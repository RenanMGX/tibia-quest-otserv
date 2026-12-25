#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Refinamento visual e ancoragem de VFX ("luva invisível que emana fogo") em outfits 64x64.

Referência oficial de ferramentas e disciplina visual PixelLab MCP:
  https://api.pixellab.ai/mcp/docs
  - Diretrizes aplicadas de `pixelart_workbench` (remoção de clusters órfãos / `orphan_pixel`,
    poda de arcos residuais de contorno e paleta pixel-art discreta) e `vfx_workbench`
    (oscilação harmônica com número inteiro de ciclos para loop perfeito sem salto).

Fluxo executado:
  1. Remove cirurgicamente pixels/bolas de fogo soltas ou desalinhadas da outfit de origem
     (ex.: `output_outfits/flamefury_mage_v2/`) preservando cabelo, barba, cinto dourado,
     pele e túnica, sem sobrescrever a pasta original.
  2. Realinha a âncora dos pés nas 4 direções ao molde Tibia (`walk_64x64_base.json`) e lê
     as coordenadas exatas dos pulsos/mãos (`LEFT ARM`, `RIGHT ARM`, `LEFT ELBOW`, `RIGHT ELBOW`)
     de `scripts/templates/walk_64x64_base_skeletons.json` em todos os quadros.
  3. Renderiza chamas compactas e brilhantes envolvendo cada mão ("luva invisível que emana fogo":
     núcleo amarelo-claro translúcido sobre os dedos, corpo laranja e borda vermelha translúcida
     em pixel-art) acompanhando o balanço natural dos braços com oscilação cíclica suave.
  4. Salva em `output_outfits/<destino>/` gerando `<destino>.aseprite`,
     `<destino>_spritesheet_64x64.png` (`aseprite -b --sheet-type rows`) e `slices_32x32/`
     na ordem exata do ObjectBuilder.
