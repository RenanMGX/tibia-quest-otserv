#!/usr/bin/env python3
"""Lightweight RFC 6455 WebSocket-to-TCP proxy + WebClient telemetry logger."""

import asyncio
import base64
import hashlib
import json
import logging
from logging.handlers import RotatingFileHandler
import os
import socket
import struct
import sys
import time

WS_GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"

LISTEN_HOST = os.environ.get("WS_PROXY_HOST", "127.0.0.1")
LISTEN_PORT = int(os.environ.get("WS_PROXY_PORT", "8080"))
TARGET_HOST = os.environ.get("GAME_TCP_HOST", "otserver-game")
LOGIN_PORT = int(os.environ.get("GAME_LOGIN_PORT", "7171"))
WORLD_PORT = int(os.environ.get("GAME_WORLD_PORT", "7172"))
MAX_WS_FRAME_BYTES = 262144  # 256 KB max per frame to isolate one client from blocking others
STREAM_BUFFER_LIMIT = 262144
WRITE_TIMEOUT_SECONDS = 30.0
PING_INTERVAL_SECONDS = 20.0
READ_TIMEOUT_SECONDS = 120.0
MAX_TOTAL_CONNECTIONS = int(os.environ.get("WS_MAX_TOTAL_CONNECTIONS", "500"))
MAX_CONNECTIONS_PER_IP = int(os.environ.get("WS_MAX_CONNECTIONS_PER_IP", "12"))
TELEMETRY_MAX_BODY_BYTES = 32768
TELEMETRY_RATE_LIMIT_PER_MIN = 90
TELEMETRY_LOG_FILE = os.environ.get("WEBCLIENT_LOG_FILE", "/tmp/webclient-debug.log")
PORT_MAP = {
    LOGIN_PORT: LOGIN_PORT,
    WORLD_PORT: WORLD_PORT,
    443: WORLD_PORT,
}

_active_total = 0
_active_per_ip: dict[str, int] = {}
_telemetry_rate: dict[str, list[float]] = {}


