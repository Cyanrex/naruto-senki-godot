"""
Alpha audit for the Cocos -> Godot atlas import (see convert_atlases.py).

convert_atlases.py *assumes* every .pvr.ccz texture is premultiplied and
un-premultiplies it (straight alpha out, which is what Godot's default canvas
blend wants); PNG textures are taken verbatim.

This script checks that assumption per source texture by decoding the raw
(pre-conversion) pixels and looking at the semi-transparent population:

  * premultiplied art obeys rgb <= a for (almost) every pixel, so the ratio
    max(rgb)/a stays <= ~1 and *falls* as alpha drops.
  * straight-alpha art lets rgb exceed a, so a sizeable fraction of
    semi-transparent pixels has rgb > a + tolerance.

It also inspects the *converted* atlases for the two visible failure modes:
dark fringes (premultiplied source that was NOT un-premultiplied) and clipped
over-bright edges (straight source that WAS wrongly un-premultiplied).

Run:  uv run --python 3.12 --with pillow --with numpy python tools/cocos_import/audit_alpha.py
"""
import os
import sys
import struct
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import convert_atlases as C

TOL = 8
SEMI_LO = 1
SEMI_HI = 254


def raw_pvr_to_image(path):
    """Same decode as convert_atlases.pvr_to_image but WITHOUT un-premultiply."""
    d = C.decompress_ccz(path)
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
    return np.stack([r, g, b, a], -1).reshape(height, width, 4)


def classify(rgba):
    """Return (verdict, stats) for one raw RGBA array."""
    a = rgba[..., 3].astype(np.int16)
    mx = rgba[..., :3].max(axis=-1).astype(np.int16)
    semi = (a >= SEMI_LO) & (a <= SEMI_HI)
    n_semi = int(semi.sum())
    total = int(a.size)
    if n_semi == 0:
        return "opaque", {"semi": 0, "total": total}
    excess = (mx[semi] - a[semi])
    frac_excess = float((excess > TOL).mean())
    ratio = float((mx[semi].astype(np.float32) / a[semi]).mean())
    if frac_excess > 0.05:
        verdict = "STRAIGHT"
    else:
        verdict = "premultiplied"
    return verdict, {"semi": n_semi, "total": total, "frac_excess": frac_excess,
                     "mean_ratio": ratio}


def atlas_edge_stats(path):
    im = Image.open(path).convert("RGBA")
    arr = np.asarray(im).astype(np.int16)
    a = arr[..., 3]
    mx = arr[..., :3].max(axis=-1)
    semi = (a >= SEMI_LO) & (a <= SEMI_HI)
    n_semi = int(semi.sum())
    stats = {"semi": n_semi, "total": int(a.size)}
    if n_semi:
        stats["mean_ratio"] = float((mx[semi].astype(np.float32) / a[semi]).mean())
        stats["dark_fringe"] = float((mx[semi] < a[semi] * 0.5).mean())
        stats["clipped"] = float(((mx[semi] >= 254) & (a[semi] < 128)).mean())
    near = (a >= 1) & (a <= 7)
    if int(near.sum()):
        stats["near_clear_colored"] = float((mx[near] > 25).mean())
    return stats


def main():
    source_dir = C.COCOS
    if not os.path.isdir(source_dir):
        print("source dir not found:", source_dir)
        return 1

    plists = []
    for root, _, files in os.walk(source_dir):
        for fn in files:
            if fn.endswith(".plist"):
                plists.append(os.path.join(root, fn))

    seen = {}
    opaque = []
    pvr_premul, pvr_straight = [], []
    png_straight, png_premul = [], []
    for p in plists:
        rel = os.path.relpath(p, source_dir)
        try:
            pl = C.load_plist(p)
        except Exception as ex:
            print("plist error", rel, ex)
            continue
        tex = C.resolve_texture(p, pl.get("metadata", {}))
        if not tex or tex in seen:
            continue
        try:
            if tex.endswith(".pvr.ccz"):
                rgba = raw_pvr_to_image(tex)
                kind = "pvr"
            else:
                rgba = np.asarray(Image.open(tex).convert("RGBA")).astype(np.int16)
                kind = "png"
        except Exception as ex:
            print("decode error", tex, ex)
            continue
        verdict, st = classify(rgba)
        seen[tex] = (kind, verdict, st, rel)
        entry = (rel, tex, kind, st)
        if st.get("semi", 0) == 0:
            opaque.append(entry)
        elif verdict == "STRAIGHT":
            (pvr_straight if kind == "pvr" else png_straight).append(entry)
        else:
            (pvr_premul if kind == "pvr" else png_premul).append(entry)

    print("=" * 78)
    print("SOURCE TEXTURES:", len(seen))
    print("  opaque (no semi-transparent pixels, alpha assumption irrelevant):",
          len(opaque))
    print("  PVR premultiplied (correct for un-premultiply):", len(pvr_premul))
    print("  PVR straight     (would be WRONGLY un-premultiplied):", len(pvr_straight))
    print("  PNG straight     (correct for verbatim copy):", len(png_straight))
    print("  PNG premultiplied(WRONGLY copied -> dark fringe):", len(png_premul))
    print()
    if pvr_straight:
        print("!! PVR flagged STRAIGHT (converter un-premultiplies these):")
        for rel, tex, kind, st in sorted(pvr_straight):
            print("   %-45s frac_excess=%.3f mean_ratio=%.2f semi=%d"
                  % (rel, st["frac_excess"], st["mean_ratio"], st["semi"]))
    if png_premul:
        print("!! PNG flagged PREMULTIPLIED (converter copies verbatim):")
        for rel, tex, kind, st in sorted(png_premul):
            print("   %-45s frac_excess=%.3f mean_ratio=%.2f semi=%d"
                  % (rel, st["frac_excess"], st["mean_ratio"], st["semi"]))
    print()
    print("lowest mean_ratio PNG sources (premultiplied look-alikes, inspect):")
    png_ranked = sorted(png_straight + png_premul,
                        key=lambda e: e[3]["mean_ratio"])
    for rel, tex, kind, st in png_ranked[:10]:
        print("   %-45s frac_excess=%.3f mean_ratio=%.2f semi=%d"
              % (rel, st["frac_excess"], st["mean_ratio"], st["semi"]))

    atlas_dir = C.OUT_ATLAS
    worst = []
    n_checked = 0
    for root, _, files in os.walk(atlas_dir):
        for fn in files:
            if not fn.endswith(".frames.json"):
                continue
            png = os.path.join(root, fn[:-len(".frames.json")] + ".png")
            if not os.path.exists(png):
                continue
            n_checked += 1
            try:
                st = atlas_edge_stats(png)
            except Exception:
                continue
            if st.get("semi"):
                worst.append((st.get("dark_fringe", 0.0),
                              st.get("clipped", 0.0),
                              st.get("near_clear_colored", 0.0),
                              st.get("mean_ratio", 0.0),
                              os.path.relpath(png, atlas_dir)))
    worst.sort(reverse=True)
    print()
    print("CONVERTED ATLASES checked:", n_checked)
    print("worst dark-fringe atlases (frac of semi pixels with max(rgb) < a/2):")
    for df, cl, nc, mr, name in worst[:12]:
        print("   %-46s dark=%.3f clipped=%.3f near_clear=%.3f ratio=%.2f"
              % (name, df, cl, nc, mr))
    return 0


if __name__ == "__main__":
    sys.exit(main())
