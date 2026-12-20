#!/usr/bin/env python3
"""Generate a compact Server ID <-> Client ID mapping TSV for OTClient ItemSelector."""

import re
import struct
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OTB_PATH = ROOT / "server" / "data" / "items" / "items.otb"
XML_PATH = ROOT / "server" / "data" / "items" / "items.xml"
OUT_PATH = ROOT / "client" / "otclientv8" / "modules" / "game_itemselector" / "items_id_map.tsv"


def load_xml_names(xml_path: Path) -> dict[int, str]:
    names: dict[int, str] = {}
    tree = ET.parse(xml_path)
    for elem in tree.getroot().findall("item"):
        raw_name = (elem.get("name") or "").strip()
        if not raw_name:
            continue
        clean_name = " ".join(raw_name.split())
        if elem.get("id"):
            names[int(elem.get("id"))] = clean_name
        elif elem.get("fromid") and elem.get("toid"):
            start = int(elem.get("fromid"))
            end = int(elem.get("toid"))
            for item_id in range(start, end + 1):
                names[item_id] = clean_name
    return names


def parse_otb_mappings(otb_path: Path) -> list[tuple[int, int]]:
    data = otb_path.read_bytes()
    token_re = re.compile(rb"\xfd.|\xfe|\xff", re.S)
    stack: list[int] = []
    mappings: list[tuple[int, int]] = []

    for match in token_re.finditer(data, 4):
        tok = match.group()
        if tok[0] == 0xFD:
            continue
        pos = match.start()
        if tok == b"\xfe":
            stack.append(pos)
            continue
        start = stack.pop()
        if len(stack) < 1:
            continue
        raw = data[start + 1 : pos]
        unescaped = bytearray()
        idx = 0
        while idx < len(raw):
            if raw[idx] == 0xFD:
                unescaped.append(raw[idx + 1])
                idx += 2
            else:
                unescaped.append(raw[idx])
                idx += 1
        body = bytes(unescaped)
        if len(body) < 5:
            continue
        off = 5
        sid = None
        cid = None
        while off + 3 <= len(body):
            attr = body[off]
            length = struct.unpack_from("<H", body, off + 1)[0]
            if attr == 0x10 and length == 2:
                sid = struct.unpack_from("<H", body, off + 3)[0]
            elif attr == 0x11 and length == 2:
                cid = struct.unpack_from("<H", body, off + 3)[0]
            off += 3 + length
        if sid and cid:
            mappings.append((sid, cid))

    mappings.sort(key=lambda pair: pair[0])
    return mappings


def main() -> None:
    names = load_xml_names(XML_PATH)
    mappings = parse_otb_mappings(OTB_PATH)

    lines: list[str] = []
    for sid, cid in mappings:
        name = names.get(sid, "")
        if name or sid != cid:
            safe_name = name.encode("latin-1", "replace").decode("latin-1")
            lines.append(f"{sid}\t{cid}\t{safe_name}")

    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUT_PATH.write_text("\n".join(lines) + "\n", encoding="latin-1")
    print(f"Generated {OUT_PATH} with {len(lines)} entries.")


if __name__ == "__main__":
    main()
