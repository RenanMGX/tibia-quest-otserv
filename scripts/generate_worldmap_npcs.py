#!/usr/bin/env python3
"""
Extract active NPCs from server/data/world/*-spawn.xml, server/data/npc/*.xml,
server/data/npc/scripts/*.lua, and startup dynamic spawn scripts, generating
client/otclientv8/modules/game_worldmap/npcs_map_data.lua in ISO-8859-1.

Run from repository root:
    python3 scripts/generate_worldmap_npcs.py
"""

from __future__ import annotations

import glob
import os
import re
import unicodedata
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPAWN_GLOB = str(ROOT / "server" / "data" / "world" / "*-spawn.xml")
NPC_DIR = ROOT / "server" / "data" / "npc"
NPC_SCRIPTS_DIR = NPC_DIR / "scripts"
OUT_LUA = ROOT / "client" / "otclientv8" / "modules" / "game_worldmap" / "npcs_map_data.lua"

# Category ID -> metadata aligned with OTClient minimap flag images
CATEGORY_ORDER = [
    "bank",
    "potions",
    "equipment",
    "food",
    "travel",
    "mail",
    "quests",
    "general",
]

# Town / region centers for nearest city attribution
CITY_ANCHORS = [
    ("Thais", 32369, 32241, 220),
    ("Carlin", 32360, 31782, 180),
    ("Venore", 32957, 32076, 180),
    ("Ab'Dendriel", 32732, 31634, 180),
    ("Kazordoon", 32649, 31925, 220),
    ("Edron", 33217, 31814, 240),
    ("Cormaya", 33310, 31975, 160),
    ("Darashia", 33213, 32454, 180),
    ("Ankrahmun", 33194, 32853, 180),
    ("Port Hope", 32594, 32745, 220),
    ("Liberty Bay", 32317, 32826, 200),
    ("Svargrond", 32212, 31132, 220),
    ("Yalahar", 32787, 31276, 260),
    ("Farmine / Zao", 33023, 31521, 260),
    ("Gray Island", 33447, 31323, 180),
    ("Roshamuul", 33513, 32363, 240),
    ("Rathleton / Oramond", 33594, 31899, 260),
    ("Krailos", 33657, 31665, 200),
    ("Feyrist", 33479, 32230, 180),
    ("Dawnport", 32070, 31900, 180),
    ("Rookgaard", 32097, 32219, 220),
    ("Rookgaard Trainers", 29500, 29500, 100),
    ("Issavi", 33920, 31480, 260),
    ("Bounac", 33250, 31020, 220),
    ("Marapur", 33810, 32700, 260),
    ("Dream Courts", 24024, 2190, 180),
    ("Zarganash", 33621, 31427, 220),
    ("Arena PvP", 31200, 32800, 160),
]

POTION_RE = re.compile(
    r"\b(?:health potion|mana potion|spirit potion|great health|great mana|great spirit|"
    r"ultimate health|ultimate mana|ultimate spirit|supreme health|sudden death|"
    r"avalanche|great fireball|thunderstorm|stone shower|icicle|fireball|"
    r"blank rune|empty potion flask|vial|magic shop|elixirs?|phials?|runes?)\b",
    re.I,
)
BANK_STRONG_RE = re.compile(
    r"(?:your account contains|check your balance|change gold|change platinum|change crystal|"
    r"\bbank account\b|\bbanker\b|account balance|transfer.*?gold|withdraw.*?money)",
    re.I,
)
TRAVEL_FUNC_RE = re.compile(
    r"(?:addTravelKeyword|StdModule\.travel|travelNode|player:teleportTo\s*\(|doTeleportThing\s*\()",
    re.I,
)
MAIL_RE = re.compile(
    r"\b(?:parcel|letter|label|stamped parcel|stamped letter|mailbox|"
    r"post officer|postman|depot|inbox)\b",
    re.I,
)
FOOD_RE = re.compile(
    r"\b(?:bread|ham|meat|cheese|fish|salmon|dragon ham|brown mushroom|"
    r"white mushroom|red mushroom|melon|banana|apple|carrot|cookie|cake|"
    r"beer|wine|ale|lemonade|milk|mug of|tavern|bakery|butcher|grocer|food)\b",
    re.I,
)
EQUIP_RE = re.compile(
    r"\b(?:sword|axe|club|mace|dagger|spear|bow|crossbow|arrow|bolt|"
    r"armor|plate armor|chain armor|shield|helmet|legs|boots|wand|rod|"
    r"spellbook|quiver|training sword|training axe|training club|ring|amulet|"
    r"djinn|equipment|weapons?|smith|armorer|blacksmith|tools?|rope|shovel|pick)\b",
    re.I,
)
BLESS_FUNC_RE = re.compile(
    r"(?:StdModule\.bless|addBlessing|hasBlessing|getBlessingsCost|\bpilgrimage\b|"
    r"\bspiritual shielding\b|\bspark of the phoenix\b|\bwisdom of solitude\b|"
    r"\bembrace of tibia\b|\bfire of the suns\b)",
    re.I,
)
QUEST_BLESS_RE = re.compile(
    r"\b(?:mission|quest|task|killing in the name|grizzly|bless|blessing|"
    r"promotion|promote|ascend|ascension|super.?promot|oracle|inquisition|"
    r"dream courts|warden|Storage|addon|outfit|mount|pilgrimage)\b",
    re.I,
)


