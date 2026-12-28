#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Aplica uma outfit 64x64 validada (Idle + Walking, 4 direções, fatias 2x2 de 32x32 em
`objectbuilder_import_map.json`) diretamente em `Tibia.dat` + `Tibia.spr` do client e
gera o arquivo `.obd` (v3.0 com Frame Groups + LZMA) para "Replace" em 1 clique no ObjectBuilder.

Referência oficial de ferramentas e otimização visual do pipeline:
  https://api.pixellab.ai/mcp/docs
  - Mantém pixels nítidos sem anti-aliasing residual nas bordas transparentes, deduplicação
    de tiles 32x32 idênticos/vazios e alinhamento exato da âncora dos pés com deslocamento
    nativo `(8, 8)` (HAS_OFFSET 0x19) compatível com outfits 64x64 do Tibia (ex.: LookType 633).

REGRAS DE SEGURANÇA:
  - Cria backup automático de `Tibia.dat` e `Tibia.spr` antes de qualquer gravação.
  - Preserva integralmente todos os demais items, outfits, effects e missiles.
  - NÃO altera `outfits.xml`, scripts do servidor nem outros looktypes.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import lzma
import shutil
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

from PIL import Image, ImageChops

SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

from extract_item_sprites import SprReader
from extrair_molde_outfit import compute_foot_anchor, render_outfit_frame_64

TIBIA_DIRECTIONS: Tuple[str, ...] = ("north", "east", "south", "west")  # px = 0..3


# ---------------------------------------------------------------------------
# 1. Seleção da pasta mais recente e aprovada em output_outfits/
# ---------------------------------------------------------------------------

def resolve_latest_outfit_dir(explicit_dir: Optional[str] = None) -> Path:
    if explicit_dir:
        p = Path(explicit_dir)
        if not (p / "slices_32x32" / "objectbuilder_import_map.json").is_file():
            raise FileNotFoundError(f"objectbuilder_import_map.json não encontrado em {p / 'slices_32x32'}")
        return p

    # Prioriza flamefury_mage_v3 caso exista e seja válido; senão pega flamefury_mage_v* mais recente
    out_root = REPO_ROOT / "output_outfits"
    preferred = [out_root / "flamefury_mage_v3", out_root / "flamefury_mage_v2_fixed"]
    existing = [
        p for p in preferred
        if (p / "slices_32x32" / "objectbuilder_import_map.json").is_file()
    ]
    if existing:
        existing.sort(key=lambda x: x.stat().st_mtime, reverse=True)
        return existing[0]

    candidates = [
        p for p in out_root.iterdir()
        if p.is_dir()
        and p.name.startswith("flamefury_mage")
        and (p / "slices_32x32" / "objectbuilder_import_map.json").is_file()
    ]
    if not candidates:
        raise FileNotFoundError(f"Nenhuma pasta aprovada de Flamefury Mage encontrada em {out_root}")
    candidates.sort(key=lambda x: x.stat().st_mtime, reverse=True)
    return candidates[0]


# ---------------------------------------------------------------------------
# 2. Parser completo de Tibia.dat (items + outfits + effects + missiles)
# ---------------------------------------------------------------------------

