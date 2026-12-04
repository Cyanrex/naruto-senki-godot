"""
Cocos2d-x (NarutoSenki) -> Godot 4 asset converter.

Phase A/B: decode every .pvr.ccz / .png atlas, un-rotate and un-trim every
TexturePacker frame, repack into clean (non-rotated, untrimmed) atlases, and
write them into the Godot project together with a frame-map JSON per atlas.

Un-trim placement formula (works for format 2 and 3):
    sx = (W - sw) / 2 + ox
    sy = (H - sh) / 2 - oy
where (W,H)=sourceSize, (sw,sh)=trimmed size, (ox,oy)=offset (cocos y-up).
Rotated frames occupy the swapped rect (x, y, h, w) and are transposed back.
"""
import os, re, zlib, struct, json, plistlib
import numpy as np
from PIL import Image

COCOS = r"C:\Users\LRX\Documents\NarutoSenki-V2-master\projects\NarutoSenki\Resources"
GODOT = r"C:\Users\LRX\Documents\naruto-senki"
OUT_ATLAS = os.path.join(GODOT, "assets", "atlas")
PAD = 2
MAX_W = 4096

def nums(s):
    return [int(round(float(x))) for x in re.findall(r"-?\d+(?:\.\d+)?", s)]

def decompress_ccz(path):
    raw = open(path, "rb").read()
    if raw[:4] != b"CCZ!":
        raise ValueError("not CCZ")
    return zlib.decompress(raw[16:])