def fold_ascii(text: str) -> str:
    norm = unicodedata.normalize("NFKD", text or "")
    return "".join(ch for ch in norm if not unicodedata.combining(ch)).lower()


def nearest_city(x: int, y: int) -> str:
    best_name = "Continente"
    best_dist = 10**9
    for name, cx, cy, radius in CITY_ANCHORS:
        d = max(abs(x - cx), abs(y - cy))
        if d <= radius and d < best_dist:
            best_dist = d
            best_name = name
    return best_name


def parse_npc_definitions() -> dict[str, dict]:
    """Load XML metadata and script contents for all NPCs keyed by lower(name)."""
    defs: dict[str, dict] = {}
    if not NPC_DIR.is_dir():
        return defs

    script_map = {
        fn.lower(): fn
        for fn in os.listdir(NPC_SCRIPTS_DIR)
        if fn.lower().endswith(".lua")
    } if NPC_SCRIPTS_DIR.is_dir() else {}

    for fn in sorted(os.listdir(NPC_DIR)):
        if not fn.lower().endswith(".xml"):
            continue
        p = NPC_DIR / fn
        raw_xml = p.read_bytes().decode("latin-1", "replace")
        try:
            root = ET.fromstring(raw_xml)
        except ET.ParseError:
            # Fallback to raw regex if malformed XML
            root = None

        npc_name = (
            root.attrib.get("name", "") if root is not None else ""
        ) or fn[:-4]
        script_rel = (
            root.attrib.get("script", "") if root is not None else ""
        )
        if not script_rel:
            m = re.search(r'script\s*=\s*["\']([^"\']+)["\']', raw_xml)
            if m:
                script_rel = m.group(1)

        shop_buyable = ""
        shop_sellable = ""
        keywords_param = ""
        if root is not None:
            for param in root.findall(".//parameter"):
                k = (param.attrib.get("key") or "").lower()
                v = param.attrib.get("value") or ""
                if k == "shop_buyable":
                    shop_buyable += " " + v
                elif k == "shop_sellable":
                    shop_sellable += " " + v
                elif k in ("keywords", "message_greet", "message_farewell"):
                    keywords_param += " " + v

        script_text = ""
        if script_rel:
            sp = NPC_SCRIPTS_DIR / script_rel
            if not sp.is_file():
                alt = script_map.get(script_rel.lower())
                if alt:
                    sp = NPC_SCRIPTS_DIR / alt
            if sp.is_file():
                script_text = sp.read_bytes().decode("latin-1", "replace")

        entry = {
            "name": npc_name,
            "file": fn,
            "script": script_rel,
            "shop_buyable": shop_buyable,
            "shop_sellable": shop_sellable,
            "keywords": keywords_param,
            "script_text": script_text,
        }
        defs[npc_name.lower()] = entry
        defs.setdefault(fn[:-4].lower(), entry)
    return defs


