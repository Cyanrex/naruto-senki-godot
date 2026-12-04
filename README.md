# Naruto Senki — Godot 4 port

A fan-made, non-commercial remake of **Naruto Senki** (Cysenki / Cocos2d-x) rebuilt in
**Godot 4.7**. Not maintained anymore.

## Requirements

- **Godot 4.7** (standard build; .NET not required)
- Desktop uses the *Forward Plus* renderer; mobile uses *GL Compatibility*.

## Running

Open the project folder in Godot and press **F5**, or from a terminal:

```sh
godot --path . --editor     # open the editor
godot --path .              # run the game
```

The main scene is `res://scenes/start_menu.tscn`.

## Project layout

```
assets/    atlases, SpriteFrames, audio, fonts, maps, unit data (.tres/.json)
scenes/    battle, start menu, character select, settings, credits, ...
scripts/
  battle/  combat state machine, AI, HUD, per-hero overrides
  data/    save profile, audio manager, string tables, static game tables
  ui/      menus, layers, screens
tools/     asset pipeline and in-editor maintenance scripts (not shipped)
addons/    YATI — Tiled map importer (editor plugin)
```

## Exporting

`export_presets.cfg` contains two presets:

- **Windows Desktop** → `build/windows/NarutoSenki.exe`
- **Android** → `../NarutoSenkiCy.apk`, package id `cy.narutosenki.game`

Both presets exclude `build/`, `tools/`, `addons/YATI/`, `.idea/`, `.git/` and `*.md`
from the exported package.

The Android keystore is **not** stored in this repository — configure it in
*Editor → Export → Android* on the machine that builds the release.

### Building it yourself

You do **not** need anyone else's keystore. No signing material is committed here.

- **Desktop:** nothing to sign.
- **Android debug build:** works with zero setup. Godot generates a debug
  keystore on first export at `%APPDATA%\Godot\keystores\debug.keystore`
  (store/key password `yourpassword`).
- **Android release build:** generate your own keystore and point the preset at
  it, or tick *Use Debug Keystore* in the export dialog.

Every machine generates its own debug key, so an APK you build locally is signed
differently from the one on the Releases page. Android will refuse to update over
it (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) — uninstall the old copy first.


## Credits & legal

This is an individual, independent **fan game** made strictly for non-commercial use.
All characters, images, music and designs belong to their respective owners —
**Bandai Namco** and **Masashi Kishimoto**. No copyright infringement is intended.

Unofficial engine additions are credited to **Zakume** and **RE (Real-RE)**.
The project was ported from the Cocos2d-x source tree using the converters in
`tools/cocos_import/`.

`addons/YATI` is third-party (Roland Helmerichs) and retains its own authorship.
