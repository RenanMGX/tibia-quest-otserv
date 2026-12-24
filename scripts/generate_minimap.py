#!/usr/bin/env python3
"""Generate client/otclientv8/data/minimap.otmm with 100% of realmap.otbm revealed."""

import re
import struct
import time
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OTBM_PATH = ROOT / "server" / "data" / "world" / "realmap.otbm"
OTB_PATH = ROOT / "server" / "data" / "items" / "items.otb"
DAT_PATH = ROOT / "client" / "otclientv8" / "data" / "things" / "1100" / "Tibia.dat"
OUT_OTMM = ROOT / "client" / "otclientv8" / "data" / "minimap.otmm"

MINIMAP_TILE_WAS_SEEN = 8
MINIMAP_TILE_NOT_WALKABLE = 1
MINIMAP_TILE_NOT_PATHABLE = 2
MINIMAP_TILE_HAS_AVOID = 4  # DAT attr 15 (NotPathable/avoid -> flag bit 2)


def load_otb_sid_to_cid(otb_path: Path) -> dict[int, int]:
    data = otb_path.read_bytes()
    pos = 4
    n = len(data)

    def rb() -> int:
        nonlocal pos
        b = data[pos]
        pos += 1
        if b == 0xFD:
            b = data[pos]
            pos += 1
        return b

    def rbs(k: int) -> bytes:
        return bytes(rb() for _ in range(k))

    assert data[pos] == 0xFE
    pos += 1
    _ = rb()
    _ = rbs(4)
    while pos < n and data[pos] not in (0xFE, 0xFF):
        _ = rb()
        al = struct.unpack("<H", rbs(2))[0]
        _ = rbs(al)

    s2c: dict[int, int] = {}
    while pos < n:
        if data[pos] == 0xFE:
            pos += 1
            _grp = rb()
            _fl = rbs(4)
            sid = cid = None
            while pos < n and data[pos] not in (0xFE, 0xFF):
                a = rb()
                al = struct.unpack("<H", rbs(2))[0]
                av = rbs(al)
                if a == 0x10 and al == 2:
                    sid = struct.unpack("<H", av)[0]
                elif a == 0x11 and al == 2:
                    cid = struct.unpack("<H", av)[0]
            if pos < n and data[pos] == 0xFF:
                pos += 1
            if sid and cid:
                s2c[sid] = cid
        elif data[pos] == 0xFF:
            pos += 1
            break
        else:
            pos += 1
    return s2c


