"""
Build the dedicated All-vs-All map: a 2x-wide (192x10 tiles, 6144x320 px) copy
of map 1 with six towers per side.

The game loads a map either from the YATI-imported `.tmx` scene or, when no
`.tmx` exists, from the pre-composited layer PNGs + object JSON in
`assets/maps/generated/`.  This script produces the latter (`6_floor.png`,
`6_tree.png`, `6.json`) from a stretched copy of map 1, and writes the source
`tools/long_map_6.tmx` for reference/regeneration.  No `.tmx` is left in
`assets/maps/`, so `Battle._map_scene()` returns null and the PNG path is used.
"""
import base64, gzip, struct, json, os, re
import xml.etree.ElementTree as ET
from PIL import Image

GODOT = r"C:\Users\LRX\Documents\naruto-senki"
MAPS = os.path.join(GODOT, "assets", "maps")
OUT = os.path.join(MAPS, "generated")
TOOLS = os.path.join(GODOT, "tools")
SRC = os.path.join(MAPS, "1.tmx")
DST_TMX = os.path.join(TOOLS, "long_map_6.tmx")

FLIP_H = 0x80000000
FLIP_V = 0x40000000
FLIP_D = 0x20000000
GID_MASK = 0x1FFFFFFF

NEW_W = 192
H = 10
TW = TH = 32


def safe(name):
    return re.sub(r"[^A-Za-z0-9_.-]", "_", name)


def decode_data(data):
    raw = "".join(data.itertext()).strip()
    b = base64.b64decode(raw)
    comp = data.get("compression")
    if comp == "gzip":
        b = gzip.decompress(b)
    elif comp == "zlib":
        b = zlib.decompress(b)
    n = len(b) // 4
    return list(struct.unpack("<%dI" % n, b[:n * 4]))


def encode_data(vals):
    b = struct.pack("<%dI" % len(vals), *vals)
    return base64.b64encode(gzip.compress(b)).decode("ascii")


def stretch_row(row, src_w, new_w):
    return [row[int(j * src_w / new_w)] for j in range(new_w)]


def build_towers():
    k_left = [160, 688, 1216, 1744, 2272, 2800]
    k_names = ["KonohaCenter", "KonohaTower1", "KonohaTower2",
               "KonohaTower3", "KonohaTower4", "KonohaTower5"]
    map_w = NEW_W * TW
    a_left = [map_w - x - 96 for x in k_left]
    a_names = ["AkatsukiCenter", "AkatsukiTower1", "AkatsukiTower2",
               "AkatsukiTower3", "AkatsukiTower4", "AkatsukiTower5"]
    objs = []
    for x, n in zip(k_left, k_names):
        objs.append((n, float(x), 160.0, 96.0, 128.0))
    for x, n in zip(a_left, a_names):
        objs.append((n, float(x), 160.0, 96.0, 128.0))
    return objs


def build_spawns():
    map_w = NEW_W * TW
    pts = [
        ("SpawnPoint01", 352.0, 160.0), ("SpawnPoint02", 352.0, 256.0),
        ("SpawnPoint03", 304.0, 208.0),
        ("SpawnPoint04", map_w - 352.0, 160.0), ("SpawnPoint05", map_w - 352.0, 256.0),
        ("SpawnPoint06", map_w - 304.0, 208.0),
    ]
    return [(n, x, y, 32.0, 32.0) for (n, x, y) in pts]


