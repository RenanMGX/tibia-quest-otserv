#!/usr/bin/env python3
"""Merge Event Room, BattleField, CTF, LMS and Zombie arenas from map1.otbm into realmap.otbm."""

import argparse
import copy
import re
import struct
from pathlib import Path

NODE_START = 0xFE
NODE_END = 0xFF
ESCAPE = 0xFD
OTBM_TILE_AREA = 4
OTBM_TILE = 5
OTBM_ITEM = 6
OTBM_HOUSETILE = 14

ATTR_TILE_FLAGS = 3
ATTR_TEXT = 6
ATTR_TELE_DEST = 8
ATTR_ITEM = 9

EVENT_REGIONS = [
    {
        "name": "Event Room",
        "src_min": (32465, 32469, 5),
        "src_max": (32481, 32475, 6),
        "dst_origin": (32465, 32469),
        "strip_items": {2263, 2275},
    },
    {
        "name": "BattleField Arena",
        "src_min": (31385, 32488, 7),
        "src_max": (31455, 32535, 7),
        "dst_origin": (31385, 32488),
        "strip_items": {1409, 2146, 2148, 2152},
    },
    {
        "name": "Capture The Flag Arena",
        "src_min": (31400, 32726, 6),
        "src_max": (31475, 32800, 7),
        "dst_origin": (31400, 32726),
        "strip_items": set(),
    },
    {
        "name": "Last Man Standing Arena",
        "src_min": (32281, 32008, 12),
        "src_max": (32341, 32040, 12),
        "dst_origin": (32281, 32008),
        "strip_items": set(),
    },
    {
        "name": "Zombie Event Arena",
        "src_min": (32438, 32518, 7),
        "src_max": (32461, 32542, 7),
        "dst_origin": (31478, 32518),
        "strip_items": set(),
    },
]

THAIS_ENTRANCE_POS = (32365, 32239, 7)
THAIS_SIGN_POS = (32365, 32238, 7)
EVENT_ROOM_ENTRY_DEST = (32470, 32473, 6)
PORTAL_ITEM_ID = 1387
SIGN_ITEM_ID = 1810
GLOWING_SWITCH_GROUND_ID = 11062

_TOKEN_RE = re.compile(rb"\xfd.|\xfe|\xff", re.S)


class Node:
    __slots__ = ("type", "props", "children")

    def __init__(self, node_type, props, children):
        self.type = node_type
        self.props = props
        self.children = children


def _unescape(raw: bytes) -> bytes:
    if b"\xfd" not in raw:
        return raw
    out = bytearray()
    i = 0
    n = len(raw)
    while i < n:
        b = raw[i]
        if b == ESCAPE and i + 1 < n:
            out.append(raw[i + 1])
            i += 2
        else:
            out.append(b)
            i += 1
    return bytes(out)


def _escape(raw: bytes) -> bytes:
    if b"\xfd" not in raw and b"\xfe" not in raw and b"\xff" not in raw:
        return raw
    return raw.replace(b"\xfd", b"\xfd\xfd").replace(b"\xfe", b"\xfd\xfe").replace(b"\xff", b"\xfd\xff")


def parse_subtree(buf: bytes, start: int) -> tuple[Node, int]:
    """Parse a single OTBM node starting at `start` (must point to 0xFE)."""
    if buf[start] != NODE_START:
        raise ValueError(f"Expected 0xFE at offset {start}")
    root = Node(buf[start + 1], b"", [])
    stack = [root]
    props_start = start + 2

    for m in _TOKEN_RE.finditer(buf, start + 2):
        tok = m.group()
        if tok[0] == ESCAPE:
            continue
        p = m.start()
        if stack[-1].props == b"" and p > props_start:
            stack[-1].props = _unescape(buf[props_start:p])
        if tok == b"\xfe":
            child = Node(buf[p + 1], b"", [])
            stack[-1].children.append(child)
            stack.append(child)
            props_start = p + 2
        else:
            stack.pop()
            props_start = p + 1
            if not stack:
                return root, p + 1

    raise ValueError(f"Unclosed OTBM subtree starting at offset {start}")


def serialize_subtree(root: Node) -> bytes:
    chunks = [bytes([NODE_START])]
    stack = [[root, -1]]
    while stack:
        node, index = stack[-1]
        if index == -1:
            chunks.append(bytes([node.type]))
            if node.props:
                chunks.append(_escape(node.props))
            stack[-1][1] = 0
            continue
        if index < len(node.children):
            stack[-1][1] += 1
            chunks.append(bytes([NODE_START]))
            stack.append([node.children[index], -1])
            continue
        chunks.append(bytes([NODE_END]))
        stack.pop()
    return b"".join(chunks)


