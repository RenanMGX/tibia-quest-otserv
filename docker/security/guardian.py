#!/usr/bin/env python3
"""
OTServer Security Watchdog (Guardian)
Opera em modo silencioso/zero-atrito (NORMAL) observando o trafego em tempo real.
Age SOMENTE quando detecta padroes claros de ataque:
  1. Flood HTTP dinamico por IP (ex: >=120 requisicoes PHP/pagina em 10s)
  2. Abuso de download do client por IP (ex: >=8 downloads em 60s)
  3. Scanner/Exploit confirmado (ex: >=5 bloqueios WAF 403/444 em 60s)
  4. DDoS global / botnet -> ativa automaticamente o modo UNDER_ATTACK
     (limites mais rigidos e reducao de banda de download) e volta para NORMAL
     assim que o trafego normalizar.

Comandos CLI:
  otserver-guardian.py status
  otserver-guardian.py ban <ip> [duracao_segundos]
  otserver-guardian.py unban <ip>
  otserver-guardian.py clear
  otserver-guardian.py mode normal|attack
"""

import ipaddress
import json
import os
import re
import signal
import subprocess
import sys
import time
from collections import defaultdict, deque
from pathlib import Path

STATE_DIR = Path(os.environ.get("SECURITY_STATE_DIR", "/var/lib/otserver-security"))
STATE_FILE = STATE_DIR / "bans.json"
MODE_FILE = STATE_DIR / "mode.json"

HTTP_BLACKLIST = Path("/etc/nginx/conf.d/blacklist-http.conf")
STREAM_BLACKLIST = Path("/etc/nginx/stream.d/blacklist-stream.conf")
MODE_GENERAL_CONF = Path("/etc/nginx/conf.d/mode-general.conf")
MODE_PHP_CONF = Path("/etc/nginx/conf.d/mode-php.conf")
MODE_DOWNLOAD_CONF = Path("/etc/nginx/conf.d/mode-download.conf")

WATCHDOG_LOG = Path("/var/log/nginx/security_watchdog.log")
ERROR_LOG = Path("/var/log/nginx/security_error.log")

AUTOBAN_ENABLED = os.environ.get("SECURITY_AUTOBAN_ENABLED", "true").strip().lower() in (
    "1",
    "true",
    "yes",
    "on",
)
BAN_DURATION = max(60, int(os.environ.get("SECURITY_AUTOBAN_DURATION", "3600")))

# Criterios de alta confianca do Watchdog (so age com certeza de ataque)
WATCHDOG_WINDOW = max(5, int(os.environ.get("SECURITY_WATCHDOG_WINDOW", "10")))
IP_FLOOD_THRESHOLD = max(30, int(os.environ.get("SECURITY_WATCHDOG_IP_FLOOD_THRESHOLD", "120")))
DOWNLOAD_ABUSE_THRESHOLD = max(3, int(os.environ.get("SECURITY_WATCHDOG_DOWNLOAD_THRESHOLD", "8")))
WAF_ATTACK_THRESHOLD = max(3, int(os.environ.get("SECURITY_WATCHDOG_WAF_THRESHOLD", "5")))
GLOBAL_FLOOD_THRESHOLD = max(100, int(os.environ.get("SECURITY_WATCHDOG_GLOBAL_FLOOD_THRESHOLD", "500")))
UNDER_ATTACK_COOLDOWN = max(30, int(os.environ.get("SECURITY_UNDER_ATTACK_COOLDOWN", "120")))

# Perfis de limites NORMAL vs UNDER_ATTACK
HTTP_CONN_NORMAL = os.environ.get("SECURITY_HTTP_CONN_PER_IP", "150")
HTTP_BURST_NORMAL = os.environ.get("SECURITY_HTTP_RATE_BURST", "200")
PHP_BURST_NORMAL = os.environ.get("SECURITY_PHP_RATE_BURST", "80")

HTTP_CONN_ATTACK = os.environ.get("SECURITY_ATTACK_HTTP_CONN_PER_IP", "25")
HTTP_BURST_ATTACK = os.environ.get("SECURITY_ATTACK_HTTP_RATE_BURST", "40")
PHP_BURST_ATTACK = os.environ.get("SECURITY_ATTACK_PHP_RATE_BURST", "15")

