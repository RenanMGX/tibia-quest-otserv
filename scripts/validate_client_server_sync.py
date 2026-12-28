#!/usr/bin/env python3
"""Validador de sincronizacao Cliente <-> Servidor <-> Website (anti-desync).

Uso:
  python scripts/validate_client_server_sync.py          # validacao rapida (~1.5s)
  python scripts/validate_client_server_sync.py --full   # inclui varredura total do realmap.otbm
"""

import argparse
import glob
import re
import struct
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Dict, List, Optional, Set, Tuple

ROOT = Path(__file__).resolve().parent.parent
DAT_PATH = ROOT / "client" / "otclientv8" / "data" / "things" / "1100" / "Tibia.dat"
SPR_PATH = ROOT / "client" / "otclientv8" / "data" / "things" / "1100" / "Tibia.spr"
OTB_PATH = ROOT / "server" / "data" / "items" / "items.otb"
ITEMS_XML_PATH = ROOT / "server" / "data" / "items" / "items.xml"
MAP_PATH = ROOT / "server" / "data" / "world" / "realmap.otbm"

PAYLOAD16 = {0, 8, 9, 26, 29, 30, 33, 35}
PAYLOAD2X16 = {22, 25}
VALID_FLUID_SOURCES = {
    "water", "blood", "beer", "slime", "lemonade", "milk", "mana", "life",
    "oil", "urine", "coconut milk", "wine", "mud", "fruit juice", "lava",
    "rum", "swamp", "tea", "mead",
}
VIRTUAL_FLUID_SIDS = set(range(40001, 40044))


def is_lfs_pointer(path: Path) -> bool:
    if not path.is_file():
        return False
    with path.open("rb") as f:
        head = f.read(64)
    return head.startswith(b"version https://git-lfs.github.com/spec/v1")


def unescape_node(buf: bytes) -> bytes:
    if b"\xfd" not in buf:
        return buf
    out = bytearray()
    i = 0
    n = len(buf)
    while i < n:
        if buf[i] == 0xFD:
            i += 1
        out.append(buf[i])
        i += 1
    return bytes(out)


def find_node_markers(data: bytes) -> List[int]:
    pat = re.compile(rb"[\xfd\xfe\xff]")
    markers: List[int] = []
    skip = -1
    for m in pat.finditer(data, 4):
        p = m.start()
        if p == skip:
            continue
        if data[p] == 0xFD:
            skip = p + 1
            continue
        markers.append(p)
    return markers


def parse_dat(dat_path: Path, spr_count: Optional[int]) -> dict:
    raw = dat_path.read_bytes()
    _sig, ni, nc, ne, nm = struct.unpack_from("<IHHHH", raw, 0)
    pos = 12

    def read_section(start_id: int, end_id: int, is_creature: bool):
        nonlocal pos
        items = {}
        bad_spr: List[int] = []
        for tid in range(start_id, end_id + 1):
            attrs: Set[int] = set()
            while True:
                a = raw[pos]
                pos += 1
                if a == 255:
                    break
                attrs.add(a)
                if a in PAYLOAD16:
                    pos += 2
                elif a in PAYLOAD2X16:
                    pos += 4
                elif a == 34:
                    n = struct.unpack_from("<H", raw, pos + 6)[0]
                    pos += 8 + n + 4

            fg_count = raw[pos] if is_creature else 1
            if is_creature:
                pos += 1
            has_spr = False
            ph0 = 1
            for fg in range(fg_count):
                if is_creature:
                    pos += 1
                w, h = raw[pos], raw[pos + 1]
                pos += 2
                if w > 1 or h > 1:
                    pos += 1
                layers, px, py, pz, ph = raw[pos : pos + 5]
                pos += 5
                if fg == 0:
                    ph0 = ph
                if ph > 1:
                    pos += 6 + 8 * ph
                cnt = w * h * layers * px * py * pz * ph
                sprs = struct.unpack_from(f"<{cnt}I", raw, pos)
                pos += 4 * cnt
                if any(sprs):
                    has_spr = True
                if spr_count is not None and any(s > spr_count for s in sprs):
                    bad_spr.append(tid)
            items[tid] = (attrs, ph0, has_spr)
        return items, bad_spr

    dat_items, bad_i = read_section(100, ni, False)
    dat_creatures, bad_c = read_section(1, nc, True)
    dat_effects, bad_e = read_section(1, ne, False)
    dat_missiles, bad_m = read_section(1, nm, False)

    if pos != len(raw):
        raise ValueError(f"Tibia.dat truncado/corrompido: lido {pos} != {len(raw)} bytes")

    return {
        "ni": ni, "nc": nc, "ne": ne, "nm": nm,
        "items": dat_items, "creatures": dat_creatures,
        "effects": dat_effects, "missiles": dat_missiles,
        "bad_spr": (bad_i, bad_c, bad_e, bad_m),
    }