def parse_full_dat(dat_path: Path) -> Dict[str, Any]:
    data = dat_path.read_bytes()
    sig, item_cnt, outfit_cnt, effect_cnt, missile_cnt = struct.unpack_from("<IHHHH", data, 0)
    pos = 12

    def parse_one(has_fg: bool) -> Dict[str, Any]:
        nonlocal pos
        start = pos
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
                raise ValueError(f"Atributo Tibia.dat desconhecido ({attr}) em offset={pos - 1}")

        gcnt = data[pos] if has_fg else 1
        if has_fg:
            pos += 1
        sprites_all: List[int] = []
        groups_info: List[Dict[str, Any]] = []
        for _ in range(gcnt):
            gt = data[pos] if has_fg else 0
            if has_fg:
                pos += 1
            w, h = data[pos], data[pos + 1]
            pos += 2
            exact = data[pos] if (w > 1 or h > 1) else 32
            if w > 1 or h > 1:
                pos += 1
            layers, px, py, pz, anims = data[pos : pos + 5]
            pos += 5
            if anims > 1:
                pos += 6 + anims * 8
            tot = w * h * layers * px * py * pz * anims
            sprs = list(struct.unpack_from(f"<{tot}I", data, pos))
            pos += tot * 4
            sprites_all.extend(sprs)
            groups_info.append({
                "group": gt, "w": w, "h": h, "exact": exact,
                "layers": layers, "px": px, "py": py, "pz": pz, "anims": anims,
            })
        return {"start": start, "end": pos, "sprites": sprites_all, "groups": groups_info}

    items = {cid: parse_one(False) for cid in range(100, item_cnt + 1)}
    outfits = {oid: parse_one(True) for oid in range(1, outfit_cnt + 1)}
    effects = {eid: parse_one(False) for eid in range(1, effect_cnt + 1)}
    missiles = {mid: parse_one(False) for mid in range(1, missile_cnt + 1)}

    if pos != len(data):
        raise ValueError(f"Tibia.dat não terminou exatamente no EOF: parsed={pos} vs len={len(data)}")

    return {
        "raw": data,
        "sig": sig,
        "item_cnt": item_cnt,
        "outfit_cnt": outfit_cnt,
        "effect_cnt": effect_cnt,
        "missile_cnt": missile_cnt,
        "items": items,
        "outfits": outfits,
        "effects": effects,
        "missiles": missiles,
    }


# ---------------------------------------------------------------------------
# 3. Codificação RLE de sprites 32x32 para Tibia.spr (transparency=false)
# ---------------------------------------------------------------------------

def encode_spr_tile_rgb(tile_32: Image.Image) -> Optional[bytes]:
    """
    Codifica um bloco 32x32 no formato RLE do Tibia.spr sem alpha (transparency=false):
      5-byte header: RGB key (255, 0, 255) + uint16 compressed_len
      chunks: [uint16 transparent_count][uint16 colored_count][colored_count * 3 bytes RGB]
    Retorna `None` se o tile for totalmente transparente (usa sprite_id = 0).
    """
    im = tile_32.convert("RGBA")
    if im.size != (32, 32):
        raise ValueError(f"Tile deve ser 32x32, recebido {im.size}")

    raw = im.tobytes()
    # Pixels com alpha >= 128 são renderizados sólidos; transparentes ficam vazios.
    # Caso um pixel opaco coincida exatamente com a cor-chave (255, 0, 255), ajusta B para 254.
    opaque = []
    has_any = False
    for k in range(0, len(raw), 4):
        r, g, b, a = raw[k], raw[k + 1], raw[k + 2], raw[k + 3]
        if a >= 128:
            has_any = True
            if r == 255 and g == 0 and b == 255:
                b = 254
            opaque.append((r, g, b))
        else:
            opaque.append(None)

    if not has_any:
        return None

    rle = bytearray()
    i = 0
    n = 1024
    while i < n:
        trans = 0
        while i < n and opaque[i] is None:
            trans += 1
            i += 1
        if i >= n:
            break
        col_start = i
        while i < n and opaque[i] is not None:
            i += 1
        colored = i - col_start
        rle.extend(struct.pack("<HH", trans, colored))
        for p in opaque[col_start:i]:
            rle.append(p[0])
            rle.append(p[1])
            rle.append(p[2])

    return bytes([255, 0, 255]) + struct.pack("<H", len(rle)) + bytes(rle)


def tile_to_obd_argb_bytes(tile_32: Image.Image) -> bytes:
    """
    Converte tile 32x32 para formato BitmapData big-endian ARGB (4096 bytes) usado pelo ObjectBuilder OBD v3.
    """
    raw = tile_32.convert("RGBA").tobytes()
    out = bytearray(32 * 32 * 4)
    for k in range(0, len(raw), 4):
        r, g, b, a = raw[k], raw[k + 1], raw[k + 2], raw[k + 3]
        if a < 128:
            out[k : k + 4] = b"\x00\x00\x00\x00"
        else:
            out[k] = 255
            out[k + 1] = r
            out[k + 2] = g
            out[k + 3] = b
    return bytes(out)