def main():
    os.makedirs(OUT, exist_ok=True)
    src_root = ET.parse(SRC).getroot()
    src_w = int(src_root.get("width"))
    assert int(src_root.get("height")) == H

    layers = []
    for layer in src_root.findall("layer"):
        vals = decode_data(layer.find("data"))
        out = []
        for y in range(H):
            row = vals[y * src_w:(y + 1) * src_w]
            out.extend(stretch_row(row, src_w, NEW_W))
        layers.append((layer.get("name"), out))

    root = ET.Element("map", {
        "version": "1.5", "tiledversion": "1.7.2", "orientation": "orthogonal",
        "renderorder": "right-down", "width": str(NEW_W), "height": str(H),
        "tilewidth": str(TW), "tileheight": str(TH), "infinite": "0",
        "nextlayerid": str(len(layers) + 3), "nextobjectid": "40",
    })
    ts = ET.SubElement(root, "tileset", {
        "firstgid": "1", "name": "tile", "tilewidth": str(TW),
        "tileheight": str(TH), "tilecount": "1024", "columns": "32"})
    ET.SubElement(ts, "image", {"source": "tile1.png", "width": "1024", "height": "1024"})
    for i, (name, vals) in enumerate(layers):
        el = ET.SubElement(root, "layer", {
            "id": str(i + 1), "name": name, "width": str(NEW_W), "height": str(H)})
        d = ET.SubElement(el, "data", {"encoding": "base64", "compression": "gzip"})
        d.text = encode_data(vals)
    og = ET.SubElement(root, "objectgroup", {"id": "4", "name": "object"})
    for i, (n, x, y, w, h) in enumerate(build_spawns()):
        ET.SubElement(og, "object", {
            "id": str(i + 1), "name": n, "x": str(x), "y": str(y),
            "width": str(w), "height": str(h)})
    mg = ET.SubElement(root, "objectgroup", {"id": "5", "name": "meta"})
    for i, (n, x, y, w, h) in enumerate(build_towers()):
        ob = ET.SubElement(mg, "object", {
            "id": str(i + 20), "name": n, "x": str(x), "y": str(y),
            "width": str(w), "height": str(h)})
        props = ET.SubElement(ob, "properties")
        ET.SubElement(props, "property", {"name": "Collidable", "value": "true"})
    ET.indent(root, space=" ")
    ET.ElementTree(root).write(DST_TMX, encoding="UTF-8", xml_declaration=True)

    tile = Image.open(os.path.join(MAPS, "tile1.png")).convert("RGBA")
    columns = 32
    for name, gids in layers:
        layer = Image.new("RGBA", (NEW_W * TW, H * TH), (0, 0, 0, 0))
        for i, gid in enumerate(gids):
            base = gid & GID_MASK
            if base == 0:
                continue
            local = base - 1
            cx = local % columns
            cy = local // columns
            t = tile.crop((cx * TW, cy * TH, cx * TW + TW, cy * TH + TH))
            if gid & FLIP_H:
                t = t.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            if gid & FLIP_V:
                t = t.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
            if gid & FLIP_D:
                t = t.transpose(Image.Transpose.ROTATE_90)
            layer.alpha_composite(t, ((i % NEW_W) * TW, (i // NEW_W) * TH))
        layer.save(os.path.join(OUT, "6_%s.png" % safe(name)))

    meta = {
        "source": "long_map_6.tmx",
        "width": NEW_W, "height": H, "tilewidth": TW, "tileheight": TH,
        "layers": [{"name": n, "count": len(g)} for n, g in layers],
        "tilesets": [{"firstgid": 1, "tw": TW, "th": TH, "src": "tile1.png",
                      "iw": 1024, "ih": 1024, "columns": columns}],
        "objects": {
            "object": [{"name": n, "x": x, "y": y, "width": w, "height": h}
                       for (n, x, y, w, h) in build_spawns()],
            "meta": [{"name": n, "x": x, "y": y, "width": w, "height": h}
                     for (n, x, y, w, h) in build_towers()],
        },
    }
    with open(os.path.join(OUT, "6.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=1)
    print("wrote", DST_TMX)
    print("wrote", os.path.join(OUT, "6.json"), "towers:", len(build_towers()))
    print("map", NEW_W, "x", H, "tiles =", NEW_W * TW, "x", H * TH, "px")


if __name__ == "__main__":
    main()