def load_dat_minimap_meta(dat_path: Path) -> dict[int, tuple[int, int, int]]:
    """Return cid -> (flags_mask, color, speed_byte)."""
    raw = dat_path.read_bytes()
    _sig, ic, _oc, _ec, _mc = struct.unpack_from("<IHHHH", raw, 0)
    pos = 12
    meta: dict[int, tuple[int, int, int]] = {}
    for cid in range(100, ic + 1):
        fl_bits = MINIMAP_TILE_WAS_SEEN
        col = 0
        spd = 0
        while True:
            a = raw[pos]
            pos += 1
            if a == 255:
                break
            if a == 0:
                gspd = struct.unpack_from("<H", raw, pos)[0]
                pos += 2
                spd = max(1, min(255, gspd // 10)) if gspd > 0 else 10
            elif a == 12:
                fl_bits |= MINIMAP_TILE_NOT_WALKABLE | MINIMAP_TILE_NOT_PATHABLE
            elif a == 15:
                fl_bits |= MINIMAP_TILE_HAS_AVOID
            elif a == 29:
                col = struct.unpack_from("<H", raw, pos)[0] & 0xFF
                pos += 2
            elif a in (8, 9, 26, 30, 33, 35):
                pos += 2
            elif a in (22, 25):
                pos += 4
            elif a == 34:
                pos += 6
                sl = struct.unpack_from("<H", raw, pos)[0]
                pos += 2 + sl + 4
        w, h = raw[pos], raw[pos + 1]
        pos += 2
        if w > 1 or h > 1:
            pos += 1
        l, px, py, pz, an = raw[pos : pos + 5]
        pos += 5
        if an > 1:
            pos += 6 + an * 8
        pos += w * h * l * px * py * pz * an * 4
        meta[cid] = (fl_bits, col, spd)
    return meta


MINIMAP_HIGHLIGHT_COLOR = 210  # amarelo (paleta 8-bit: 5*36+5*6+0), igual as escadas do Tibia


def load_highlight_positions() -> set[tuple[int, int, int]]:
    """Tiles de transicao das Hunt Vaults (rachaduras/escadas/portais) destacados em amarelo no minimapa."""
    lib = ROOT / "server" / "data" / "lib" / "hunt_vaults.lua"
    marks: set[tuple[int, int, int]] = set()
    if not lib.exists():
        return marks
    txt = lib.read_text("latin-1")
    for m in re.finditer(r'\["(\d+),(\d+),(\d+)"\]\s*=', txt):
        marks.add((int(m.group(1)), int(m.group(2)), int(m.group(3))))
    for m in re.finditer(r"HuntVaults\.(ASURA_MIRROR|SUMMER_PORTAL|WZ5_PORTAL)\s*=\s*Position\((\d+),\s*(\d+),\s*(\d+)\)", txt):
        marks.add((int(m.group(2)), int(m.group(3)), int(m.group(4))))
    for m in re.finditer(r"HuntVaults\.(ASURA|SUMMER|WZ5)_DEST\s*=\s*Position\((\d+),\s*(\d+),\s*(\d+)\)", txt):
        marks.add((int(m.group(2)) - 1, int(m.group(3)), int(m.group(4))))  # portal de saida fica 1 tile a oeste da chegada
    return marks


def main() -> None:
    t0 = time.time()
    HIGHLIGHTS = load_highlight_positions()
    s2c = load_otb_sid_to_cid(OTB_PATH)
    dat_meta = load_dat_minimap_meta(DAT_PATH)

    # Precompute sid -> (fl_bits, color, speed_byte)
    sid_meta: list[tuple[int, int, int]] = [(MINIMAP_TILE_WAS_SEEN, 0, 0)] * (max(s2c) + 1)
    for sid, cid in s2c.items():
        if cid in dat_meta:
            sid_meta[sid] = dat_meta[cid]
    max_sid = len(sid_meta)

    rm = OTBM_PATH.read_bytes()
    n = len(rm)
    blocks: dict[tuple[int, int, int], bytearray] = {}

    idx = 4
    tiles_count = 0
    while True:
        p = rm.find(b"\xfe\x04", idx)
        if p == -1:
            break
        k = p - 1
        c = 0
        while k >= 0 and rm[k] == 0xFD:
            c += 1
            k -= 1
        if c & 1:
            idx = p + 1
            continue

        q = p + 2
        hdr = []
        for _ in range(5):
            v = rm[q]
            q += 1
            if v == 0xFD:
                v = rm[q]
                q += 1
            hdr.append(v)
        ax, ay, az = hdr[0] | (hdr[1] << 8), hdr[2] | (hdr[3] << 8), hdr[4]

        depth = 1
        cur = q
        cur_tile_off = None
        cur_tile_pos = None
        cur_blk = None
        t_fl = MINIMAP_TILE_WAS_SEEN
        t_col = 0
        t_spd = 10

        while depth > 0 and cur < n:
            b = rm[cur]
            if b == 0xFE:
                depth += 1
                cur += 1
                # Fast unescape node props up to next 0xFE/0xFF
                raw = bytearray()
                while cur < n and rm[cur] not in (0xFE, 0xFF):
                    if rm[cur] == 0xFD:
                        raw.append(rm[cur + 1])
                        cur += 2
                    else:
                        raw.append(rm[cur])
                        cur += 1
                if depth == 2 and raw and raw[0] in (5, 14) and len(raw) >= 3:
                    tx = ax + raw[1]
                    ty = ay + raw[2]
                    t_fl = MINIMAP_TILE_WAS_SEEN
                    t_col = 0
                    t_spd = 0
                    j = 3 if raw[0] == 5 else 7
                    while j < len(raw):
                        at = raw[j]
                        j += 1
                        if at == 3 and j + 4 <= len(raw):
                            j += 4
                        elif at == 9 and j + 2 <= len(raw):
                            gid = raw[j] | (raw[j + 1] << 8)
                            j += 2
                            if gid < max_sid:
                                m_fl, m_col, m_spd = sid_meta[gid]
                                t_fl |= m_fl
                                if m_col:
                                    t_col = m_col
                                if m_spd:
                                    t_spd = m_spd
                        else:
                            break
                    bkey = (tx & ~63, ty & ~63, az)
                    blk = blocks.get(bkey)
                    if blk is None:
                        blk = bytearray(12288)
                        blocks[bkey] = blk
                    cur_blk = blk
                    cur_tile_off = ((ty & 63) * 64 + (tx & 63)) * 3
                    cur_tile_pos = (tx, ty, az)
                    tiles_count += 1
                elif depth == 3 and cur_blk is not None and raw and raw[0] == 6 and len(raw) >= 3:
                    sid = raw[1] | (raw[2] << 8)
                    if sid < max_sid:
                        m_fl, m_col, m_spd = sid_meta[sid]
                        t_fl |= m_fl
                        if m_col:
                            t_col = m_col
                        if m_spd and not t_spd:
                            t_spd = m_spd
            elif b == 0xFF:
                if depth == 2 and cur_blk is not None:
                    cur_blk[cur_tile_off] = t_fl
                    cur_blk[cur_tile_off + 1] = MINIMAP_HIGHLIGHT_COLOR if cur_tile_pos in HIGHLIGHTS else t_col
                    cur_blk[cur_tile_off + 2] = t_spd or 10
                    cur_blk = None
                depth -= 1
                cur += 1
            elif b == 0xFD:
                cur += 2
            else:
                cur += 1
        idx = cur

    # Serialize OTMM 1.0
    out = bytearray(b"OTMM")
    out.extend(struct.pack("<HHIH", 22, 1, 0, 8))
    out.extend(b"OTMM 1.0")
    for (bx, by, bz), blk in sorted(blocks.items()):
        zbuf = zlib.compress(bytes(blk), level=6)
        out.extend(struct.pack("<HHBH", bx, by, bz, len(zbuf)))
        out.extend(zbuf)
    # OTMM 1.0 EOF sentinel (x=65535, y=65535, z=255)
    out.extend(struct.pack("<HHB", 65535, 65535, 255))

    OUT_OTMM.write_bytes(bytes(out))
    print(f"Generated {OUT_OTMM} in {time.time() - t0:.2f}s: {len(blocks)} blocks, {tiles_count} tiles, {len(out)} bytes.")


if __name__ == "__main__":
    main()