# ---------------------------------------------------------------------------
# 4. Leitura dos frames 2x2 ordenados segundo objectbuilder_import_map.json
# ---------------------------------------------------------------------------

def load_slices_from_import_map(outfit_dir: Path) -> Tuple[List[Image.Image], List[Image.Image], int, int]:
    """
    Retorna `(idle_quads_16, walk_quads_N, walk_frames, exact_size)` na ordem exata de leitura
    do Tibia.dat / ObjectBuilder:
      for anim in range(anims):
        for px in range(4):        # north(0), east(1), south(2), west(3)
          for y in range(2):       # y=0 (Bottom), y=1 (Top)
            for x in range(2):     # x=0 (Right),  x=1 (Left)
    """
    slices_dir = outfit_dir / "slices_32x32"
    map_path = slices_dir / "objectbuilder_import_map.json"
    import_map = json.loads(map_path.read_text(encoding="utf-8"))

    by_key: Dict[Tuple[int, int, int, int], Image.Image] = {}
    frames_count_by_dir: Dict[int, int] = {0: 0, 1: 0, 2: 0, 3: 0}
    max_extent = 32

    for f_entry in import_map["frames"]:
        px_idx = int(f_entry["direction_px_index"])
        f_idx = int(f_entry["frame_index"])
        frames_count_by_dir[px_idx] = max(frames_count_by_dir[px_idx], f_idx + 1)

        # Mede exact_size a partir da reconstrução 64x64 do frame
        recon = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        for q in f_entry["quadrants_32x32"]:
            ob_x = int(q["dat_slot_x"])
            ob_y = int(q["dat_slot_y"])
            tile = Image.open(slices_dir / q["file"]).convert("RGBA")
            if tile.size != (32, 32):
                raise ValueError(f"Slice {q['file']} não é 32x32: {tile.size}")
            by_key[(px_idx, f_idx, ob_y, ob_x)] = tile
            dx = (2 - 1 - ob_x) * 32
            dy = (2 - 1 - ob_y) * 32
            recon.alpha_composite(tile, (dx, dy))

        bb = recon.getchannel("A").getbbox()
        if bb:
            max_extent = max(max_extent, 64 - bb[0], 64 - bb[1])

    total_frames_per_dir = frames_count_by_dir[0]
    if set(frames_count_by_dir.values()) != {total_frames_per_dir} or total_frames_per_dir < 2:
        raise ValueError(f"Contagem de frames inconsistente entre direções: {frames_count_by_dir}")

    idle_quads: List[Image.Image] = []
    for px_idx in range(4):
        for y in range(2):
            for x in range(2):
                idle_quads.append(by_key[(px_idx, 0, y, x)])

    walk_frames = total_frames_per_dir - 1
    walk_quads: List[Image.Image] = []
    for f_idx in range(1, total_frames_per_dir):
        for px_idx in range(4):
            for y in range(2):
                for x in range(2):
                    walk_quads.append(by_key[(px_idx, f_idx, y, x)])

    exact_size = min(64, max(32, max_extent))
    return idle_quads, walk_quads, walk_frames, exact_size


# ---------------------------------------------------------------------------
# 5. Gravação de Tibia.spr, Tibia.dat e .obd (OBD v3.0)
# ---------------------------------------------------------------------------