def classify_npc(name: str, npc_def: dict | None) -> tuple[str, str, list[str]]:
    """Return (category_id, role_label_pt, extra_keywords)."""
    nl = name.lower()
    if nl == "rashid":
        return (
            "equipment",
            "Comerciante Itinerante (Armas/Equip.)",
            ["rashid", "itinerante", "trader", "equipamentos", "armas", "loot", "djinn"],
        )
    if nl == "yasir":
        return (
            "equipment",
            "Comerciante Itinerante (Creature Products)",
            ["yasir", "itinerante", "creature products", "oriental", "trader"],
        )
    if nl == "archon aurelius":
        return (
            "quests",
            "Super Promocoes & Ascensao (Lv 400+)",
            ["super", "promotion", "ascensao", "quest", "vocacao"],
        )
    if nl == "rookgaard trainer":
        return (
            "equipment",
            "Armas de Treino (Rookgaard)",
            ["training", "treino", "arma", "weapon", "rookgaard"],
        )

    shop_text = ""
    script_text = ""
    kw_text = ""
    if npc_def:
        shop_text = f"{npc_def.get('shop_buyable', '')} {npc_def.get('shop_sellable', '')}"
        script_text = npc_def.get("script_text", "")
        kw_text = npc_def.get("keywords", "")
    combined = f"{name}\n{kw_text}\n{shop_text}\n{script_text}"
    shop_only = f"{kw_text}\n{shop_text}"
    comb_low = combined.lower()

    # 1. Bless / Temple first (e.g. Humphrey, Norf, Edala, Kawill, Pydar, Eremo, Henricus)
    if BLESS_FUNC_RE.search(script_text):
        extra_bl = ["bless", "blessing", "bencao", "temple", "templo", "heal", "quest", "inquisition", "promotion"]
        if "amulet of loss" in comb_low:
            extra_bl.extend(["aol", "amulet", "amuleto"])
        return (
            "quests",
            "Templo / Blessings & Quests",
            extra_bl,
        )

    # 2. Travel / Boat / Carpet / Steamship
    is_travel_name = nl.startswith(("captain ", "ferryman ", "gnomish operative")) or any(
        w in nl for w in ("boat", "brodrosch", "buddel", "chemar", "pemaret", "uzon", "maris", "jack fate", "gurbasch", "lorek", "harlow", "charles", "anderson", "nielson")
    )
    has_travel_logic = bool(TRAVEL_FUNC_RE.search(script_text)) and (
        "bring me to" in comb_low or "passage" in comb_low or "sail" in comb_low or "carpet" in comb_low or "steamship" in comb_low or "ferry" in comb_low or "travel" in comb_low or is_travel_name
    )
    if (is_travel_name or has_travel_logic) and "rashid" not in nl and "dream courts" not in comb_low and not shop_text.strip():
        return (
            "travel",
            "Barco / Tapete / Viagem",
            ["barco", "boat", "ship", "navio", "viagem", "travel", "tapete", "carpet", "sail", "passage"],
        )

    # 3. Bank (strictly financial: avoid vial 'deposit' false positives)
    is_bank = bool(BANK_STRONG_RE.search(script_text)) or (
        "transfer" in comb_low and "balance" in comb_low and "withdraw" in comb_low and not shop_text.strip()
    )
    if is_bank:
        return (
            "bank",
            "Banco / Cambio",
            ["banco", "bank", "banker", "gold", "transfer", "deposit", "withdraw", "balance", "dinheiro"],
        )

    # 4. Mail / Depot / Postman
    if MAIL_RE.search(combined):
        return (
            "mail",
            "Correio / Depot",
            ["correio", "mail", "parcel", "letter", "label", "depot", "inbox", "post"],
        )

    # 5. Potions & Runes
    potion_hits = len(POTION_RE.findall(shop_text + "\n" + script_text))
    if potion_hits >= 2 or (potion_hits >= 1 and ("magic" in comb_low or "potion" in comb_low or "rune" in comb_low or "spellbook" in shop_only.lower())):
        if "health potion" in comb_low or "mana potion" in comb_low or "sudden death" in comb_low or "blank rune" in comb_low or "spellbook" in shop_only.lower() or "wand" in shop_only.lower() or "elixir" in comb_low or "vial" in comb_low:
            return (
                "potions",
                "Pocoes, Runas & Magia",
                ["pocao", "pocoes", "potion", "potions", "mana", "health", "runa", "rune", "runes", "wand", "rod", "fluid", "vial"],
            )

    # 6. Weapons, Armor, Tools & Equipment Shops (prioritize real shops or food-plus-training like Frodo)
    has_equip_shop = bool(shop_text.strip() and EQUIP_RE.search(shop_text))
    equip_hits = len(EQUIP_RE.findall(shop_only + "\n" + script_text))
    if has_equip_shop or (shop_text.strip() == "" and equip_hits >= 3 and not QUEST_BLESS_RE.search(combined)):
        extra_eq = ["arma", "armas", "weapon", "weapons", "sword", "axe", "club", "armor", "shield", "helmet", "boots", "legs", "distance", "arrow", "bolt", "equip", "loja", "shop"]
        if FOOD_RE.search(shop_text):
            extra_eq.extend(["comida", "food", "tavern", "bread", "ham", "training", "treino"])
        return (
            "equipment",
            "Armas, Armaduras & Equipamentos",
            extra_eq,
        )

    # 7. Food & Tavern
    food_hits = len(FOOD_RE.findall(shop_only + "\n" + script_text))
    if food_hits >= 2 or (food_hits >= 1 and ("food" in nl or "tavern" in comb_low or "ham," in shop_only.lower() or "bread," in shop_only.lower())):
        return (
            "food",
            "Comida & Taverna",
            ["comida", "food", "bread", "ham", "meat", "cheese", "tavern", "drink", "fish"],
        )

    # 8. Bless / Temple / Quests / Tasks / Promotions
    has_bless = bool(BLESS_FUNC_RE.search(combined) or re.search(r"\b(?:bless|blessing|temple)\b", combined, re.I))
    has_task = bool(re.search(r"\b(?:grizzly|addTask|paw and fur|killing in the name|task|hunter)\b", combined, re.I))
    has_quest = bool(QUEST_BLESS_RE.search(combined))
    if has_bless:
        return (
            "quests",
            "Templo / Blessings & Quests",
            ["bless", "blessing", "bencao", "temple", "templo", "heal", "quest", "promotion"],
        )
    if has_task or has_quest:
        role = "Tasks & Quests" if has_task else "Quests & Missoes"
        return (
            "quests",
            role,
            ["quest", "quests", "task", "tasks", "mission", "missao", "addon", "outfit", "bless"],
        )

    # 9. Remaining shops
    if shop_text.strip():
        if EQUIP_RE.search(combined):
            return (
                "equipment",
                "Comercio & Equipamentos",
                ["loja", "shop", "comercio", "trader", "equipamentos", "itens"],
            )
        if FOOD_RE.search(combined):
            return (
                "food",
                "Comida & Suprimentos",
                ["comida", "food", "suprimentos", "shop"],
            )
        return (
            "general",
            "Comerciante Geral",
            ["loja", "shop", "comercio", "trader", "geral"],
        )

    return (
        "general",
        "NPC / Cidade & Lore",
        ["geral", "general", "npc", "info"],
    )