DL_RATE_NORMAL = os.environ.get("SECURITY_CLIENT_DOWNLOAD_RATE", "2m")
DL_RATE_AFTER_NORMAL = os.environ.get("SECURITY_CLIENT_DOWNLOAD_RATE_AFTER", "512k")
DL_CONN_IP_NORMAL = os.environ.get("SECURITY_CLIENT_DOWNLOAD_CONN_PER_IP", "2")
DL_CONN_TOTAL_NORMAL = os.environ.get("SECURITY_CLIENT_DOWNLOAD_CONN_TOTAL", "10")

DL_RATE_ATTACK = os.environ.get("SECURITY_ATTACK_CLIENT_DOWNLOAD_RATE", "512k")
DL_CONN_IP_ATTACK = os.environ.get("SECURITY_ATTACK_CLIENT_DOWNLOAD_CONN_PER_IP", "1")
DL_CONN_TOTAL_ATTACK = os.environ.get("SECURITY_ATTACK_CLIENT_DOWNLOAD_CONN_TOTAL", "5")

RELOAD_COOLDOWN = 2.0

WHITELIST_RAW = os.environ.get(
    "SECURITY_WHITELIST_IPS",
    "127.0.0.1,::1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16",
)

WATCHDOG_RE = re.compile(r"^(\S+)\s+(\d{3})\s+(\S+)")
ERROR_CLIENT_RE = re.compile(
    r"(?:limiting requests|limiting connections).*?client:\s*([0-9a-fA-F:.]+)"
)


def log(msg: str) -> None:
    ts = time.strftime("%Y-%m-%d %H:%M:%S")
    print(f"[SECURITY-WATCHDOG {ts}] {msg}", flush=True)


def parse_whitelist() -> list:
    nets = []
    for raw in WHITELIST_RAW.split(","):
        item = raw.strip()
        if not item:
            continue
        try:
            nets.append(ipaddress.ip_network(item, strict=False))
        except ValueError:
            log(f"Aviso: entrada invalida em SECURITY_WHITELIST_IPS ignorada: {item}")
    return nets


WHITELIST_NETS = parse_whitelist()


def normalize_ip(raw_ip: str) -> str | None:
    ip_str = raw_ip.strip().strip("[]")
    try:
        return str(ipaddress.ip_address(ip_str))
    except ValueError:
        return None


def is_whitelisted(ip_str: str) -> bool:
    try:
        addr = ipaddress.ip_address(ip_str)
    except ValueError:
        return True
    return any(addr in net for net in WHITELIST_NETS)


def atomic_write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(content, encoding="utf-8")
    tmp.replace(path)


def load_bans() -> dict[str, dict]:
    if not STATE_FILE.exists():
        return {}
    try:
        data = json.loads(STATE_FILE.read_text(encoding="utf-8"))
        if isinstance(data, dict):
            return data
    except Exception as exc:
        log(f"Aviso: falha ao ler {STATE_FILE}: {exc}")
    return {}


def save_bans(bans: dict[str, dict]) -> None:
    atomic_write(STATE_FILE, json.dumps(bans, indent=2, sort_keys=True))


def load_mode() -> dict:
    if not MODE_FILE.exists():
        return {"mode": "normal", "reason": "inicial", "updated_at": time.time(), "manual": False}
    try:
        data = json.loads(MODE_FILE.read_text(encoding="utf-8"))
        if isinstance(data, dict) and data.get("mode") in ("normal", "attack"):
            return data
    except Exception:
        pass
    return {"mode": "normal", "reason": "inicial", "updated_at": time.time(), "manual": False}