def patch_spr_with_dedup(
    spr_path: Path,
    tiles_list: List[Image.Image],
    free_exclusive_ids: Sequence[int],
) -> Tuple[List[int], int, int]:
    """
    Grava todos os tiles não-vazios ao final de `Tibia.spr`, deduplicando tiles idênticos,
    zerando os slots antigos exclusivos do looktype substituído e atualizando a tabela de
    offsets para o novo `spriteCount`.
    Retorna `(mapped_sprite_ids, old_count, new_count)`.
    """
    with spr_path.open("rb") as f:
        sig, old_cnt = struct.unpack("<II", f.read(8))
        offsets = list(struct.unpack(f"<{old_cnt}I", f.read(old_cnt * 4)))
        body_bytes = f.read()

    old_header_size = 8 + old_cnt * 4

    # Libera apenas sprites que pertenciam exclusivamente ao looktype substituído
    for fid in free_exclusive_ids:
        if 1 <= fid <= old_cnt:
            offsets[fid - 1] = 0

    # Codifica e deduplica blocos RLE de 32x32
    blob_to_id: Dict[bytes, int] = {}
    new_blobs: List[bytes] = []
    mapped_ids: List[int] = []
    for tile in tiles_list:
        blob = encode_spr_tile_rgb(tile)
        if blob is None:
            mapped_ids.append(0)
            continue
        existing_id = blob_to_id.get(blob)
        if existing_id is not None:
            mapped_ids.append(existing_id)
            continue
        new_id = old_cnt + len(new_blobs) + 1
        blob_to_id[blob] = new_id
        new_blobs.append(blob)
        mapped_ids.append(new_id)

    new_cnt = old_cnt + len(new_blobs)
    header_delta = (new_cnt - old_cnt) * 4

    shifted_offsets = [
        (off + header_delta) if off > 0 else 0
        for off in offsets
    ]

    append_cursor = old_header_size + header_delta + len(body_bytes)
    new_offsets: List[int] = []
    for blob in new_blobs:
        new_offsets.append(append_cursor)
        append_cursor += len(blob)

    all_offsets = shifted_offsets + new_offsets
    assert len(all_offsets) == new_cnt

    tmp_spr = spr_path.with_suffix(".spr.tmp")
    with tmp_spr.open("wb") as out_f:
        out_f.write(struct.pack("<II", sig, new_cnt))
        out_f.write(struct.pack(f"<{new_cnt}I", *all_offsets))
        out_f.write(body_bytes)
        for blob in new_blobs:
            out_f.write(blob)

    tmp_spr.replace(spr_path)
    return mapped_ids, old_cnt, new_cnt


def build_outfit_dat_record(
    idle_ids: Sequence[int],
    walk_ids: Sequence[int],
    walk_frames: int,
    exact_size: int,
    offset_xy: Tuple[int, int] = (8, 8),
    frame_duration_ms: int = 300,
) -> bytes:
    """
    Constrói o bloco binário de uma Outfit em Tibia.dat (protocolo 10.57+/11.00):
      - HAS_OFFSET (0x19) com deslocamento `(8, 8)` + 0xFF (igual LookType 633)
      - 2 Frame Groups: Group 0 (Idle, 1 frame) + Group 1 (Walking, 8 frames)
      - Dimensões 2x2 (64x64), layers=1, px=4 (N,E,S,W), py=1, pz=1
    """
    if len(idle_ids) != 16:
        raise ValueError(f"Idle precisa ter 16 sprite IDs, recebido {len(idle_ids)}")
    if len(walk_ids) != walk_frames * 16:
        raise ValueError(f"Walking precisa ter {walk_frames * 16} sprite IDs, recebido {len(walk_ids)}")

    buf = bytearray()
    # Attributes: HAS_OFFSET (0x19 = 25) dx=8, dy=8 + LAST_FLAG (0xFF)
    buf.append(0x19)
    buf.extend(struct.pack("<HH", offset_xy[0], offset_xy[1]))
    buf.append(0xFF)

    # Frame Groups count = 2 (Idle=0, Walking=1)
    buf.append(2)

    # Group 0: Idle
    buf.append(0)  # group type 0 (DEFAULT/IDLE)
    buf.extend(bytes([2, 2, exact_size, 1, 4, 1, 1, 1]))
    buf.extend(struct.pack(f"<{len(idle_ids)}I", *idle_ids))

    # Group 1: Walking
    buf.append(1)  # group type 1 (WALKING)
    buf.extend(bytes([2, 2, exact_size, 1, 4, 1, 1, walk_frames]))
    # Animation metadata (async=0, loopCount=0, startFrame=0) + FrameDurations
    buf.extend(struct.pack("<BiB", 0, 0, 0))
    for _ in range(walk_frames):
        buf.extend(struct.pack("<II", frame_duration_ms, frame_duration_ms))
    buf.extend(struct.pack(f"<{len(walk_ids)}I", *walk_ids))

    return bytes(buf)