def extract_spawn_npcs() -> list[dict]:
    records: list[dict] = []
    seen_coords: set[tuple[str, int, int, int]] = set()

    def add_record(
        name: str,
        x: int,
        y: int,
        z: int,
        source: str,
        itinerant: bool = False,
        rashid_day: int | None = None,
        rashid_day_name: str = "",
        city_override: str = "",
        extra_note: str = "",
    ):
        key = (name.lower(), x, y, z)
        if key in seen_coords:
            return
        seen_coords.add(key)
        records.append({
            "name": name,
            "x": x,
            "y": y,
            "z": z,
            "source": source,
            "itinerant": itinerant,
            "rashidDay": rashid_day,
            "rashidDayName": rashid_day_name,
            "city": city_override or nearest_city(x, y),
            "note": extra_note,
        })

    # 1. Static spawns from world/*-spawn.xml
    for spawn_path in sorted(glob.glob(SPAWN_GLOB)):
        for _, elem in ET.iterparse(spawn_path, events=("end",)):
            if elem.tag == "spawn":
                cx = int(elem.attrib.get("centerx", 0))
                cy = int(elem.attrib.get("centery", 0))
                cz = int(elem.attrib.get("centerz", 0))
                for ch in elem:
                    if ch.tag == "npc":
                        n = (ch.attrib.get("name") or "").strip()
                        if not n:
                            continue
                        dx = int(ch.attrib.get("x", 0))
                        dy = int(ch.attrib.get("y", 0))
                        z = int(ch.attrib.get("z", cz))
                        add_record(n, cx + dx, cy + dy, z, "spawn")
                elem.clear()

    # 2. Rashid (active globalevents/scripts/rashid.lua - wday 1=Sunday..7=Saturday)
    rashid_lua = ROOT / "server" / "data" / "globalevents" / "scripts" / "rashid.lua"
    wday_names = {
        1: "Domingo (Carlin)",
        2: "Segunda-feira (Svargrond)",
        3: "Terca-feira (Liberty Bay)",
        4: "Quarta-feira (Port Hope)",
        5: "Quinta-feira (Ankrahmun)",
        6: "Sexta-feira (Darashia)",
        7: "Sabado (Edron)",
    }
    wday_cities = {
        1: "Carlin",
        2: "Svargrond",
        3: "Liberty Bay",
        4: "Port Hope",
        5: "Ankrahmun",
        6: "Darashia",
        7: "Edron",
    }
    if rashid_lua.is_file():
        rtxt = rashid_lua.read_bytes().decode("latin-1", "replace")
        for m in re.finditer(
            r"\[(\d+)\]\s*=\s*\{\s*x\s*=\s*(\d+)\s*,\s*y\s*=\s*(\d+)\s*,\s*z\s*=\s*(\d+)\s*\}",
            rtxt,
        ):
            wday = int(m.group(1))
            rx, ry, rz = int(m.group(2)), int(m.group(3)), int(m.group(4))
            day_label = wday_names.get(wday, f"Dia {wday}")
            add_record(
                "Rashid",
                rx,
                ry,
                rz,
                "rashid",
                itinerant=True,
                rashid_day=wday,
                rashid_day_name=day_label,
                city_override=wday_cities.get(wday, nearest_city(rx, ry)),
                extra_note=f"Itinerante: {day_label}",
            )

    # 3. Yasir (worldchanges/yasir.lua - 3 world-change ports)
    yasir_lua = ROOT / "server" / "data" / "globalevents" / "scripts" / "worldchanges" / "yasir.lua"
    if yasir_lua.is_file():
        ytxt = yasir_lua.read_bytes().decode("latin-1", "replace")
        for m in re.finditer(
            r"mapName\s*=\s*'([^']+)'.*?yasirPosition\s*=\s*Position\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)",
            ytxt,
            re.S,
        ):
            city_raw = m.group(1).strip().title()
            city_map = {"Ankrahmun": "Ankrahmun", "Carlin": "Carlin", "Libertybay": "Liberty Bay"}
            c_name = city_map.get(city_raw, city_raw)
            add_record(
                "Yasir",
                int(m.group(2)),
                int(m.group(3)),
                int(m.group(4)),
                "yasir",
                itinerant=True,
                city_override=c_name,
                extra_note=f"World Change (33% chance): {c_name}",
            )

    # 4. npcspawn.lua (Stan)
    npcspawn_lua = ROOT / "server" / "data" / "globalevents" / "scripts" / "others" / "npcspawn.lua"
    if npcspawn_lua.is_file():
        stxt = npcspawn_lua.read_bytes().decode("latin-1", "replace")
        for m in re.finditer(
            r"Game\.createNpc\(\s*['\"]([^'\"]+)['\"]\s*,\s*Position\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)",
            stxt,
        ):
            add_record(m.group(1), int(m.group(2)), int(m.group(3)), int(m.group(4)), "startup")

    # 5. SuperPromotions Archon Aurelius
    sp_lua = ROOT / "server" / "data" / "lib" / "super_promotions.lua"
    if sp_lua.is_file():
        sptxt = sp_lua.read_bytes().decode("latin-1", "replace")
        m_name = re.search(r'npcName\s*=\s*["\']([^"\']+)["\']', sptxt)
        m_pos = re.search(r'npcPos\s*=\s*Position\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)', sptxt)
        if m_name and m_pos:
            add_record(
                m_name.group(1),
                int(m_pos.group(1)),
                int(m_pos.group(2)),
                int(m_pos.group(3)),
                "super_promotions",
                extra_note="Ascensao & Super Promocoes (Lv 400+)",
            )

    # 6. HuntVaults (Myzzi & Vanys)
    hv_lua = ROOT / "server" / "data" / "lib" / "hunt_vaults.lua"
    if hv_lua.is_file():
        hvtxt = hv_lua.read_bytes().decode("latin-1", "replace")
        m_myzzi = re.search(r'HuntVaults\.MYZZI_POS\s*=\s*Position\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)', hvtxt)
        if m_myzzi:
            add_record("Myzzi", int(m_myzzi.group(1)), int(m_myzzi.group(2)), int(m_myzzi.group(3)), "hunt_vaults", extra_note="Acesso The Dream Courts / Feyrist")
        m_vanys = re.search(r'HuntVaults\.VANYS_POS\s*=\s*Position\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)', hvtxt)
        if m_vanys:
            add_record("Vanys", int(m_vanys.group(1)), int(m_vanys.group(2)), int(m_vanys.group(3)), "hunt_vaults", extra_note="Dream Courts / Summer Court")

    # 7. TrainerPortals (Rookgaard Trainer)
    tp_lua = ROOT / "server" / "data" / "lib" / "trainer_portals.lua"
    if tp_lua.is_file():
        tptxt = tp_lua.read_bytes().decode("latin-1", "replace")
        m_tp = re.search(r'npcPos\s*=\s*Position\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)', tptxt)
        if m_tp:
            add_record(
                "Rookgaard Trainer",
                int(m_tp.group(1)),
                int(m_tp.group(2)),
                int(m_tp.group(3)),
                "trainer_portals",
                city_override="Rookgaard Trainers",
            )

    return records