def parse_otb(otb_path: Path) -> Dict[int, Tuple[int, int, int]]:
    raw = otb_path.read_bytes()
    ms = find_node_markers(raw)
    otb: Dict[int, Tuple[int, int, int]] = {}
    depth = 0
    for i, pos in enumerate(ms):
        if raw[pos] == 0xFE:
            depth += 1
            if depth == 2:
                nxt = ms[i + 1] if i + 1 < len(ms) else len(raw)
                pl = unescape_node(raw[pos + 2 : nxt])
                grp = raw[pos + 1]
                fl = struct.unpack_from("<I", pl, 0)[0]
                j = 4
                at = {}
                while j + 3 <= len(pl):
                    a = pl[j]
                    ln = struct.unpack_from("<H", pl, j + 1)[0]
                    at[a] = pl[j + 3 : j + 3 + ln]
                    j += 3 + ln
                if 0x10 in at:
                    sid = struct.unpack("<H", at[0x10])[0]
                    cid = struct.unpack("<H", at[0x11])[0] if 0x11 in at else 0
                    otb[sid] = (grp, fl, cid)
        else:
            depth -= 1
    return otb


def check_client_versions(errors: List[str]) -> None:
    ver = (ROOT / "client" / "otclientv8" / "VERSION").read_text(encoding="utf-8").strip()
    m = re.match(r"^(\d+)\.(\d+)\.(\d+)$", ver)
    if not m:
        errors.append(f"client/otclientv8/VERSION invalido: {ver!r}")
        return
    expected_code = int(m.group(1)) * 10000 + int(m.group(2)) * 100 + int(m.group(3))

    init_lua = (ROOT / "client" / "otclientv8" / "init.lua").read_text(encoding="latin-1")
    m_str = re.search(r'APP_VERSION_STR\s*=\s*"([^"]+)"', init_lua)
    m_code = re.search(r"APP_VERSION\s*=\s*(\d+)", init_lua)
    if not m_str or m_str.group(1) != ver:
        errors.append(f"client/otclientv8/init.lua APP_VERSION_STR != VERSION ({ver})")
    if not m_code or int(m_code.group(1)) != expected_code:
        errors.append(f"client/otclientv8/init.lua APP_VERSION != {expected_code}")

    cfg_js = (ROOT / "client" / "otclient-web" / "config.js").read_text(encoding="utf-8")
    m_wstr = re.search(r'clientAppVersion\s*:\s*"([^"]+)"', cfg_js)
    m_wcode = re.search(r"clientAppVersionCode\s*:\s*(\d+)", cfg_js)
    if not m_wstr or m_wstr.group(1) != ver:
        errors.append(f"client/otclient-web/config.js clientAppVersion != {ver}")
    if not m_wcode or int(m_wcode.group(1)) != expected_code:
        errors.append(f"client/otclient-web/config.js clientAppVersionCode != {expected_code}")

    idx_html = (ROOT / "client" / "otclient-web" / "index.html").read_text(encoding="utf-8")
    m_hver = re.search(r'WEB_ASSET_VER\s*=\s*String\([^)]*\|\|\s*"([^"]+)"\)', idx_html)
    if m_hver and m_hver.group(1) != ver:
        errors.append(f"client/otclient-web/index.html fallback WEB_ASSET_VER ({m_hver.group(1)}) != {ver}")


