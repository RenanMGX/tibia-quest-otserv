import struct, pickle, re

p = r"c:\OTServer\OtServer\server\data\items\items.otb"
data = open(p, "rb").read()
print(len(data))
FLAGS = ["BLOCK_SOLID","BLOCK_PROJECTILE","BLOCK_PATHFIND","HAS_HEIGHT","USEABLE","PICKUPABLE","MOVEABLE","STACKABLE","FLOORCHANGEDOWN","FLOORCHANGENORTH","FLOORCHANGEEAST","FLOORCHANGESOUTH","FLOORCHANGEWEST","ALWAYSONTOP","READABLE","ROTABLE","HANGABLE","VERTICAL","HORIZONTAL","CANNOTDECAY","ALLOWDISTREAD","UNUSED","CLIENTCHARGES","LOOKTHROUGH","ANIMATION","FULLTILE","FORCEUSE"]
pat = re.compile(rb"\xfd.|\xfe|\xff", re.S)
stack = []
items = {}
for m in pat.finditer(data, 4):
    tok = m.group()
    if tok[0] == 0xFD:
        continue
    pos = m.start()
    if tok == b"\xfe":
        stack.append(pos)
        continue
    start = stack.pop()
    # corpo ate proximo FE/FF: pegamos so ate o primeiro filho; itens sao folhas
    body = data[start + 1:pos]
    # unescape
    out = bytearray(); i = 0
    while i < len(body):
        if body[i] == 0xFD:
            out.append(body[i + 1]); i += 2
        else:
            out.append(body[i]); i += 1
    b = bytes(out)
    if len(b) < 5 or len(stack) < 1:
        continue
    group = b[0]
    flags = struct.unpack_from("<I", b, 1)[0]
    off = 5
    sid = None
    while off + 3 <= len(b):
        a = b[off]; ln = struct.unpack_from("<H", b, off + 1)[0]
        if a == 0x10 and ln == 2:
            sid = struct.unpack_from("<H", b, off + 3)[0]
        off += 3 + ln
    if sid:
        items[sid] = (group, flags)
pickle.dump(items, open(r"c:\OTServer\OtServer\scripts\seasonal\otb_meta.pkl", "wb"))
print(len(items))
def show(i):
    g, f = items.get(i, (None, 0))
    print(i, "group", g, [n for k, n in enumerate(FLAGS) if f & (1 << k)])
for i in [670,6580,4737,9043,724,2105,7171,7172,7173,6502,6503,6513,6514,6517,6518,6506,6510,6511,8705,8706,6576,6572,486,6501,1479,1480,2688,6278,6279,2111,2102,2104,1209,1210]:
    show(i)
