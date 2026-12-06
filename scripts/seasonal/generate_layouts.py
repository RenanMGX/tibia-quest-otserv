"""Gera data/lib/seasonal_layouts.lua: layout FIXO e planejado por cidade a partir do mapa real.

Entradas : city_tiles.pkl, items_meta.pkl, otb_meta.pkl (gerados pelos scripts desta pasta)
Saida    : server/data/lib/seasonal_layouts.lua
"""
import pickle, collections, sys

BASE = r"c:\OTServer\OtServer\scripts\seasonal"
OUT = r"c:\OTServer\OtServer\server\data\lib\seasonal_layouts.lua"

D = pickle.load(open(BASE + r"\city_tiles.pkl", "rb"))
NAMES, TYPES = pickle.load(open(BASE + r"\items_meta.pkl", "rb"))
OTB = pickle.load(open(BASE + r"\otb_meta.pkl", "rb"))

F_BLOCK_SOLID = 1 << 0
F_FLOOR = (1 << 8) | (1 << 9) | (1 << 10) | (1 << 11) | (1 << 12)
F_ALWAYSONTOP = 1 << 13
F_HANGABLE = 1 << 16

TREE = 2105
SNOWMEN = (7171, 7172, 7173)
PRESENTS = (6506, 6510, 6511)
GINGER = 6501
BALLOON_A, BALLOON_B = 8705, 8706
CAKE = 6279
ROCKET = 6576

NONWALK_WORDS = ("water", "ocean", "sea floor", "lava", "swamp", "brook", "void")

PAVE_THAIS = {"cobbled pavement", "stone tile", "white marble floor", "pavement", "stone floor"}

CFG = {
    "Thais":      dict(floors=[7], style="royal",   snow=True,  snow_g={"grass", "dirt", "gravel", "sand"}, pave=PAVE_THAIS),
    "Carlin":     dict(floors=[7], style="frost",   snow=True,  snow_g={"grass", "dirt", "sand"}, pave={"pavement", "white marble floor", "stone tile", "stone floor", "sandstone"}),
    "AbDendriel": dict(floors=[7], style="forest",  snow=True,  snow_g={"grass", "dirt", "forest floor"}, pave={"black marble floor", "white marble floor", "dirt floor", "forest floor", "branches", "stone tile"}),
    "Rookgaard":  dict(floors=[7], style="frost",   snow=True,  snow_g={"grass", "dirt", "gravel"}, pave={"cobbled pavement", "stone floor", "gravel", "white marble floor"}),
    "LibertyBay": dict(floors=[7], style="harbor",  snow=True,  snow_g={"grass", "dirt", "sand"}, pave={"cobbled pavement", "white marble floor", "stone floor", "carpet"}),
    "PortHope":   dict(floors=[7], style="forest",  snow=False, snow_g=set(), pave={"earth", "dirt", "wooden floor"}),
    "Ankrahmun":  dict(floors=[7], style="desert",  snow=False, snow_g=set(), pave={"sandstone", "sandstone floor", "sandstone tile", "tiled floor", "earth"}),
    "Darashia":   dict(floors=[7], style="desert",  snow=False, snow_g=set(), pave={"white marble floor", "sand", "stone floor", "stone tile"}),
    "Edron":      dict(floors=[7], style="royal",   snow=True,  snow_g={"earth", "dirt", "dirt floor", "grass"}, pave={"stone tile", "white marble floor", "stone floor", "black marble floor"}),
    "Svargrond":  dict(floors=[7], style="frost",   snow=False, snow_g=set(), pave={"stone floor", "stony floor", "snow", "tiled floor", "sandstone tile"}),
    "Yalahar":    dict(floors=[7], style="harbor",  snow=True,  snow_g={"grass", "dirt", "dirt floor", "dried grass"}, pave={"brown pavement", "white marble floor", "sandstone", "iron floor"}),
    "Kazordoon":  dict(floors=[10, 11], style="dwarven", snow=False, snow_g=set(), pave={"black marble floor", "stone tile", "stone floor", "white marble floor", "dirt floor"}),
    "Rathleton":  dict(floors=[6], style="royal",   snow=False, snow_g=set(), pave={"stone floor", "stone tile", "iron floor", "black marble floor"}),
    "Farmine":    dict(floors=[11], style="dwarven", snow=False, snow_g=set(), pave={"stone floor", "stone tile", "black marble floor", "white marble floor"}, outpost=True),
    "Krailos":    dict(floors=[8], style="desert",  snow=False, snow_g=set(), pave={"stone floor", "stone tile", "sand"}, outpost=True),
    "Roshamuul":  dict(floors=[6], style="dwarven", snow=False, snow_g=set(), pave={"terracotta", "stone pavement", "stone pebble floor", "mossy floor"}, outpost=True),
    "GrayBeach":  dict(floors=[9], style="harbor",  snow=False, snow_g=set(), pave={"marble floor", "wet temple floor", "cracked temple floor", "grotto"}, outpost=True),
}