def write_mode_configs(mode: str, reason: str, manual: bool = False) -> None:
    if mode == "attack":
        atomic_write(
            MODE_GENERAL_CONF,
            f"limit_conn http_conn_ip {HTTP_CONN_ATTACK};\n"
            f"limit_req zone=http_general_attack burst={HTTP_BURST_ATTACK} nodelay;\n",
        )
        atomic_write(
            MODE_PHP_CONF,
            f"limit_conn http_conn_ip {HTTP_CONN_ATTACK};\n"
            f"limit_req zone=http_php_attack burst={PHP_BURST_ATTACK} nodelay;\n",
        )
        atomic_write(
            MODE_DOWNLOAD_CONF,
            f"limit_conn client_dl_ip {DL_CONN_IP_ATTACK};\n"
            f"limit_conn client_dl_global {DL_CONN_TOTAL_ATTACK};\n"
            f"limit_req zone=client_dl_req burst=1 nodelay;\n"
            f"limit_rate_after 256k;\n"
            f"limit_rate {DL_RATE_ATTACK};\n",
        )
    else:
        atomic_write(
            MODE_GENERAL_CONF,
            f"limit_conn http_conn_ip {HTTP_CONN_NORMAL};\n"
            f"limit_req zone=http_general_normal burst={HTTP_BURST_NORMAL} nodelay;\n",
        )
        atomic_write(
            MODE_PHP_CONF,
            f"limit_conn http_conn_ip {HTTP_CONN_NORMAL};\n"
            f"limit_req zone=http_php_normal burst={PHP_BURST_NORMAL} nodelay;\n",
        )
        atomic_write(
            MODE_DOWNLOAD_CONF,
            f"limit_conn client_dl_ip {DL_CONN_IP_NORMAL};\n"
            f"limit_conn client_dl_global {DL_CONN_TOTAL_NORMAL};\n"
            f"limit_req zone=client_dl_req burst=5 nodelay;\n"
            f"limit_rate_after {DL_RATE_AFTER_NORMAL};\n"
            f"limit_rate {DL_RATE_NORMAL};\n",
        )

    atomic_write(
        MODE_FILE,
        json.dumps(
            {"mode": mode, "reason": reason, "updated_at": time.time(), "manual": manual},
            indent=2,
        ),
    )


def write_nginx_blacklists(bans: dict[str, dict]) -> None:
    now = time.time()
    active_ips = sorted(
        ip
        for ip, info in bans.items()
        if info.get("expires_at", 0) == 0 or info.get("expires_at", 0) > now
    )
    header = "# Gerado automaticamente pelo OTServer Security Watchdog\n"
    body = "".join(f"deny {ip};\n" for ip in active_ips)
    content = header + body
    atomic_write(HTTP_BLACKLIST, content)
    atomic_write(STREAM_BLACKLIST, content)


def reload_nginx() -> bool:
    try:
        res = subprocess.run(
            ["nginx", "-s", "reload"],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=10,
        )
        if res.returncode != 0:
            log(f"Erro ao recarregar nginx: {res.stderr.strip()}")
            return False
        return True
    except Exception as exc:
        log(f"Excecao ao recarregar nginx: {exc}")
        return False


def prune_expired(bans: dict[str, dict]) -> list[str]:
    now = time.time()
    expired = [
        ip
        for ip, info in bans.items()
        if info.get("expires_at", 0) > 0 and info["expires_at"] <= now
    ]
    for ip in expired:
        del bans[ip]
    return expired


def cmd_status() -> int:
    bans = load_bans()
    expired = prune_expired(bans)
    if expired:
        save_bans(bans)
        write_nginx_blacklists(bans)

    mode_info = load_mode()
    mode_label = (
        "UNDER_ATTACK (Escudo rigido ativo)"
        if mode_info.get("mode") == "attack"
        else "NORMAL (Watchdog passivo - zero atrito)"
    )

    now = time.time()
    print("=== OTServer Security Watchdog Status ===")
    print(f"Modo atual     : {mode_label}")
    print(f"Motivo do modo : {mode_info.get('reason', '-')}")
    print(f"Auto-ban ativo : {AUTOBAN_ENABLED}")
    print(f"Gatilho IP     : {IP_FLOOD_THRESHOLD} req dinamicas/{WATCHDOG_WINDOW}s | {DOWNLOAD_ABUSE_THRESHOLD} downloads/60s | {WAF_ATTACK_THRESHOLD} WAF/60s")
    print(f"Gatilho Global : {GLOBAL_FLOOD_THRESHOLD} req dinamicas/{WATCHDOG_WINDOW}s (cooldown {UNDER_ATTACK_COOLDOWN}s)")
    print(f"Duracao do ban : {BAN_DURATION}s")
    print(f"Whitelist      : {WHITELIST_RAW}")
    print(f"IPs banidos    : {len(bans)}")
    if bans:
        print("")
        print(f"{'IP':<40} {'RESTANTE':<12} {'MOTIVO'}")
        print("-" * 78)
        for ip, info in sorted(bans.items()):
            exp = info.get("expires_at", 0)
            rem = "permanente" if exp == 0 else f"{max(0, int(exp - now))}s"
            reason = info.get("reason", "-")
            print(f"{ip:<40} {rem:<12} {reason}")
    return 0