def iter_matching_tile_areas(buf: bytes, boxes):
    """Yield (area_start, area_end, ax, ay, az, matched_boxes) for OTBM_TILE_AREA nodes intersecting any box."""
    n = len(buf)
    idx = 4
    while True:
        p = buf.find(b"\xfe\x04", idx)
        if p == -1:
            break
        k = p - 1
        esc = 0
        while k >= 0 and buf[k] == ESCAPE:
            esc += 1
            k -= 1
        if esc & 1:
            idx = p + 1
            continue

        q = p + 2
        hdr = bytearray()
        for _ in range(5):
            if q >= n:
                break
            v = buf[q]
            q += 1
            if v == ESCAPE and q < n:
                v = buf[q]
                q += 1
            hdr.append(v)
        if len(hdr) < 5:
            idx = q
            continue

        ax, ay, az = hdr[0] | (hdr[1] << 8), hdr[2] | (hdr[3] << 8), hdr[4]
        matched = [
            bx for bx in boxes
            if bx[4] <= az <= bx[5] and ax <= bx[1] and ax + 255 >= bx[0] and ay <= bx[3] and ay + 255 >= bx[2]
        ]
        if not matched:
            idx = q
            continue

        # Find end of this OTBM_TILE_AREA using fast token scan
        depth = 1
        end = q
        for m in _TOKEN_RE.finditer(buf, q):
            tok = m.group()
            if tok[0] == ESCAPE:
                continue
            if tok == b"\xfe":
                depth += 1
            else:
                depth -= 1
                if depth == 0:
                    end = m.start() + 1
                    break
        yield p, end, ax, ay, az, matched
        idx = end


def tile_position(area: Node, tile: Node):
    if tile.type not in (OTBM_TILE, OTBM_HOUSETILE):
        return None
    ax = int.from_bytes(area.props[0:2], "little")
    ay = int.from_bytes(area.props[2:4], "little")
    az = area.props[4]
    return ax + tile.props[0], ay + tile.props[1], az


def in_bounds(pos, bmin, bmax):
    return bmin[0] <= pos[0] <= bmax[0] and bmin[1] <= pos[1] <= bmax[1] and bmin[2] <= pos[2] <= bmax[2]


def set_tile_ground(tile: Node, new_ground_id: int):
    props = bytearray(tile.props)
    pos = 2 if tile.type == OTBM_TILE else 6
    while pos < len(props):
        attr = props[pos]
        pos += 1
        if attr == ATTR_TILE_FLAGS:
            pos += 4
        elif attr == ATTR_ITEM:
            props[pos:pos + 2] = struct.pack("<H", new_ground_id)
            tile.props = bytes(props)
            return
        else:
            break
    props.extend(bytes([ATTR_ITEM]) + struct.pack("<H", new_ground_id))
    tile.props = bytes(props)


def patch_thais_portal_tile(tile: Node) -> bool:
    has_portal = any(
        ch.type == OTBM_ITEM and len(ch.props) >= 2 and int.from_bytes(ch.props[:2], "little") == PORTAL_ITEM_ID
        for ch in tile.children
    )
    if has_portal:
        return False
    set_tile_ground(tile, GLOWING_SWITCH_GROUND_ID)
    tp_props = (
        struct.pack("<H", PORTAL_ITEM_ID)
        + bytes([ATTR_TELE_DEST])
        + struct.pack("<HHB", *EVENT_ROOM_ENTRY_DEST)
    )
    tile.children.append(Node(OTBM_ITEM, tp_props, []))
    return True


def patch_thais_sign_tile(tile: Node) -> bool:
    has_sign = any(
        ch.type == OTBM_ITEM and len(ch.props) >= 2 and int.from_bytes(ch.props[:2], "little") == SIGN_ITEM_ID
        for ch in tile.children
    )
    if has_sign:
        return False
    sign_text = b"EVENTS ROOM."
    sign_props = (
        struct.pack("<H", SIGN_ITEM_ID)
        + bytes([ATTR_TEXT])
        + struct.pack("<H", len(sign_text))
        + sign_text
    )
    tile.children.append(Node(OTBM_ITEM, sign_props, []))
    return True