def lua_escape(text: str) -> str:
    # Ensure pure ISO-8859-1 compatible characters first
    safe = (text or "").replace("\\", "\\\\").replace('"', '\\"').replace("\r", " ").replace("\n", " ")
    # Replace characters outside Latin-1 with '?'
    out = []
    for ch in safe:
        code = ord(ch)
        if 0x80 <= code <= 0x9F or code > 0xFF:
            out.append("-")
        else:
            out.append(ch)
    return "".join(out)


def main() -> None:
    npc_defs = parse_npc_definitions()
    spawns = extract_spawn_npcs()

    enriched = []
    cat_counts: Counter = Counter()

    for rec in spawns:
        name = rec["name"]
        ndef = npc_defs.get(name.lower())
        cat, role, extra_kw = classify_npc(name, ndef)
        cat_counts[cat] += 1

        if rec["itinerant"] or rec["name"].lower() in ("rashid", "yasir"):
            icon = 3  # gold star for Rashid / Yasir
        else:
            icon = {
                "bank": 11,
                "potions": 7,
                "equipment": 8,
                "food": 10,
                "travel": 14,
                "mail": 9,
                "quests": 2,
                "general": 1,
            }[cat]

        kw_tokens = [name, cat, role, rec["city"], rec["note"]] + extra_kw
        if rec["rashidDayName"]:
            kw_tokens.append(rec["rashidDayName"])
        search_str = fold_ascii(" ".join(t for t in kw_tokens if t))
        # Deduplicate whitespace
        search_str = re.sub(r"\s+", " ", search_str).strip()

        enriched.append({
            **rec,
            "category": cat,
            "role": role,
            "icon": icon,
            "search": search_str,
        })

    # Sort nicely: itinerant specials first when searching or alphabetical within z/name
    enriched.sort(key=lambda r: (r["name"].lower(), r["z"], r["x"], r["y"]))

    OUT_LUA.parent.mkdir(parents=True, exist_ok=True)
    lines = [
        "-- Gerado automaticamente por scripts/generate_worldmap_npcs.py",
        "-- NAO EDITE MANUALMENTE: execute `python3 scripts/generate_worldmap_npcs.py` apos alterar o mapa ou NPCs.",
        "-- Encoding obrigatorio: ISO-8859-1 (Latin-1).",
        "",
        "WorldMapNpcCategories = {",
        '  { id = "bank",      label = "Banco",            icon = "/images/game/minimap/flag11", color = "#4ade80" },',
        '  { id = "potions",   label = "Po\u00e7\u00f5es / Runas",   icon = "/images/game/minimap/flag7",  color = "#60a5fa" },',
        '  { id = "equipment", label = "Armas / Equip.",   icon = "/images/game/minimap/flag8",  color = "#fbbf24" },',
        '  { id = "food",      label = "Comida",           icon = "/images/game/minimap/flag10", color = "#fb923c" },',
        '  { id = "travel",    label = "Barco / Viagem",   icon = "/images/game/minimap/flag14", color = "#38bdf8" },',
        '  { id = "mail",      label = "Correio / Depot",  icon = "/images/game/minimap/flag9",  color = "#facc15" },',
        '  { id = "quests",    label = "Quests / Bless",   icon = "/images/game/minimap/flag2",  color = "#f87171" },',
        '  { id = "general",   label = "Geral",            icon = "/images/game/minimap/flag1",  color = "#cbd5e1" },',
        "}",
        "",
        "WorldMapNpcs = {",
    ]

    # Map display strings with proper Portuguese accents in ISO-8859-1
    pt_role_map = {
        "Comerciante Itinerante (Armas/Equip.)": "Comerciante Itinerante (Armas/Equip.)",
        "Comerciante Itinerante (Creature Products)": "Comerciante Itinerante (Creature Products)",
        "Super Promocoes & Ascensao (Lv 400+)": "Super Promo\u00e7\u00f5es & Ascens\u00e3o (Lv 400+)",
        "Armas de Treino (Rookgaard)": "Armas de Treino (Rookgaard)",
        "Barco / Tapete / Viagem": "Barco / Tapete / Viagem",
        "Banco / Cambio": "Banco / C\u00e2mbio",
        "Correio / Depot": "Correio / Depot",
        "Pocoes, Runas & Magia": "Po\u00e7\u00f5es, Runas & Magia",
        "Armas, Armaduras & Equipamentos": "Armas, Armaduras & Equipamentos",
        "Comida & Taverna": "Comida & Taverna",
        "Templo / Blessings & Quests": "Templo / Blessings & Quests",
        "Tasks & Quests": "Tasks & Quests",
        "Quests & Missoes": "Quests & Miss\u00f5es",
        "Comercio & Equipamentos": "Com\u00e9rcio & Equipamentos",
        "Comida & Suprimentos": "Comida & Suprimentos",
        "Comerciante Geral": "Comerciante Geral",
        "NPC / Cidade & Lore": "NPC / Cidade & Lore",
    }

    pt_day_map = {
        "Terca-feira (Liberty Bay)": "Ter\u00e7a-feira (Liberty Bay)",
        "Sabado (Edron)": "S\u00e1bado (Edron)",
    }

    for r in enriched:
        role_pt = pt_role_map.get(r["role"], r["role"])
        note_pt = r["note"]
        day_pt = pt_day_map.get(r["rashidDayName"], r["rashidDayName"])
        for k, v in pt_day_map.items():
            note_pt = note_pt.replace(k, v)
        parts = [
            f'name = "{lua_escape(r["name"])}"',
            f'x = {r["x"]}',
            f'y = {r["y"]}',
            f'z = {r["z"]}',
            f'category = "{r["category"]}"',
            f'role = "{lua_escape(role_pt)}"',
            f'city = "{lua_escape(r["city"])}"',
            f'icon = {r["icon"]}',
            f'search = "{lua_escape(r["search"])}"',
        ]
        if r["itinerant"]:
            parts.append("itinerant = true")
        if r["rashidDay"] is not None:
            parts.append(f'rashidDay = {r["rashidDay"]}')
            parts.append(f'rashidDayName = "{lua_escape(day_pt)}"')
        if note_pt:
            parts.append(f'note = "{lua_escape(note_pt)}"')
        lines.append("  { " + ", ".join(parts) + " },")

    lines.append("}")
    lines.append("")

    content = "\n".join(lines)
    OUT_LUA.write_bytes(content.encode("iso-8859-1", errors="strict"))
    print(f"Gerado {OUT_LUA} com {len(enriched)} marcadores de NPCs.")
    print("Distribuicao por categoria:")
    for cat in CATEGORY_ORDER:
        print(f"  {cat:10s}: {cat_counts[cat]}")


if __name__ == "__main__":
    main()
