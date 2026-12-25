#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Automação CLI para geração de outfits 64x64 (4 direções + caminhada fluida estilo Tibia)
usando PixelLab API v2 (Animation-to-Animation / Transfer Outfit ou Skeleton v3) +
pós-processamento via Aseprite CLI (`aseprite -b`) e fatiamento 2x2 (32x32) na ordem
exata do ObjectBuilder.

Uso rápido:
  py scripts/gerar_outfit.py --name flamefury_mage --prompt "mago piromante com armadura rubro-dourada e chamas arcanas"

Requer PIXELLAB_API_KEY definida no arquivo .env (ou variável de ambiente).
NÃO modifica Tibia.dat, Tibia.spr, outfits.xml nem arquivos do servidor.
"""

from __future__ import annotations

import argparse
import base64
import io
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from collections import deque
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

from PIL import Image

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TEMPLATE = REPO_ROOT / "scripts" / "templates" / "walk_64x64_base.png"
DEFAULT_OUTPUT_ROOT = REPO_ROOT / "output_outfits"
PIXELLAB_API_BASE = "https://api.pixellab.ai/v2"

# Ordem canônica das 4 direções no Tibia.dat / ObjectBuilder (px = 0, 1, 2, 3)
TIBIA_DIRECTIONS: Tuple[str, ...] = ("north", "east", "south", "west")

# Ordem interna 2x2 (32x32) de cada frame 64x64 no Tibia.dat / ObjectBuilder:
#   dx = (w - 1 - x) * 32, dy = (h - 1 - y) * 32 para w=2, h=2
OBJECTBUILDER_QUADRANTS: Tuple[Tuple[str, int, int, Tuple[int, int, int, int]], ...] = (
    ("01_BR_anchor_x0y0", 0, 0, (32, 32, 64, 64)),  # Quadrante inferior direito (pés / âncora)
    ("02_BL_x1y0", 1, 0, (0, 32, 32, 64)),          # Quadrante inferior esquerdo
    ("03_TR_x0y1", 0, 1, (32, 0, 64, 32)),          # Quadrante superior direito
    ("04_TL_x1y1", 1, 1, (0, 0, 32, 32)),           # Quadrante superior esquerdo
)


# ---------------------------------------------------------------------------
# Utilitários de ambiente (.env) e sanitização
# ---------------------------------------------------------------------------

def load_dotenv_key(key_name: str, env_file: Optional[Path] = None) -> Optional[str]:
    """Lê `key_name` do ambiente ou do arquivo `.env` sem expor nem hardcodar segredos."""
    val = os.environ.get(key_name, "").strip()
    if val:
        return val

    candidates = [env_file] if env_file else [REPO_ROOT / ".env", Path.cwd() / ".env"]
    for path in candidates:
        if not path or not path.is_file():
            continue
        for raw_line in path.read_text(encoding="utf-8", errors="replace").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("export "):
                line = line[7:].strip()
            if "=" not in line:
                continue
            k, v = line.split("=", 1)
            if k.strip() != key_name:
                continue
            v = v.strip()
            if len(v) >= 2 and v[0] == v[-1] and v[0] in ("'", '"'):
                v = v[1:-1].strip()
            elif " #" in v:
                v = v.split(" #", 1)[0].strip()
            if v:
                return v
    return None


def slugify_name(name: str) -> str:
    slug = re.sub(r"[^a-zA-Z0-9_-]+", "_", name.strip().lower()).strip("_")
    if not slug:
        raise ValueError("O parâmetro --name precisa conter letras ou números válidos.")
    return slug


# ---------------------------------------------------------------------------
# Geometria de pixels, limpeza de transparência e âncora dos pés (64x64)
# ---------------------------------------------------------------------------

def image_to_b64_png(im: Image.Image) -> str:
    buf = io.BytesIO()
    im.convert("RGBA").save(buf, format="PNG")
    return base64.b64encode(buf.getvalue()).decode("ascii")


def b64_to_image(b64_str: str) -> Image.Image:
    payload = b64_str.strip()
    if payload.startswith("data:") and "," in payload:
        payload = payload.split(",", 1)[1]
    raw = base64.b64decode(payload)
    im = Image.open(io.BytesIO(raw))
    im.load()
    return im.convert("RGBA")


def compute_foot_anchor(im: Image.Image, band_height: int = 5) -> Optional[Tuple[float, float]]:
    """Retorna o centroide (x, y) ponderado por alpha da faixa inferior dos pés."""
    rgba = im.convert("RGBA")
    alpha = rgba.getchannel("A")
    bbox = alpha.getbbox()
    if not bbox:
        return None
    x0, y0, x1, y1 = bbox
    y_start = max(y0, y1 - band_height)
    px = alpha.load()
    sum_x = 0.0
    sum_y = 0.0
    total_w = 0.0
    for y in range(y_start, y1):
        for x in range(x0, x1):
            a = px[x, y]
            if a > 32:
                sum_x += x * a
                sum_y += y * a
                total_w += a
    if total_w <= 0:
        return ((x0 + x1 - 1) / 2.0, float(y1 - 1))
    return (sum_x / total_w, sum_y / total_w)


def clean_sprite_transparency(im: Image.Image, alpha_cutoff: int = 24) -> Image.Image:
    """
    Remove fundo residual sólido (caso todos os cantos venham opacos da IA) e zera
    ruídos semitransparentes quase invisíveis para manter pixel art limpa no Tibia.
    """
    out = im.convert("RGBA").copy()
    w, h = out.size
    px = out.load()

    corners = [px[0, 0], px[w - 1, 0], px[0, h - 1], px[w - 1, h - 1]]
    opaque_corners = [c for c in corners if c[3] >= 240]
    if len(opaque_corners) >= 3:
        ref_r, ref_g, ref_b, _ = opaque_corners[0]
        def is_bg(c: Tuple[int, int, int, int]) -> bool:
            return (
                c[3] >= 220
                and abs(c[0] - ref_r) <= 14
                and abs(c[1] - ref_g) <= 14
                and abs(c[2] - ref_b) <= 14
            )

        visited = [[False] * w for _ in range(h)]
        q: deque[Tuple[int, int]] = deque()
        for bx in range(w):
            for by in (0, h - 1):
                if is_bg(px[bx, by]) and not visited[by][bx]:
                    visited[by][bx] = True
                    q.append((bx, by))
        for by in range(h):
            for bx in (0, w - 1):
                if is_bg(px[bx, by]) and not visited[by][bx]:
                    visited[by][bx] = True
                    q.append((bx, by))
        while q:
            cx, cy = q.popleft()
            px[cx, cy] = (0, 0, 0, 0)
            for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx] and is_bg(px[nx, ny]):
                    visited[ny][nx] = True
                    q.append((nx, ny))

    # Limpa halo de baixa opacidade e torna pixels de contorno nítidos
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < alpha_cutoff:
                px[x, y] = (0, 0, 0, 0)
            elif a < 255 and a >= 180:
                px[x, y] = (r, g, b, 255)
    return out


def align_sprite_to_foot_anchor(
    im: Image.Image,
    target_anchor: Tuple[float, float],
    max_body_span: int = 56,
) -> Image.Image:
    """
    Posiciona um sprite em quadro 64x64 alinhando sua base dos pés exatamente em
    `target_anchor` (quadrante inferior direito do Tibia), usando apenas NEAREST se
    precisar reduzir um sprite grande demais para caber sem cortar cabeça/pés.
    """
    cleaned = clean_sprite_transparency(im)
    if cleaned.size != (64, 64):
        cleaned = cleaned.resize((64, 64), Image.Resampling.NEAREST)

    bbox = cleaned.getchannel("A").getbbox()
    if not bbox:
        return cleaned

    crop = cleaned.crop(bbox)
    cw, ch = crop.size
    if cw > max_body_span or ch > max_body_span:
        scale = min(max_body_span / cw, max_body_span / ch)
        nw = max(1, int(round(cw * scale)))
        nh = max(1, int(round(ch * scale)))
        crop = crop.resize((nw, nh), Image.Resampling.NEAREST)
        cw, ch = crop.size

    local_anchor = compute_foot_anchor(crop)
    if local_anchor is None:
        lx, ly = cw / 2.0, float(ch - 1)
    else:
        lx, ly = local_anchor

    tx, ty = target_anchor
    dx = int(round(tx - lx))
    dy = int(round(ty - ly))
    # Impede que o recorte saia da borda 64x64
    dx = max(0, min(64 - cw, dx))
    dy = max(0, min(64 - ch, dy))

    canvas = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    canvas.alpha_composite(crop, (dx, dy))
    return canvas


def shift_frame_clamped(im: Image.Image, shift_x: int, shift_y: int) -> Image.Image:
    if shift_x == 0 and shift_y == 0:
        return im
    bbox = im.getchannel("A").getbbox()
    if not bbox:
        return im
    x0, y0, x1, y1 = bbox
    # Trava o deslocamento para jamais cortar pixels nas bordas do quadro 64x64
    sx = max(-x0, min(64 - x1, shift_x))
    sy = max(-y0, min(64 - y1, shift_y))
    if sx == 0 and sy == 0:
        return im
    crop = im.crop(bbox)
    canvas = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    canvas.alpha_composite(crop, (x0 + sx, y0 + sy))
    return canvas


def stabilize_direction_frames(
    frames: List[Image.Image],
    template_anchors: List[Optional[Tuple[float, float]]],
    max_step_drift: float,
) -> List[Image.Image]:
    """
    Mantém o ritmo natural da passada, corrigindo apenas offset global em relação à
    âncora inferior direita do molde do Tibia e eventuais saltos bruscos isolados.
    """
    cleaned = [clean_sprite_transparency(f.resize((64, 64), Image.Resampling.NEAREST) if f.size != (64, 64) else f) for f in frames]
    anchors = [compute_foot_anchor(f) for f in cleaned]

    # 1) Alinha a média global dos pés da direção à média global do molde (sem achatar a passada)
    valid_pairs = [
        (a, ta)
        for a, ta in zip(anchors, template_anchors)
        if a is not None and ta is not None
    ]
    if valid_pairs:
        mean_dx = sum(ta[0] - a[0] for a, ta in valid_pairs) / len(valid_pairs)
        mean_dy = sum(ta[1] - a[1] for a, ta in valid_pairs) / len(valid_pairs)
        gx, gy = int(round(mean_dx)), int(round(mean_dy))
        if abs(gx) >= 1 or abs(gy) >= 1:
            cleaned = [shift_frame_clamped(f, gx, gy) for f in cleaned]
            anchors = [compute_foot_anchor(f) for f in cleaned]

    # 2) Corrige saltos individuais que excedam o limiar entre frames consecutivos
    out = list(cleaned)
    prev_anchor = anchors[0]
    for idx in range(1, len(out)):
        cur = compute_foot_anchor(out[idx])
        tmpl = template_anchors[idx] if idx < len(template_anchors) else None
        if cur is None or prev_anchor is None:
            prev_anchor = cur or prev_anchor
            continue
        dist = math.hypot(cur[0] - prev_anchor[0], cur[1] - prev_anchor[1])
        if dist > max_step_drift * 0.9:
            target = tmpl if tmpl is not None else prev_anchor
            sx = int(round(target[0] - cur[0]))
            sy = int(round(target[1] - cur[1]))
            out[idx] = shift_frame_clamped(out[idx], sx, sy)
            cur = compute_foot_anchor(out[idx])
            # Se ainda exceder por limite de borda, aproxima suavemente de prev_anchor
            if cur is not None and math.hypot(cur[0] - prev_anchor[0], cur[1] - prev_anchor[1]) > max_step_drift * 0.9:
                dx = cur[0] - prev_anchor[0]
                dy = cur[1] - prev_anchor[1]
                cur_d = math.hypot(dx, dy)
                allowed = max_step_drift * 0.8
                tx = prev_anchor[0] + dx * (allowed / cur_d)
                ty = prev_anchor[1] + dy * (allowed / cur_d)
                out[idx] = shift_frame_clamped(out[idx], int(round(tx - cur[0])), int(round(ty - cur[1])))
                cur = compute_foot_anchor(out[idx])
        prev_anchor = cur
    return out


# ---------------------------------------------------------------------------
# Leitura e estruturação do molde 64x64 (Etapa 1)
# ---------------------------------------------------------------------------

def is_neon_mask_cell(im: Image.Image) -> bool:
    """Detecta células de máscara de cores do ObjectBuilder (#FF0000/#00FF00/#0000FF/#FFFF00)."""
    px = im.convert("RGBA").load()
    total = 0
    pure = 0
    for y in range(0, 64, 2):
        for x in range(0, 64, 2):
            r, g, b, a = px[x, y]
            if a < 128:
                continue
            total += 1
            if (
                (r > 235 and g < 20 and b < 20)
                or (r < 20 and g > 235 and b < 20)
                or (r < 20 and g < 20 and b > 235)
                or (r > 235 and g > 235 and b < 20)
            ):
                pure += 1
    return total >= 8 and (pure / total) > 0.65


def load_template_64x64(
    template_path: Path,
    dir_order: Sequence[str] = TIBIA_DIRECTIONS,
    max_frames_per_dir: int = 15,
) -> Tuple[Dict[str, List[Image.Image]], Dict[str, List[Optional[Tuple[float, float]]]], Dict[str, Any]]:
    """
    Carrega uma spritesheet 64x64 (molde padrão extraído do Tibia.dat ou exportado do ObjectBuilder)
    e organiza em 4 direções (north, east, south, west) preservando a âncora no quadrante inferior direito.
    """
    if not template_path.is_file():
        if template_path.resolve() == DEFAULT_TEMPLATE.resolve():
            print(f"[Molde] Gerando molde padrão automaticamente em {DEFAULT_TEMPLATE} (LookType 633 - Champion)...")
            sys.path.insert(0, str(REPO_ROOT / "scripts"))
            from extrair_molde_outfit import extract_template_spritesheet
            extract_template_spritesheet(out_png=str(DEFAULT_TEMPLATE))
        else:
            raise FileNotFoundError(f"Spritesheet molde não encontrada: {template_path}")

    sheet = Image.open(template_path).convert("RGBA")
    if sheet.width % 64 != 0 or sheet.height % 64 != 0:
        raise ValueError(
            f"A spritesheet molde {template_path} ({sheet.width}x{sheet.height}) precisa ter dimensões múltiplas de 64x64."
        )

    cols = sheet.width // 64
    rows = sheet.height // 64
    meta_path = template_path.with_suffix(".json")
    meta: Dict[str, Any] = {}
    if meta_path.is_file():
        try:
            meta = json.loads(meta_path.read_text(encoding="utf-8"))
        except Exception:
            meta = {}

    row_dirs = list(meta.get("directions_row_order") or dir_order)
    if sorted(row_dirs) != sorted(TIBIA_DIRECTIONS):
        raise ValueError(f"Ordem de direções inválida: {row_dirs}. Use uma permutação de north,east,south,west.")

    by_dir: Dict[str, List[Image.Image]] = {d: [] for d in TIBIA_DIRECTIONS}

    if rows == 4 and cols >= 2:
        # Layout padrão horizontal por direção: 4 linhas x N colunas
        for r_idx, d_name in enumerate(row_dirs):
            for c_idx in range(cols):
                cell = sheet.crop((c_idx * 64, r_idx * 64, (c_idx + 1) * 64, (r_idx + 1) * 64))
                if cell.getchannel("A").getbbox() is not None:
                    by_dir[d_name].append(cell)
    elif cols in (4, 8) and rows >= 2:
        # Layout vertical do ObjectBuilder: 4 colunas (N,E,S,W) ou 8 colunas (base + máscara neon)
        step_rows = 3 if (cols == 8 and rows >= 12 and rows % 3 == 0) else 1
        for r_idx in range(0, rows, step_rows):
            for c_idx, d_name in enumerate(row_dirs):
                cell = sheet.crop((c_idx * 64, r_idx * 64, (c_idx + 1) * 64, (r_idx + 1) * 64))
                if cell.getchannel("A").getbbox() is not None and not is_neon_mask_cell(cell):
                    by_dir[d_name].append(cell)
    else:
        raise ValueError(
            f"Layout de spritesheet não reconhecido em {template_path}: {cols} colunas x {rows} linhas de 64x64. "
            f"Esperado 4 linhas x N colunas ou 4/8 colunas x N linhas."
        )

    for d_name in TIBIA_DIRECTIONS:
        if len(by_dir[d_name]) < 2:
            raise ValueError(f"Molde {template_path} possui menos de 2 frames válidos na direção '{d_name}'.")
        if len(by_dir[d_name]) > max_frames_per_dir:
            by_dir[d_name] = by_dir[d_name][:max_frames_per_dir]

    frame_counts = {len(v) for v in by_dir.values()}
    if len(frame_counts) > 1:
        min_len = min(frame_counts)
        for d_name in TIBIA_DIRECTIONS:
            by_dir[d_name] = by_dir[d_name][:min_len]

    anchors: Dict[str, List[Optional[Tuple[float, float]]]] = {
        d_name: [compute_foot_anchor(frm) for frm in by_dir[d_name]]
        for d_name in TIBIA_DIRECTIONS
    }
    info = {
        "template_path": str(template_path),
        "looktype": meta.get("looktype"),
        "template_name": meta.get("name", template_path.name),
        "frames_per_direction": len(by_dir["south"]),
        "has_idle_frame0": bool(meta.get("has_idle_frame0", len(by_dir["south"]) == 9)),
    }
    return by_dir, anchors, info


# ---------------------------------------------------------------------------
# Cliente PixelLab API v2 (Etapa 2)
# ---------------------------------------------------------------------------

class PixelLabV2Client:
    def __init__(self, api_key: str, base_url: str = PIXELLAB_API_BASE, timeout: int = 90) -> None:
        self._api_key = api_key
        self._base_url = base_url.rstrip("/")
        self._timeout = timeout

    def _request(
        self,
        method: str,
        endpoint: str,
        payload: Optional[Dict[str, Any]] = None,
        max_retries: int = 4,
    ) -> Dict[str, Any]:
        url = endpoint if endpoint.startswith("http") else f"{self._base_url}/{endpoint.lstrip('/')}"
        body = json.dumps(payload).encode("utf-8") if payload is not None else None
        headers = {
            "Authorization": f"Bearer {self._api_key}",
            "Accept": "application/json",
            "User-Agent": "OTServer-OutfitGenerator/1.0",
        }
        if body is not None:
            headers["Content-Type"] = "application/json"

        last_err: Optional[Exception] = None
        for attempt in range(max_retries):
            req = urllib.request.Request(url, data=body, headers=headers, method=method.upper())
            try:
                with urllib.request.urlopen(req, timeout=self._timeout) as resp:
                    raw = resp.read().decode("utf-8", errors="replace")
                    return json.loads(raw) if raw.strip() else {}
            except urllib.error.HTTPError as exc:
                err_body = exc.read().decode("utf-8", errors="replace")
                if exc.code in (429, 502, 503, 504) and attempt + 1 < max_retries:
                    wait_s = 4 * (2 ** attempt)
                    print(f"  [PixelLab] HTTP {exc.code} em {endpoint}; aguardando {wait_s}s para tentar novamente...")
                    time.sleep(wait_s)
                    last_err = exc
                    continue
                detail = err_body
                try:
                    parsed = json.loads(err_body)
                    detail = json.dumps(parsed.get("detail") or parsed, ensure_ascii=False)
                except Exception:
                    pass
                if exc.code == 401:
                    raise RuntimeError("PIXELLAB_API_KEY inválida ou não autorizada (HTTP 401).") from exc
                if exc.code == 402:
                    raise RuntimeError(f"Créditos/gerações insuficientes na conta PixelLab (HTTP 402): {detail}") from exc
                raise RuntimeError(f"Erro PixelLab HTTP {exc.code} em {method} {endpoint}: {detail}") from exc
            except (urllib.error.URLError, TimeoutError) as exc:
                if attempt + 1 < max_retries:
                    wait_s = 3 * (attempt + 1)
                    print(f"  [PixelLab] Falha de rede temporária ({exc}); retentando em {wait_s}s...")
                    time.sleep(wait_s)
                    last_err = exc
                    continue
                raise RuntimeError(f"Falha de conexão com PixelLab ({endpoint}): {exc}") from exc
        raise RuntimeError(f"Falha ao chamar PixelLab {endpoint}: {last_err}")

    def download_image_url(self, url: str) -> Image.Image:
        req = urllib.request.Request(url, headers={"User-Agent": "OTServer-OutfitGenerator/1.0"})
        with urllib.request.urlopen(req, timeout=self._timeout) as resp:
            raw = resp.read()
        im = Image.open(io.BytesIO(raw))
        im.load()
        return im.convert("RGBA")

    def decode_image_entry(self, entry: Any) -> Image.Image:
        if isinstance(entry, str):
            if entry.startswith(("http://", "https://")):
                return self.download_image_url(entry)
            return b64_to_image(entry)
        if isinstance(entry, dict):
            if "base64" in entry and entry["base64"]:
                return b64_to_image(entry["base64"])
            if "image" in entry:
                return self.decode_image_entry(entry["image"])
            if "url" in entry and entry["url"]:
                return self.download_image_url(entry["url"])
        raise ValueError(f"Formato de imagem não reconhecido na resposta da API: {type(entry)}")

    def check_balance(self) -> Dict[str, Any]:
        return self._request("GET", "/balance")

    def poll_job(self, job_id: str, label: str, poll_interval: float = 5.0, max_wait: float = 900.0) -> Dict[str, Any]:
        t0 = time.time()
        while True:
            data = self._request("GET", f"/background-jobs/{job_id}")
            status = str(data.get("status", "")).lower()
            elapsed = int(time.time() - t0)
            last_resp = data.get("last_response") or {}
            if status == "completed":
                print(f"  [PixelLab] {label} concluído em {elapsed}s (job={job_id[:8]}...).")
                return data
            if status in ("failed", "cancelled", "canceled", "error"):
                raise RuntimeError(f"Job PixelLab '{label}' ({job_id}) falhou: {json.dumps(data, ensure_ascii=False)}")
            if elapsed > max_wait:
                raise TimeoutError(f"Timeout ({int(max_wait)}s) aguardando job PixelLab '{label}' ({job_id}).")
            qpos = last_resp.get("queue_position") if isinstance(last_resp, dict) else None
            q_info = f", fila={qpos}" if qpos is not None else ""
            print(f"  [PixelLab] Aguardando {label} ({status}{q_info}, {elapsed}s)...")
            time.sleep(poll_interval)

    def poll_jobs_parallel(
        self,
        jobs: Dict[str, str],
        poll_interval: float = 5.0,
        max_wait: float = 900.0,
    ) -> Dict[str, Dict[str, Any]]:
        """Monitora múltiplos background_jobs simultaneamente para reduzir o tempo total em ~4x."""
        t0 = time.time()
        pending = dict(jobs)
        completed: Dict[str, Dict[str, Any]] = {}
        while pending:
            elapsed = int(time.time() - t0)
            if elapsed > max_wait:
                raise TimeoutError(f"Timeout ({int(max_wait)}s) aguardando jobs: {list(pending.keys())}")
            for key, job_id in list(pending.items()):
                data = self._request("GET", f"/background-jobs/{job_id}")
                status = str(data.get("status", "")).lower()
                if status == "completed":
                    print(f"  [PixelLab] Direção '{key}' concluída em {elapsed}s (job={job_id[:8]}...).")
                    completed[key] = data
                    del pending[key]
                elif status in ("failed", "cancelled", "canceled", "error"):
                    raise RuntimeError(
                        f"Job PixelLab direção '{key}' ({job_id}) falhou: {json.dumps(data, ensure_ascii=False)}"
                    )
            if pending:
                print(f"  [PixelLab] Aguardando direções {list(pending.keys())} ({elapsed}s)...")
                time.sleep(poll_interval)
        return completed

    def create_character_4_directions(
        self,
        prompt: str,
        char_mode: str = "4dir",
        view: Optional[str] = None,
        seed: int = 0,
    ) -> Tuple[Dict[str, Image.Image], Dict[str, Any]]:
        tibia_prompt = (
            f"{prompt.strip()}. Full-body humanoid RPG character sprite, crisp dark pixel-art outline, "
            f"clear head, torso, arms and boots, no floor shadow, no background."
        )

        if char_mode == "v3":
            use_view = view if view in ("low top-down", "high top-down", "side") else "high top-down"
            payload: Dict[str, Any] = {
                "description": tibia_prompt,
                "image_size": {"width": 64, "height": 64},
                "view": use_view,
                "template_id": "mannequin",
                "no_background": True,
                "outline": "single color black outline",
                "detail": "medium detail",
            }
            if seed > 0:
                payload["seed"] = seed
            endpoint = "/create-character-v3"
        else:
            use_view = view or "oblique"
            payload = {
                "description": tibia_prompt,
                "image_size": {"width": 64, "height": 64},
                "view": use_view,
                "outline": "single color black outline",
                "shading": "medium shading",
                "detail": "medium detail",
                "template_id": "mannequin",
                "text_guidance_scale": 8.0,
            }
            if seed > 0:
                payload["seed"] = seed
            endpoint = "/create-character-with-4-directions"

        print(f"[Etapa 2.1] Criando personagem 64x64 em 4 direções via {endpoint} (view='{use_view}')...")
        init_resp = self._request("POST", endpoint, payload)
        job_id = init_resp["background_job_id"]
        char_id = init_resp.get("character_id")
        job_done = self.poll_job(job_id, "personagem 4 direções")

        rotations: Dict[str, Image.Image] = {}
        char_detail: Dict[str, Any] = {}

        if char_id:
            for _ in range(10):
                char_detail = self._request("GET", f"/characters/{char_id}")
                if char_detail.get("status") == "completed" and char_detail.get("rotation_urls"):
                    break
                time.sleep(2.0)
            rot_urls = char_detail.get("rotation_urls") or {}
            for d_name in TIBIA_DIRECTIONS:
                if rot_urls.get(d_name):
                    rotations[d_name] = self.download_image_url(rot_urls[d_name])

        if len(rotations) < 4:
            lr = job_done.get("last_response") or {}
            cand_map = lr.get("images") or lr.get("rotations") or lr.get("rotation_urls") or lr.get("storage_urls")
            if isinstance(cand_map, dict):
                for d_name in TIBIA_DIRECTIONS:
                    if d_name not in rotations and cand_map.get(d_name):
                        rotations[d_name] = self.decode_image_entry(cand_map[d_name])

        missing = [d for d in TIBIA_DIRECTIONS if d not in rotations]
        if missing:
            raise RuntimeError(f"A API não retornou as rotações {missing} para o personagem {char_id}.")

        meta = {
            "character_id": char_id,
            "character_job_id": job_id,
            "endpoint": endpoint,
            "view": use_view,
        }
        return rotations, meta

    def start_transfer_outfit_job(
        self,
        direction: str,
        ref_image_64: Image.Image,
        template_frames_64: Sequence[Image.Image],
        prompt: str,
        seed: int = 0,
    ) -> str:
        dir_hints = {
            "north": "seen from behind walking away (north-facing back view)",
            "east": "facing right walking east",
            "south": "seen from the front walking towards camera (south-facing front view)",
            "west": "facing left walking west",
        }
        payload: Dict[str, Any] = {
            "reference_image": {
                "image": {"type": "base64", "base64": image_to_b64_png(ref_image_64), "format": "png"},
                "size": {"width": 64, "height": 64},
            },
            "frames": [
                {
                    "image": {"type": "base64", "base64": image_to_b64_png(frm), "format": "png"},
                    "size": {"width": 64, "height": 64},
                }
                for frm in template_frames_64
            ],
            "image_size": {"width": 64, "height": 64},
            "no_background": True,
            "additional_instructions": (
                f"{prompt.strip()}, {dir_hints[direction]} in 45-degree oblique top-down pixel art. "
                f"Keep exact foot anchor in bottom-right quadrant and match leg stride phase of each frame."
            ),
        }
        if seed > 0:
            payload["seed"] = seed
        resp = self._request("POST", "/transfer-outfit-v2", payload)
        return resp["background_job_id"]

    def estimate_skeleton(self, im_64: Image.Image) -> List[Dict[str, Any]]:
        resp = self._request(
            "POST",
            "/estimate-skeleton",
            {"image": {"type": "base64", "base64": image_to_b64_png(im_64), "format": "png"}},
        )
        kps = resp.get("keypoints") or []
        if not kps:
            raise RuntimeError("POST /estimate-skeleton não retornou keypoints.")
        return [
            {
                "x": max(0.0, min(1.0, float(kp["x"]))),
                "y": max(0.0, min(1.0, float(kp["y"]))),
                "label": str(kp["label"]),
                "z_index": int(round(float(kp.get("z_index", 0)))),
            }
            for kp in kps
        ]

    def start_skeleton_v3_job(
        self,
        direction: str,
        prompt: str,
        first_frame_64: Image.Image,
        first_frame_kps: List[Dict[str, Any]],
        walk_kps: List[List[Dict[str, Any]]],
        seed: int = 0,
    ) -> str:
        payload: Dict[str, Any] = {
            "description": prompt.strip(),
            "action": "walk",
            "direction": direction,
            "view": "high top-down",
            "first_frame": {"type": "base64", "base64": image_to_b64_png(first_frame_64), "format": "png"},
            "first_frame_keypoints": first_frame_kps,
            "keypoints": walk_kps,
            "template_id": "mannequin",
            "no_background": True,
            "seed": max(0, seed),
        }
        resp = self._request("POST", "/animate-with-skeleton-v3", payload)
        return resp["background_job_id"]

    def extract_frames_from_job(self, job_data: Dict[str, Any]) -> List[Image.Image]:
        lr = job_data.get("last_response") or {}
        entries = (
            lr.get("images")
            or lr.get("frames")
            or lr.get("frame_urls")
            or lr.get("storage_urls")
        )
        if not entries or not isinstance(entries, list):
            raise RuntimeError(
                f"Resposta de job concluído não contém lista de frames: chaves={list(lr.keys())}"
            )
        return [self.decode_image_entry(item) for item in entries]


def align_skeleton_sequence(
    ref_kps: List[Dict[str, Any]],
    tmpl_idle_kps: List[Dict[str, Any]],
    tmpl_walk_kps: List[List[Dict[str, Any]]],
) -> List[List[Dict[str, Any]]]:
    """Alinha o offset de quadril/pernas do esqueleto do molde à referência gerada."""
    def root_xy(kps: List[Dict[str, Any]]) -> Tuple[float, float]:
        pts = [kp for kp in kps if kp["label"] in ("RIGHT LEG", "LEFT LEG", "RIGHT HIP", "LEFT HIP")]
        if not pts:
            pts = kps
        return (
            sum(p["x"] for p in pts) / len(pts),
            sum(p["y"] for p in pts) / len(pts),
        )

    rx, ry = root_xy(ref_kps)
    tx, ty = root_xy(tmpl_idle_kps)
    dx, dy = rx - tx, ry - ty

    aligned: List[List[Dict[str, Any]]] = []
    for frame_kps in tmpl_walk_kps:
        aligned.append([
            {
                "x": round(max(0.0, min(1.0, kp["x"] + dx)), 4),
                "y": round(max(0.0, min(1.0, kp["y"] + dy)), 4),
                "label": kp["label"],
                "z_index": int(kp.get("z_index", 0)),
            }
            for kp in frame_kps
        ])
    return aligned


# ---------------------------------------------------------------------------
# Pós-processamento Aseprite CLI + Fatiamento 2x2 ObjectBuilder (Etapa 3)
# ---------------------------------------------------------------------------

def detect_aseprite_exe(override_path: Optional[str] = None) -> Optional[Path]:
    """Detecta automaticamente o executável do Aseprite no Windows."""
    if override_path:
        p = Path(override_path)
        if p.is_file():
            return p
        raise FileNotFoundError(f"Executável do Aseprite informado em --aseprite não existe: {p}")

    which_hit = shutil.which("aseprite") or shutil.which("Aseprite")
    if which_hit:
        return Path(which_hit)

    candidates: List[Path] = [
        Path(r"C:\Program Files\Aseprite\Aseprite.exe"),
        Path(r"C:\Program Files (x86)\Aseprite\Aseprite.exe"),
    ]
    local_app = os.environ.get("LOCALAPPDATA")
    if local_app:
        candidates.append(Path(local_app) / "Programs" / "Aseprite" / "Aseprite.exe")

    for drive in "CDEFGHIJ":
        candidates.append(Path(rf"{drive}:\Program Files (x86)\Steam\steamapps\common\Aseprite\Aseprite.exe"))
        candidates.append(Path(rf"{drive}:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe"))
        candidates.append(Path(rf"{drive}:\Steam\steamapps\common\Aseprite\Aseprite.exe"))

    for cand in candidates:
        if cand.is_file():
            return cand

    if sys.platform == "win32":
        try:
            import winreg
            for hive in (winreg.HKEY_LOCAL_MACHINE, winreg.HKEY_CURRENT_USER):
                for subkey in (
                    r"SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\Aseprite.exe",
                    r"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths\Aseprite.exe",
                ):
                    try:
                        with winreg.OpenKey(hive, subkey) as k:
                            val, _ = winreg.QueryValueEx(k, "")
                            if val and Path(val).is_file():
                                return Path(val)
                    except OSError:
                        pass
        except Exception:
            pass
    return None


def build_aseprite_and_spritesheet(
    aseprite_exe: Path,
    outfit_name: str,
    frames_by_dir: Dict[str, List[Image.Image]],
    has_idle_frame0: bool,
    out_dir: Path,
) -> Tuple[Path, Path, Path]:
    """
    Executa `aseprite -b` para montar:
      1) `output_outfits/<nome>/<nome>.aseprite` com tags na timeline para revisão com Onion Skinning;
      2) `output_outfits/<nome>/<nome>_spritesheet_64x64.png` (`--sheet-type rows`) com transparência limpa.
    """
    frames_per_dir = len(frames_by_dir["south"])
    ase_path = out_dir / f"{outfit_name}.aseprite"
    sheet_png = out_dir / f"{outfit_name}_spritesheet_64x64.png"
    sheet_json = out_dir / f"{outfit_name}_spritesheet_64x64.json"

    with tempfile.TemporaryDirectory(prefix="otserv_ase_") as tmp_dir:
        tmp = Path(tmp_dir)
        seq_idx = 0
        tag_specs: List[Tuple[str, int, int]] = []

        for d_name in TIBIA_DIRECTIONS:
            d_label = d_name.capitalize()
            start_frame = seq_idx + 1
            for f_im in frames_by_dir[d_name]:
                seq_idx += 1
                f_im.save(tmp / f"seq_{seq_idx:03d}.png", format="PNG")
            end_frame = seq_idx
            if has_idle_frame0 and frames_per_dir >= 2:
                tag_specs.append((f"{d_label}_Idle", start_frame, start_frame))
                tag_specs.append((f"{d_label}_Walk", start_frame + 1, end_frame))
            else:
                tag_specs.append((f"{d_label}_Walk", start_frame, end_frame))

        tag_lua_lines = []
        for t_name, t_from, t_to in tag_specs:
            tag_lua_lines.append(f'do local t = spr:newTag({t_from}, {t_to}); t.name = "{t_name}" end')

        idle_mod_check = (
            f"((i - 1) % {frames_per_dir} == 0) and 0.25 or 0.10"
            if (has_idle_frame0 and frames_per_dir >= 2)
            else "0.10"
        )

        lua_script = "\n".join([
            "local spr = Sprite(64, 64, ColorMode.RGB)",
            "local layer = spr.layers[1]",
            f'layer.name = "{outfit_name}"',
            f"for i = 1, {seq_idx} do",
            "  local frm = (i == 1) and spr.frames[1] or spr:newEmptyFrame()",
            f"  frm.duration = {idle_mod_check}",
            '  local fpath = app.params["seqdir"] .. "/seq_" .. string.format("%03d", i) .. ".png"',
            "  local img = Image{ fromFile = fpath }",
            "  spr:newCel(layer, frm, img, Point(0, 0))",
            "end",
            *tag_lua_lines,
            'spr:saveCopyAs(app.params["aseout"])',
            "",
        ])
        lua_path = tmp / "assemble_outfit.lua"
        lua_path.write_text(lua_script, encoding="utf-8")

        if ase_path.exists():
            ase_path.unlink()
        if sheet_png.exists():
            sheet_png.unlink()

        cmd_build = [
            str(aseprite_exe),
            "-b",
            "--script-param", f"seqdir={tmp.as_posix()}",
            "--script-param", f"aseout={ase_path.as_posix()}",
            "--script", str(lua_path),
        ]
        res1 = subprocess.run(cmd_build, capture_output=True, text=True)
        if res1.returncode != 0 or not ase_path.is_file() or ase_path.stat().st_size == 0:
            raise RuntimeError(
                f"Falha ao gerar {ase_path} via Aseprite CLI (code={res1.returncode}):\n"
                f"{res1.stdout}\n{res1.stderr}"
            )

        cmd_sheet = [
            str(aseprite_exe),
            "-b",
            str(ase_path),
            "--sheet", str(sheet_png),
            "--sheet-type", "rows",
            "--sheet-columns", str(frames_per_dir),
            "--data", str(sheet_json),
        ]
        res2 = subprocess.run(cmd_sheet, capture_output=True, text=True)
        if res2.returncode != 0 or not sheet_png.is_file() or sheet_png.stat().st_size == 0:
            raise RuntimeError(
                f"Falha ao exportar spritesheet 64x64 via Aseprite CLI (code={res2.returncode}):\n"
                f"{res2.stdout}\n{res2.stderr}"
            )

    return ase_path, sheet_png, sheet_json


def slice_frames_2x2_objectbuilder(
    outfit_name: str,
    frames_by_dir: Dict[str, List[Image.Image]],
    has_idle_frame0: bool,
    slices_dir: Path,
) -> Tuple[List[Path], Path, Path]:
    """
    Recorta todos os quadros 64x64 em blocos 2x2 de 32x32 na ordem exata do ObjectBuilder:
      01: BR (x=0, y=0) -> (32..64, 32..64) [âncora dos pés]
      02: BL (x=1, y=0) -> ( 0..32, 32..64)
      03: TR (x=0, y=1) -> (32..64,  0..32)
      04: TL (x=1, y=1) -> ( 0..32,  0..32)
    """
    if slices_dir.exists():
        shutil.rmtree(slices_dir)
    slices_dir.mkdir(parents=True, exist_ok=True)

    frames_per_dir = len(frames_by_dir["south"])
    grid_sheet = Image.new("RGBA", (frames_per_dir * 4 * 32, 4 * 32), (0, 0, 0, 0))
    written_slices: List[Path] = []
    manifest_entries: List[Dict[str, Any]] = []

    for dir_row, d_name in enumerate(TIBIA_DIRECTIONS):
        d_folder = slices_dir / f"{dir_row}_{d_name}"
        d_folder.mkdir(parents=True, exist_ok=True)

        for f_idx, frame_64 in enumerate(frames_by_dir[d_name]):
            role = "idle" if (has_idle_frame0 and f_idx == 0) else f"walk{(f_idx if has_idle_frame0 else f_idx + 1):02d}"
            quad_files: List[Dict[str, Any]] = []
            for q_idx, (q_tag, ob_x, ob_y, crop_box) in enumerate(OBJECTBUILDER_QUADRANTS):
                tile_32 = frame_64.crop(crop_box)
                fname = f"{d_name}_f{f_idx:02d}_{role}_{q_tag}.png"
                fpath = d_folder / fname
                tile_32.save(fpath, format="PNG")
                written_slices.append(fpath)
                grid_sheet.alpha_composite(tile_32, ((f_idx * 4 + q_idx) * 32, dir_row * 32))
                quad_files.append({
                    "order": q_idx + 1,
                    "tag": q_tag,
                    "dat_slot_x": ob_x,
                    "dat_slot_y": ob_y,
                    "crop_box_64": list(crop_box),
                    "file": str(fpath.relative_to(slices_dir)).replace("\\", "/"),
                })

            manifest_entries.append({
                "direction": d_name,
                "direction_px_index": dir_row,
                "frame_index": f_idx,
                "role": role,
                "quadrants_32x32": quad_files,
            })

    grid_path = slices_dir / f"{outfit_name}_objectbuilder_32x32_strip.png"
    grid_sheet.save(grid_path, format="PNG")

    guide_path = slices_dir / "objectbuilder_import_map.json"
    guide_data = {
        "outfit_name": outfit_name,
        "tile_size": [32, 32],
        "frame_size": [64, 64],
        "objectbuilder_slot_order_explanation": [
            "Slot 1 (x=0, y=0): Bottom-Right (32..64, 32..64) - Ancora principal dos pes",
            "Slot 2 (x=1, y=0): Bottom-Left  ( 0..32, 32..64) - Extensao esquerda inferior",
            "Slot 3 (x=0, y=1): Top-Right    (32..64,  0..32) - Extensao superior direita",
            "Slot 4 (x=1, y=1): Top-Left     ( 0..32,  0..32) - Extensao diagonal superior esquerda",
        ],
        "total_slices": len(written_slices),
        "frames": manifest_entries,
    }
    guide_path.write_text(json.dumps(guide_data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return written_slices, grid_path, guide_path


# ---------------------------------------------------------------------------
# Validação automática de integridade e estabilidade dos pés (Etapa 3.3)
# ---------------------------------------------------------------------------

def validate_outputs(
    out_dir: Path,
    ase_path: Path,
    sheet_png: Path,
    frame_paths: Sequence[Path],
    slice_paths: Sequence[Path],
    frames_by_dir: Dict[str, List[Image.Image]],
    has_idle_frame0: bool,
    max_foot_drift: float,
) -> Dict[str, Any]:
    errors: List[str] = []

    if not ase_path.is_file() or ase_path.stat().st_size < 64:
        errors.append(f"Arquivo Aseprite ausente ou vazio: {ase_path}")

    frames_per_dir = len(frames_by_dir["south"])
    expected_sheet_size = (frames_per_dir * 64, 4 * 64)
    try:
        with Image.open(sheet_png) as sh_verify:
            sh_verify.verify()
        with Image.open(sheet_png) as sh_im:
            sh_im.load()
            if sh_im.size != expected_sheet_size:
                errors.append(f"Spritesheet final com tamanho {sh_im.size}, esperado {expected_sheet_size}")
            if sh_im.mode != "RGBA":
                errors.append(f"Spritesheet final sem canal alpha RGBA (modo={sh_im.mode})")
    except Exception as exc:
        errors.append(f"Spritesheet final corrompida ({sheet_png}): {exc}")

    for fp in frame_paths:
        try:
            with Image.open(fp) as im_v:
                im_v.verify()
            with Image.open(fp) as im_f:
                im_f.load()
                if im_f.size != (64, 64):
                    errors.append(f"Frame fora de 64x64 ({im_f.size}): {fp}")
                if im_f.getchannel("A").getbbox() is None:
                    errors.append(f"Frame totalmente vazio/transparente: {fp}")
        except Exception as exc:
            errors.append(f"Frame corrompido ({fp}): {exc}")

    for sp in slice_paths:
        try:
            with Image.open(sp) as im_v:
                im_v.verify()
            with Image.open(sp) as im_s:
                im_s.load()
                if im_s.size != (32, 32):
                    errors.append(f"Slice fora de 32x32 ({im_s.size}): {sp}")
        except Exception as exc:
            errors.append(f"Slice 32x32 corrompido ({sp}): {exc}")

    foot_metrics: Dict[str, Any] = {}
    for d_name in TIBIA_DIRECTIONS:
        d_frames = frames_by_dir[d_name]
        anchors = [compute_foot_anchor(f) for f in d_frames]
        if any(a is None for a in anchors):
            errors.append(f"Direção '{d_name}' contém frame sem pixels visíveis para medir os pés.")
            continue

        pts = [a for a in anchors if a is not None]
        # Avalia deslocamento entre frames consecutivos da caminhada (e fechamento do ciclo)
        walk_pts = pts[1:] if (has_idle_frame0 and len(pts) >= 3) else pts
        step_deltas: List[float] = []
        for idx in range(len(walk_pts)):
            p_cur = walk_pts[idx]
            p_nxt = walk_pts[(idx + 1) % len(walk_pts)]
            step_deltas.append(round(math.hypot(p_nxt[0] - p_cur[0], p_nxt[1] - p_cur[1]), 2))

        max_step = max(step_deltas) if step_deltas else 0.0
        mean_x = round(sum(p[0] for p in pts) / len(pts), 2)
        mean_y = round(sum(p[1] for p in pts) / len(pts), 2)

        if max_step > max_foot_drift:
            errors.append(
                f"Deslocamento brusco nos pés em '{d_name}': salto máximo {max_step:.2f}px > limite {max_foot_drift:.2f}px"
            )
        if mean_x < 28.0 or mean_y < 42.0:
            errors.append(
                f"Âncora média dos pés fora do quadrante inferior direito em '{d_name}': ({mean_x}, {mean_y})"
            )

        foot_metrics[d_name] = {
            "mean_foot_xy": [mean_x, mean_y],
            "max_consecutive_step_px": max_step,
            "step_deltas_px": step_deltas,
            "anchors_xy": [[round(p[0], 2), round(p[1], 2)] for p in pts],
        }

    report = {
        "valid": len(errors) == 0,
        "aseprite_file": str(ase_path),
        "spritesheet_64x64": str(sheet_png),
        "spritesheet_size": list(expected_sheet_size),
        "validated_64x64_frames": len(frame_paths),
        "validated_32x32_slices": len(slice_paths),
        "max_allowed_foot_step_px": max_foot_drift,
        "foot_stability": foot_metrics,
        "errors": errors,
    }
    report_path = out_dir / "validation_report.json"
    report_path.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    if errors:
        raise RuntimeError(
            "Falha na validação automática da outfit:\n- " + "\n- ".join(errors)
        )
    return report


# ---------------------------------------------------------------------------
# Fluxo Principal CLI
# ---------------------------------------------------------------------------

def load_frames_from_raw_dir(raw_dir: Path, expected_per_dir: int) -> Dict[str, List[Image.Image]]:
    if not raw_dir.is_dir():
        raise FileNotFoundError(f"Diretório raw não encontrado para --from-raw: {raw_dir}")
    by_dir: Dict[str, List[Image.Image]] = {}
    for d_name in TIBIA_DIRECTIONS:
        files = sorted(raw_dir.glob(f"{d_name}_frame_*.png"))
        if not files:
            raise FileNotFoundError(f"Nenhum frame '{d_name}_frame_*.png' encontrado em {raw_dir}")
        by_dir[d_name] = [Image.open(p).convert("RGBA") for p in files[:expected_per_dir]]
    return by_dir


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Gera outfit 64x64 (4 direções + caminhada Tibia) via PixelLab API v2 + Aseprite CLI + fatias 2x2 ObjectBuilder."
    )
    parser.add_argument("--name", "-n", required=True, help="Nome/identificador da outfit (ex: flamefury_mage)")
    parser.add_argument("--prompt", "-p", default="", help="Descrição visual da classe/outfit")
    parser.add_argument(
        "--template",
        "-t",
        default=str(DEFAULT_TEMPLATE),
        help=f"Caminho da spritesheet 64x64 molde (padrão: {DEFAULT_TEMPLATE.relative_to(REPO_ROOT)})",
    )
    parser.add_argument(
        "--template-looktype",
        type=int,
        default=None,
        help="Opcional: extrair automaticamente outro LookType do Tibia.dat/Tibia.spr como molde (ex: 633, 128, 134)",
    )
    parser.add_argument(
        "--template-dir-order",
        default="north,east,south,west",
        help="Ordem das 4 direções na spritesheet molde externa (padrão: north,east,south,west)",
    )
    parser.add_argument(
        "--anim-mode",
        choices=("transfer", "skeleton"),
        default="transfer",
        help="Modo de transferência de movimento: 'transfer' (/v2/transfer-outfit-v2, padrão) ou 'skeleton' (/v2/animate-with-skeleton-v3)",
    )
    parser.add_argument(
        "--char-mode",
        choices=("4dir", "v3"),
        default="4dir",
        help="Endpoint base do personagem: '4dir' (/v2/create-character-with-4-directions oblíquo, padrão) ou 'v3' (/v2/create-character-v3)",
    )
    parser.add_argument("--view", default=None, help="Override opcional de câmera ('oblique', 'high top-down', 'low top-down')")
    parser.add_argument("--seed", type=int, default=0, help="Seed opcional para geração reproduzível")
    parser.add_argument("--aseprite", default=None, help="Caminho opcional para Aseprite.exe (auto-detectado no Windows)")
    parser.add_argument("--env-file", default=None, help="Caminho opcional do arquivo .env contendo PIXELLAB_API_KEY")
    parser.add_argument("--max-foot-drift", type=float, default=8.5, help="Limite máximo (px) de salto dos pés entre frames consecutivos")
    parser.add_argument("--no-stabilize-feet", action="store_true", help="Desativar estabilização automática da âncora dos pés")
    parser.add_argument("--from-raw", action="store_true", help="Reprocessar apenas Etapa 3 (Aseprite + slices 2x2) a partir de output_outfits/<name>/raw/")
    parser.add_argument("--dry-run-local", action="store_true", help="Testar todo o pipeline local (molde + Aseprite CLI + slices 2x2 + validação) sem chamar a API")
    args = parser.parse_args()

    outfit_name = slugify_name(args.name)
    if not args.from_raw and not args.dry_run_local and not args.prompt.strip():
        parser.error("O argumento --prompt é obrigatório ao gerar via API PixelLab.")

    aseprite_exe = detect_aseprite_exe(args.aseprite)
    if aseprite_exe is None:
        raise RuntimeError(
            "Executável do Aseprite não encontrado no Windows. Instale o Aseprite ou informe --aseprite \"C:\\caminho\\Aseprite.exe\"."
        )
    print(f"[Setup] Aseprite CLI detectado: {aseprite_exe}")

    out_dir = DEFAULT_OUTPUT_ROOT / outfit_name
    raw_dir = out_dir / "raw"
    frames_dir = out_dir / "frames_64x64"
    slices_dir = out_dir / "slices_32x32"
    raw_dir.mkdir(parents=True, exist_ok=True)
    frames_dir.mkdir(parents=True, exist_ok=True)

    # Etapa 1: Carrega ou extrai molde 64x64
    template_path = Path(args.template)
    if args.template_looktype is not None:
        sys.path.insert(0, str(REPO_ROOT / "scripts"))
        from extrair_molde_outfit import extract_template_spritesheet
        template_path = REPO_ROOT / "scripts" / "templates" / f"walk_64x64_looktype_{args.template_looktype}.png"
        if not template_path.is_file():
            print(f"[Etapa 1] Extraindo LookType {args.template_looktype} (somente leitura) para {template_path}...")
            extract_template_spritesheet(looktype=args.template_looktype, out_png=str(template_path))

    dir_order = [d.strip().lower() for d in args.template_dir_order.split(",") if d.strip()]
    tmpl_by_dir, tmpl_anchors, tmpl_info = load_template_64x64(template_path, dir_order=dir_order)
    frames_per_dir = tmpl_info["frames_per_direction"]
    has_idle = tmpl_info["has_idle_frame0"]
    print(
        f"[Etapa 1] Molde carregado: {tmpl_info['template_name']} ({template_path}) | "
        f"4 direções x {frames_per_dir} frames 64x64 (idle_frame0={has_idle})"
    )

    # Etapa 2: Geração na API v2 do PixelLab (ou reuso raw / dry-run local)
    raw_frames_by_dir: Dict[str, List[Image.Image]] = {}
    api_manifest: Dict[str, Any] = {
        "outfit_name": outfit_name,
        "prompt": args.prompt,
        "anim_mode": args.anim_mode,
        "char_mode": args.char_mode,
        "template": tmpl_info,
    }

    if args.dry_run_local:
        print("[Etapa 2] Modo --dry-run-local ativo: copiando frames do molde para validar Aseprite CLI e recortes 2x2...")
        for d_name in TIBIA_DIRECTIONS:
            raw_frames_by_dir[d_name] = [f.copy() for f in tmpl_by_dir[d_name]]
            for idx, frm in enumerate(raw_frames_by_dir[d_name]):
                frm.save(raw_dir / f"{d_name}_frame_{idx:02d}.png", format="PNG")
        api_manifest["mode"] = "dry-run-local"
    elif args.from_raw:
        print(f"[Etapa 2] Modo --from-raw ativo: reutilizando frames existentes em {raw_dir}...")
        raw_frames_by_dir = load_frames_from_raw_dir(raw_dir, expected_per_dir=frames_per_dir)
        api_manifest["mode"] = "from-raw"
    else:
        env_path = Path(args.env_file) if args.env_file else None
        api_key = load_dotenv_key("PIXELLAB_API_KEY", env_file=env_path)
        if not api_key or api_key in ("YOUR_API_TOKEN", "sua_chave_aqui", "changeme"):
            raise RuntimeError(
                "Variável PIXELLAB_API_KEY ausente! Defina PIXELLAB_API_KEY=<seu_token> no arquivo .env na raiz do projeto."
            )

        client = PixelLabV2Client(api_key=api_key)
        bal = client.check_balance()
        print(f"[Etapa 2] Autenticado na PixelLab API v2 (saldo/plano verificado: {json.dumps(bal, ensure_ascii=False)}).")

        rotations_raw, char_meta = client.create_character_4_directions(
            prompt=args.prompt,
            char_mode=args.char_mode,
            view=args.view,
            seed=args.seed,
        )
        api_manifest["character"] = char_meta

        anchored_refs: Dict[str, Image.Image] = {}
        for d_name in TIBIA_DIRECTIONS:
            rot_im = rotations_raw[d_name]
            rot_im.save(raw_dir / f"00_char_{d_name}_api.png", format="PNG")
            idle_anchor = tmpl_anchors[d_name][0] or (52.0, 59.0)
            anchored = align_sprite_to_foot_anchor(rot_im, target_anchor=idle_anchor)
            anchored.save(raw_dir / f"00_char_{d_name}_anchored.png", format="PNG")
            anchored_refs[d_name] = anchored

        if args.anim_mode == "transfer":
            print(f"[Etapa 2.2] Disparando Animation-to-Animation (/v2/transfer-outfit-v2) nas 4 direções ({frames_per_dir} frames/direção)...")
            dir_jobs: Dict[str, str] = {}
            for d_name in TIBIA_DIRECTIONS:
                dir_jobs[d_name] = client.start_transfer_outfit_job(
                    direction=d_name,
                    ref_image_64=anchored_refs[d_name],
                    template_frames_64=tmpl_by_dir[d_name],
                    prompt=args.prompt,
                    seed=args.seed,
                )
            api_manifest["animation_jobs"] = dir_jobs
            completed_jobs = client.poll_jobs_parallel(dir_jobs)

            for d_name in TIBIA_DIRECTIONS:
                gen_frames = client.extract_frames_from_job(completed_jobs[d_name])
                raw_frames_by_dir[d_name] = gen_frames
                for idx, frm in enumerate(gen_frames):
                    frm.save(raw_dir / f"{d_name}_frame_{idx:02d}.png", format="PNG")
        else:
            print("[Etapa 2.2] Extraindo esqueletos de 18 articulações (/v2/estimate-skeleton) e animando (/v2/animate-with-skeleton-v3)...")
            skel_cache_path = template_path.with_name(f"{template_path.stem}_skeletons.json")
            tmpl_skels: Dict[str, List[List[Dict[str, Any]]]] = {}
            if skel_cache_path.is_file():
                try:
                    tmpl_skels = json.loads(skel_cache_path.read_text(encoding="utf-8"))
                except Exception:
                    tmpl_skels = {}

            for d_name in TIBIA_DIRECTIONS:
                if d_name not in tmpl_skels or len(tmpl_skels[d_name]) != len(tmpl_by_dir[d_name]):
                    print(f"  [PixelLab] Estimando esqueleto do molde para direção '{d_name}'...")
                    tmpl_skels[d_name] = [client.estimate_skeleton(f) for f in tmpl_by_dir[d_name]]
            skel_cache_path.write_text(json.dumps(tmpl_skels, indent=2) + "\n", encoding="utf-8")

            dir_jobs = {}
            for d_name in TIBIA_DIRECTIONS:
                ref_kps = client.estimate_skeleton(anchored_refs[d_name])
                walk_src = tmpl_skels[d_name][1:] if (has_idle and len(tmpl_skels[d_name]) >= 4) else tmpl_skels[d_name]
                aligned_walk_kps = align_skeleton_sequence(ref_kps, tmpl_skels[d_name][0], walk_src)
                dir_jobs[d_name] = client.start_skeleton_v3_job(
                    direction=d_name,
                    prompt=args.prompt,
                    first_frame_64=anchored_refs[d_name],
                    first_frame_kps=ref_kps,
                    walk_kps=aligned_walk_kps,
                    seed=args.seed,
                )
            api_manifest["animation_jobs"] = dir_jobs
            completed_jobs = client.poll_jobs_parallel(dir_jobs)

            for d_name in TIBIA_DIRECTIONS:
                walk_gen = client.extract_frames_from_job(completed_jobs[d_name])
                full_seq = ([anchored_refs[d_name]] + walk_gen) if (has_idle and len(tmpl_skels[d_name]) >= 4) else walk_gen
                raw_frames_by_dir[d_name] = full_seq
                for idx, frm in enumerate(full_seq):
                    frm.save(raw_dir / f"{d_name}_frame_{idx:02d}.png", format="PNG")

    (raw_dir / "generation_manifest.json").write_text(
        json.dumps(api_manifest, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    # Etapa 3: Limpeza de transparência, estabilização da âncora dos pés, Aseprite CLI e recortes 2x2
    print("[Etapa 3.1] Limpando transparência, estabilizando âncora dos pés e montando timeline/spritesheet no Aseprite...")
    final_frames_by_dir: Dict[str, List[Image.Image]] = {}
    saved_frame_paths: List[Path] = []

    for f_old in frames_dir.glob("*.png"):
        f_old.unlink()

    for d_name in TIBIA_DIRECTIONS:
        if args.no_stabilize_feet:
            proc = [
                clean_sprite_transparency(f.resize((64, 64), Image.Resampling.NEAREST) if f.size != (64, 64) else f)
                for f in raw_frames_by_dir[d_name]
            ]
        else:
            proc = stabilize_direction_frames(
                raw_frames_by_dir[d_name],
                template_anchors=tmpl_anchors[d_name],
                max_step_drift=args.max_foot_drift,
            )
        final_frames_by_dir[d_name] = proc
        for idx, frm in enumerate(proc):
            fp = frames_dir / f"{d_name}_{idx:02d}.png"
            frm.save(fp, format="PNG")
            saved_frame_paths.append(fp)

    ase_path, sheet_png, _ = build_aseprite_and_spritesheet(
        aseprite_exe=aseprite_exe,
        outfit_name=outfit_name,
        frames_by_dir=final_frames_by_dir,
        has_idle_frame0=has_idle,
        out_dir=out_dir,
    )

    print("[Etapa 3.2] Gerando recortes 2x2 de 32x32 na ordem interna do ObjectBuilder...")
    slice_paths, grid_32_path, guide_json_path = slice_frames_2x2_objectbuilder(
        outfit_name=outfit_name,
        frames_by_dir=final_frames_by_dir,
        has_idle_frame0=has_idle,
        slices_dir=slices_dir,
    )

    print("[Etapa 3.3] Validando dimensões 64x64 / 32x32, integridade PNG/Aseprite e estabilidade dos pés...")
    report = validate_outputs(
        out_dir=out_dir,
        ase_path=ase_path,
        sheet_png=sheet_png,
        frame_paths=saved_frame_paths,
        slice_paths=slice_paths,
        frames_by_dir=final_frames_by_dir,
        has_idle_frame0=has_idle,
        max_foot_drift=args.max_foot_drift,
    )

    print("\n=== OUTFIT 64x64 PROCESSADA COM SUCESSO ===")
    print(f"  Frames brutos (raw):       {raw_dir}")
    print(f"  Timeline Aseprite:         {ase_path}")
    print(f"  Spritesheet 64x64 (rows):  {sheet_png} ({report['spritesheet_size'][0]}x{report['spritesheet_size'][1]})")
    print(f"  Fatias 2x2 (32x32 OB):     {slices_dir} ({len(slice_paths)} blocos + {grid_32_path.name})")
    print(f"  Guia ObjectBuilder:        {guide_json_path}")
    print(f"  Relatório de validação:    {out_dir / 'validation_report.json'}")
    for d_name, m in report["foot_stability"].items():
        print(f"    - {d_name:5s}: âncora média={tuple(m['mean_foot_xy'])}, passo máx={m['max_consecutive_step_px']}px")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