def check_items_xml(otb: Optional[Dict[int, Tuple[int, int, int]]], errors: List[str]) -> Tuple[Set[int], Set[int]]:
    raw = ITEMS_XML_PATH.read_bytes().decode("iso-8859-1")
    root = ET.fromstring(raw)
    xml_sids: Set[int] = set()
    named_xml_sids: Set[int] = set()
    for elem in root.findall("item"):
        sids: List[int] = []
        if elem.get("id"):
            sids = [int(elem.get("id"))]
        elif elem.get("fromid") and elem.get("toid"):
            sids = list(range(int(elem.get("fromid")), int(elem.get("toid")) + 1))
        has_name = bool((elem.get("name") or "").strip())
        for sid in sids:
            xml_sids.add(sid)
            if has_name:
                named_xml_sids.add(sid)
            if otb is not None and sid not in VIRTUAL_FLUID_SIDS and sid not in otb:
                errors.append(f"items.xml SID {sid} nao existe em items.otb")
        for attr in elem.findall("attribute"):
            if (attr.get("key") or "").lower() == "fluidsource":
                val = (attr.get("value") or "").lower()
                if val not in VALID_FLUID_SOURCES:
                    errors.append(f"items.xml SID {sids[:1]} fluidSource invalido: {val!r}")
    return xml_sids, named_xml_sids


def parse_php_assoc_str_map(txt: str, var_pattern: str) -> Dict[int, str]:
    m = re.search(var_pattern, txt, re.S)
    if not m:
        return {}
    return {int(k): v for k, v in re.findall(r"(\d+)\s*=>\s*'([^']*)'", m.group(1))}


def parse_php_int_list(txt: str, var_pattern: str) -> List[int]:
    m = re.search(var_pattern, txt, re.S)
    if not m:
        return []
    return [int(x) for x in re.findall(r"\d+", m.group(1))]