"""

from __future__ import annotations

import argparse
import json
import math
import shutil
import sys
from collections import deque
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from PIL import Image

SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

from gerar_outfit import (
    DEFAULT_OUTPUT_ROOT,
    TIBIA_DIRECTIONS,
    build_aseprite_and_spritesheet,
    compute_foot_anchor,
    detect_aseprite_exe,
    shift_frame_clamped,
    slice_frames_2x2_objectbuilder,
    slugify_name,
    validate_outputs,
)

DEFAULT_SKELETONS_JSON = REPO_ROOT / "scripts" / "templates" / "walk_64x64_base_skeletons.json"
DEFAULT_TEMPLATE_JSON = REPO_ROOT / "scripts" / "templates" / "walk_64x64_base.json"


# ---------------------------------------------------------------------------
# 1. Remoção cirúrgica de chamas flutuantes / desalinhadas
# ---------------------------------------------------------------------------

def is_seed_fire_pixel(r: int, g: int, b: int, a: int) -> bool:
    """Detecta pixels laranja/vermelho/amarelo vivos pertencentes às bolas de fogo soltas."""
    if a < 16:
        return False
    if b > 95 or (r - b) < 110:
        return False
    if r >= 215 and g >= 45 and b <= 90:
        return True
    if r >= 185 and g <= 95 and b <= 48 and (r - g) >= 100:
        return True
    return False


def is_hot_yellow_core(r: int, g: int, b: int, a: int) -> bool:
    """Núcleo amarelo-claro quente adjacente ao fogo (sem confundir com cabelo branco neutro)."""
    if a < 16:
        return False
    return r >= 225 and g >= 185 and (r - b) >= 18


def is_fire_rim_pixel(r: int, g: int, b: int, a: int) -> bool:
    """Borda rubra/marrom/salmão desenhada ao redor das bolas de fogo antigas."""
    if a < 16:
        return False
    return r >= 115 and g <= 165 and b <= 145 and (r - g) >= 36 and (r - b) >= 50


def remove_detached_fire(im: Image.Image) -> Tuple[Image.Image, int]:
    """
    Remove 100% dos clusters de fogo soltos/desalinhados, seus núcleos claros internos
    e fiapos/antenas de contorno que encostavam na silhueta, mantendo apenas o corpo limpo.
    Retorna `(imagem_limpa, total_pixels_removidos)`.
    """
    out = im.convert("RGBA").copy()
    px = out.load()
    before_opaque = sum(1 for y in range(64) for x in range(64) if px[x, y][3] >= 16)

    # Passo A: Sementes do fogo laranja/vermelho
    fire_mask = [[False] * 64 for _ in range(64)]
    q: deque[Tuple[int, int]] = deque()
    for y in range(64):
        for x in range(64):
            r, g, b, a = px[x, y]
            if is_seed_fire_pixel(r, g, b, a):
                fire_mask[y][x] = True
                q.append((x, y))

    # Passo B: Expansão controlada para o miolo amarelo/branco incandescente cercado por fogo
    while q:
        cx, cy = q.popleft()
        for ny in range(max(0, cy - 1), min(64, cy + 2)):
            for nx in range(max(0, cx - 1), min(64, cx + 2)):
                if fire_mask[ny][nx]:
                    continue
                r, g, b, a = px[nx, ny]
                if a < 16:
                    continue
                if is_hot_yellow_core(r, g, b, a):
                    fire_mask[ny][nx] = True
                    q.append((nx, ny))
                elif r >= 228 and g >= 218 and b >= 198:
                    fire_nb = sum(
                        1
                        for uy in range(max(0, ny - 1), min(64, ny + 2))
                        for ux in range(max(0, nx - 1), min(64, nx + 2))
                        if fire_mask[uy][ux]
                    )
                    if fire_nb >= 3:
                        fire_mask[ny][nx] = True
                        q.append((nx, ny))

    for y in range(64):
        for x in range(64):
            if fire_mask[y][x]:
                px[x, y] = (0, 0, 0, 0)

    # Passo C: Poda morfológica de fiapos/cascas finas (1-2px) na zona vizinha ao fogo removido
    near_fire = [[False] * 64 for _ in range(64)]
    for y in range(64):
        for x in range(64):
            if fire_mask[y][x]:
                for ny in range(max(0, y - 3), min(64, y + 4)):
                    for nx in range(max(0, x - 3), min(64, x + 4)):
                        near_fire[ny][nx] = True

    for _ in range(4):
        to_clear: List[Tuple[int, int]] = []
        for y in range(64):
            for x in range(64):
                r, g, b, a = px[x, y]
                if a == 0 or not near_fire[y][x]:
                    continue
                all_nb = sum(
                    1
                    for ny in range(max(0, y - 1), min(64, y + 2))
                    for nx in range(max(0, x - 1), min(64, x + 2))
                    if (nx, ny) != (x, y) and px[nx, ny][3] >= 64
                )
                anchor_nb = sum(
                    1
                    for ny in range(max(0, y - 1), min(64, y + 2))
                    for nx in range(max(0, x - 1), min(64, x + 2))
                    if (nx, ny) != (x, y) and px[nx, ny][3] >= 180 and not near_fire[ny][nx]
                )
                # Remove pontas/antenas finas de contorno residual do fogo (all_nb <= 3 sem base sólida no corpo)
                if a < 180 and all_nb <= 3:
                    to_clear.append((x, y))
                elif is_fire_rim_pixel(r, g, b, a) and (all_nb <= 3 or (anchor_nb == 0 and all_nb <= 4)):
                    to_clear.append((x, y))
                elif all_nb <= 1:
                    to_clear.append((x, y))
        if not to_clear:
            break
        for x, y in to_clear:
            px[x, y] = (0, 0, 0, 0)

    # Passo D: Mantém apenas o maior componente conexo 8-conectado (corpo principal do mago)
    visited = [[False] * 64 for _ in range(64)]
    components: List[List[Tuple[int, int]]] = []
    for y in range(64):
        for x in range(64):
            if px[x, y][3] >= 24 and not visited[y][x]:
                comp: List[Tuple[int, int]] = []
                cq: deque[Tuple[int, int]] = deque([(x, y)])
                visited[y][x] = True
                while cq:
                    cx, cy = cq.popleft()
                    comp.append((cx, cy))
                    for ny in range(max(0, cy - 1), min(64, cy + 2)):
                        for nx in range(max(0, cx - 1), min(64, cx + 2)):
                            if not visited[ny][nx] and px[nx, ny][3] >= 24:
                                visited[ny][nx] = True
                                cq.append((nx, ny))
                components.append(comp)

    if components:
        main_body = set(max(components, key=len))
        for y in range(64):
            for x in range(64):
                if (x, y) not in main_body:
                    px[x, y] = (0, 0, 0, 0)

    after_opaque = sum(1 for y in range(64) for x in range(64) if px[x, y][3] >= 16)
    return out, max(0, before_opaque - after_opaque)


# ---------------------------------------------------------------------------
# 2. Ancoragem nos pulsos/mãos via walk_64x64_base_skeletons.json + pele visível
# ---------------------------------------------------------------------------

def is_hand_skin_pixel(r: int, g: int, b: int, a: int) -> bool:
    if a < 180:
        return False
    return (
        r >= 145
        and g >= 95
        and b >= 65
        and r > g > b
        and (r - g) <= 75
        and (g - b) <= 55
        and 30 <= (r - b) <= 115
    )


def compute_hand_anchors_for_direction(
    cleaned_frames: List[Image.Image],
    dir_skeletons: List[List[Dict[str, Any]]],
    tmpl_foot_anchors: List[Optional[Tuple[float, float]]],
) -> Dict[str, List[Tuple[float, float, Tuple[float, float]]]]:
    """
    Calcula as coordenadas exatas `(hx, hy, forearm_unit_vec)` para `LEFT` e `RIGHT` em
    todos os frames da direção, partindo de `LEFT ARM` / `RIGHT ARM` de
    `walk_64x64_base_skeletons.json` e refinando suavemente sobre os pixels reais da mão.
    """
    raw_tracks: Dict[str, List[Tuple[float, float, Tuple[float, float]]]] = {"LEFT": [], "RIGHT": []}

    for f_idx, body_im in enumerate(cleaned_frames):
        skel_list = dir_skeletons[min(f_idx, len(dir_skeletons) - 1)]
        kps = {kp["label"]: kp for kp in skel_list}

        cur_foot = compute_foot_anchor(body_im)
        t_foot = tmpl_foot_anchors[f_idx] if f_idx < len(tmpl_foot_anchors) else None
        if cur_foot is not None and t_foot is not None:
            dx_foot = cur_foot[0] - t_foot[0]
            dy_foot = cur_foot[1] - t_foot[1]
        else:
            dx_foot, dy_foot = 0.0, 0.0

        nose_kp = kps.get("NOSE") or kps["NECK"]
        nose_x = nose_kp["x"] * 64.0 + dx_foot
        nose_y = nose_kp["y"] * 64.0 + dy_foot
        px = body_im.load()

        for side in ("LEFT", "RIGHT"):
            arm = kps[f"{side} ARM"]
            elb = kps[f"{side} ELBOW"]

            ax = arm["x"] * 64.0 + dx_foot
            ay = arm["y"] * 64.0 + dy_foot
            ex = elb["x"] * 64.0 + dx_foot
            ey = elb["y"] * 64.0 + dy_foot

            vx, vy = ax - ex, ay - ey
            vlen = math.hypot(vx, vy)
            uvec = (vx / vlen, vy / vlen) if vlen > 0.1 else (0.0, 1.0)

            # Projeta ~0.9px do pulso em direção aos dedos
            fx = ax + uvec[0] * 0.9
            fy = ay + uvec[1] * 0.9

            # Refina com pixels de pele da mão num raio curto (4px), ignorando o rosto
            skin_pts: List[Tuple[int, int]] = []
            ix, iy = int(round(fx)), int(round(fy))
            for sy in range(max(0, iy - 4), min(64, iy + 5)):
                for sx in range(max(0, ix - 4), min(64, ix + 5)):
                    if math.hypot(sx - fx, sy - fy) > 4.2:
                        continue
                    if math.hypot(sx - nose_x, sy - nose_y) < 5.5:
                        continue
                    r, g, b, a = px[sx, sy]
                    if is_hand_skin_pixel(r, g, b, a):
                        skin_pts.append((sx, sy))

            if skin_pts:
                sx_mean = sum(p[0] for p in skin_pts) / len(skin_pts)
                sy_mean = sum(p[1] for p in skin_pts) / len(skin_pts)
                hx = 0.55 * fx + 0.45 * sx_mean
                hy = 0.55 * fy + 0.45 * sy_mean
            else:
                hx, hy = fx, fy

            raw_tracks[side].append((hx, hy, uvec))

    # Suavização temporal leve nos frames de caminhada (1..N-1) para evitar micro-tremor de 1px
    smoothed: Dict[str, List[Tuple[float, float, Tuple[float, float]]]] = {"LEFT": [], "RIGHT": []}
    n_total = len(cleaned_frames)
    has_idle = n_total == 9
    for side in ("LEFT", "RIGHT"):
        pts = raw_tracks[side]
        if not has_idle or n_total < 4:
            smoothed[side] = pts
            continue
        out_pts = [pts[0]]  # Frame 0 (Idle) permanece exato
        walk = pts[1:]
        wlen = len(walk)
        for wi in range(wlen):
            p_prev = walk[(wi - 1) % wlen]
            p_cur = walk[wi]
            p_next = walk[(wi + 1) % wlen]
            sx = 0.15 * p_prev[0] + 0.70 * p_cur[0] + 0.15 * p_next[0]
            sy = 0.15 * p_prev[1] + 0.70 * p_cur[1] + 0.15 * p_next[1]
            out_pts.append((sx, sy, p_cur[2]))
        smoothed[side] = out_pts

    return smoothed


# ---------------------------------------------------------------------------
# 3. Síntese Pixel-Art da "Luva Invisível que Emana Fogo"
# ---------------------------------------------------------------------------

def render_invisible_fire_glove(
    body_im: Image.Image,
    hand_specs: List[Tuple[int, str, Tuple[float, float, Tuple[float, float]], int]],
) -> Image.Image:
    """
    Desenha chamas compactas envolvendo cada mão como uma luva invisível incandescente:
      - Halo externo rubro translúcido sob e ao redor do punho;
      - Contorno vermelho/rubi pixel-art e línguas laranjas curtas subindo (-Y) rente aos dedos;
      - Núcleo amarelo-claro luminoso com leve transparência no centro da palma/dedos para dar
        a leitura de "luva invisível emanando fogo" em vez de uma bola opaca solta.
    """
    under_layer = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    over_layer = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    upx = under_layer.load()
    opx = over_layer.load()
    bpx = body_im.load()

    # Paleta pixel-art calibrada (alto contraste em pisos claros e escuros do Tibia)
    C_HALO = (145, 16, 4, 118)        # borda rubra translúcida externa
    C_RED = (206, 28, 6, 212)         # borda vermelha viva pixel-art
    C_DEEP_ORG = (244, 86, 10, 238)   # laranja brasa
    C_ORANGE = (255, 154, 22, 246)    # corpo laranja brilhante
    C_YELLOW = (255, 224, 82, 250)    # amarelo chama
    C_CORE_RING = (255, 248, 190, 242)  # núcleo amarelo-claro intenso
    C_PALM_GLOW = (255, 238, 145, 168)  # véu luminoso semitransparente sobre os dedos ("luva invisível")

    def put(px_grid: Any, x: int, y: int, col: Tuple[int, int, int, int], force: bool = False) -> None:
        if 0 <= x < 64 and 0 <= y < 64:
            cur = px_grid[x, y]
            if force or cur[3] == 0 or col[3] >= cur[3]:
                px_grid[x, y] = col

    # Ordena por z_index para consistência de sobreposição
    for _, _, (hx, hy, uvec), phase in sorted(hand_specs, key=lambda item: item[0]):
        cx = int(round(hx))
        cy = int(round(hy))

        # Oscilação cíclica inteira (2 ciclos completos ao longo dos 8 frames de caminhada)
        wave_x = (0, 1, 0, -1, 0, 1, 0, -1)[phase % 8]
        crest_a = (1, 1, 0, 1, 1, 0, 1, 0)[phase % 8]
        crest_b = (0, 1, 1, 0, 0, 1, 1, 0)[phase % 8]
        side_flick = -1 if (phase % 4 < 2) else 1

        # Leve inclinação da ponta acompanhando a direção do antebraço
        lean_x = 1 if uvec[0] > 0.45 else (-1 if uvec[0] < -0.45 else 0)

        # Camada inferior (brilho rubro/laranja que abraça por trás do punho/manga)
        for oy in range(-3, 3):
            for ox in range(-3, 4):
                dist = math.hypot(ox, oy * 0.9)
                if dist <= 2.3:
                    put(upx, cx + ox, cy + oy, C_DEEP_ORG)
                elif dist <= 3.1:
                    put(upx, cx + ox, cy + oy, C_HALO)

        # 1) Halo vermelho translúcido contornando rente a mão
        halo_pts = [
            (-3, 0), (3, 0), (-3, -1), (3, -1),
            (-2, 1), (2, 1), (-1, 2), (0, 2), (1, 2),
            (-2, -2), (2, -2), (-1, -3 - crest_b), (1, -3 - crest_a),
            (wave_x, -4 - crest_a),
        ]
        for ox, oy in halo_pts:
            put(opx, cx + ox, cy + oy, C_HALO)

        # 2) Borda vermelha pixel-art definindo a silhueta da luva de chamas
        red_pts = [
            (-2, 1), (2, 1), (0, 2),
            (-2, 0), (2, 0),
            (-2, -1), (2, -1),
            (-2, -2), (2, -2),
            (-1, -2 - crest_b), (1, -2 - crest_a),
            (wave_x + lean_x, -3 - crest_a),
        ]
        for ox, oy in red_pts:
            put(opx, cx + ox, cy + oy, C_RED)

        # 3) Corpo laranja envolvendo as laterais dos dedos/punho (formato de cálice/luva)
        deep_org_pts = [
            (-1, 1), (0, 1), (1, 1),
            (-2, 0), (2, 0),
            (-1, -1), (1, -1),
            (-1, -2), (1, -2),
            (wave_x, -2 - crest_a),
        ]
        for ox, oy in deep_org_pts:
            put(opx, cx + ox, cy + oy, C_DEEP_ORG)

        bright_org_pts = [
            (-1, 0), (1, 0), (0, 1),
            (-1, -1), (1, -1), (0, -2),
            (side_flick, -2),
        ]
        for ox, oy in bright_org_pts:
            put(opx, cx + ox, cy + oy, C_ORANGE)

        # 4) Núcleo amarelo-claro brilhante nos nós dos dedos + véu translúcido na palma
        put(opx, cx - 1, cy, C_YELLOW)
        put(opx, cx + 1, cy, C_YELLOW)
        put(opx, cx, cy - 1, C_CORE_RING)
        put(opx, cx + wave_x, cy - 1, C_YELLOW)

        # Centro exato da mão: se há pixel sólido da mão/punho embaixo, usa brilho translúcido
        # para parecer uma luva invisível incandescente envolvendo a mão; se transparente, núcleo cheio
        if 0 <= cx < 64 and 0 <= cy < 64 and bpx[cx, cy][3] >= 180:
            put(opx, cx, cy, C_PALM_GLOW, force=True)
            put(opx, cx, cy - 1, C_CORE_RING, force=True)
        else:
            put(opx, cx, cy, C_CORE_RING, force=True)

        # Língua/fagulha viva sutil no topo da oscilação
        if (phase % 2) == 1:
            put(opx, cx + wave_x, cy - 3 - crest_a, C_DEEP_ORG)

    composed = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    composed.alpha_composite(under_layer)
    composed.alpha_composite(body_im)
    composed.alpha_composite(over_layer)
    return composed


# ---------------------------------------------------------------------------
# 4. Pipeline Principal
# ---------------------------------------------------------------------------

def process_outfit_fire_hands(
    source_dir: Path,
    target_dir: Path,
    skeletons_json: Path = DEFAULT_SKELETONS_JSON,
    template_json: Path = DEFAULT_TEMPLATE_JSON,
    aseprite_override: Optional[str] = None,
    max_foot_drift: float = 8.5,
) -> Dict[str, Any]:
    if not source_dir.is_dir():
        raise FileNotFoundError(f"Pasta da outfit de origem não encontrada: {source_dir}")
    if source_dir.resolve() == target_dir.resolve():
        raise ValueError("A pasta de destino não pode ser igual à de origem (proibido sobrescrever o original).")
    if not skeletons_json.is_file():
        raise FileNotFoundError(f"Arquivo de esqueletos não encontrado: {skeletons_json}")
    if not template_json.is_file():
        raise FileNotFoundError(f"Metadados do molde não encontrados: {template_json}")

    aseprite_exe = detect_aseprite_exe(aseprite_override)
    if aseprite_exe is None:
        raise RuntimeError("Executável do Aseprite não encontrado no Windows.")

    outfit_name = slugify_name(target_dir.name)
    skeletons: Dict[str, List[List[Dict[str, Any]]]] = json.loads(skeletons_json.read_text(encoding="utf-8"))
    tmpl_meta: Dict[str, Any] = json.loads(template_json.read_text(encoding="utf-8"))
    has_idle = bool(tmpl_meta.get("has_idle_frame0", True))

    src_frames_dir = source_dir / "frames_64x64"
    src_raw_dir = source_dir / "raw"

    out_raw_dir = target_dir / "raw"
    out_clean_dir = target_dir / "cleaned_no_fire_64x64"
    out_frames_dir = target_dir / "frames_64x64"
    out_slices_dir = target_dir / "slices_32x32"
    for d in (out_raw_dir, out_clean_dir, out_frames_dir):
        d.mkdir(parents=True, exist_ok=True)

    # Preserva cópia de rastreabilidade do manifesto original sem tocar na pasta de origem
    if (src_raw_dir / "generation_manifest.json").is_file():
        shutil.copy2(src_raw_dir / "generation_manifest.json", out_raw_dir / "source_generation_manifest.json")

    final_by_dir: Dict[str, List[Image.Image]] = {}
    saved_frame_paths: List[Path] = []
    removed_fire_stats: Dict[str, int] = {}
    hand_anchors_log: Dict[str, Any] = {}

    for d_name in TIBIA_DIRECTIONS:
        src_files = sorted(src_frames_dir.glob(f"{d_name}_*.png"))
        if not src_files:
            src_files = sorted(src_raw_dir.glob(f"{d_name}_frame_*.png"))
        if not src_files:
            raise FileNotFoundError(f"Frames da direção '{d_name}' não encontrados em {source_dir}")

        cleaned_dir: List[Image.Image] = []
        removed_total = 0
        for p in src_files:
            im = Image.open(p).convert("RGBA")
            clean_im, rem_cnt = remove_detached_fire(im)
            cleaned_dir.append(clean_im)
            removed_total += rem_cnt
        removed_fire_stats[d_name] = removed_total

        # Realinha a média dos pés do corpo limpo à âncora oficial do molde Tibia
        tmpl_anchors = tmpl_meta.get("foot_anchors_xy", {}).get(d_name, [])
        cur_anchors = [compute_foot_anchor(im) for im in cleaned_dir]
        valid_pairs = [(ca, ta) for ca, ta in zip(cur_anchors, tmpl_anchors) if ca is not None and ta is not None]
        if valid_pairs:
            mean_dx = sum(ta[0] - ca[0] for ca, ta in valid_pairs) / len(valid_pairs)
            mean_dy = sum(ta[1] - ca[1] for ca, ta in valid_pairs) / len(valid_pairs)
            gx, gy = int(round(mean_dx)), int(round(mean_dy))
            if gx != 0 or gy != 0:
                cleaned_dir = [shift_frame_clamped(im, gx, gy) for im in cleaned_dir]

        # Calcula âncoras exatas das mãos esquerda e direita a partir do JSON de esqueleto
        dir_skels = skeletons[d_name]
        hand_tracks = compute_hand_anchors_for_direction(cleaned_dir, dir_skels, tmpl_anchors)
        hand_anchors_log[d_name] = {
            side: [[round(pt[0], 2), round(pt[1], 2)] for pt in pts]
            for side, pts in hand_tracks.items()
        }

        dir_final: List[Image.Image] = []
        for f_idx, clean_body in enumerate(cleaned_dir):
            clean_body.save(out_clean_dir / f"{d_name}_{f_idx:02d}_clean.png", format="PNG")
            kps_map = {kp["label"]: kp for kp in dir_skels[min(f_idx, len(dir_skels) - 1)]}
            walk_phase = 0 if f_idx == 0 else (f_idx - 1)
            specs = [
                (int(kps_map["LEFT ARM"].get("z_index", 0)), "LEFT", hand_tracks["LEFT"][f_idx], (walk_phase + 0) % 8),
                (int(kps_map["RIGHT ARM"].get("z_index", 0)), "RIGHT", hand_tracks["RIGHT"][f_idx], (walk_phase + 4) % 8),
            ]
            with_gloves = render_invisible_fire_glove(clean_body, specs)
            dir_final.append(with_gloves)

            raw_out = out_raw_dir / f"{d_name}_frame_{f_idx:02d}.png"
            frm_out = out_frames_dir / f"{d_name}_{f_idx:02d}.png"
            with_gloves.save(raw_out, format="PNG")
            with_gloves.save(frm_out, format="PNG")
            saved_frame_paths.append(frm_out)

        final_by_dir[d_name] = dir_final

    # Monta .aseprite (timeline com tags para Onion Skinning) e spritesheet 64x64 via Aseprite CLI
    ase_path, sheet_png, _ = build_aseprite_and_spritesheet(
        aseprite_exe=aseprite_exe,
        outfit_name=outfit_name,
        frames_by_dir=final_by_dir,
        has_idle_frame0=has_idle,
        out_dir=target_dir,
    )

    # Recorta blocos 2x2 de 32x32 na ordem interna do ObjectBuilder
    slice_paths, grid_32_path, guide_json_path = slice_frames_2x2_objectbuilder(
        outfit_name=outfit_name,
        frames_by_dir=final_by_dir,
        has_idle_frame0=has_idle,
        slices_dir=out_slices_dir,
    )

    # Valida dimensões, integridade e estabilidade dos pés
    report = validate_outputs(
        out_dir=target_dir,
        ase_path=ase_path,
        sheet_png=sheet_png,
        frame_paths=saved_frame_paths,
        slice_paths=slice_paths,
        frames_by_dir=final_by_dir,
        has_idle_frame0=has_idle,
        max_foot_drift=max_foot_drift,
    )
    report["removed_detached_fire_pixels"] = removed_fire_stats
    report["hand_anchors_xy"] = hand_anchors_log
    report["mcp_docs_reference"] = "https://api.pixellab.ai/mcp/docs"
    (target_dir / "validation_report.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    print("=== AJUSTE DE FOGO NAS MÃOS CONCLUÍDO COM SUCESSO ===")
    print(f"  Origem preservada:         {source_dir}")
    print(f"  Pixels de fogo removidos:  {removed_fire_stats} (total={sum(removed_fire_stats.values())} px)")
    print(f"  Timeline Aseprite:         {ase_path}")
    print(f"  Spritesheet 64x64 (rows):  {sheet_png} ({report['spritesheet_size'][0]}x{report['spritesheet_size'][1]})")
    print(f"  Fatias 2x2 (32x32 OB):     {out_slices_dir} ({len(slice_paths)} blocos + {grid_32_path.name})")
    print(f"  Guia ObjectBuilder:        {guide_json_path}")
    for d_name, m in report["foot_stability"].items():
        print(f"    - {d_name:5s}: âncora pés={tuple(m['mean_foot_xy'])}, passo máx={m['max_consecutive_step_px']}px")
    return report


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Remove chamas soltas e ancora luvas de fogo pixel-art nos pulsos/mãos do esqueleto 64x64."
    )
    parser.add_argument(
        "--source",
        default=str(DEFAULT_OUTPUT_ROOT / "flamefury_mage_v2"),
        help="Pasta da outfit gerada original (padrão: output_outfits/flamefury_mage_v2)",
    )
    parser.add_argument(
        "--target",
        default=str(DEFAULT_OUTPUT_ROOT / "flamefury_mage_v2_fixed"),
        help="Pasta de saída ajustada sem sobrescrever a original (padrão: output_outfits/flamefury_mage_v2_fixed)",
    )
    parser.add_argument(
        "--skeletons",
        default=str(DEFAULT_SKELETONS_JSON),
        help="JSON com as articulações 64x64 (padrão: scripts/templates/walk_64x64_base_skeletons.json)",
    )
    parser.add_argument(
        "--template-meta",
        default=str(DEFAULT_TEMPLATE_JSON),
        help="JSON de âncoras do molde 64x64 (padrão: scripts/templates/walk_64x64_base.json)",
    )
    parser.add_argument("--aseprite", default=None, help="Override opcional para o executável do Aseprite")
    parser.add_argument("--max-foot-drift", type=float, default=8.5, help="Deslocamento máximo permitido dos pés (px)")
    args = parser.parse_args()

    process_outfit_fire_hands(
        source_dir=Path(args.source),
        target_dir=Path(args.target),
        skeletons_json=Path(args.skeletons),
        template_json=Path(args.template_meta),
        aseprite_override=args.aseprite,
        max_foot_drift=args.max_foot_drift,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
