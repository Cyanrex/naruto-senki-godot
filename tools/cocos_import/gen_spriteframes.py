"""
Phase C: build Godot SpriteFrames .tres from the unit XML action data,
referencing AtlasTextures on the repacked atlases.
"""
import os, re, json, xml.etree.ElementTree as ET

COCOS = r"C:\Users\LRX\Documents\NarutoSenki-V2-master\projects\NarutoSenki\Resources"
GODOT = r"C:\Users\LRX\Documents\naruto-senki"
ATLAS_DIR = os.path.join(GODOT, "assets", "atlas")
OUT_DIR = os.path.join(GODOT, "assets", "sprites")

def res_path(p):
    return "res://" + os.path.relpath(p, GODOT).replace("\\", "/")

frame_map = {}
collisions = 0
frame_files = []
for root, _, files in os.walk(ATLAS_DIR):
    for fn in files:
        if fn.endswith(".frames.json"):
            frame_files.append(os.path.join(root, fn))
for path in sorted(frame_files):
    data = json.load(open(path, encoding="utf-8"))
    png = path.replace(".frames.json", ".png")
    rp = res_path(png)
    for name, r in data["frames"].items():
        if name in frame_map:
            collisions += 1
            continue
        frame_map[name] = (rp, r)
print("frame map:", len(frame_map), "collisions skipped:", collisions)

def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')

def build_tres(actions):
    """actions: list of (actionName, [frameName...]) -> .tres text"""
    used_textures = []
    for _, frames in actions:
        for f in frames:
            if f in frame_map:
                rp = frame_map[f][0]
                if rp not in used_textures:
                    used_textures.append(rp)

    ext_ids = {}
    for i, rp in enumerate(used_textures, 1):
        ext_ids[rp] = str(i)

    lines = []
    sub_text = []
    sub_id = 0
    anim_blocks = []
    for name, frames in actions:
        entries = []
        for f in frames:
            if f not in frame_map:
                continue
            rp, r = frame_map[f]
            sub_id += 1
            sid = "AtlasTexture_%d" % sub_id
            sub_text.append('[sub_resource type="AtlasTexture" id="%s"]\natlas = ExtResource("%s")\nregion = Rect2(%d, %d, %d, %d)\n'
                            % (sid, ext_ids[rp], r[0], r[1], r[2], r[3]))
            entries.append('{\n"duration": 1.0,\n"texture": SubResource("%s")\n}' % sid)
        if not entries:
            continue
        loop = name in ("Idle", "Walk")
        speed = 5.0 if name == "Idle" else 10.0
        anim_blocks.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}'
                           % (", ".join(entries), "true" if loop else "false", esc(name), speed))

    n_ext = len(used_textures)
    n_sub = sub_id
    lines.append('[gd_resource type="SpriteFrames" load_steps=%d format=3]' % (n_ext + n_sub + 1))
    lines.append("")
    for rp, i in ext_ids.items():
        lines.append('[ext_resource type="Texture2D" path="%s" id="%s"]' % (rp, i))
    if used_textures:
        lines.append("")
    lines.extend(sub_text)
    lines.append("[resource]")
    lines.append("animations = [" + ", ".join(anim_blocks) + "]")
    return "\n".join(lines) + "\n"

SPC_NAMES = {17: "skill10", 18: "skill11", 19: "skill12"}

def parse_actions(xml_path):
    tree = ET.parse(xml_path)
    root = tree.getroot()
    actions = []
    for i, action in enumerate(root.findall("action")):
        name = action.get("name")
        if i in SPC_NAMES and name == "skill10":
            name = SPC_NAMES[i]
        frames = []
        for frame in action.findall("frame"):
            for child in frame:
                if child.tag == "f":
                    frames.append((child.text or "").strip())
        if frames:
            actions.append((name, frames))
    return actions

def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    xmls = []
    for root, _, files in os.walk(os.path.join(COCOS, "Unit")):
        for fn in files:
            if fn.endswith(".xml"):
                xmls.append(os.path.join(root, fn))
    written = 0
    skipped = 0
    missing = set()
    for x in xmls:
        rel = os.path.relpath(x, COCOS)
        try:
            actions = parse_actions(x)
        except Exception as ex:
            print("parse error", rel, ex)
            continue
        if not actions:
            skipped += 1
            continue
        for _, frames in actions:
            for f in frames:
                if f not in frame_map:
                    missing.add(f)
        text = build_tres(actions)
        out = os.path.join(OUT_DIR, os.path.splitext(rel)[0] + ".tres")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "w", encoding="utf-8").write(text)
        written += 1
    print("spriteframes written:", written, "skipped(no frames):", skipped)
    print("missing frames not in any atlas:", len(missing))
    for m in list(missing)[:20]:
        print("  missing:", m)

if __name__ == "__main__":
    main()
