#!/usr/bin/env python3
"""Extract all item sprites from items.otb + Tibia.dat + Tibia.spr to web_site/images/items/<server_id>.gif."""

import argparse
import os
import struct
import sys
import time
from PIL import Image

NODE_ESC = 0xFD
NODE_INIT = 0xFE
NODE_TERM = 0xFF

ITEM_ATTR_SERVERID = 0x10
ITEM_ATTR_CLIENTID = 0x11


def parse_otb(otb_path: str) -> dict[int, int]:
    """Return mapping of server_id -> client_id from items.otb."""
    with open(otb_path, "rb") as f:
        data = f.read()

    def read_props(buf: bytes, start: int) -> tuple[bytes, int]:
        out = bytearray()
        i = start
        n = len(buf)
        while i < n:
            b = buf[i]
            if b == NODE_ESC:
                out.append(buf[i + 1])
                i += 2
            elif b == NODE_INIT or b == NODE_TERM:
                return bytes(out), i
            else:
                out.append(b)
                i += 1
        return bytes(out), i

    pos = 4  # skip 4-byte version
    if data[pos] != NODE_INIT:
        raise ValueError(f"Expected NODE_INIT at {pos}")
    pos += 1
    _, pos = read_props(data, pos)

    mapping: dict[int, int] = {}
    while pos < len(data):
        b = data[pos]
        if b == NODE_INIT:
            pos += 1
            props, pos = read_props(data, pos)
            if len(props) >= 5:
                p = 5  # 1 byte group + 4 bytes flags
                sid = None
                cid = None
                while p + 3 <= len(props):
                    attr = props[p]
                    alen = struct.unpack_from("<H", props, p + 1)[0]
                    p += 3
                    if p + alen > len(props):
                        break
                    if attr == ITEM_ATTR_SERVERID and alen == 2:
                        sid = struct.unpack_from("<H", props, p)[0]
                    elif attr == ITEM_ATTR_CLIENTID and alen == 2:
                        cid = struct.unpack_from("<H", props, p)[0]
                    p += alen
                if sid is not None and cid is not None:
                    mapping[sid] = cid
            if data[pos] != NODE_TERM:
                raise ValueError(f"Expected NODE_TERM at {pos}")
            pos += 1
        elif b == NODE_TERM:
            pos += 1
            break
        else:
            raise ValueError(f"Unexpected byte 0x{b:02x} at {pos}")
    return mapping