def patch_dat_outfit(dat_path: Path, looktype: int, new_record: bytes, parsed_dat: Dict[str, Any]) -> None:
    if looktype not in parsed_dat["outfits"]:
        raise ValueError(f"LookType {looktype} não existe em {dat_path} (máximo={parsed_dat['outfit_cnt']})")
    span = parsed_dat["outfits"][looktype]
    raw = parsed_dat["raw"]
    updated = raw[: span["start"]] + new_record + raw[span["end"] :]

    tmp_dat = dat_path.with_suffix(".dat.tmp")
    tmp_dat.write_bytes(updated)
    tmp_dat.replace(dat_path)


def export_obd_v3(
    obd_path: Path,
    idle_tiles: Sequence[Image.Image],
    walk_tiles: Sequence[Image.Image],
    idle_ids: Sequence[int],
    walk_ids: Sequence[int],
    walk_frames: int,
    exact_size: int,
    client_version: int = 1100,
    offset_xy: Tuple[int, int] = (8, 8),
    frame_duration_ms: int = 300,
) -> bytes:
    """
    Gera arquivo `.obd` compatível com ObjectBuilder `OBDEncoder.encodeV3` (OBD_VERSION_3 = 300),
    comprimido em LZMA-Alone idêntico ao `ByteArray.compress(CompressionAlgorithm.LZMA)` do AIR.
    """
    buf = bytearray()
    buf.extend(struct.pack("<HHB", 300, client_version, 2))  # obdVersion=300, clientVersion=1100, category=2 (OUTFIT)
    pos_marker = len(buf)
    buf.extend(struct.pack("<I", 0))  # placeholder spritesPosition

    # Properties matching OBDEncoder.writeProperties: HAS_OFFSET (0x19) + LAST_FLAG (0xFF)
    buf.append(0x19)
    buf.extend(struct.pack("<HH", offset_xy[0], offset_xy[1]))
    buf.append(0xFF)

    # Patch spritesPosition
    sprites_pos = len(buf)
    struct.pack_into("<I", buf, pos_marker, sprites_pos)

    # groupCount = 2
    buf.append(2)

    groups_payload = [
        (0, 1, idle_tiles, idle_ids),
        (1, walk_frames, walk_tiles, walk_ids),
    ]
    for gtype, anims, tiles, ids in groups_payload:
        buf.append(gtype)
        buf.extend(bytes([2, 2, exact_size, 1, 4, 1, 1, anims]))
        if anims > 1:
            buf.extend(struct.pack("<BiB", 0, 0, 0))
            for _ in range(anims):
                buf.extend(struct.pack("<II", frame_duration_ms, frame_duration_ms))
        for tile_im, spr_id in zip(tiles, ids):
            argb = tile_to_obd_argb_bytes(tile_im)
            buf.extend(struct.pack("<II", spr_id, len(argb)))
            buf.extend(argb)

    compressed = lzma.compress(bytes(buf), format=lzma.FORMAT_ALONE)
    obd_path.parent.mkdir(parents=True, exist_ok=True)
    obd_path.write_bytes(compressed)
    return bytes(buf)


def verify_obd_v3_roundtrip(obd_path: Path, expected_raw_len: int) -> Dict[str, Any]:
    raw_lzma = obd_path.read_bytes()
    dec = lzma.decompress(raw_lzma, format=lzma.FORMAT_ALONE)
    assert len(dec) == expected_raw_len, f"OBD roundtrip size mismatch: {len(dec)} != {expected_raw_len}"

    off = 0
    obd_ver, cli_ver, cat, spr_pos = struct.unpack_from("<HHBI", dec, off)
    off += 9
    assert obd_ver == 300 and cli_ver == 1100 and cat == 2
    # Properties: 0x19 dx dy 0xFF
    flag = dec[off]; off += 1
    assert flag == 0x19
    dx, dy = struct.unpack_from("<HH", dec, off); off += 4
    end_flag = dec[off]; off += 1
    assert end_flag == 0xFF and off == spr_pos

    gcnt = dec[off]; off += 1
    assert gcnt == 2
    summary = []
    for g in range(gcnt):
        gt = dec[off]; off += 1
        w, h, exact, l, px, py, pz, frames = dec[off : off + 8]
        off += 8
        if frames > 1:
            off += 6 + frames * 8
        tot = w * h * l * px * py * pz * frames
        for _ in range(tot):
            sid, plen = struct.unpack_from("<II", dec, off)
            off += 8
            assert plen == 4096
            off += plen
        summary.append({"group": gt, "w": w, "h": h, "exact": exact, "frames": frames, "sprites": tot})
    assert off == len(dec), f"OBD EOF mismatch {off} != {len(dec)}"
    return {"obd_version": obd_ver, "client_version": cli_ver, "offset": [dx, dy], "groups": summary}