def merge_events(source_path: str, target_path: str, output_path: str):
    src_bytes = Path(source_path).read_bytes()
    tgt_bytes = Path(target_path).read_bytes()

    if tgt_bytes[-2:] != b"\xff\xff":
        raise ValueError("Target OTBM does not end with expected MAP_DATA + ROOT closing 0xFF 0xFF")

    # 1. Extract source tiles for each event region
    src_boxes = [
        (cfg["src_min"][0], cfg["src_max"][0], cfg["src_min"][1], cfg["src_max"][1], cfg["src_min"][2], cfg["src_max"][2], idx)
        for idx, cfg in enumerate(EVENT_REGIONS)
    ]
    extracted_by_region = [{} for _ in EVENT_REGIONS]
    for p, end, _ax, _ay, _az, matched in iter_matching_tile_areas(src_bytes, src_boxes):
        area, _ = parse_subtree(src_bytes, p)
        for src_tile in area.children:
            pos = tile_position(area, src_tile)
            if pos is None:
                continue
            for bx in matched:
                cfg = EVENT_REGIONS[bx[6]]
                if in_bounds(pos, cfg["src_min"], cfg["src_max"]):
                    extracted_by_region[bx[6]][pos] = src_tile

    # 2. Validate target regions are empty & locate Thais Temple area
    tgt_boxes = []
    for idx, cfg in enumerate(EVENT_REGIONS):
        s_min, s_max = cfg["src_min"], cfg["src_max"]
        dx_w = s_max[0] - s_min[0]
        dy_h = s_max[1] - s_min[1]
        if dx_w >= 256 or dy_h >= 256:
            raise ValueError(f"{cfg['name']}: size exceeds 256x256")
        dst_x, dst_y = cfg["dst_origin"]
        tgt_boxes.append((dst_x, dst_x + dx_w, dst_y, dst_y + dy_h, s_min[2], s_max[2], idx))

    thais_box_idx = len(EVENT_REGIONS)
    tgt_boxes.append((
        THAIS_ENTRANCE_POS[0], THAIS_ENTRANCE_POS[0],
        THAIS_SIGN_POS[1], THAIS_ENTRANCE_POS[1],
        7, 7, thais_box_idx,
    ))

    thais_spans = {}
    found_entrance = False
    found_sign = False
    for p, end, _ax, _ay, _az, matched in iter_matching_tile_areas(tgt_bytes, tgt_boxes):
        area, _ = parse_subtree(tgt_bytes, p)
        for tile in area.children:
            pos = tile_position(area, tile)
            if pos is None:
                continue
            for bx in matched:
                if bx[6] == thais_box_idx:
                    if pos == THAIS_ENTRANCE_POS:
                        thais_spans[(p, end)] = area
                        found_entrance = True
                    elif pos == THAIS_SIGN_POS:
                        thais_spans[(p, end)] = area
                        found_sign = True
                else:
                    cfg = EVENT_REGIONS[bx[6]]
                    t_min = (bx[0], bx[2], bx[4])
                    t_max = (bx[1], bx[3], bx[5])
                    if in_bounds(pos, t_min, t_max):
                        raise ValueError(f"{cfg['name']}: target position {pos} already occupied in {target_path}")

    if not found_entrance or not found_sign:
        raise ValueError(f"Could not find Thais entrance tiles {THAIS_SIGN_POS}/{THAIS_ENTRANCE_POS} in {target_path}")

    # 3. Build new OTBM_TILE_AREA chunks
    new_area_chunks = []
    for idx, cfg in enumerate(EVENT_REGIONS):
        tiles_map = extracted_by_region[idx]
        if not tiles_map:
            raise ValueError(f"{cfg['name']}: no tiles found in {source_path}")
        s_min = cfg["src_min"]
        dst_x, dst_y = cfg["dst_origin"]
        dx = dst_x - s_min[0]
        dy = dst_y - s_min[1]
        strip_ids = cfg["strip_items"]
        tiles_by_z = {}

        for pos, src_tile in sorted(tiles_map.items()):
            tx = pos[0] + dx
            ty = pos[1] + dy
            tile = copy.deepcopy(src_tile)
            props = bytearray(tile.props)
            props[0] = tx - dst_x
            props[1] = ty - dst_y
            tile.props = bytes(props)
            if strip_ids and tile.children:
                tile.children = [
                    ch for ch in tile.children
                    if not (ch.type == OTBM_ITEM and len(ch.props) >= 2 and int.from_bytes(ch.props[:2], "little") in strip_ids)
                ]
            tiles_by_z.setdefault(pos[2], []).append(tile)

        count = 0
        for z in sorted(tiles_by_z):
            area_node = Node(OTBM_TILE_AREA, struct.pack("<HHB", dst_x, dst_y, z), tiles_by_z[z])
            new_area_chunks.append(serialize_subtree(area_node))
            count += len(tiles_by_z[z])
        print(f"Prepared {cfg['name']}: {count} tiles -> origin {cfg['dst_origin']}")

    # 4. Patch Thais area(s) & assemble output
    for area_node in thais_spans.values():
        for tile in area_node.children:
            pos = tile_position(area_node, tile)
            if pos == THAIS_ENTRANCE_POS:
                patch_thais_portal_tile(tile)
            elif pos == THAIS_SIGN_POS:
                patch_thais_sign_tile(tile)

    parts = []
    cursor = 0
    for (p_start, p_end), area_node in sorted(thais_spans.items()):
        parts.append(tgt_bytes[cursor:p_start])
        parts.append(serialize_subtree(area_node))
        cursor = p_end
    parts.append(tgt_bytes[cursor:-2])
    parts.extend(new_area_chunks)
    parts.append(tgt_bytes[-2:])

    out_bytes = b"".join(parts)
    Path(output_path).write_bytes(out_bytes)
    print(f"Installed Thais Event Room entrance at {THAIS_ENTRANCE_POS} -> {EVENT_ROOM_ENTRY_DEST}")
    print(f"Wrote {output_path} ({len(out_bytes)} bytes, delta {len(out_bytes) - len(tgt_bytes):+d})")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", required=True, help="Path to source map1.otbm")
    parser.add_argument("--target", default="server/data/world/realmap.otbm")
    parser.add_argument("--output", default="server/data/world/realmap.otbm")
    args = parser.parse_args()
    merge_events(args.source, args.target, args.output)


if __name__ == "__main__":
    main()