def pvr_to_image(path):
    d = decompress_ccz(path)
    if struct.unpack("<I", d[44:48])[0] != 0x21525650:
        raise ValueError("only PVR v2 supported: " + path)
    height = struct.unpack("<I", d[4:8])[0]
    width = struct.unpack("<I", d[8:12])[0]
    off = struct.unpack("<I", d[0:4])[0]
    bpp = struct.unpack("<I", d[24:28])[0]
    rmask, gmask, bmask, amask = struct.unpack("<IIII", d[28:44])
    nch = bpp // 8
    buf = np.frombuffer(d, dtype=np.uint8, count=width * height * nch, offset=off)
    if nch == 2:
        px = buf[0::2].astype(np.uint32) | (buf[1::2].astype(np.uint32) << 8)
    else:
        px = (buf[0::4].astype(np.uint32) | (buf[1::4].astype(np.uint32) << 8)
              | (buf[2::4].astype(np.uint32) << 16) | (buf[3::4].astype(np.uint32) << 24))
    def chan(m):
        if m == 0:
            return np.full(px.shape, 255, np.uint8)
        sh = (m & -m).bit_length() - 1
        return ((((px & m) >> sh) * 255) // (m >> sh)).astype(np.uint8)
    r, g, b, a = chan(rmask), chan(gmask), chan(bmask), chan(amask)
    af = a.astype(np.float32)
    nz = af > 0
    def un(v):
        return np.where(nz, np.minimum(255, v.astype(np.float32) * 255.0 / np.maximum(af, 1)), 0).astype(np.uint8)
    arr = np.stack([un(r), un(g), un(b), a], -1).reshape(height, width, 4)
    return Image.fromarray(arr, "RGBA")

def load_plist(path):
    raw = open(path, "rb").read()
    stripped = raw.lstrip(b"\xef\xbb\xbf \t\r\n")
    if not stripped.startswith(b"<?xml"):
        stripped = b'<?xml version="1.0" encoding="UTF-8"?>\n' + stripped
    return plistlib.loads(stripped)

def resolve_texture(plist_path, meta):
    name = meta.get("textureFileName") or meta.get("realTextureFileName")
    if not name:
        return None
    cand = os.path.join(os.path.dirname(plist_path), name)
    tries = [cand, cand.replace("..", "."), cand.replace(".pvr.ccz", ".png"), cand.replace(".png", ".pvr.ccz")]
    for t in tries:
        if os.path.exists(t):
            return t
    return None

def frame_fields(e):
    """Normalize a format-2/3 frame entry to (x,y,w,h,rotated,W,H,ox,oy)."""
    if "frame" in e:
        x, y, w, h = nums(e["frame"])
        rot = bool(e.get("rotated"))
        W, H = nums(e["sourceSize"])[:2]
        ox, oy = nums(e.get("offset", "{0,0}"))[:2]
    else:
        x, y, w, h = nums(e["textureRect"])
        rot = bool(e.get("textureRotated"))
        W, H = nums(e["spriteSourceSize"])[:2]
        ox, oy = nums(e["spriteOffset"])
    sw, sh = w, h
    return x, y, sw, sh, rot, W, H, ox, oy

def extract_frame(atlas, e):
    x, y, sw, sh, rot, W, H, ox, oy = frame_fields(e)
    if sw <= 0 or sh <= 0 or W <= 0 or H <= 0:
        return None
    if rot:
        stored = atlas.crop((x, y, x + sh, y + sw)).transpose(Image.Transpose.ROTATE_90)
    else:
        stored = atlas.crop((x, y, x + sw, y + sh))
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sx = (W - sw) // 2 + ox
    sy = (H - sh) // 2 - oy
    canvas.alpha_composite(stored, (sx, sy))
    return canvas

def pack(frames):
    """frames: list of (name, PIL.Image) -> (atlas_image, {name: (x,y,w,h)})"""
    items = sorted(frames, key=lambda kv: kv[1].height, reverse=True)
    placed = []
    x = PAD
    y = PAD
    shelf_h = 0
    for name, im in items:
        w, h = im.size
        if x + w + PAD > MAX_W:
            x = PAD
            y += shelf_h + PAD
            shelf_h = 0
        placed.append((name, im, x, y))
        x += w + PAD
        if h > shelf_h:
            shelf_h = h
    total_h = y + shelf_h + PAD
    max_right = max((px + im.width for _, im, px, _ in placed), default=1) + PAD
    atlas_w = 1
    while atlas_w < max_right:
        atlas_w *= 2
    atlas_h = 1
    while atlas_h < total_h:
        atlas_h *= 2
    atlas = Image.new("RGBA", (atlas_w, atlas_h), (0, 0, 0, 0))
    rects = {}
    for name, im, px, py in placed:
        atlas.alpha_composite(im, (px, py))
        rects[name] = [px, py, im.width, im.height]
    return atlas, rects

def main():
    plists = []
    for root, _, files in os.walk(COCOS):
        for fn in files:
            if fn.endswith(".plist"):
                plists.append(os.path.join(root, fn))
    print("plists:", len(plists))

    tex_cache = {}
    total_frames = 0
    written = 0
    errors = []
    for p in plists:
        rel = os.path.relpath(p, COCOS)
        try:
            pl = load_plist(p)
        except Exception as ex:
            errors.append((rel, "plist:" + str(ex)))
            continue
        texpath = resolve_texture(p, pl.get("metadata", {}))
        if not texpath:
            errors.append((rel, "no texture"))
            continue
        if texpath not in tex_cache:
            tex_cache[texpath] = pvr_to_image(texpath) if texpath.endswith(".pvr.ccz") else Image.open(texpath).convert("RGBA")
        atlas_src = tex_cache[texpath]

        frames = []
        for name, e in pl.get("frames", {}).items():
            try:
                im = extract_frame(atlas_src, e)
            except Exception as ex:
                errors.append((rel + " :: " + str(name), str(ex)))
                continue
            if im is not None:
                frames.append((name, im))
        if not frames:
            continue
        packed, rects = pack(frames)
        out_png = os.path.join(OUT_ATLAS, os.path.splitext(rel)[0] + ".png")
        os.makedirs(os.path.dirname(out_png), exist_ok=True)
        packed.save(out_png)
        meta = {"source": rel.replace("\\", "/"), "texture": os.path.basename(texpath),
                "atlas": [packed.width, packed.height],
                "frames": {k: v for k, v in rects.items()}}
        with open(os.path.splitext(out_png)[0] + ".frames.json", "w", encoding="utf-8") as f:
            json.dump(meta, f)
        written += 1
        total_frames += len(rects)

    print("atlases written:", written, "frames:", total_frames)
    print("errors:", len(errors))
    for e in errors[:20]:
        print("  ", e)

if __name__ == "__main__":
    main()
