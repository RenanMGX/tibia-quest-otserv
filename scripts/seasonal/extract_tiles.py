"""Extrai tiles (itens + house id) ao redor de cada cidade real do map1.otbm -> city_tiles.pkl"""
import re, struct, pickle, time

PATH = r"c:\OTServer\OtServer\server\data\world\map1.otbm"
OUT = r"c:\OTServer\OtServer\scripts\seasonal\city_tiles.pkl"
RADIUS = 85

CITIES = {
    "Thais": (32369, 32241, 7),
    "Kazordoon": (32649, 31925, 11),
    "Carlin": (32360, 31782, 7),
    "AbDendriel": (32732, 31634, 7),
    "Rookgaard": (32097, 32219, 7),
    "LibertyBay": (32317, 32826, 7),
    "PortHope": (32594, 32745, 7),
    "Ankrahmun": (33194, 32853, 8),
    "Darashia": (33213, 32454, 7),
    "Edron": (33217, 31814, 8),
    "Svargrond": (32212, 31132, 7),
    "Yalahar": (32787, 31276, 7),
    "Farmine": (33023, 31521, 11),
    "Rathleton": (33594, 31899, 6),
    "Krailos": (33657, 31665, 8),
    "Roshamuul": (33513, 32363, 6),
    "GrayBeach": (33447, 31323, 9),
}
boxes = {n: (x - RADIUS, x + RADIUS, y - RADIUS, y + RADIUS, {zz for zz in (z - 1, z, z + 1, 7) if 0 <= zz <= 15}) for n, (x, y, z) in CITIES.items()}


def unesc(b):
    if b"\xfd" not in b:
        return b
    out = bytearray(); i = 0; n = len(b)
    while i < n:
        if b[i] == 0xFD and i + 1 < n:
            out.append(b[i + 1]); i += 2
        else:
            out.append(b[i]); i += 1
    return bytes(out)


def city_of(x, y, z):
    for n, (x0, x1, y0, y1, bz) in boxes.items():
        if z in bz and x0 <= x <= x1 and y0 <= y <= y1:
            return n
    return None


def area_hit(ax, ay, az):
    for n, (x0, x1, y0, y1, bz) in boxes.items():
        if az in bz and ax <= x1 and ax + 255 >= x0 and ay <= y1 and ay + 255 >= y0:
            return True
    return False


t0 = time.time()
with open(PATH, "rb") as f:
    data = f.read()
print("lido", len(data), round(time.time() - t0, 1), flush=True)

tiles = {n: {} for n in CITIES}
pat = re.compile(rb"\xfd.|\xfe|\xff", re.S)
stack = []        # tipos
area = None       # (ax, ay, az) da area ativa
area_skip = False
cur = None        # (city, (x,y,z), info) tile ativo
tile_depth = -1
nodes = 0

for m in pat.finditer(data, 4):
    tok = m.group()
    if tok[0] == 0xFD:
        continue
    p = m.start()
    if tok == b"\xfe":
        t = data[p + 1]
        stack.append(t)
        nodes += 1
        if t == 4:
            h = unesc(data[p + 2:p + 14])
            ax, ay, az = struct.unpack_from("<HHB", h, 0)
            area = (ax, ay, az)
            area_skip = not area_hit(ax, ay, az)
        elif t in (5, 14) and area is not None and not area_skip and len(stack) >= 2 and stack[-2] == 4:
            h = unesc(data[p + 2:p + 22])
            dx, dy = h[0], h[1]
            x, y, z = area[0] + dx, area[1] + dy, area[2]
            city = city_of(x, y, z)
            if city:
                house = struct.unpack_from("<I", h, 2)[0] if t == 14 else 0
                off = 6 if t == 14 else 2
                ground = 0
                flags = 0
                while off < len(h):
                    a = h[off]
                    if a == 3 and off + 5 <= len(h):
                        flags = struct.unpack_from("<I", h, off + 1)[0]; off += 5
                    elif a == 9 and off + 3 <= len(h):
                        ground = struct.unpack_from("<H", h, off + 1)[0]; off += 3
                    else:
                        break
                cur = (city, (x, y, z), {"items": [ground] if ground else [], "house": house, "flags": flags})
                tile_depth = len(stack)
        elif t == 6 and cur is not None and len(stack) == tile_depth + 1:
            h = unesc(data[p + 2:p + 6])
            cur[2]["items"].append(struct.unpack_from("<H", h, 0)[0])
        continue
    # 0xFF
    t = stack.pop()
    if t == 4:
        area = None; area_skip = False
    elif t in (5, 14) and cur is not None and len(stack) + 1 == tile_depth:
        city, key, info = cur
        tiles[city][key] = info
        cur = None; tile_depth = -1

print("nodes", nodes, round(time.time() - t0, 1), flush=True)
for n in CITIES:
    print(n, len(tiles[n]))
with open(OUT, "wb") as f:
    pickle.dump({"cities": CITIES, "tiles": tiles}, f)
print("ok")
