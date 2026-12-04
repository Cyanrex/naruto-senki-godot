"""
Phase 3: convert unit/skill/monster XML (+ strings + audio manifest) into
Godot data resources.

Each unit -> assets/data/units/<rel>.json with:
  { "id", "source", "actions": [ { "name", "data": {..}, "steps": [
        {"kind":"frame","frame":"Kakashi_Idle_01"},
        {"kind":"event","type":"setDelay","value":"10"} ] } ] }

The ordered `steps` preserve the original frame/event interleaving that the
C++ createAnimation() consumes, so they can drive an AnimationPlayer with
frame + method tracks.
"""
import os, sys, re, json, csv
import xml.etree.ElementTree as ET

COCOS = r"C:\Users\LRX\Documents\NarutoSenki-V2-master\projects\NarutoSenki\Resources"
GODOT = r"C:\Users\LRX\Documents\naruto-senki"
OUT_UNITS = os.path.join(GODOT, "assets", "data", "units")
OUT_DATA = os.path.join(GODOT, "assets", "data")

SPC_NAMES = {17: "skill10", 18: "skill11", 19: "skill12"}

def parse_unit(path):
    root = ET.parse(path).getroot()
    actions = []
    for i, a in enumerate(root.findall("action")):
        name = a.get("name")
        if i in SPC_NAMES and name == "skill10":
            name = SPC_NAMES[i]
        data = {}
        for d in a.findall("data"):
            for el in d:
                key = el.get("type") or el.tag
                data[key] = (el.text or "").strip()
        steps = []
        for fr in a.findall("frame"):
            for el in fr:
                if el.tag == "f":
                    steps.append({"kind": "frame", "frame": (el.text or "").strip()})
                elif el.tag == "e":
                    steps.append({"kind": "event", "type": el.get("type"), "value": (el.text or "").strip()})
        actions.append({"name": name, "data": data, "steps": steps})
    return actions

def convert_units():
    written = 0
    for root, _, files in os.walk(os.path.join(COCOS, "Unit")):
        for fn in files:
            if not fn.endswith(".xml"):
                continue
            p = os.path.join(root, fn)
            rel = os.path.relpath(p, COCOS)
            try:
                actions = parse_unit(p)
            except Exception as e:
                print("ERR", rel, e)
                continue
            if not actions:
                continue
            unit_id = os.path.splitext(fn)[0]
            obj = {"id": unit_id, "source": rel.replace("\\", "/"), "actions": actions}
            out = os.path.join(OUT_UNITS, os.path.splitext(rel)[0] + ".json")
            os.makedirs(os.path.dirname(out), exist_ok=True)
            with open(out, "w", encoding="utf-8") as f:
                json.dump(obj, f, ensure_ascii=False, indent=1)
            written += 1
    print("unit json written:", written)

STRINGS_EN = {
    "UpdateNotice": "Notice updated",
    "Failed": "Failed",
    "Successed": "Success",
    "ComingSoon": "Coming soon",
    "LimitedChar": "That character cannot be selected",
    "Notice": "Naruto Senki has officially returned and is currently being "
              "redeveloped by ZxAkito. For more information, please click the "
              "news button.",
    "ServerMainten": "The server is under maintenance, please try again later",
}

def convert_strings():
    p = os.path.join(COCOS, "Config", "strings.xml")
    root = ET.parse(p).getroot()
    out = {}
    key = None
    for child in root:
        if child.tag == "key":
            key = (child.text or "").strip()
        elif child.tag == "string" and key is not None:
            out[key] = child.text or ""
            key = None
    path = os.path.join(OUT_DATA, "strings.csv")
    with open(path, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["keys", "en", "zh"])
        for k, v in out.items():
            w.writerow([k, STRINGS_EN.get(k, v), v])
    print("strings:", len(out))

def convert_audio_manifest():
    p = os.path.join(COCOS, "Audio", "list.xml")
    root = ET.parse(p).getroot()
    groups = {}
    for path in root.findall("path"):
        src = path.get("src")
        groups.setdefault(src, []).append((path.text or "").strip().replace("\\", "/"))
    with open(os.path.join(OUT_DATA, "audio_manifest.json"), "w", encoding="utf-8") as f:
        json.dump(groups, f, ensure_ascii=False, indent=1)
    print("audio manifest groups:", len(groups))

def main():
    os.makedirs(OUT_UNITS, exist_ok=True)
    os.makedirs(OUT_DATA, exist_ok=True)
    convert_units()
    convert_strings()
    convert_audio_manifest()

if __name__ == "__main__":
    main()