def cmd_ban(raw_ip: str, duration: int) -> int:
    ip = normalize_ip(raw_ip)
    if not ip:
        print(f"[ERRO] IP invalido: {raw_ip}", file=sys.stderr)
        return 1
    if is_whitelisted(ip):
        print(f"[ERRO] IP {ip} esta na whitelist (SECURITY_WHITELIST_IPS).", file=sys.stderr)
        return 1

    bans = load_bans()
    now = time.time()
    bans[ip] = {
        "banned_at": now,
        "expires_at": 0 if duration <= 0 else now + duration,
        "reason": "manual",
    }
    save_bans(bans)
    write_nginx_blacklists(bans)
    reload_nginx()
    dur_label = "permanente" if duration <= 0 else f"{duration}s"
    print(f"[OK] IP {ip} banido ({dur_label}).")
    return 0


def cmd_unban(raw_ip: str) -> int:
    ip = normalize_ip(raw_ip)
    if not ip:
        print(f"[ERRO] IP invalido: {raw_ip}", file=sys.stderr)
        return 1
    bans = load_bans()
    if ip not in bans:
        print(f"[INFO] IP {ip} nao esta banido.")
        return 0
    del bans[ip]
    save_bans(bans)
    write_nginx_blacklists(bans)
    reload_nginx()
    print(f"[OK] IP {ip} removido da lista de bloqueio.")
    return 0


def cmd_clear() -> int:
    save_bans({})
    write_nginx_blacklists({})
    reload_nginx()
    print("[OK] Todos os bans foram limpos.")
    return 0


def cmd_mode(target: str) -> int:
    target = target.strip().lower()
    if target not in ("normal", "attack"):
        print("Uso: otserver-guardian.py mode normal|attack", file=sys.stderr)
        return 1
    write_mode_configs(target, f"manual:{target}", manual=(target == "attack"))
    reload_nginx()
    print(f"[OK] Modo alterado para {target.upper()}.")
    return 0


class LogTailer:
    def __init__(self, path: Path) -> None:
        self.path = path
        self.fp = None
        self.inode = None

    def _open_if_needed(self, seek_end: bool = False) -> None:
        if not self.path.exists():
            return
        try:
            st = self.path.stat()
        except OSError:
            return
        if self.fp is None or self.inode != st.st_ino or st.st_size < self.fp.tell():
            if self.fp is not None:
                try:
                    self.fp.close()
                except OSError:
                    pass
            self.fp = self.path.open("r", encoding="utf-8", errors="ignore")
            self.inode = st.st_ino
            if seek_end:
                self.fp.seek(0, os.SEEK_END)

    def read_lines(self) -> list[str]:
        self._open_if_needed(seek_end=False)
        if self.fp is None:
            return []
        lines = []
        while True:
            line = self.fp.readline()
            if not line:
                break
            lines.append(line)
        return lines

    def seek_to_end(self) -> None:
        self._open_if_needed(seek_end=True)


def trim_deque(q: deque, cutoff: float) -> None:
    while q and q[0] < cutoff:
        q.popleft()