PRETTY = {"AbDendriel": "Ab'Dendriel", "LibertyBay": "Liberty Bay", "PortHope": "Port Hope", "GrayBeach": "Gray Beach"}


def oflags(i):
    return OTB.get(i, (0, 0))[1]


def ogroup(i):
    return OTB.get(i, (0, 0))[0]


class City:
    def __init__(self, name, cfg, tiles, temple):
        self.name = name
        self.cfg = cfg
        self.tiles = tiles
        self.temple = temple
        self.floors = cfg["floors"]
        self.occ = set()

    def t(self, x, y, z):
        return self.tiles.get((x, y, z))

    def ground(self, x, y, z):
        t = self.t(x, y, z)
        if not t or not t["items"]:
            return None
        g = t["items"][0]
        return g if ogroup(g) == 1 else None

    def gname(self, x, y, z):
        g = self.ground(x, y, z)
        return NAMES.get(g, "?") if g else None

    def walkable(self, x, y, z):
        t = self.t(x, y, z)
        g = self.ground(x, y, z)
        if not t or g is None:
            return False
        n = NAMES.get(g, "?")
        if any(w in n for w in NONWALK_WORDS):
            return False
        if oflags(g) & F_BLOCK_SOLID:
            return False
        for i in t["items"][1:]:
            if oflags(i) & (F_BLOCK_SOLID | F_FLOOR):
                return False
        return True

    def clean(self, x, y, z):
        """Piso livre onde um enfeite pode ficar (so ground e bordas nao bloqueantes)."""
        if not self.walkable(x, y, z):
            return False
        t = self.t(x, y, z)
        if t["house"]:
            return False
        for i in t["items"][1:]:
            f = oflags(i)
            if not (f & F_ALWAYSONTOP):
                return False
            if TYPES.get(i) in ("door", "teleport", "trashholder", "mailbox", "magicfield"):
                return False
        return (x, y, z) not in self.occ

    def nb_walk(self, x, y, z):
        c = 0
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                if (dx or dy) and self.walkable(x + dx, y + dy, z):
                    c += 1
        return c


