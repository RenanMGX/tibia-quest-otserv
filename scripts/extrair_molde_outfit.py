#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Extrai (somente leitura) uma spritesheet molde 64x64 (4 direções: Norte, Leste, Sul, Oeste)
diretamente de Tibia.dat + Tibia.spr do projeto para uso como referência de movimento
em scripts/gerar_outfit.py.

NÃO modifica Tibia.dat, Tibia.spr nem outfits.xml.
"""

from __future__ import annotations

import argparse
import json
import os
import struct
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Dict, List, Optional, Tuple

from PIL import Image

from extract_item_sprites import SprReader

DIRECTIONS = ("north", "east", "south", "west")  # Tibia .dat px indices 0, 1, 2, 3


def load_xml_outfit_names(xml_path: str) -> Dict[int, str]:
    names: Dict[int, str] = {}
    if not os.path.isfile(xml_path):
        return names
    tree = ET.parse(xml_path)
    for el in tree.getroot().findall("outfit"):
        try:
            lt = int(el.attrib["looktype"])
        except (KeyError, ValueError):
            continue
        sex = "Female" if el.attrib.get("type") == "0" else "Male"
        names[lt] = f"{el.attrib.get('name', f'Outfit {lt}')} ({sex})"
    return names


def parse_dat_outfits(dat_path: str) -> Dict[int, Dict[int, Tuple]]:
    """Read Tibia.dat (10.57+/11.00 format with outfit frameGroups) read-only."""
    with open(dat_path, "rb") as f:
        data = f.read()

    _, item_cnt, outfit_cnt, _, _ = struct.unpack_from("<IHHHH", data, 0)
    pos = 12

    def read_thing(has_frame_groups: bool) -> Dict[int, Tuple]:
        nonlocal pos
        while True:
            attr = data[pos]
            pos += 1
            if attr == 255:
                break
            if attr in (0, 8, 9, 26, 29, 30, 33, 35):
                pos += 2
            elif attr in (22, 25):
                pos += 4
            elif attr == 34:
                pos += 6
                slen = struct.unpack_from("<H", data, pos)[0]
                pos += 2 + slen + 4
            elif attr in (
                1, 2, 3, 4, 5, 6, 7, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
                21, 23, 24, 27, 28, 31, 32, 36, 37, 38, 254,
            ):
                pass
            else:
                raise ValueError(f"Atributo Tibia.dat desconhecido ({attr}) no offset {pos - 1}")

        group_cnt = data[pos] if has_frame_groups else 1
        if has_frame_groups:
            pos += 1

        groups: Dict[int, Tuple] = {}
        for _ in range(group_cnt):
            gtype = data[pos] if has_frame_groups else 0
            if has_frame_groups:
                pos += 1
            w, h = data[pos], data[pos + 1]
            pos += 2
            exact = 32
            if w > 1 or h > 1:
                exact = data[pos]
                pos += 1
            layers, px, py, pz, anims = data[pos : pos + 5]
            pos += 5
            durations: List[Tuple[int, int]] = []
            if anims > 1:
                pos += 6
                for _ in range(anims):
                    min_d, max_d = struct.unpack_from("<II", data, pos)
                    pos += 8
                    durations.append((min_d, max_d))
            total = w * h * layers * px * py * pz * anims
            sprites = struct.unpack_from(f"<{total}I", data, pos)
            pos += total * 4
            groups[gtype] = (w, h, exact, layers, px, py, pz, anims, durations, sprites)
        return groups

    for _ in range(100, item_cnt + 1):
        read_thing(False)

    outfits: Dict[int, Dict[int, Tuple]] = {}
    for oid in range(1, outfit_cnt + 1):
        outfits[oid] = read_thing(True)
    return outfits


def compute_foot_anchor(im: Image.Image, band_height: int = 5) -> Optional[Tuple[float, float]]:
    """
    Calcula o centroide (x, y) da base dos pés (últimas `band_height` linhas com alpha > 32).
    """
    alpha = im.getchannel("A")
    bbox = alpha.getbbox()
    if not bbox:
        return None
    x0, y0, x1, y1 = bbox
    y_start = max(y0, y1 - band_height)
    px = alpha.load()
    sum_x = 0.0
    sum_y = 0.0
    weight = 0.0
    for y in range(y_start, y1):
        for x in range(x0, x1):
            a = px[x, y]
            if a > 32:
                sum_x += x * a
                sum_y += y * a
                weight += a
    if weight <= 0:
        return ((x0 + x1 - 1) / 2.0, float(y1 - 1))
    return (round(sum_x / weight, 2), round(sum_y / weight, 2))


def render_outfit_frame_64(
    spr: SprReader,
    group_tuple: Tuple,
    anim_idx: int,
    dir_idx: int,
    addon_idx: int = 0,
    tint_neutral: bool = True,
) -> Image.Image:
    """
    Renderiza um quadro 64x64 preservando a âncora nativa do Tibia no quadrante inferior direito.
    Aplica colorização neutra na máscara de camadas (evitando cores neon puras R/G/B/Y).
    """
    w, h, _, layers, px, py, pz, _, _, sprites = group_tuple
    raw_w, raw_h = w * 32, h * 32
    canvas = Image.new("RGBA", (raw_w, raw_h), (0, 0, 0, 0))
    py_use = min(addon_idx, py - 1)

    for y in range(h):
        for x in range(w):
            idx0 = (((((anim_idx * pz + 0) * py + py_use) * px + dir_idx) * layers + 0) * h + y) * w + x
            tile0 = spr.get_sprite(sprites[idx0])
            if tile0 is not None:
                dx = (w - 1 - x) * 32
                dy = (h - 1 - y) * 32
                canvas.alpha_composite(tile0, (dx, dy))

    if tint_neutral and layers >= 2:
        mask_canvas = Image.new("RGBA", (raw_w, raw_h), (0, 0, 0, 0))
        for y in range(h):
            for x in range(w):
                idx1 = (((((anim_idx * pz + 0) * py + py_use) * px + dir_idx) * layers + 1) * h + y) * w + x
                tile1 = spr.get_sprite(sprites[idx1])
                if tile1 is not None:
                    dx = (w - 1 - x) * 32
                    dy = (h - 1 - y) * 32
                    mask_canvas.alpha_composite(tile1, (dx, dy))

        base_px = canvas.load()
        mask_px = mask_canvas.load()
        for py_y in range(raw_h):
            for px_x in range(raw_w):
                r, g, b, a = base_px[px_x, py_y]
                if a == 0:
                    continue
                mr, mg, mb, ma = mask_px[px_x, py_y]
                if ma > 0:
                    if mr > 200 and mg > 200 and mb < 50:      # Amarelo: cabeça / cabelo
                        tr, tg, tb = 165, 118, 82
                    elif mr > 200 and mg < 50 and mb < 50:     # Vermelho: torso
                        tr, tg, tb = 90, 122, 165
                    elif mr < 50 and mg > 200 and mb < 50:     # Verde: pernas
                        tr, tg, tb = 82, 88, 102
                    elif mr < 50 and mg < 50 and mb > 200:     # Azul: botas / detalhes
                        tr, tg, tb = 115, 78, 52
                    else:
                        continue
                    base_px[px_x, py_y] = (
                        min(255, (r * tr) // 255),
                        min(255, (g * tg) // 255),
                        min(255, (b * tb) // 255),
                        a,
                    )

    if (raw_w, raw_h) == (64, 64):
        return canvas

    out = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    # Preserva âncora no canto inferior direito
    ox = 64 - raw_w
    oy = 64 - raw_h
    out.alpha_composite(canvas.crop((max(0, -ox), max(0, -oy), raw_w, raw_h)), (max(0, ox), max(0, oy)))
    return out


def extract_template_spritesheet(
    looktype: int = 633,
    dat_path: str = "client/otclientv8/data/things/1100/Tibia.dat",
    spr_path: str = "client/otclientv8/data/things/1100/Tibia.spr",
    xml_path: str = "server/data/XML/outfits.xml",
    out_png: str = "scripts/templates/walk_64x64_base.png",
    include_idle: bool = True,
) -> Tuple[Path, Path]:
    outfits = parse_dat_outfits(dat_path)
    if looktype not in outfits:
        raise ValueError(f"LookType {looktype} não existe em {dat_path} (máx: {max(outfits)})")

    xml_names = load_xml_outfit_names(xml_path)
    outfit_label = xml_names.get(looktype, f"LookType {looktype}")
    groups = outfits[looktype]
    idle_group = groups.get(0)
    walk_group = groups.get(1) or idle_group
    if walk_group is None:
        raise ValueError(f"LookType {looktype} não possui grupos de frames válidos")

    w, h, exact, layers, px, py, pz, walk_anims, durations, _ = walk_group
    if px < 4:
        raise ValueError(f"LookType {looktype} não possui 4 direções (px={px})")

    spr = SprReader(spr_path)
    try:
        cols = walk_anims + (1 if (include_idle and idle_group is not None) else 0)
        sheet = Image.new("RGBA", (cols * 64, 4 * 64), (0, 0, 0, 0))
        anchors: Dict[str, List[Optional[Tuple[float, float]]]] = {}

        for row_idx, dir_name in enumerate(DIRECTIONS):
            dir_anchors: List[Optional[Tuple[float, float]]] = []
            col_offset = 0
            if include_idle and idle_group is not None:
                im_idle = render_outfit_frame_64(spr, idle_group, 0, row_idx, addon_idx=0, tint_neutral=True)
                sheet.alpha_composite(im_idle, (0, row_idx * 64))
                dir_anchors.append(compute_foot_anchor(im_idle))
                col_offset = 1

            for anim_i in range(walk_anims):
                im_walk = render_outfit_frame_64(spr, walk_group, anim_i, row_idx, addon_idx=0, tint_neutral=True)
                sheet.alpha_composite(im_walk, ((col_offset + anim_i) * 64, row_idx * 64))
                dir_anchors.append(compute_foot_anchor(im_walk))

            anchors[dir_name] = dir_anchors
    finally:
        spr.close()

    out_png_path = Path(out_png)
    out_png_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_png_path, format="PNG")

    meta = {
        "looktype": looktype,
        "name": outfit_label,
        "source_dat": dat_path,
        "cell_size": [64, 64],
        "sheet_size": [sheet.width, sheet.height],
        "directions_row_order": list(DIRECTIONS),
        "has_idle_frame0": bool(include_idle and idle_group is not None),
        "walk_frames": walk_anims,
        "frames_per_direction": cols,
        "dat_dimensions": {"w": w, "h": h, "exact_size": exact, "layers": layers, "addons_py": py},
        "frame_duration_ms": durations[0][0] if durations else 100,
        "foot_anchors_xy": anchors,
    }
    meta_path = out_png_path.with_suffix(".json")
    meta_path.write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return out_png_path, meta_path


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Extrai spritesheet molde 64x64 (Norte, Leste, Sul, Oeste) de uma outfit do projeto."
    )
    parser.add_argument("--looktype", type=int, default=633, help="LookType da outfit molde (padrão: 633 - Champion Male)")
    parser.add_argument("--dat", default="client/otclientv8/data/things/1100/Tibia.dat", help="Caminho do Tibia.dat")
    parser.add_argument("--spr", default="client/otclientv8/data/things/1100/Tibia.spr", help="Caminho do Tibia.spr")
    parser.add_argument("--xml", default="server/data/XML/outfits.xml", help="Caminho do outfits.xml")
    parser.add_argument("--out", default="scripts/templates/walk_64x64_base.png", help="PNG 64x64 de saída")
    parser.add_argument("--no-idle", action="store_true", help="Exportar apenas os frames de caminhada (sem o frame 0 idle)")
    args = parser.parse_args()

    png_path, json_path = extract_template_spritesheet(
        looktype=args.looktype,
        dat_path=args.dat,
        spr_path=args.spr,
        xml_path=args.xml,
        out_png=args.out,
        include_idle=not args.no_idle,
    )
    print(f"[OK] Molde 64x64 extraído: {png_path}")
    print(f"[OK] Metadados de âncora:  {json_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