# ---------------------------------------------------------------------------
# 6. Validação binária completa pós-gravação
# ---------------------------------------------------------------------------

def collect_dat_sprite_anomalies(parsed: Dict[str, Any], offsets: Sequence[int]) -> set:
    scnt = len(offsets)
    anomalies = set()
    for cat in ("items", "outfits", "effects", "missiles"):
        for tid, info in parsed[cat].items():
            for sid in info["sprites"]:
                if sid < 0 or sid > scnt or (sid > 0 and offsets[sid - 1] == 0):
                    anomalies.add((cat, tid, sid))
    return anomalies


def validate_patched_dat_spr(
    dat_path: Path,
    spr_path: Path,
    bak_dat_path: Path,
    bak_spr_path: Path,
    looktype: int,
    source_frames_dir: Path,
    expected_walk_frames: int,
) -> Dict[str, Any]:
    parsed = parse_full_dat(dat_path)
    if looktype not in parsed["outfits"]:
        raise RuntimeError(f"LookType {looktype} ausente após gravação!")

    o = parsed["outfits"][looktype]
    assert len(o["groups"]) == 2, f"Esperado 2 FrameGroups em {looktype}, encontrado {len(o['groups'])}"
    g0, g1 = o["groups"][0], o["groups"][1]
    assert (g0["group"], g0["w"], g0["h"], g0["px"], g0["anims"]) == (0, 2, 2, 4, 1)
    assert (g1["group"], g1["w"], g1["h"], g1["px"], g1["anims"]) == (1, 2, 2, 4, expected_walk_frames)

    with spr_path.open("rb") as sf:
        ssig, scnt = struct.unpack("<II", sf.read(8))
        offs = struct.unpack(f"<{scnt}I", sf.read(scnt * 4))

    # Valida que o looktype atualizado NÃO possui nenhuma sprite inválida ou vazia
    lt_bad = [sid for sid in o["sprites"] if sid < 0 or sid > scnt or (sid > 0 and offs[sid - 1] == 0)]
    if lt_bad:
        raise RuntimeError(f"Sprites inválidas no LookType {looktype}: {lt_bad}")

    # Valida integridade global comparando com o backup original (zero novas anomalias no DAT/SPR)
    parsed_bak = parse_full_dat(bak_dat_path)
    with bak_spr_path.open("rb") as bsf:
        _, bcnt = struct.unpack("<II", bsf.read(8))
        boffs = struct.unpack(f"<{bcnt}I", bsf.read(bcnt * 4))

    new_anom = collect_dat_sprite_anomalies(parsed, offs)
    old_anom = {x for x in collect_dat_sprite_anomalies(parsed_bak, boffs) if not (x[0] == "outfits" and x[1] == looktype)}
    regressions = sorted(new_anom - old_anom)
    if regressions:
        raise RuntimeError(f"Regressões de sprites detectadas no Tibia.dat/Tibia.spr: {regressions[:10]}")

    # Verifica que todas as sprites de 1228 não são vazias e compara pixel-a-pixel contra source_frames_dir!
    from extrair_molde_outfit import parse_dat_outfits
    outfits_map = parse_dat_outfits(str(dat_path))
    spr_reader = SprReader(str(spr_path))
    try:
        lt_groups = outfits_map[looktype]
        mismatches = 0
        checked_frames = 0
        anchors: Dict[str, List[Optional[Tuple[float, float]]]] = {}

        for d_idx, d_name in enumerate(TIBIA_DIRECTIONS):
            anchors[d_name] = []
            for f_idx in range(1 + expected_walk_frames):
                grp = lt_groups[0] if f_idx == 0 else lt_groups[1]
                anim_i = 0 if f_idx == 0 else (f_idx - 1)
                rendered = render_outfit_frame_64(spr_reader, grp, anim_i, d_idx, addon_idx=0, tint_neutral=False)

                expected_im = Image.open(source_frames_dir / f"{d_name}_{f_idx:02d}.png").convert("RGBA")
                # Normaliza alpha binário (Tibia.spr não armazena semi-transparência sem alpha flag)
                exp_px = expected_im.copy()
                epx = exp_px.load()
                for yy in range(64):
                    for xx in range(64):
                        r, g, b, a = epx[xx, yy]
                        if a < 128:
                            epx[xx, yy] = (0, 0, 0, 0)
                        else:
                            if r == 255 and g == 0 and b == 255:
                                b = 254
                            epx[xx, yy] = (r, g, b, 255)

                diff = ImageChops.difference(rendered, exp_px)
                if diff.getbbox() is not None:
                    mismatches += 1
                checked_frames += 1
                fa = compute_foot_anchor(rendered)
                anchors[d_name].append((round(fa[0], 2), round(fa[1], 2)) if fa else None)
    finally:
        spr_reader.close()

    if mismatches > 0:
        raise RuntimeError(f"Divergência pixel-a-pixel em {mismatches}/{checked_frames} frames após re-leitura de Tibia.dat/spr")

    return {
        "dat_size_bytes": dat_path.stat().st_size,
        "spr_size_bytes": spr_path.stat().st_size,
        "spr_sig": f"0x{ssig:08X}",
        "spr_total_count": scnt,
        "looktype": looktype,
        "groups": o["groups"],
        "sprites_assigned_1228": len(o["sprites"]),
        "verified_frames_exact_match": checked_frames,
        "foot_anchors_xy": anchors,
    }


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Sobrescreve o LookType alvo em Tibia.dat/Tibia.spr usando slices 32x32 aprovadas + gera .obd v3."
    )
    parser.add_argument("--source", default=None, help="Pasta da outfit aprovada (padrão: mais recente em output_outfits/)")
    parser.add_argument("--looktype", type=int, default=1228, help="LookType alvo no Tibia.dat (padrão: 1228 - Flamefury Mage)")
    parser.add_argument("--dat", default="client/otclientv8/data/things/1100/Tibia.dat", help="Caminho do Tibia.dat alvo")
    parser.add_argument("--spr", default="client/otclientv8/data/things/1100/Tibia.spr", help="Caminho do Tibia.spr alvo")
    parser.add_argument("--backup-dir", default="backups/things_1100", help="Diretório seguro para backups (fora de data/)")
    parser.add_argument("--obd-out", default="output_outfits/flamefury_mage_1228.obd", help="Arquivo .obd de saída")
    args = parser.parse_args()

    outfit_dir = resolve_latest_outfit_dir(args.source)
    dat_path = Path(args.dat)
    spr_path = Path(args.spr)
    backup_dir = Path(args.backup_dir)
    obd_path = Path(args.obd_out)

    if not dat_path.is_file() or not spr_path.is_file():
        raise FileNotFoundError(f"Tibia.dat ou Tibia.spr não encontrado em {dat_path.parent}")

    print(f"[1/6] Outfit aprovada selecionada: {outfit_dir}")
    print(f"[1/6] Alvo binary: looktype={args.looktype} em {dat_path} + {spr_path}")

    # 1. Backups automáticos fora de client/otclientv8/data/ (para patch_client.py não zipar dentro do cliente!)
    backup_dir.mkdir(parents=True, exist_ok=True)
    bak_dat = backup_dir / f"Tibia.dat.bak_{args.looktype}"
    bak_spr = backup_dir / f"Tibia.spr.bak_{args.looktype}"
    if not bak_dat.exists():
        shutil.copy2(dat_path, bak_dat)
        print(f"[2/6] Backup criado: {bak_dat}")
    else:
        print(f"[2/6] Backup original preservado (já existe): {bak_dat}")
    if not bak_spr.exists():
        shutil.copy2(spr_path, bak_spr)
        print(f"[2/6] Backup criado: {bak_spr}")
    else:
        print(f"[2/6] Backup original preservado (já existe): {bak_spr}")

    # 2. Parse completo do Tibia.dat e levantamento de sprites exclusivas do looktype alvo
    parsed = parse_full_dat(dat_path)
    if args.looktype not in parsed["outfits"]:
        raise ValueError(f"LookType {args.looktype} não encontrado em {dat_path}")

    used_other = set()
    for cat in ("items", "outfits", "effects", "missiles"):
        for tid, info in parsed[cat].items():
            if cat == "outfits" and tid == args.looktype:
                continue
            used_other.update(info["sprites"])

    old_lt_sprites = set(parsed["outfits"][args.looktype]["sprites"]) - {0}
    exclusive_old = sorted(old_lt_sprites - used_other)
    print(f"[3/6] LookType {args.looktype} atual possui {len(old_lt_sprites)} sprites ({len(exclusive_old)} exclusivas).")

    # 3. Carrega fatias 2x2 na ordem do objectbuilder_import_map.json
    idle_tiles, walk_tiles, walk_frames, exact_size = load_slices_from_import_map(outfit_dir)
    all_tiles = idle_tiles + walk_tiles
    print(f"[3/6] Carregados {len(all_tiles)} blocos 32x32 (Idle=1 + Walking={walk_frames}, exact_size={exact_size}, HAS_OFFSET=8,8).")

    # 4. Grava sprites no Tibia.spr (deduplicadas) e atualiza registro no Tibia.dat
    mapped_ids, old_spr_cnt, new_spr_cnt = patch_spr_with_dedup(spr_path, all_tiles, exclusive_old)
    idle_ids = mapped_ids[:16]
    walk_ids = mapped_ids[16:]

    new_record = build_outfit_dat_record(
        idle_ids=idle_ids,
        walk_ids=walk_ids,
        walk_frames=walk_frames,
        exact_size=exact_size,
        offset_xy=(8, 8),
        frame_duration_ms=300,
    )
    patch_dat_outfit(dat_path, args.looktype, new_record, parsed)
    print(f"[4/6] Tibia.spr atualizado ({old_spr_cnt} -> {new_spr_cnt} slots; {len(set(mapped_ids) - {0})} sprites únicas gravadas).")
    print(f"[4/6] Tibia.dat atualizado (looktype {args.looktype}: 2x2 / 64x64, FrameGroup Idle+Walking).")

    # 5. Exporta e valida .obd v3.0
    raw_obd = export_obd_v3(
        obd_path=obd_path,
        idle_tiles=idle_tiles,
        walk_tiles=walk_tiles,
        idle_ids=idle_ids,
        walk_ids=walk_ids,
        walk_frames=walk_frames,
        exact_size=exact_size,
        client_version=1100,
        offset_xy=(8, 8),
        frame_duration_ms=300,
    )
    obd_check = verify_obd_v3_roundtrip(obd_path, len(raw_obd))
    print(f"[5/6] OBD v3 exportado e validado: {obd_path} ({obd_path.stat().st_size} bytes, groups={len(obd_check['groups'])}).")

    # 6. Validação completa de integridade de Tibia.dat + Tibia.spr pós-gravação
    val_report = validate_patched_dat_spr(
        dat_path=dat_path,
        spr_path=spr_path,
        bak_dat_path=bak_dat,
        bak_spr_path=bak_spr,
        looktype=args.looktype,
        source_frames_dir=outfit_dir / "frames_64x64",
        expected_walk_frames=walk_frames,
    )
    val_report["source_outfit_dir"] = str(outfit_dir)
    val_report["backup_dat"] = str(bak_dat)
    val_report["backup_spr"] = str(bak_spr)
    val_report["obd_file"] = str(obd_path)
    val_report["obd_verification"] = obd_check
    val_report["dat_sha256"] = hashlib.sha256(dat_path.read_bytes()).hexdigest()

    report_out = outfit_dir / f"apply_report_{args.looktype}.json"
    report_out.write_text(json.dumps(val_report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(f"[6/6] Integridade verificada com sucesso! {val_report['verified_frames_exact_match']}/36 frames == 0px diff.")
    print(f"[6/6] Relatório salvo em: {report_out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
