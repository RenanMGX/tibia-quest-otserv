import pickle, re, collections, xml.etree.ElementTree as ET, sys

d = pickle.load(open(r"c:\OTServer\OtServer\scripts\seasonal\city_tiles.pkl", "rb"))
root = ET.parse(r"c:\OTServer\OtServer\server\data\items\items.xml").getroot()
names = {}
types = {}
for it in root.iter("item"):
    n = it.get("name", "")
    t = None
    for a in it.findall("attribute"):
        if a.get("key") == "type":
            t = a.get("value")
    if it.get("id"):
        ids = [int(it.get("id"))]
    elif it.get("fromid"):
        ids = range(int(it.get("fromid")), int(it.get("toid")) + 1)
    else:
        continue
    for i in ids:
        names[i] = n
        types[i] = t
pickle.dump((names, types), open(r"c:\OTServer\OtServer\scripts\seasonal\items_meta.pkl", "wb"))

city = sys.argv[1]
tiles = d["tiles"][city]
ground = collections.Counter()
for k, v in tiles.items():
    if v["items"]:
        ground[v["items"][0]] += 1
print(city, "tiles", len(tiles))
for gid, c in ground.most_common(25):
    print(gid, names.get(gid), c)
door = collections.Counter()
for k, v in tiles.items():
    for i in v["items"]:
        if types.get(i) == "door":
            door[i] += 1
print("doors", sum(door.values()))