def parse_dat(dat_path: str) -> dict[int, tuple]:
    """Return mapping of client_id -> (w, h, layers, px, py, pz, anims, durations, sprites)."""
    with open(dat_path, "rb") as f:
        data = f.read()

    sig, item_cnt, _, _, _ = struct.unpack_from("<IHHHH", data, 0)
    pos = 12

    items: dict[int, tuple] = {}
    for cid in range(100, item_cnt + 1):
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
            elif attr in (1, 2, 3, 4, 5, 6, 7, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
                          21, 23, 24, 27, 28, 31, 32, 36, 37, 38, 254):
                pass
            else:
                raise ValueError(f"Unknown DAT attr {attr} at cid={cid}, pos={pos - 1}")

        w = data[pos]
        h = data[pos + 1]
        pos += 2
        if w > 1 or h > 1:
            pos += 1  # exact_size
        layers = data[pos]
        px = data[pos + 1]
        py = data[pos + 2]
        pz = data[pos + 3]
        anims = data[pos + 4]
        pos += 5

        durations: list[int] = []
        if anims > 1:
            pos += 6  # async(1), loopCount(4), startPhase(1)
            for _ in range(anims):
                min_d, max_d = struct.unpack_from("<II", data, pos)
                pos += 8
                durations.append(max(50, (min_d + max_d) // 2))

        total_sprites = w * h * layers * px * py * pz * anims
        sprites = struct.unpack_from(f"<{total_sprites}I", data, pos)
        pos += total_sprites * 4
        items[cid] = (w, h, layers, px, py, pz, anims, durations, sprites)

    return items


class SprReader:
    """Lazy RLE sprite decoder for Tibia.spr (3-byte RGB + RLE transparency)."""

    def __init__(self, spr_path: str) -> None:
        self._f = open(spr_path, "rb")
        sig, spr_cnt = struct.unpack("<II", self._f.read(8))
        self.spr_cnt = spr_cnt
        self.offsets = struct.unpack(f"<{spr_cnt}I", self._f.read(spr_cnt * 4))
        self._cache: dict[int, Image.Image | None] = {}

    def close(self) -> None:
        self._f.close()

    def get_sprite(self, spr_id: int) -> Image.Image | None:
        if spr_id <= 0 or spr_id > self.spr_cnt:
            return None
        cached = self._cache.get(spr_id, ...)
        if cached is not ...:
            return cached

        off = self.offsets[spr_id - 1]
        if off == 0:
            self._cache[spr_id] = None
            return None

        self._f.seek(off)
        _, _, _, size = struct.unpack("<BBBH", self._f.read(5))
        if size == 0:
            self._cache[spr_id] = None
            return None

        buf = self._f.read(size)
        pixels = bytearray(32 * 32 * 4)
        p = 0
        pix_idx = 0
        blen = len(buf)
        while p + 4 <= blen and pix_idx < 1024:
            trans, colored = struct.unpack_from("<HH", buf, p)
            p += 4
            pix_idx += trans
            end = min(1024, pix_idx + colored)
            for idx in range(pix_idx, end):
                if p + 3 > blen:
                    break
                o = idx * 4
                pixels[o] = buf[p]
                pixels[o + 1] = buf[p + 1]
                pixels[o + 2] = buf[p + 2]
                pixels[o + 3] = 255
                p += 3
            pix_idx = end

        im = Image.frombytes("RGBA", (32, 32), bytes(pixels))
        if len(self._cache) > 50000:
            self._cache.clear()
        self._cache[spr_id] = im
        return im


def render_frame(
    spr: SprReader,
    item_data: tuple,
    anim_idx: int,
    px_idx: int = 0,
    py_idx: int = 0,
    pz_idx: int = 0,
) -> Image.Image:
    w, h, layers, px, py, pz, anims, _, sprites = item_data
    canvas = Image.new("RGBA", (w * 32, h * 32), (0, 0, 0, 0))
    for l in range(layers):
        for y in range(h):
            for x in range(w):
                idx = (((((anim_idx * pz + pz_idx) * py + py_idx) * px + px_idx) * layers + l) * h + y) * w + x
                spr_id = sprites[idx]
                tile = spr.get_sprite(spr_id)
                if tile is not None:
                    dx = (w - 1 - x) * 32
                    dy = (h - 1 - y) * 32
                    canvas.alpha_composite(tile, (dx, dy))
    return canvas


def save_gif(frames: list[Image.Image], durations: list[int], out_path: str) -> None:
    if len(frames) == 1:
        frames[0].save(out_path, format="GIF", disposal=2)
    else:
        frames[0].save(
            out_path,
            format="GIF",
            save_all=True,
            append_images=frames[1:],
            duration=durations,
            loop=0,
            disposal=2,
        )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--otb", default="server/data/items/items.otb")
    parser.add_argument("--dat", default="client/otclientv8/data/things/1100/Tibia.dat")
    parser.add_argument("--spr", default="client/otclientv8/data/things/1100/Tibia.spr")
    parser.add_argument("--out", default="web_site/images/items")
    parser.add_argument("--overwrite", action="store_true")
    args = parser.parse_args()

    t0 = time.time()
    os.makedirs(args.out, exist_ok=True)
    otb_map = parse_otb(args.otb)
    dat_items = parse_dat(args.dat)
    spr = SprReader(args.spr)

    created = 0
    skipped_existing = 0
    skipped_missing_dat = 0
    skipped_empty = 0

    try:
        for sid, cid in sorted(otb_map.items()):
            out_path = os.path.join(args.out, f"{sid}.gif")
            if not args.overwrite and os.path.exists(out_path):
                skipped_existing += 1
                continue

            item_data = dat_items.get(cid)
            if item_data is None:
                skipped_missing_dat += 1
                continue

            _, _, _, _, _, _, anims, durations, sprites = item_data
            if not any(sprites):
                skipped_empty += 1
                continue

            frames = [render_frame(spr, item_data, a) for a in range(anims)]
            # Check if rendered frames actually have any non-transparent pixel;
            # if pattern (0,0,0) was empty, try finding first non-zero pattern.
            if not any(f.getbbox() for f in frames):
                w, h, layers, px, py, pz, anims, _, _ = item_data
                found = False
                for pz_i in range(pz):
                    for py_i in range(py):
                        for px_i in range(px):
                            test_frames = [render_frame(spr, item_data, a, px_i, py_i, pz_i) for a in range(anims)]
                            if any(f.getbbox() for f in test_frames):
                                frames = test_frames
                                found = True
                                break
                        if found:
                            break
                    if found:
                        break
                if not found:
                    skipped_empty += 1
                    continue

            durs = durations if len(durations) == len(frames) else [200] * len(frames)
            save_gif(frames, durs, out_path)
            created += 1
    finally:
        spr.close()

    elapsed = time.time() - t0
    print(
        f"Done in {elapsed:.1f}s: created={created}, "
        f"skipped_existing={skipped_existing}, "
        f"skipped_missing_dat={skipped_missing_dat}, "
        f"skipped_empty={skipped_empty}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