def run_daemon() -> int:
    running = True

    def handle_signal(_signum, _frame):
        nonlocal running
        running = False

    signal.signal(signal.SIGTERM, handle_signal)
    signal.signal(signal.SIGINT, handle_signal)

    bans = load_bans()
    prune_expired(bans)
    save_bans(bans)
    write_nginx_blacklists(bans)

    # Sempre inicia em modo NORMAL (zero atrito)
    current_mode = "normal"
    write_mode_configs("normal", "startup", manual=False)
    last_attack_seen = 0.0

    if not AUTOBAN_ENABLED:
        log("Auto-ban desabilitado (SECURITY_AUTOBAN_ENABLED=false). Watchdog em modo apenas observacao.")
        while running:
            time.sleep(5)
        return 0

    log(
        f"Watchdog iniciado em modo NORMAL: "
        f"ip_flood={IP_FLOOD_THRESHOLD}/{WATCHDOG_WINDOW}s, "
        f"download_abuse={DOWNLOAD_ABUSE_THRESHOLD}/60s, "
        f"waf={WAF_ATTACK_THRESHOLD}/60s, "
        f"global_ddos={GLOBAL_FLOOD_THRESHOLD}/{WATCHDOG_WINDOW}s"
    )

    watchdog_tailer = LogTailer(WATCHDOG_LOG)
    error_tailer = LogTailer(ERROR_LOG)
    watchdog_tailer.seek_to_end()
    error_tailer.seek_to_end()

    ip_dynamic_hits: dict[str, deque] = defaultdict(deque)
    ip_download_hits: dict[str, deque] = defaultdict(deque)
    ip_waf_hits: dict[str, deque] = defaultdict(deque)
    ip_limit_hits: dict[str, deque] = defaultdict(deque)
    global_dynamic_hits: deque = deque()
    global_download_hits: deque = deque()
    recent_bans: deque = deque()

    dirty_bans = False
    dirty_mode = False
    last_reload = 0.0
    last_prune = time.time()

    def ban_ip(ip: str, reason: str) -> None:
        nonlocal dirty_bans, last_attack_seen
        if is_whitelisted(ip) or ip in bans:
            return
        now = time.time()
        bans[ip] = {
            "banned_at": now,
            "expires_at": now + BAN_DURATION,
            "reason": reason,
        }
        recent_bans.append(now)
        last_attack_seen = now
        dirty_bans = True
        ip_dynamic_hits.pop(ip, None)
        ip_download_hits.pop(ip, None)
        ip_waf_hits.pop(ip, None)
        ip_limit_hits.pop(ip, None)
        log(f"ATAQUE CONFIRMADO - BAN {ip} por {BAN_DURATION}s ({reason})")

    def trigger_under_attack(reason: str) -> None:
        nonlocal current_mode, dirty_mode, last_attack_seen
        last_attack_seen = time.time()
        if current_mode != "attack":
            current_mode = "attack"
            write_mode_configs("attack", reason, manual=False)
            dirty_mode = True
            log(f"ALERTA DDOS - Ativando modo UNDER_ATTACK ({reason})")

    while running:
        now = time.time()

        for line in watchdog_tailer.read_lines():
            m = WATCHDOG_RE.match(line)
            if not m:
                continue
            raw_ip, status, kind = m.group(1), m.group(2), m.group(3)
            ip = normalize_ip(raw_ip)
            if not ip:
                continue

            # Trafego dinamico global (usado para detectar DDoS distribuido/botnet)
            if kind in ("php", "page"):
                global_dynamic_hits.append(now)
                if not is_whitelisted(ip) and ip not in bans:
                    q = ip_dynamic_hits[ip]
                    q.append(now)
                    trim_deque(q, now - WATCHDOG_WINDOW)
                    if len(q) >= IP_FLOOD_THRESHOLD:
                        ban_ip(ip, f"http_flood ({len(q)} req/{WATCHDOG_WINDOW}s)")

            elif kind == "download":
                global_download_hits.append(now)
                if not is_whitelisted(ip) and ip not in bans:
                    q = ip_download_hits[ip]
                    q.append(now)
                    trim_deque(q, now - 60.0)
                    if len(q) >= DOWNLOAD_ABUSE_THRESHOLD:
                        ban_ip(ip, f"download_flood ({len(q)} req/60s)")

            # Assinaturas de ataque confirmadas pelo WAF (403/444)
            if status in ("403", "444") and not is_whitelisted(ip) and ip not in bans:
                q = ip_waf_hits[ip]
                q.append(now)
                trim_deque(q, now - 60.0)
                if len(q) >= WAF_ATTACK_THRESHOLD:
                    ban_ip(ip, f"waf_exploit ({len(q)} hits/60s)")

            # Estouro repetido do teto de emergencia (429)
            elif status == "429" and not is_whitelisted(ip) and ip not in bans:
                q = ip_limit_hits[ip]
                q.append(now)
                trim_deque(q, now - 30.0)
                if len(q) >= 25:
                    ban_ip(ip, f"rate_limit_flood ({len(q)}x 429/30s)")

        for line in error_tailer.read_lines():
            m = ERROR_CLIENT_RE.search(line)
            if m:
                ip = normalize_ip(m.group(1))
                if ip and not is_whitelisted(ip) and ip not in bans:
                    q = ip_limit_hits[ip]
                    q.append(now)
                    trim_deque(q, now - 30.0)
                    if len(q) >= 25:
                        ban_ip(ip, f"conn_flood ({len(q)}x/30s)")

        # Avalia condicoes globais de ataque (DDoS / Botnet / Flood de downloads)
        trim_deque(global_dynamic_hits, now - WATCHDOG_WINDOW)
        trim_deque(global_download_hits, now - 30.0)
        trim_deque(recent_bans, now - 60.0)

        if len(global_dynamic_hits) >= GLOBAL_FLOOD_THRESHOLD:
            trigger_under_attack(f"global_http_flood ({len(global_dynamic_hits)} req/{WATCHDOG_WINDOW}s)")
        elif len(recent_bans) >= 5:
            trigger_under_attack(f"botnet_detected ({len(recent_bans)} IPs banidos/60s)")
        elif len(global_download_hits) >= 40:
            trigger_under_attack(f"global_download_flood ({len(global_download_hits)} req/30s)")

        # Retorno automatico para NORMAL apos o cooldown sem novos sinais de ataque
        if current_mode == "attack" and (now - last_attack_seen >= UNDER_ATTACK_COOLDOWN):
            mode_state = load_mode()
            if not mode_state.get("manual", False):
                current_mode = "normal"
                write_mode_configs("normal", "cooldown_recovered", manual=False)
                dirty_mode = True
                log("Trafego normalizado - Retornando automaticamente ao modo NORMAL (zero atrito).")

        # Limpeza periodica de bans expirados e memoria
        if now - last_prune >= 15.0:
            expired = prune_expired(bans)
            if expired:
                for ip in expired:
                    log(f"BAN EXPIRADO: {ip} desbloqueado automaticamente")
                dirty_bans = True
            for bucket, win in (
                (ip_dynamic_hits, WATCHDOG_WINDOW),
                (ip_download_hits, 60.0),
                (ip_waf_hits, 60.0),
                (ip_limit_hits, 30.0),
            ):
                cutoff = now - win
                stale = [ip for ip, q in bucket.items() if not q or q[-1] < cutoff]
                for ip in stale:
                    del bucket[ip]
            last_prune = now

        if (dirty_bans or dirty_mode) and (now - last_reload >= RELOAD_COOLDOWN):
            if dirty_bans:
                save_bans(bans)
                write_nginx_blacklists(bans)
            if reload_nginx():
                dirty_bans = False
                dirty_mode = False
                last_reload = now

        time.sleep(1.0)

    log("Encerrando watchdog de seguranca.")
    return 0


def main() -> int:
    if len(sys.argv) < 2 or sys.argv[1] == "daemon":
        return run_daemon()
    cmd = sys.argv[1].lower()
    if cmd == "status":
        return cmd_status()
    if cmd == "ban":
        if len(sys.argv) < 3:
            print("Uso: otserver-guardian.py ban <ip> [segundos]", file=sys.stderr)
            return 1
        dur = int(sys.argv[3]) if len(sys.argv) >= 4 else BAN_DURATION
        return cmd_ban(sys.argv[2], dur)
    if cmd == "unban":
        if len(sys.argv) < 3:
            print("Uso: otserver-guardian.py unban <ip>", file=sys.stderr)
            return 1
        return cmd_unban(sys.argv[2])
    if cmd == "clear":
        return cmd_clear()
    if cmd == "mode":
        if len(sys.argv) < 3:
            print("Uso: otserver-guardian.py mode normal|attack", file=sys.stderr)
            return 1
        return cmd_mode(sys.argv[2])
    print(f"Comando desconhecido: {cmd}", file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