def build_city(name):
    cfg = CFG[name]
    temple = D["cities"][name]
    c = City(name, cfg, D["tiles"][name], temple)
    out = {"name": PRETTY.get(name, name), "doors": [], "plazas": [], "snow": [], "emit": [], "reserved_F": set()}

    # ---------- 1. portas de casas ----------
    doors = []
    for (x, y, z), t in c.tiles.items():
        if z not in c.floors or not t["house"]:
            continue
        if not any(TYPES.get(i) == "door" for i in t["items"][1:]):
            continue
        for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            F = (x + dx, y + dy, z)
            B = (x - dx, y - dy, z)
            tf = c.t(*F)
            tb = c.t(*B)
            if not tf or not tb or tf["house"] or not tb["house"]:
                continue
            if not c.walkable(*F) or not c.walkable(*B):
                continue
            G = (x + 2 * dx, y + 2 * dy, z)
            if not c.walkable(*G):
                continue
            doors.append(((x, y, z), F, (dy, dx)))  # perp = (dy,dx) troca eixo
            break
    doors.sort()
    reservedF = set()
    for D_, F, perp in doors:
        reservedF.add(F)
    out["reserved_F"] = reservedF

    # ---------- 2. pracas (maiores areas livres e pavimentadas) ----------
    pave = cfg["pave"]
    tx, ty, tz = temple
    house_tiles = [(x, y) for (x, y, z), t in c.tiles.items() if t["house"] and z in c.floors]
    near_house = set()
    R = 12
    for (x, y) in house_tiles[::3]:
        near_house.add((x // 6, y // 6))

    def urban(x, y):
        if abs(x - tx) <= 34 and abs(y - ty) <= 34:
            return True
        for ax in (-3, -2, -1, 0, 1, 2, 3):
            for ay in (-3, -2, -1, 0, 1, 2, 3):
                if (x // 6 + ax, y // 6 + ay) in near_house:
                    return True
        return False

    plaza_defs = []
    for z in c.floors:
        free = {}
        xs = [k[0] for k in c.tiles if k[2] == z]
        ys = [k[1] for k in c.tiles if k[2] == z]
        if not xs:
            continue
        x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
        dp = {}
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                ok = (
                    c.gname(x, y, z) in pave
                    and c.clean(x, y, z)
                    and (x, y, z) not in reservedF
                    and urban(x, y)
                )
                if ok:
                    s = 1 + min(dp.get((x - 1, y), 0), dp.get((x, y - 1), 0), dp.get((x - 1, y - 1), 0))
                    dp[(x, y)] = s
        cands = []
        for (x, y), s in dp.items():
            if s >= 3:
                r = (s - 1) // 2
                cx, cy = x - s // 2, y - s // 2
                cands.append((s, cx, cy, z))
        plaza_defs.append(cands)
    cands = [c_ for lst in plaza_defs for c_ in lst]
    # prioriza grandes e proximos ao templo
    cands.sort(key=lambda a: (-min(a[0], 9), abs(a[1] - tx) + abs(a[2] - ty)))
    chosen = []
    max_plazas = 1 if cfg.get("outpost") else 7
    sep = 13
    for s, cx, cy, z in cands:
        if len(chosen) >= max_plazas:
            break
        if cfg.get("outpost") and abs(cx - tx) + abs(cy - ty) > 30:
            continue
        if any(abs(cx - a[1]) < sep and abs(cy - a[2]) < sep and z == a[3] for a in chosen):
            continue
        # garante que o quadrado inteiro ainda esta livre
        r = (min(s, 7) - 1) // 2
        if all(c.clean(cx + dx, cy + dy, z) for dx in range(-r, r + 1) for dy in range(-r, r + 1)):
            chosen.append((min(s, 7), cx, cy, z))
    # a praca mais proxima do templo vira a "praca principal"
    chosen.sort(key=lambda a: abs(a[1] - tx) + abs(a[2] - ty) + (0 if a[3] == tz else 50))
    c.plazas = chosen
    for s, cx, cy, z in chosen:
        for dx in range(-1, 2):
            for dy in range(-1, 2):
                c.occ.add((cx + dx, cy + dy, z))  # reserva nucleo; itens reais sao gerados por evento
    c.doors = doors
    c.reservedF = reservedF
    return c


def sno(x, y):
    return SNOWMEN[(x * 7 + y * 13) % 3]


def pres(x, y):
    return PRESENTS[(x * 5 + y * 3) % 3]


def plaza_items(style, event, r):
    """Lista (dx, dy, item) por estilo de cidade. r = raio livre do quadrado."""
    items = []
    if event == "christmas":
        items.append((0, 0, TREE))
        if style == "royal":
            if r >= 3:
                items += [(3, 0, "S"), (-3, 0, "S"), (0, 3, "S"), (0, -3, "S")]
            if r >= 2:
                items += [(2, 2, "P"), (-2, 2, "P"), (2, -2, "P"), (-2, -2, "P")]
        elif style == "frost":
            if r >= 2:
                items += [(2, 2, "S"), (-2, 2, "S"), (2, -2, "S"), (-2, -2, "S"), (2, 0, "P"), (-2, 0, "P"), (0, 2, "P"), (0, -2, "P")]
        elif style == "forest":
            if r >= 2:
                items += [(2, 0, TREE), (-2, 0, TREE), (0, 2, TREE), (0, -2, TREE), (2, 2, "P"), (-2, -2, "P")]
        elif style == "harbor":
            if r >= 2:
                items += [(2, 2, "P"), (-2, 2, "P"), (2, -2, "P"), (-2, -2, "P")]
            if r >= 3:
                items += [(3, 0, "S"), (-3, 0, "S")]
        elif style == "desert":
            if r >= 2:
                items += [(2, 0, GINGER), (-2, 0, GINGER), (0, 2, GINGER), (0, -2, GINGER), (2, 2, "P"), (-2, -2, "P")]
        else:  # dwarven
            if r >= 2:
                items += [(2, 2, "P"), (-2, 2, "P"), (2, -2, "P"), (-2, -2, "P"), (2, 0, GINGER), (-2, 0, GINGER)]
    else:  # new_year
        items.append((0, 0, BALLOON_B))
        if r >= 2:
            items += [(2, 0, CAKE), (-2, 0, CAKE), (0, 2, CAKE), (0, -2, CAKE),
                      (2, 2, BALLOON_A), (-2, 2, BALLOON_B), (2, -2, BALLOON_B), (-2, -2, BALLOON_A)]
        if r >= 3:
            items += [(3, 0, ROCKET), (-3, 0, ROCKET), (0, 3, ROCKET), (0, -3, ROCKET)]
    return items


def flank_items(style, event, idx, x, y):
    """(item_lado0, item_lado1) para os dois lados da porta; None = nada."""
    if event == "new_year":
        a, b = BALLOON_A, BALLOON_B
        if style in ("forest", "desert"):
            return (None, b)
        return (a, b)
    if style in ("royal", "dwarven"):
        return (TREE, TREE)
    if style == "frost":
        return (sno(x, y), TREE) if idx % 2 == 0 else (TREE, sno(x, y))
    if style == "forest":
        return (None, TREE)
    if style == "harbor":
        return (sno(x, y), TREE) if idx % 3 == 0 else (TREE, TREE)
    if style == "desert":
        return (TREE, None)
    return (TREE, TREE)


def resolve(token, x, y):
    if token == "S":
        return sno(x, y)
    if token == "P":
        return pres(x, y)
    return token


NPC_OFFS = [(1, 1), (-1, 1), (1, -1), (-1, -1), (0, 2), (2, 0), (0, -2), (-2, 0), (1, 2), (-1, 2)]


def layout_for_event(c, event):
    style = c.cfg["style"]
    c.occ = set()
    # recomputa a reserva dos nucleos de praca
    items_out = []     # (x,y,z,id)
    emit = []
    npcs = []
    used_npc = 0
    for pi, (s, cx, cy, z) in enumerate(c.plazas):
        r = (s - 1) // 2
        for dx, dy, tok in plaza_items(style, event, r):
            x, y = cx + dx, cy + dy
            if not c.clean(x, y, z):
                continue
            iid = resolve(tok, x, y)
            items_out.append((x, y, z, iid))
            c.occ.add((x, y, z))
        emit.append((cx, cy, z, 0))
        if event == "new_year":
            for dx, dy in ((2, 2), (-2, 2), (2, -2), (-2, -2)):
                if r >= 2 and c.walkable(cx + dx, cy + dy, z):
                    emit.append((cx + dx, cy + dy, z, 1))
        if pi == 0:
            wanted = ["New Year Herald"] if event == "new_year" else ["Santa Claus", "Messenger of Santa"]
            for nm in wanted:
                while used_npc < len(NPC_OFFS):
                    dx, dy = NPC_OFFS[used_npc]
                    used_npc += 1
                    x, y = cx + dx, cy + dy
                    if c.clean(x, y, z):
                        npcs.append((nm, x, y, z))
                        c.occ.add((x, y, z))
                        break
    # postos avancados (cavernas/ruinas sem praca): enfeite simples junto ao templo
    if not c.plazas:
        tx, ty, tz = c.temple
        spots = []
        for dx in range(-8, 9):
            for dy in range(-8, 9):
                x, y = tx + dx, ty + dy
                if c.clean(x, y, tz) and c.nb_walk(x, y, tz) >= 6:
                    spots.append((abs(dx) + abs(dy), x, y))
        spots.sort()
        if len(spots) >= 3:
            _, x, y = spots[0]
            items_out.append((x, y, tz, TREE if event == "christmas" else BALLOON_B))
            c.occ.add((x, y, tz))
            emit.append((x, y, tz, 0))
            wanted = ["New Year Herald"] if event == "new_year" else ["Santa Claus"]
            for nm in wanted:
                for _, nx, ny in spots[1:]:
                    if c.clean(nx, ny, tz):
                        npcs.append((nm, nx, ny, tz))
                        c.occ.add((nx, ny, tz))
                        break

    # portas
    placed_flanks = 0
    for idx, (Dpos, F, perp) in enumerate(c.doors):
        a, b = flank_items(style, event, idx, Dpos[0], Dpos[1])
        z = Dpos[2]
        for side, item in ((0, a), (1, b)):
            if item is None:
                continue
            sgn = -1 if side == 0 else 1
            x, y = F[0] + sgn * perp[0], F[1] + sgn * perp[1]
            if (x, y, z) in c.reservedF or (x, y, z) in c.occ:
                continue
            if not c.clean(x, y, z):
                continue
            blocking = item in (TREE,) or item in SNOWMEN
            if blocking:
                if c.nb_walk(x, y, z) < 5:
                    continue
                # tile alem do F (para fora) precisa continuar livre
                outx, outy = F[0] + (F[0] - Dpos[0]), F[1] + (F[1] - Dpos[1])
                if not c.walkable(outx, outy, z):
                    continue
            items_out.append((x, y, z, item))
            c.occ.add((x, y, z))
            placed_flanks += 1

    # neve no chao (so natal e so cidades com snow=True)
    snow = []
    if event == "christmas" and c.cfg["snow"]:
        seeds = set()
        for (x, y, z), t in c.tiles.items():
            if z not in c.floors:
                continue
            if t["house"] or c.gname(x, y, z) in c.cfg["pave"]:
                seeds.add((x, y, z))
        # dilatacao por cubos de 6 (grid grosso) + raio fino
        coarse = collections.defaultdict(int)
        for (x, y, z) in seeds:
            coarse[(x // 4, y // 4, z)] += 1
        def near_urban(x, y, z):
            for ax in (-3, -2, -1, 0, 1, 2, 3):
                for ay in (-3, -2, -1, 0, 1, 2, 3):
                    if coarse.get((x // 4 + ax, y // 4 + ay, z), 0) >= 2:
                        return True
            return False
        by_orig = collections.defaultdict(lambda: collections.defaultdict(list))
        count = 0
        for (x, y, z), t in sorted(c.tiles.items()):
            if z not in c.floors or t["house"]:
                continue
            g = c.ground(x, y, z)
            if g is None or NAMES.get(g) not in c.cfg["snow_g"]:
                continue
            if any(oflags(i) & F_FLOOR for i in t["items"][1:]):
                continue
            if not near_urban(x, y, z):
                continue
            by_orig[(g, z)][y].append(x)
            count += 1
        for (g, z), rows in by_orig.items():
            flat = []
            for y in sorted(rows):
                xs = sorted(rows[y])
                s0 = p = xs[0]
                for x in xs[1:]:
                    if x == p + 1:
                        p = x
                        continue
                    flat += [y, s0, p]
                    s0 = p = x
                flat += [y, s0, p]
            snow.append((g, z, flat))
        c.snow_count = count
    return items_out, emit, npcs, snow


def q(s):
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'") + "'"


def lua_list(vals):
    return "{" + ",".join(str(v) for v in vals) + "}"


def main():
    only = sys.argv[1:]
    lines = ["-- ARQUIVO GERADO por scripts/seasonal/generate_layouts.py (nao edite a mao).",
             "-- Layout fixo e planejado por cidade, calculado a partir do mapa real.",
             "SeasonalLayouts = {}", ""]
    summary = []
    for event in ("christmas", "new_year"):
        lines.append("SeasonalLayouts.%s = {" % event)
        for name in CFG:
            if only and name not in only:
                continue
            c = build_city(name)
            items, emit, npcs, snow = layout_for_event(c, event)
            summary.append((event, name, len(c.doors), len(c.plazas), len(items), sum(len(s[2]) // 3 for s in snow), getattr(c, "snow_count", 0), len(npcs)))
            lines.append("  [%s] = {" % q(name))
            lines.append("    name = %s," % q(PRETTY.get(name, name)))
            lines.append("    items = {" + ",".join("{%d,%d,%d,%d}" % it for it in items) + "},")
            lines.append("    emit = {" + ",".join("{%d,%d,%d,%d}" % e for e in emit) + "},")
            lines.append("    npcs = {" + ",".join("{%s,%d,%d,%d}" % (q(n[0]), n[1], n[2], n[3]) for n in npcs) + "},")
            lines.append("    snow = {" + ",".join("{orig=%d,z=%d,d=%s}" % (g, z, lua_list(fl)) for g, z, fl in snow) + "},")
            lines.append("  },")
        lines.append("}")
        lines.append("")
    open(OUT, "w", encoding="utf-8").write("\n".join(lines))
    print("%-10s %-11s %6s %6s %6s %7s %7s %5s" % ("evento", "cidade", "portas", "pracas", "itens", "spans", "neveTl", "npcs"))
    for s in summary:
        print("%-10s %-11s %6d %6d %6d %7d %7d %5d" % s)


if __name__ == "__main__":
    main()