def setup_logger() -> logging.Logger:
    logger = logging.getLogger("webclient")
    logger.setLevel(logging.INFO)
    logger.propagate = False
    formatter = logging.Formatter(
        fmt="%(asctime)s %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )
    formatter.converter = time.gmtime

    stream_handler = logging.StreamHandler(sys.stdout)
    stream_handler.setFormatter(formatter)
    logger.addHandler(stream_handler)

    try:
        file_handler = RotatingFileHandler(
            TELEMETRY_LOG_FILE,
            maxBytes=5 * 1024 * 1024,
            backupCount=2,
            encoding="utf-8",
        )
        file_handler.setFormatter(formatter)
        logger.addHandler(file_handler)
    except OSError:
        pass

    return logger


LOG = setup_logger()


def sanitize_log_text(value: object, max_len: int = 800) -> str:
    text = str(value or "")
    text = text.replace("\r", " ").replace("\n", " | ")
    if len(text) > max_len:
        text = text[:max_len] + "...(truncated)"
    return text


def allow_telemetry_ip(client_ip: str) -> bool:
    now = time.monotonic()
    cutoff = now - 60.0
    if len(_telemetry_rate) > 1000:
        stale = [ip for ip, ts_list in _telemetry_rate.items() if not ts_list or ts_list[-1] < cutoff]
        for ip in stale:
            _telemetry_rate.pop(ip, None)
    bucket = _telemetry_rate.get(client_ip)
    if bucket is None:
        _telemetry_rate[client_ip] = [now]
        return True
    bucket = [t for t in bucket if t >= cutoff]
    if len(bucket) >= TELEMETRY_RATE_LIMIT_PER_MIN:
        _telemetry_rate[client_ip] = bucket
        return False
    bucket.append(now)
    _telemetry_rate[client_ip] = bucket
    return True


async def handle_telemetry(
    ws_reader: asyncio.StreamReader,
    ws_writer: asyncio.StreamWriter,
    headers: dict[str, str],
    client_ip: str,
) -> None:
    try:
        raw_len = headers.get("content-length", "0").strip()
        content_length = int(raw_len) if raw_len.isdigit() else 0
        if content_length <= 0 or content_length > TELEMETRY_MAX_BODY_BYTES:
            ws_writer.write(b"HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            return

        body = await asyncio.wait_for(ws_reader.readexactly(content_length), timeout=5.0)
        if not allow_telemetry_ip(client_ip):
            ws_writer.write(b"HTTP/1.1 429 Too Many Requests\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            return

        payload = json.loads(body.decode("utf-8", errors="replace"))
        if not isinstance(payload, dict):
            ws_writer.write(b"HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            return

        sid = sanitize_log_text(payload.get("sid", "-"), 32)
        ver = sanitize_log_text(payload.get("ver", "-"), 24)
        events = payload.get("events")
        if not isinstance(events, list):
            events = [payload]

        for ev in events[:30]:
            if not isinstance(ev, dict):
                continue
            level = sanitize_log_text(ev.get("level", "INFO"), 12).upper()
            ev_type = sanitize_log_text(ev.get("type", "log"), 32)
            msg = sanitize_log_text(ev.get("msg", ""), 1000)
            extra = ev.get("extra")
            extra_str = ""
            if extra is not None:
                if isinstance(extra, (dict, list)):
                    extra_str = " extra=" + sanitize_log_text(
                        json.dumps(extra, ensure_ascii=False, separators=(",", ":")), 600
                    )
                else:
                    extra_str = " extra=" + sanitize_log_text(extra, 600)
            LOG.info(
                "[WEBCLIENT] [ip=%s] [sid=%s] [v=%s] [%s] [%s] %s%s",
                client_ip,
                sid,
                ver,
                level,
                ev_type,
                msg,
                extra_str,
            )

        ws_writer.write(b"HTTP/1.1 204 No Content\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n")
        await ws_writer.drain()
    except Exception as exc:
        LOG.info("[WEBCLIENT] [ip=%s] [ERROR] [telemetry_parse] %s", client_ip, sanitize_log_text(exc, 200))
        try:
            ws_writer.write(b"HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
        except Exception:
            pass


def encode_ws_frame(opcode: int, payload: bytes) -> bytes:
    header = bytearray([0x80 | (opcode & 0x0F)])
    length = len(payload)
    if length < 126:
        header.append(length)
    elif length < 65536:
        header.append(126)
        header.extend(struct.pack("!H", length))
    else:
        header.append(127)
        header.extend(struct.pack("!Q", length))
    return bytes(header) + payload


async def read_ws_frame(reader: asyncio.StreamReader) -> tuple[bool, int, bytes] | None:
    try:
        hdr = await reader.readexactly(2)
    except (asyncio.IncompleteReadError, ConnectionError):
        return None

    b1, b2 = hdr[0], hdr[1]
    fin = bool(b1 & 0x80)
    opcode = b1 & 0x0F
    masked = bool(b2 & 0x80)
    length = b2 & 0x7F

    if length == 126:
        length = struct.unpack("!H", await reader.readexactly(2))[0]
    elif length == 127:
        length = struct.unpack("!Q", await reader.readexactly(8))[0]

    if length > MAX_WS_FRAME_BYTES:
        raise ValueError(f"WebSocket frame exceeds max allowed size ({length} > {MAX_WS_FRAME_BYTES})")

    mask_key = await reader.readexactly(4) if masked else b""
    raw_payload = await reader.readexactly(length) if length > 0 else b""

    if masked and length > 0:
        repeated_mask = (mask_key * ((length + 3) // 4))[:length]
        payload_bytes = (
            int.from_bytes(raw_payload, "big") ^ int.from_bytes(repeated_mask, "big")
        ).to_bytes(length, "big")
    else:
        payload_bytes = raw_payload

    return fin, opcode, payload_bytes


async def handle_client(ws_reader: asyncio.StreamReader, ws_writer: asyncio.StreamWriter) -> None:
    global _active_total
    tcp_writer: asyncio.StreamWriter | None = None
    client_ip = "unknown"
    counted = False
    started_at = time.monotonic()
    target_port = 0
    bytes_in = 0
    bytes_out = 0
    close_reason = "unknown"

    try:
        raw_req = await asyncio.wait_for(ws_reader.readuntil(b"\r\n\r\n"), timeout=10.0)
        lines = raw_req.decode("latin1").split("\r\n")
        request_line = lines[0].split()
        if len(request_line) < 2:
            ws_writer.close()
            return

        method = request_line[0].upper()
        path = request_line[1].split("?", 1)[0].rstrip("/")

        headers = {}
        for line in lines[1:]:
            if ":" in line:
                k, v = line.split(":", 1)
                headers[k.strip().lower()] = v.strip()

        fwd = headers.get("x-forwarded-for", "")
        client_ip = (
            fwd.split(",")[0].strip()
            if fwd
            else headers.get("x-real-ip", "").strip()
        )
        if not client_ip:
            peer = ws_writer.get_extra_info("peername")
            client_ip = peer[0] if peer else "unknown"

        if path == "/play/telemetry":
            if method == "OPTIONS":
                ws_writer.write(b"HTTP/1.1 204 No Content\r\nConnection: close\r\n\r\n")
                await ws_writer.drain()
            elif method == "POST":
                await handle_telemetry(ws_reader, ws_writer, headers, client_ip)
            else:
                ws_writer.write(b"HTTP/1.1 405 Method Not Allowed\r\nConnection: close\r\n\r\n")
                await ws_writer.drain()
            return

        port_str = path.rsplit("/", 1)[-1]
        if not port_str.isdigit() or int(port_str) not in PORT_MAP:
            ws_writer.write(b"HTTP/1.1 403 Forbidden\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            ws_writer.close()
            return

        target_port = PORT_MAP[int(port_str)]

        if _active_total >= MAX_TOTAL_CONNECTIONS or _active_per_ip.get(client_ip, 0) >= MAX_CONNECTIONS_PER_IP:
            LOG.info(
                "[WS-PROXY] [ip=%s] [port=%d] REJECTED rate_limit active_total=%d active_ip=%d",
                client_ip,
                target_port,
                _active_total,
                _active_per_ip.get(client_ip, 0),
            )
            ws_writer.write(b"HTTP/1.1 429 Too Many Requests\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            ws_writer.close()
            return

        _active_total += 1
        _active_per_ip[client_ip] = _active_per_ip.get(client_ip, 0) + 1
        counted = True

        ws_key = headers.get("sec-websocket-key")
        if not ws_key:
            ws_writer.write(b"HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            ws_writer.close()
            return

        accept_val = base64.b64encode(
            hashlib.sha1((ws_key + WS_GUID).encode("ascii")).digest()
        ).decode("ascii")

        resp = [
            "HTTP/1.1 101 Switching Protocols",
            "Upgrade: websocket",
            "Connection: Upgrade",
            f"Sec-WebSocket-Accept: {accept_val}",
        ]
        protocols = headers.get("sec-websocket-protocol", "")
        if "binary" in [p.strip().lower() for p in protocols.split(",")]:
            resp.append("Sec-WebSocket-Protocol: binary")
        resp.append("\r\n")

        try:
            tcp_reader, tcp_writer = await asyncio.wait_for(
                asyncio.open_connection(TARGET_HOST, target_port, limit=STREAM_BUFFER_LIMIT),
                timeout=10.0,
            )
        except Exception as exc:
            close_reason = f"tcp_connect_error:{type(exc).__name__}:{exc}"
            LOG.info("[WS-PROXY] [ip=%s] [port=%d] ERROR %s", client_ip, target_port, close_reason)
            return

        for writer in (ws_writer, tcp_writer):
            sock = writer.get_extra_info("socket")
            if sock is not None:
                try:
                    sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
                except OSError:
                    pass

        ws_writer.write("\r\n".join(resp).encode("ascii"))
        await asyncio.wait_for(ws_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)
        if target_port == WORLD_PORT:
            LOG.info("[WS-PROXY] [ip=%s] [port=%d] OPEN", client_ip, target_port)

        ws_write_lock = asyncio.Lock()

        async def send_ws_frame(opcode: int, payload: bytes) -> None:
            async with ws_write_lock:
                ws_writer.write(encode_ws_frame(opcode, payload))
                await asyncio.wait_for(ws_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)

        async def ws_to_tcp() -> str:
            nonlocal bytes_in
            frag_buf = bytearray()
            while True:
                try:
                    frame = await asyncio.wait_for(read_ws_frame(ws_reader), timeout=READ_TIMEOUT_SECONDS)
                except asyncio.TimeoutError:
                    return "ws_read_timeout"
                except ValueError as exc:
                    return f"ws_frame_error:{exc}"
                if frame is None:
                    return "ws_eof"
                fin, opcode, payload = frame
                if opcode == 0x8:  # Close
                    code = struct.unpack("!H", payload[:2])[0] if len(payload) >= 2 else 0
                    return f"ws_close_frame(code={code})"
                if opcode == 0x9:  # Ping
                    await send_ws_frame(0xA, payload)
                    continue
                if opcode == 0xA:  # Pong
                    continue
                if opcode in (0x1, 0x2):
                    if fin:
                        bytes_in += len(payload)
                        tcp_writer.write(payload)
                        await asyncio.wait_for(tcp_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)
                    else:
                        if len(payload) > MAX_WS_FRAME_BYTES:
                            return "ws_frag_too_large"
                        frag_buf = bytearray(payload)
                elif opcode == 0x0:
                    if len(frag_buf) + len(payload) > MAX_WS_FRAME_BYTES:
                        return "ws_frag_too_large"
                    frag_buf.extend(payload)
                    if fin:
                        bytes_in += len(frag_buf)
                        tcp_writer.write(bytes(frag_buf))
                        await asyncio.wait_for(tcp_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)
                        frag_buf.clear()

        async def tcp_to_ws() -> str:
            nonlocal bytes_out
            while True:
                try:
                    header = await tcp_reader.readexactly(2)
                except (asyncio.IncompleteReadError, ConnectionError):
                    return "tcp_eof"
                pkt_len = struct.unpack("<H", header)[0]
                if pkt_len == 0:
                    continue
                try:
                    body = await tcp_reader.readexactly(pkt_len)
                except (asyncio.IncompleteReadError, ConnectionError):
                    return "tcp_eof_body"
                pkt = header + body
                bytes_out += len(pkt)
                await send_ws_frame(0x2, pkt)

        async def ws_heartbeat() -> str:
            while True:
                await asyncio.sleep(PING_INTERVAL_SECONDS)
                await send_ws_frame(0x9, b"hb")

        tasks = [
            asyncio.create_task(ws_to_tcp(), name="ws_to_tcp"),
            asyncio.create_task(tcp_to_ws(), name="tcp_to_ws"),
            asyncio.create_task(ws_heartbeat(), name="ws_heartbeat"),
        ]
        done, pending = await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
        for t in done:
            try:
                res = t.result()
                close_reason = f"{t.get_name()}:{res}"
            except Exception as exc:
                close_reason = f"{t.get_name()}:{type(exc).__name__}:{exc}"
        for task in pending:
            task.cancel()
        await asyncio.gather(*pending, return_exceptions=True)
        # Graceful WS close (1000) so the browser does not report code 1006 (abnormal closure)
        if "tcp_eof" in close_reason or "tcp_to_ws" in close_reason:
            try:
                ws_writer.write(encode_ws_frame(0x8, struct.pack("!H", 1000)))
                await asyncio.wait_for(ws_writer.drain(), timeout=2.0)
            except Exception:
                pass
    except Exception as exc:
        close_reason = f"exception:{type(exc).__name__}:{exc}"
    finally:
        if counted:
            duration = time.monotonic() - started_at
            # Log world-port sessions or any abnormal close on login port
            if target_port == WORLD_PORT or not close_reason.startswith(("tcp_to_ws:tcp_eof", "ws_to_tcp:ws_close_frame")):
                LOG.info(
                    "[WS-PROXY] [ip=%s] [port=%d] CLOSED reason=%s dur=%.1fs in=%dB out=%dB",
                    client_ip,
                    target_port,
                    sanitize_log_text(close_reason, 200),
                    duration,
                    bytes_in,
                    bytes_out,
                )
            _active_total = max(0, _active_total - 1)
            rem = _active_per_ip.get(client_ip, 1) - 1
            if rem <= 0:
                _active_per_ip.pop(client_ip, None)
            else:
                _active_per_ip[client_ip] = rem
        if tcp_writer is not None:
            tcp_writer.close()
        ws_writer.close()


async def main() -> None:
    server = await asyncio.start_server(
        handle_client, LISTEN_HOST, LISTEN_PORT, limit=STREAM_BUFFER_LIMIT
    )
    LOG.info(
        "[WS-PROXY] Listening on %s:%d -> %s:%s (telemetry=/play/telemetry, logfile=%s)",
        LISTEN_HOST,
        LISTEN_PORT,
        TARGET_HOST,
        PORT_MAP,
        TELEMETRY_LOG_FILE,
    )
    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    asyncio.run(main())