def main() -> int:
    ap = argparse.ArgumentParser(description="Valida sincronizacao Cliente <-> Servidor <-> Site")
    ap.add_argument("--full", action="store_true", help="Inclui varredura completa do realmap.otbm")
    args = ap.parse_args()

    errors: List[str] = []
    notes: List[str] = []

    check_client_versions(errors)

    spr_count = None
    if SPR_PATH.is_file() and not is_lfs_pointer(SPR_PATH):
        with SPR_PATH.open("rb") as f:
            _ssig, spr_count = struct.unpack("<II", f.read(8))
    else:
        notes.append("[SKIP LFS] Tibia.spr ausente ou ponteiro Git LFS")

    dat_info = None
    if DAT_PATH.is_file() and not is_lfs_pointer(DAT_PATH):
        dat_info = parse_dat(DAT_PATH, spr_count)
        for label, bad_ids in zip(("items", "creatures", "effects", "missiles"), dat_info["bad_spr"]):
            if bad_ids:
                errors.append(f"Tibia.dat {label} com sprite ID fora do limite: {bad_ids[:10]}")
    else:
        notes.append("[SKIP LFS] Tibia.dat ausente ou ponteiro Git LFS")

    otb = None
    if OTB_PATH.is_file() and not is_lfs_pointer(OTB_PATH):
        otb = parse_otb(OTB_PATH)
    else:
        notes.append("[SKIP LFS] items.otb ausente ou ponteiro Git LFS")

    xml_sids, named_xml_sids = check_items_xml(otb, errors)

    # 1. Protocol flag parity OTB <-> DAT
    mismatched_sids: Dict[int, str] = {}
    if otb is not None and dat_info is not None:
        dat_items = dat_info["items"]
        ni = dat_info["ni"]
        for sid, (grp, fl, cid) in otb.items():
            if cid == 0:
                continue
            if cid > ni or cid not in dat_items:
                mismatched_sids[sid] = f"CID_OOB({cid}>{ni})"
                continue
            d_attrs, d_ph, _ = dat_items[cid]
            issues = []
            if bool(fl & (1 << 7)) != (5 in d_attrs):
                issues.append("STACKABLE")
            if (grp == 11) != (11 in d_attrs):
                issues.append("SPLASH")
            if (grp == 12) != (10 in d_attrs):
                issues.append("FLUID")
            if bool(fl & (1 << 24)) != (d_ph > 1):
                issues.append("ANIMATION")
            if issues:
                mismatched_sids[sid] = "+".join(issues)

        if mismatched_sids:
            sample = [(s, mismatched_sids[s]) for s in sorted(mismatched_sids)[:15]]
            errors.append(
                f"items.otb <-> Tibia.dat possui {len(mismatched_sids)} divergencias de protocolo (amostra: {sample})"
            )

        # Verify items_id_map.tsv covers all named OTB client items
        tsv_path = ROOT / "client" / "otclientv8" / "modules" / "game_itemselector" / "items_id_map.tsv"
        if tsv_path.is_file():
            tsv_map = {}
            for line in tsv_path.read_text(encoding="utf-8", errors="replace").splitlines():
                parts = line.split("\t")
                if len(parts) >= 2 and parts[0].isdigit() and parts[1].isdigit():
                    tsv_map[int(parts[0])] = int(parts[1])
            missing_tsv = [s for s, (_, _, c) in otb.items() if c > 0 and s in named_xml_sids and s not in tsv_map]
            if missing_tsv:
                errors.append(
                    f"game_itemselector/items_id_map.tsv sem {len(missing_tsv)} itens do OTB/XML (ex: {missing_tsv[:10]})"
                )

    # 2. vocations.xml, outfits.xml, mounts.xml, const.h, action/movement/weapon registries
    voc_root = ET.fromstring((ROOT / "server" / "data" / "XML" / "vocations.xml").read_bytes().decode("iso-8859-1"))
    valid_vocs = {int(v.get("id")) for v in voc_root.findall("vocation") if v.get("id")}

    out_root = ET.fromstring((ROOT / "server" / "data" / "XML" / "outfits.xml").read_bytes().decode("iso-8859-1"))
    mnt_root = ET.fromstring((ROOT / "server" / "data" / "XML" / "mounts.xml").read_bytes().decode("iso-8859-1"))
    valid_mounts = {int(m.get("id")): int(m.get("clientid")) for m in mnt_root.findall("mount") if m.get("id") and m.get("clientid")}

    if dat_info is not None:
        nc, ne, nm = dat_info["nc"], dat_info["ne"], dat_info["nm"]
        dat_creatures = dat_info["creatures"]
        for o in out_root.findall("outfit"):
            lt = int(o.get("looktype") or 0)
            if lt <= 0 or lt > nc or not dat_creatures[lt][2]:
                errors.append(f"outfits.xml looktype invalido/sem sprite no Tibia.dat: {lt} ({o.get('name')})")
        for mid, cid in valid_mounts.items():
            if cid <= 0 or cid > nc or not dat_creatures[cid][2]:
                errors.append(f"mounts.xml mount {mid} clientid invalido/sem sprite no Tibia.dat: {cid}")

        const_h = (ROOT / "sources" / "src" / "const.h").read_text(encoding="utf-8", errors="replace")
        me_nums = [int(x) for x in re.findall(r"CONST_ME_[A-Z0-9_]+\s*=\s*(\d+)", const_h)]
        ani_nums = [int(x) for x in re.findall(r"CONST_ANI_[A-Z0-9_]+\s*=\s*(\d+)", const_h)]
        if me_nums and max(me_nums) > ne:
            errors.append(f"const.h CONST_ME max ({max(me_nums)}) > Tibia.dat effects ({ne})")
        if ani_nums and max(ani_nums) > nm:
            errors.append(f"const.h CONST_ANI max ({max(ani_nums)}) > Tibia.dat missiles ({nm})")

    if otb is not None:
        for reg_rel in ("actions/actions.xml", "movements/movements.xml", "weapons/weapons.xml"):
            reg_txt = (ROOT / "server" / "data" / reg_rel).read_bytes().decode("iso-8859-1", "replace")
            for m in re.finditer(r'\b(?:itemid|id)="(\d+)"', reg_txt):
                sid = int(m.group(1))
                if sid not in otb or otb[sid][2] == 0 or (dat_info and otb[sid][2] > dat_info["ni"]):
                    errors.append(f"{reg_rel}: item {sid} invalido/cid0 no OTB/DAT")
                elif sid in mismatched_sids:
                    errors.append(f"{reg_rel}: item {sid} desync {mismatched_sids[sid]}")

    # 3. Monsters XML (lookType bounds, valid corpse & loot OTB/DAT parity)
    monster_errs: List[str] = []
    for mf in glob.glob(str(ROOT / "server" / "data" / "monster" / "**" / "*.xml"), recursive=True):
        if mf.lower().endswith("monsters.xml"):
            continue
        txt = Path(mf).read_bytes().decode("iso-8859-1", "replace")
        lk = re.search(r"<look\s+([^>]+)>", txt)
        if lk:
            lat = lk.group(1)
            lt = re.search(r'type="(\d+)"', lat)
            cp = re.search(r'corpse="(\d+)"', lat)
            if lt and dat_info is not None:
                ltv = int(lt.group(1))
                if ltv <= 0 or ltv > dat_info["nc"]:
                    monster_errs.append(f"{Path(mf).name}: lookType={ltv} fora do Tibia.dat (max={dat_info['nc']})")
            if cp and otb is not None and int(cp.group(1)) != 0:
                cps = int(cp.group(1))
                if cps not in otb or otb[cps][2] == 0 or (dat_info and otb[cps][2] > dat_info["ni"]):
                    monster_errs.append(f"{Path(mf).name}: corpse={cps} invalido")
                elif cps in mismatched_sids:
                    monster_errs.append(f"{Path(mf).name}: corpse={cps} desync {mismatched_sids[cps]}")
        for lm in re.finditer(r'<item\s+id="(\d+)"', txt):
            sid = int(lm.group(1))
            if otb is not None:
                if sid not in otb or otb[sid][2] == 0 or (dat_info and otb[sid][2] > dat_info["ni"]):
                    monster_errs.append(f"{Path(mf).name}: loot SID={sid} invalido/cid0 no OTB/DAT")
                elif sid in mismatched_sids:
                    monster_errs.append(f"{Path(mf).name}: loot SID={sid} desync {mismatched_sids[sid]}")
    if monster_errs:
        errors.append(f"Monstros com {len(monster_errs)} erro(s) (amostra: {monster_errs[:10]})")

    # 4. Super Promotions / Hidden Powers item IDs
    sp_txt = (ROOT / "server" / "data" / "lib" / "super_promotions.lua").read_bytes().decode("iso-8859-1")
    sp_sids = {int(x) for x in re.findall(r"\[(\d{4,5})\]\s*=\s*\{", sp_txt)}
    for sid in sorted(sp_sids):
        if sid not in xml_sids:
            errors.append(f"super_promotions.lua item {sid} ausente no items.xml")
        elif otb is not None and (sid not in otb or otb[sid][2] == 0 or sid in mismatched_sids):
            errors.append(f"super_promotions.lua item {sid} invalido/desync no OTB/DAT")

    # 5. Website <-> Server <-> Client sync (Shop, Vocations, Towns, Character Creation, Item Icons)
    shop_txt = (ROOT / "web_site" / "config" / "shop_catalog.php").read_text(encoding="utf-8")
    for m in re.finditer(r"array\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*'([^']+)'\s*,\s*'([^']*)'\s*,\s*'([^']*)'", shop_txt):
        id1, cnt1, typ, name = int(m.group(2)), int(m.group(3)), m.group(4), m.group(6)
        if typ == "item":
            if id1 not in xml_sids:
                errors.append(f"shop_catalog.php item {id1} ({name}) ausente no items.xml")
            if otb is not None:
                if id1 not in otb or otb[id1][2] == 0:
                    errors.append(f"shop_catalog.php item {id1} ({name}) ausente ou cid=0 no items.otb")
                elif dat_info is not None:
                    cid = otb[id1][2]
                    if cid > dat_info["ni"] or not dat_info["items"][cid][2]:
                        errors.append(f"shop_catalog.php item {id1} ({name}) cid={cid} sem sprite no Tibia.dat")
                if id1 in mismatched_sids:
                    errors.append(f"shop_catalog.php item {id1} ({name}) desync {mismatched_sids[id1]}")
            icon = ROOT / "web_site" / "images" / "items" / f"{id1}.gif"
            if not icon.is_file():
                errors.append(f"shop_catalog.php item {id1} ({name}) sem icone em web_site/images/items/{id1}.gif")
        elif typ == "mount":
            if id1 not in valid_mounts:
                errors.append(f"shop_catalog.php mount {id1} ({name}) ausente em mounts.xml")
        elif typ in ("outfit", "addon"):
            if dat_info is not None:
                for lt in (id1, cnt1):
                    if lt > 0 and (lt > dat_info["nc"] or not dat_info["creatures"][lt][2]):
                        errors.append(f"shop_catalog.php outfit {lt} ({name}) invalido/sem sprite no Tibia.dat")

    # Verify /images/items/<id>.gif references across web_site PHP files exist and point to valid OTB/XML items
    skip_item_img_files = {"storeaddons.php", "storemounts.php", "shopadmin copy 1.php", "createaccount.bkp.php"}
    for php_path in glob.glob(str(ROOT / "web_site" / "**" / "*.php"), recursive=True):
        pobj = Path(php_path)
        if pobj.name in skip_item_img_files:
            continue
        ptxt = pobj.read_text(encoding="utf-8", errors="ignore")
        for m in re.finditer(r"images/items/(\d+)\.gif", ptxt):
            sid = int(m.group(1))
            rel = pobj.relative_to(ROOT)
            if not (ROOT / "web_site" / "images" / "items" / f"{sid}.gif").is_file():
                errors.append(f"{rel}: icone ausente web_site/images/items/{sid}.gif")
            if otb is not None and (sid not in otb or otb[sid][2] == 0 or sid in mismatched_sids):
                errors.append(f"{rel}: item {sid} invalido/desync no OTB/DAT")

    web_cfg = (ROOT / "web_site" / "config" / "config.php").read_text(encoding="utf-8")
    doc_cfg = (ROOT / "docker" / "web" / "config.php").read_text(encoding="utf-8")
    map_town_ids: Optional[Set[int]] = None
    for label, regex, parser in (
        ("newchar_vocations", r"\$config\['site'\]\['newchar_vocations'\]\s*=\s*array\((.*?)\);", parse_php_assoc_str_map),
        ("towns_list", r"\$towns_list\s*=\s*array\((.*?)\);", parse_php_assoc_str_map),
        ("newchar_towns", r"\$config\['site'\]\['newchar_towns'\]\s*=\s*array\((.*?)\);", parse_php_int_list),
    ):
        a = parser(web_cfg, regex)
        b = parser(doc_cfg, regex)
        if a != b:
            errors.append(f"web_site/config/config.php vs docker/web/config.php divergencia em {label}: {a} != {b}")
        if label == "newchar_vocations":
            bad_vocs = [vid for vid in a if vid not in valid_vocs]
            if bad_vocs:
                errors.append(f"newchar_vocations contem IDs ausentes de vocations.xml: {bad_vocs}")

    acc_php = (ROOT / "web_site" / "pages" / "accountmanagement.php").read_text(encoding="utf-8")
    if dat_info is not None:
        for m in re.finditer(r"setLookType\(([^)]+)\)", acc_php):
            for lt_str in re.findall(r"\b(\d{2,4})\b", m.group(1)):
                lt = int(lt_str)
                if lt > dat_info["nc"] or not dat_info["creatures"][lt][2]:
                    errors.append(f"accountmanagement.php setLookType({lt}) invalido/sem sprite no Tibia.dat")
    m_vlist = re.search(r"in_array\(\$newchar_vocation,\s*array\(([^)]+)\)", acc_php)
    if m_vlist:
        for v_str in re.findall(r"\d+", m_vlist.group(1)):
            if int(v_str) not in valid_vocs:
                errors.append(f"accountmanagement.php newchar_vocation {v_str} ausente em vocations.xml")

    # 6. Optional full realmap.otbm tile + town scan (--full)
    if args.full:
        if not MAP_PATH.is_file() or is_lfs_pointer(MAP_PATH):
            notes.append("[SKIP LFS] realmap.otbm ausente ou ponteiro Git LFS")
        elif otb is None:
            errors.append("--full exige items.otb para validar realmap.otbm")
        else:
            raw = MAP_PATH.read_bytes()
            ms = find_node_markers(raw)
            st: List[int] = []
            match: Dict[int, int] = {}
            for i, p in enumerate(ms):
                if raw[p] == 0xFE:
                    st.append(i)
                else:
                    match[st.pop()] = i
            map_errs: Dict[Tuple[int, str], Tuple[int, int, int]] = {}
            map_town_ids = set()
            idx = 2
            end_map = match[1]
            while idx < end_map:
                end_idx = match[idx]
                ntype = raw[ms[idx] + 1]
                if ntype == 4:
                    pl = unescape_node(raw[ms[idx] + 2 : ms[idx + 1]])
                    bx, by, bz = struct.unpack("<HHB", pl[:5])
                    c = idx + 1
                    while c < end_idx:
                        ce = match[c]
                        tpl = unescape_node(raw[ms[c] + 2 : ms[c + 1]])
                        x, y = bx + tpl[0], by + tpl[1]
                        j = 2 if raw[ms[c] + 1] == 5 else 6
                        while j < len(tpl):
                            a = tpl[j]
                            j += 1
                            if a == 3:
                                j += 4
                            elif a == 9:
                                s = struct.unpack_from("<H", tpl, j)[0]
                                j += 2
                                if s not in otb or otb[s][2] == 0 or (dat_info and otb[s][2] > dat_info["ni"]):
                                    map_errs.setdefault((s, "CID_0_OR_OOB"), (x, y, bz))
                                elif s in mismatched_sids:
                                    map_errs.setdefault((s, mismatched_sids[s]), (x, y, bz))
                            else:
                                break
                        ci = c + 1
                        while ci < ce:
                            cie = match[ci]
                            ipl = unescape_node(raw[ms[ci] + 2 : ms[ci + 1]])
                            if len(ipl) >= 2:
                                s = struct.unpack_from("<H", ipl, 0)[0]
                                if s not in otb or otb[s][2] == 0 or (dat_info and otb[s][2] > dat_info["ni"]):
                                    map_errs.setdefault((s, "CID_0_OR_OOB"), (x, y, bz))
                                elif s in mismatched_sids:
                                    map_errs.setdefault((s, mismatched_sids[s]), (x, y, bz))
                                if cie > ci + 1 and s in otb and otb[s][0] != 2:
                                    map_errs.setdefault((s, "NON_CONT_WITH_CHILDREN"), (x, y, bz))
                            ci = cie + 1
                        c = ce + 1
                elif ntype == 12:  # OTBM_TOWNS
                    t = idx + 1
                    while t < end_idx:
                        te = match[t]
                        tpl = unescape_node(raw[ms[t] + 2 : ms[t + 1]])
                        if len(tpl) >= 4:
                            map_town_ids.add(struct.unpack_from("<I", tpl, 0)[0])
                        t = te + 1
                idx = end_idx + 1
            if map_errs:
                sample = [(k[0], k[1], v) for k, v in list(map_errs.items())[:15]]
                errors.append(f"realmap.otbm possui {len(map_errs)} tipo(s) de item com desync/erro (amostra: {sample})")
            newchar_towns = parse_php_int_list(web_cfg, r"\$config\['site'\]\['newchar_towns'\]\s*=\s*array\((.*?)\);")
            missing_towns = [t for t in newchar_towns if t not in map_town_ids]
            if missing_towns:
                errors.append(f"newchar_towns contem town ID(s) ausentes no realmap.otbm: {missing_towns}")

    for note in notes:
        print(note)

    if errors:
        print("ERRO DE SINCRONIZACAO CLIENTE <-> SERVIDOR <-> SITE:", file=sys.stderr)
        for err in errors:
            print(f"- {err}", file=sys.stderr)
        return 1

    print(
        f"Sincronizacao Cliente <-> Servidor <-> Site VALIDADA "
        f"(OTB={len(otb) if otb else 'LFS'}, DAT={dat_info['ni'] if dat_info else 'LFS'}, "
        f"XML={len(xml_sids)}, Vocs={len(valid_vocs)}, Mounts={len(valid_mounts)}"
        f"{', Mapa=FULL_OK' if args.full and MAP_PATH.is_file() and not is_lfs_pointer(MAP_PATH) else ''})."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
