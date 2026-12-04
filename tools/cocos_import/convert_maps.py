"""
Convert Cocos Tiled .tmx maps (embedded tileset, gzip+base64 layers) into
Godot-ready assets: one composited PNG per tile layer + a JSON of the
object groups (spawn points, tower/meta markers, ...).

Godot 4 has no built-in .tmx importer, so this avoids a third-party addon.
"""
import os, sys, re, json, base64, gzip, zlib, struct
import xml.etree.ElementTree as ET
from PIL import Image

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass

def safe(name):
    return re.sub(r"[^A-Za-z0-9_.-]", "_", name)

GODOT = r"C:\Users\LRX\Documents\naruto-senki"
MAPS = os.path.join(GODOT, "assets", "maps")
OUT = os.path.join(MAPS, "generated")

FLIP_H = 0x80000000
FLIP_V = 0x40000000
FLIP_D = 0x20000000
GID_MASK = 0x1FFFFFFF

def decode_data(data):
    enc = data.get("encoding")
    comp = data.get("compression")
    raw = "".join(data.itertext()).strip()
    b = base64.b64decode(raw)
    if comp == "gzip":
        b = gzip.decompress(b)
    elif comp == "zlib":
        b = zlib.decompress(b)
    elif comp not in (None, ""):
        raise ValueError("unsupported compression " + comp)
    n = len(b) // 4
    return list(struct.unpack("<%dI" % n, b[:n * 4]))

def parse_tmx(path):
    root = ET.parse(path).getroot()
    info = {
        "width": int(root.get("width")), "height": int(root.get("height")),
        "tilewidth": int(root.get("tilewidth")), "tileheight": int(root.get("tileheight")),
        "tilesets": [], "layers": [], "objects": [],
    }
    for ts in root.findall("tileset"):
        img = ts.find("image")
        tw = int(ts.get("tilewidth"))
        th = int(ts.get("tileheight"))
        iw = int(img.get("width"))
        ih = int(img.get("height"))
        cols = int(ts.get("columns")) if ts.get("columns") else iw // tw
        info["tilesets"].append({
            "firstgid": int(ts.get("firstgid")), "tw": tw, "th": th,
            "src": img.get("source"), "iw": iw, "ih": ih, "columns": cols,
        })
    for layer in root.findall("layer"):
        data = layer.find("data")
        info["layers"].append((layer.get("name"), decode_data(data)))
    for og in root.findall("objectgroup"):
        items = []
        for ob in og.findall("object"):
            items.append({
                "name": ob.get("name"),
                "x": float(ob.get("x")), "y": float(ob.get("y")),
                "width": float(ob.get("width", 0)), "height": float(ob.get("height", 0)),
            })
        info["objects"].append((og.get("name"), items))
    return info

def main():
    os.makedirs(OUT, exist_ok=True)
    texcache = {}
    for fn in sorted(os.listdir(MAPS)):
        if not fn.endswith(".tmx"):
            continue
        mp = os.path.join(MAPS, fn)
        info = parse_tmx(mp)
        W, H = info["width"], info["height"]
        tw, th = info["tilewidth"], info["tileheight"]
        tilesets = info["tilesets"]

        for ts in tilesets:
            if ts["src"] not in texcache:
                texcache[ts["src"]] = Image.open(os.path.join(MAPS, ts["src"])).convert("RGBA")

        used = set()
        for name, gids in info["layers"]:
            layer = Image.new("RGBA", (W * tw, H * th), (0, 0, 0, 0))
            for i, gid in enumerate(gids):
                base = gid & GID_MASK
                if base == 0:
                    continue
                used.add(base)
                ts = None
                for cand in tilesets:
                    if base >= cand["firstgid"]:
                        ts = cand
                local = base - ts["firstgid"]
                cx = local % ts["columns"]
                cy = local // ts["columns"]
                tile = texcache[ts["src"]].crop((cx * ts["tw"], cy * ts["th"], cx * ts["tw"] + ts["tw"], cy * ts["th"] + ts["th"]))
                if gid & FLIP_H:
                    tile = tile.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                if gid & FLIP_V:
                    tile = tile.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
                if gid & FLIP_D:
                    tile = tile.transpose(Image.Transpose.ROTATE_90)
                x = (i % W) * tw
                y = (i // W) * th
                layer.alpha_composite(tile, (x, y))
            out = os.path.join(OUT, os.path.splitext(fn)[0] + "_" + safe(name) + ".png")
            layer.save(out)

        meta = {
            "source": fn,
            "width": W, "height": H, "tilewidth": tw, "tileheight": th,
            "layers": [{"name": n, "count": len(g)} for n, g in info["layers"]],
            "tilesets": tilesets,
            "objects": {n: items for n, items in info["objects"]},
        }
        with open(os.path.join(OUT, os.path.splitext(fn)[0] + ".json"), "w", encoding="utf-8") as f:
            json.dump(meta, f, indent=1)
        print(fn, "->", W, "x", H, "layers:", [n for n, _ in info["layers"]],
              "objects:", [n for n, _ in info["objects"]])

if __name__ == "__main__":
    main()
