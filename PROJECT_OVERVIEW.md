# Project Overview — Naruto Senki (Godot 4 Port)

Dokumentasi teknis komprehensif berdasarkan analisis seluruh codebase proyek `naruto-senki-godot`.

---

## 1. Ringkasan Proyek & Tech Stack

- **Nama & Versi Proyek**: `"Naruto senki"` (`config/version="2.1"` di `project.godot`; konstanta versi internal `V1.8` di `GameData` dan `version/name="1.8"` untuk preset Android di `export_presets.cfg`).
- **Engine & Renderer**: **Godot 4.7** (GDScript, tanpa .NET).
  - Desktop menggunakan renderer **Forward Plus** (`d3d12` di Windows).
  - Mobile menggunakan **GL Compatibility** (`etc2_astc` aktif).
  - Physics engine dikonfigurasi ke `Jolt Physics` untuk 3D (meski game sepenuhnya 2D/2.5D).
  - Resolusi viewport `1280x720` (`canvas_items`, aspect `expand`), dengan sistem tata letak UI internal berbasis tinggi virtual `320 px` (`DESIGN_H = 320.0`, `GameData.RES = Vector2(570, 320)`).
- **Plugin / Addon**:
  - **YATI v1.7.1** (`addons/YATI/`, karya Roland Helmerichs) — Editor plugin untuk mengimpor file peta Tiled (`.tmx`) menjadi `PackedScene` Godot, dipadukan dengan `tools/tiled/map_post_process.gd` untuk mengonversi `TileMap` menjadi `TileMapLayer` dan membuang node helper `object`/`meta`.
- **Target Ekspor (`export_presets.cfg`)**:
  - **Windows Desktop** (`x86_64`) → `build/windows/NarutoSenki.exe`
  - **Android** (`cy.narutosenki.game`, `armeabi-v7a` & `arm64-v8a`) → `../NarutoSenkiCy.apk`
- **Genre & Mekanik Utama**:
  - **2D / 2.5D Side-Scrolling Arena Brawler / MOBA** (porting non-komersial dari *Naruto Senki* versi Cocos2d-x V2/Cysenki).
  - Pertarungan tim **Konoha vs Akatsuki** pada arena satu lane dengan kedalaman sumbu-Y (`y_sort_enabled`), disertai wave minion (*Frog*), pertahanan *Tower* & *Center*, *Guardian* penjaga base, sistem level (Lv 1–6) & EXP, Chakra & *Ougi* (Jutsu pamungkas), sistem *Gear/Shop*, serta dukungan kontrol keyboard (`WASD`, `J/U/I/O/K/H/L`, `Esc`) maupun kontrol sentuh (*virtual joystick* & tombol layar).

---

## 2. Struktur Folder & Fungsi Utama

```text
naruto-senki-godot/
├── project.godot               # Konfigurasi engine, autoload, input map, plugin YATI
├── export_presets.cfg          # Konfigurasi ekspor Windows Desktop & Android
├── test_preview.tscn           # Scene uji coba animasi sprite di editor
├── addons/YATI/                # Plugin importer Tiled (.tmx -> PackedScene)
├── scenes/                     # File .tscn (kebanyakan root node kosong yang diisi via skrip)
├── scripts/
│   ├── battle/                 # Logika gameplay battle, AI, HUD, efek, shop, result
│   ├── data/                   # Autoload data global, save/load, audio, lokalisasi, Resource
│   └── ui/                     # Menu, layar pemilihan, loading, pause, pengaturan, fx
├── assets/                     # Atlas PNG+JSON, SpriteFrames, data unit, audio, font, map
└── tools/                      # Skrip Python/GDScript pipeline konversi & audit (tidak diekspor)
```

### Pemetaan Skrip Utama

#### `scenes/`
Semua `.tscn` di folder ini sangat ringan (9–77 baris) karena UI dibangun secara prosedural oleh skripnya masing-masing:
- `start_menu.tscn`, `mode_select.tscn`, `select.tscn`, `skill.tscn`, `load.tscn`, `settings.tscn`, `credits.tscn` — Root `Control` untuk masing-masing layar menu.
- `battle.tscn` — Root `Node2D` arena pertarungan (memuat placeholder `MapFloor/Tree/Tower`, `Player`, `Enemy` + `Camera2D`, `HUD/Result`, dan `BattleHUD`).
- `battle_unit.tscn` — Template `Node2D` (`BattleCharacter` + `AnimatedSprite2D`) untuk spawn unit dinamis (hero tambahan, clone, frog, tower, summon, projectile).

#### `scripts/data/` (Autoload & Data Core)
- `game_data.gd` (`GameData`) — Konstanta global: daftar 36 hero, 11 form, 3 clone, 7 kugutsu, 6 summon, 4 projectile, 77 skill/mon, 9 deskripsi `GEAR_INFO`, `ACTION_FLAGS`, `Z_*`, serta konstanta timing animasi.
- `unit_data.gd` (`UnitData`) — `Resource` kustom (`id`, `source`, `actions: Array[Dictionary]`) penyimpan metadata dan urutan langkah frame/event setiap unit.
- `save_game.gd` (`SaveGame`, **Autoload**) — Menyimpan/memuat `user://savegame.json` (terenkode XOR `0x5A` + Base64): jumlah koin, rekor menang & waktu tercepat per hero kanonik, perhitungan skor/rank (`Defeat`, `C`–`SSS`, `SR`–`SSSR`), pengaturan audio/layar/HUD, serta pintasan `F11` fullscreen.
- `audio_manager.gd` (`AudioManager`, **Autoload**) — Mengelola bus `Music`, `SFX` (pool 16 player), dan `Voice` (pool 4 player); menyediakan fade BGM, preloading grup dari `audio_manifest.json`, dan sinkronisasi volume dengan `SaveGame`.
- `strings.gd` (`Strings`, **Autoload**) — Memuat terjemahan `.translation` (`en`/`zh`) ke `TranslationServer`.

#### `scripts/ui/`
- `game_config.gd` (`GameConfig`, **Autoload**) — Menyimpan state sesi pertandingan lintas scene (`mode`, `player_roster`, `enemy_roster`, `map_id`, `player_group`, `view_name`).
- `screen_fx.gd` (`ScreenFx`, **Autoload**) — `CanvasLayer` tertinggi (layer 128) untuk transisi fade antar-scene (`transition_to_scene`), screen flash, dan camera/node shake.
- `start_menu.gd` — Menu utama dengan carousel 3 item (`Play`, `Credits`, `Exit`), running text notice, tombol Settings/News/Login, serta rotasi ilustrasi karakter.
- `mode_select.gd` — Layar pemilihan 7 mode permainan (`1v1`, `3v3`, `4v4`, `hardcore`, `clone`, `all_vs_all`, `deathmatch`).
- `select_layer.gd` — Grid pemilihan hero 3 halaman (total 36 karakter), penunjukan slot P1/COM & rekan setim, preview potret/nama, serta pemutaran voice intro.
- `skill_layer.gd` & `skill_labels.gd` — Halaman detail karakter: menampilkan rank penguasaan (berdasarkan jumlah menang), tombol preview transformasi form, dan teks penjelasan 5 skill (`SkillLabels`).
- `load_layer.gd` — Layar loading dengan tip acak, animasi karakter berjalan, pre-resolve aset unit via `UnitLoader`, dan `ResourceLoader.load_threaded_request` untuk `battle.tscn`.
- `settings.gd` — Pengaturan volume `BGM`, `Sound`, `Mute`, serta skala tombol HUD (`HudLayout`).
- `credits_layer.gd` — Halaman disclaimer & kredit.
- `pause_layer.gd` — Overlay pause (`CanvasLayer` layer 40) dengan tombol Resume, Control Layout, Skill Size, Back to Menu (beserta dialog konfirmasi), dan toggle `bgm`/`voice`/`preload`.
- `layout_editor.gd` — Editor drag-and-drop in-game untuk memindahkan posisi kontrol virtual di `BattleHUD`.
- `cc_tips.gd` (`CCTips`) — Toast/popup teks singkat di bagian bawah layar.

#### `scripts/battle/`
- `battle.gd` — Manajer utama arena pertarungan: setup peta, spawn skuad/tower/guardian/wave frog, rotasi BGM, sistem poin/kill, kondisi menang/kalah, efek angka damage/koin, dan cut-in Ougi.
- `battle_character.gd` (`BattleCharacter`) — Entitas inti seluruh unit (Hero, Clone, Frog, Tower, Mon, Kugutsu, Kuchiyose, Bullet, Trap); menangani state machine, timeline animasi-event, pergerakan 2.5D, hit detection, kalkulasi damage, level/EXP, gear, status buff/debuff, dan AI unit.
- `battle_overrides.gd` (`BattleOverrides`) — Kumpulan tabel dan logika khusus per-karakter/summon (4.909 baris): AI prioritas tiap hero, aturan transformasi, mekanik *change action*, summon berantai, pasif unik (Lee 8 Gates, Tobi Phasing, Hidan Curse Reflect, Kakuzu Hearts, dll.).
- `unit_loader.gd` (`UnitLoader`) — Resolver dan cache aset `UnitData` + `SpriteFrames` berdasarkan nama unit dan kategori (`KINDS`).
- `ai_director.gd` (`AIDirector`) — Koordinator AI tingkat tim (`attack`, `defend`, `retreat`, `clear_frogs`).
- `game_modes.gd` (`GameModes`) — Definisi parameter 7 mode permainan dan daftar 36 hero.
- `gear_shop.gd` (`GearShop`) — UI toko in-battle untuk membeli maksimal 3 dari 9 gear.
- `hud.gd` (`BattleHUD`) — Seluruh HUD pertempuran (joystick virtual, tombol skill/attack/item/gear, gauge ougi, minimap, kill feed/streak announcer, panel cheat HyperCore).
- `hud_layout.gd` (`HudLayout`) — Penyimpanan & normalisasi koordinat custom layout dan skala tombol ke `SaveGame`.
- `map_loader.gd` (`MapLoader`) — Pembaca JSON metadata peta dan tekstur layer PNG dari `assets/maps/generated/`.
- `effect_defs.gd` & `effect.gd` — Definisi dan node `AnimatedSprite2D` sementara untuk VFX hit dan aura/buff.
- `ougi_cutin.gd` & `ougi_gauge.gd` — Cut-in animasi penuh saat *Ougi* serta pengukur radial bar Chakra di atas tombol Ougi 1/2.
- `result_screen.gd` (`ResultScreen`) — Layar hasil akhir pertandingan (K/D/Frog, gear, waktu, rank, reward koin).
- `ui_atlas.gd` (`UiAtlas`) — Pembuat & cache `AtlasTexture` dari spritesheet `.png` + `.frames.json`.

#### `assets/` & `tools/`
- `assets/atlas/` — Spritesheet UI, efek, map, potret, dan unit beserta file indeks `.frames.json`.
- `assets/data/units/` — 156 pasangan `.json` + `.tres` (`UnitData`) untuk seluruh karakter, summon, kugutsu, guardian, frog, tower, dan proyektil.
- `assets/sprites/Unit/` — `SpriteFrames` `.tres` hasil generasi untuk seluruh unit.
- `assets/maps/` — `1.tmx`–`5.tmx` beserta `.png` tileset/background, dan folder `generated/` berisi layer PNG komposit + `1.json`–`6.json`.
- `assets/audio/` — SFX, voice karakter/intro/ougis, suara menu, dan 15 track `Battle1..15.ogg` + musik menu/select/loading/credits, diindeks oleh `assets/data/audio_manifest.json`.
- `assets/fonts/` — Bitmap fonts (`.fnt`/`.png`) dan `njnaruto.ttf` di root.
- `tools/` — Skrip konversi aset dari Cocos2d-x (`tools/cocos_import/*.py`), generator map 36v36 (`make_long_map.py`), audit timing animasi (`audit_animation_timing.py`), generator ikon (`make_icons.gd`), dan verifikasi preset ekspor (`verify_export_presets.gd`).

---

## 3. Alur Permainan (Game Flow & Scene Loop)

Perpindahan antar-scene hampir seluruhnya menggunakan `ScreenFx.transition_to_scene(path, duration)` yang melakukan fade-out/fade-in dengan `ColorRect` pada layer 128 (`PROCESS_MODE_ALWAYS`), sementara konfigurasi pertandingan dibawa oleh singleton `GameConfig`.

```text
                       ┌──────────────────────────┐
                       │   start_menu.tscn        │◄──────────────────────────────┐
                       │ (Play / Credits / Exit / │                               │
                       │  Settings / News / Login)│                               │
                       └────┬──────┬─────────┬────┘                               │
                            │      │         │                                    │
               [Credits]    │      │         │  [Settings]                        │
          ┌─────────────────┘      │         └──────────────────┐                 │
          ▼                        │ [Play]                     ▼                 │
   credits.tscn                    ▼                     settings.tscn            │
                            mode_select.tscn                                      │
                             │            │                                       │
             [no_pick:       │            │ [Mode lain]                           │
              Deathmatch]    │            ▼                                       │
                             │       select.tscn ◄───────► skill.tscn             │
                             │            │                                       │
                             └─────┬──────┘ [randomize_map()]                     │
                                   ▼                                              │
                              load.tscn                                           │
                      (Preload unit & battle.tscn)                                │
                                   │                                              │
                                   ▼                                              │
                              battle.tscn                                         │
                        ├──► PauseLayer ──► [Surrender / Yes] ────────────────────┤
                        └──► Victory/Defeat ──► ResultScreen ──► [Close] ─────────┘
```

### Rincian Alur Scene
1. **Main Menu (`start_menu.tscn`)**: Scene awal (`run/main_scene`). Pengguna menggeser atau mengetuk carousel 3 opsi (`play`, `credits`, `exit`), atau membuka `settings.tscn` / popup `CCTips` (`news_btn`, `login_btn`).
2. **Mode Select (`mode_select.tscn`)**: Ketukan pertama memilih & memfokuskan kartu mode; ketukan kedua pada mode yang sama memanggil `GameConfig.start_mode(mode)`. Jika mode memiliki flag `no_pick` (`deathmatch`), game langsung mengacak map (`1..5`) dan masuk ke `load.tscn`; selain itu berpindah ke `select.tscn`.
3. **Character Select (`select.tscn`) & Skill Info (`skill.tscn`)**:
   - Menyesuaikan ukuran `player_roster` & `enemy_roster` di `GameConfig` sesuai jumlah slot mode.
   - Mode `clone` mengisi seluruh tim dengan 1 hero pilihan; mode `all_vs_all` memakai `solo_pick` (pemain hanya memilih hero utamanya).
   - Ketukan pertama pada sel hero menampilkan preview potret & voice intro; ketukan kedua mengonfirmasi pengisian slot aktif (jika ada slot kosong di `battle.gd`, AI akan mengisinya secara acak dari `GameModes.HEROES`).
   - Tombol `Skill` membuka `skill.tscn` untuk melihat detail 5 skill, rekor kemenangan, dan preview transformasi; tombol `Start` memanggil `GameConfig.randomize_map()` lalu pindah ke `load.tscn`.
4. **Loading (`load.tscn`)**: Memanggil `UnitLoader.resolve()` untuk seluruh hero di roster dan menjalankan `ResourceLoader.load_threaded_request("res://scenes/battle.tscn")`. Menunggu minimal `1.5` detik dan maksimal `4.0` detik sebelum masuk ke `battle.tscn`.
5. **Battle (`battle.tscn`)**: Berjalan hingga seluruh *Tower/Center* salah satu tim hancur, atau salah satu tim mencapai `kill_target` (15 kill di mode `deathmatch`), atau hero non-respawn mati.
6. **Result & Loop Kembali**: `Battle._end_match()` menghitung skor, memanggil `SaveGame.record_match()` (menyimpan koin, rank, win, best time), lalu menampilkan overlay `ResultScreen`. Menekan tombol tutup (`close_btn1.png`) atau memilih `Back to Menu` dari `PauseLayer` akan kembali ke `start_menu.tscn`.

---

## 4. Arsitektur Sistem Inti (Core Systems)

### A. Battle System (`battle.gd`, `battle_character.gd`, `unit_loader.gd`, `battle_overrides.gd`)

- **Pemuatan Unit (`UnitLoader`)**: `UnitLoader.resolve(name, kind)` mencari pasangan `UnitData` (`.tres`) dan `SpriteFrames` (`.tres`) di `assets/data/units/Unit/<Kind>/` dan `assets/sprites/Unit/<Kind>/` pada 8 kategori (`Ninja`, `Kuchiyose`, `Kugutsu`, `Guardian`, `Mon`, `Projectile`, `Tower`, `Frog`) dengan caching statis.
- **Inisialisasi Arena (`battle.gd`)**:
  - Mengonfigurasi node `Player` dan `Enemy` yang sudah ada di `battle.tscn`, lalu men-spawn hero tambahan menggunakan `battle_unit.tscn`.
  - Mode `1v1` memberi modal awal khusus (`coin = 3000`, `exp = 2500` → Level 6, `ckr = 25000`, HP penuh).
  - Mode `all_vs_all` mengaktifkan `char_hp_mult = 5.0`, `skill_cd_cut = 10.0`, `guardians_per_tower = true`, `directors_enabled = true`, serta mematikan `frog_enabled` dan `cutin_enabled`.
- **Tower, Minion (*Frog*), & Guardian**:
  - Tower (`TowerData`, HP 50.000) dan Center (`CenterData`, HP 80.000) ditempatkan dari objek `meta` peta dan menggunakan sprite dari atlas `Unit/Tower/Tower<map_id>`. Tower hanya menerima damage dari basic attack (`_is_basic` / `nAttack`) atau skill berjenis `n_hit` (`_damages_tower`).
  - Gelombang *Frog* muncul tiap `frog_interval` (15 detik; 7.5 detik di mode `hardcore`) sebanyak 6 unit per sisi. Tier *Frog* dan bonus EXP meningkat seiring hancurnya tower lawan (`KotetsuFrog` → `IzumoFrog` → `KakashiFrog` untuk Konoha; `FemalePainFrog` → `PainFrog` → `ObitoFrog` untuk Akatsuki).
  - Jika HP *Center* (atau setiap tower jika `guardians_per_tower = true`) turun di bawah 80% (`GUARDIAN_TRIGGER = 0.8`), `Battle` memanggil Guardian (`Han` / `Roshi`) dengan level 6.
- **State Machine & Timeline Event (`BattleCharacter`)**:
  - Enum `St`: `DEAD`, `IDLE`, `WALK`, `NATTACK`, `SATTACK`, `OATTACK`, `O2ATTACK`, `HURT`, `KNOCKDOWN`, `FLOAT`, `JUMP`, `AIRHURT`.
  - Aksi di `UnitData` tidak memakai `AnimationPlayer`; `BattleCharacter._drive_timeline()` memutar langkah `frame` (default `5 fps` untuk `Idle`, `10 fps` untuk aksi lain) yang diselingi `event` secara sekuensial (`setDelay`, `setAttackBox`, `setMove`, `setCharge`, `setChargeB`, `setJump`, `stopJump`, `setBuff`, `setClone`, `setMon`, `setMonAttack`, `setBullet`, `setTrap`, `setSkillEffect`, `setCommand`, `setTransform`, `setOugis`, `setShadow`, `setDetonation`, `setActionResume`).
- **Combat, Hit Reaction, Damage & Leveling**:
  - Deteksi serangan (`_x_overlap`) mengecek jarak sumbu-X dan Y (dengan toleransi `origin_y` saat unit melompat/melayang) antara penyerang dan semua anggota grup `"characters"`.
  - Tipe hit (`_react_to_hit`) menentukan efek kontrol: hitstun biasa (`l_hit`, `c_hit`), stun (`o2_hit`, `ob_hit` + DoT deheal), knockup parabola (`f_hit`, `f2_hit`, `b_hit`), air juggle (`ac_hit`), knockback (`o_hit`), tarikan (`ab_hit`, `s_hit`), penahanan/catch (`ct_hit` seperti Kuroari/Kamui/Shikamaru), slow (`sl_hit`), hingga teleport (`ts_hit`).
  - Kalkulasi damage (`apply_damage`): `attack_value - defense + rand(0..49)` (atau menembus defense jika `has_armor_broken` atau skill khusus seperti Reaper Death Seal Hiruzen), lalu dikurangi persentase armor (`has_armor` 25% + `BattleOverrides.damage_reduction()`).
  - Chakra (`ckr` cap 45.000 untuk Ougi 1 [LV2, butuh 15.000], `ckr2` cap 50.000 untuk Ougi 2 [LV4, butuh 25.000]) bertambah saat menerima damage, memukul dengan item/pasif tertentu, atau melalui klon Naruto.
  - Level naik hingga `MAX_LEVEL = 6` berdasarkan ambang EXP (`500`, `1000`, `1500`, `2000`, `2500`), menambah `max_hp`, `n_attack.value`, dan `reborn_time` (kecuali mode `fixed_reborn`).
- **Kustomisasi Karakter (`BattleOverrides`)**:
  - Mengelola transformasi permanen (`Naruto` → `SageNaruto` → `RikudoNaruto`, `Jiraiya` → `SageJiraiya`, `Sasuke` → `ImmortalSasuke`, `Pain` → `Nagato`, `Lee` ↔ `RockLee`), mode sementara (`CHANGE_ACTIONS` seperti Susanoo, Sage/Butterfly/Kazekage/Paper/Flying Thunder God), mekanik hati Kakuzu, Gerbang Kedelapan Lee (`hachimon`), refleksi kutukan Hidan, dan mind control Ino (`_apply_mind_control`).

---

### B. AI System (`ai_director.gd`, `battle_character.gd`, `battle_overrides.gd`)

Arsitektur AI terbagi menjadi dua lapis:

1. **AI Taktis Per-Unit (`BattleCharacter._ai_throttled` tiap 0.1 detik)**:
   - **Frog AI (`_handle_frog_ai`)**: Berjalan di jalur Y (`main_pos_y`) menuju sisi lawan, memprioritaskan Frog lawan, lalu Hero terdekat (jarak ≤ 64 px), lalu Tower.
   - **Mon / Trap AI (`_mon_ai` & `BattleOverrides.mon_ai`)**: Mencari target sesuai tabel `MON_TARGETS`, mengejar atau meledak saat bersentuhan (`Rocket`, `Spider`, `ClayBird`, `Mine`, `Traps`), atau mengunci target (`Kage`).
   - **Summon & Clone AI (`BattleOverrides.summon_ai` / `clone_ai`)**: Mengendalikan perilaku khusus seperti `Akamaru`, `Karasu`/`Sanshouuo`/`Saso`, `Parents`, `Kurama`, `Slug`, `Mask*`, `NarakaPath` beserta path Pain lainnya.
   - **Hero AI (`_perform_ai`)**:
     1. Evaluasi item/gear (`_tick_gear_ai` membeli gear sesuai preferensi `GEAR_BUY`, otomatis memakai Substitution Log `gear 6` saat HP < 50% dan terkena CC).
     2. Cek kebutuhan mundur untuk heal di base (`_need_back_to_tower_to_restore_hp`, menggunakan ramen jika HP rendah dan punya cukup koin) atau bertahan saat base terancam (`_need_back_to_defend_tower`).
     3. Jika tidak ada musuh dekat dan `AIDirector` aktif, jalankan order dari `AIDirector`.
     4. Jika menemukan musuh (`Hero`/`Mon`), panggil `BattleOverrides.hero_priority()` (logika kombo spesifik per-hero) atau fallback ke `_hero_priority()` (evaluasi `ougi2` → `skill2` → `ougi1` → pertimbangan mundur berbasis selisih `enemy_combat_point - friend_combat_point` → `skill1` → `skill3` → `nAttack`).
     5. Jika tidak ada hero musuh, serang `Frog` lalu `Tower` (`hero_fallback`).

2. **AI Strategis Tingkat Tim (`AIDirector`)**:
   - Diperbarui tiap interval acak `3.0`, `5.0`, atau `7.0` detik (`_reassess()`).
   - Menghasilkan 4 kemungkinan instruksi (`directive_for`):
     - `defend`: Bertahan di tower yang paling banyak dikepung musuh jika jumlah tower tim `<= 1` atau ada `>= 4` musuh di dekat base.
     - `clear_frogs`: Membersihkan minion jika terdapat `>= 3` Frog musuh yang sudah melewati garis tengah map dan ancaman base `< 2`.
     - `retreat`: Mundur ke `base_guard_x` jika rata-rata rasio HP hero tim `< 0.35` dan jumlah tower tim `<=` tower musuh.
     - `attack`: Instruksi default untuk mendorong lane.
   - **Catatan**: Saat ini `directors_enabled` di `battle.gd` hanya diaktifkan pada mode `all_vs_all` (`false` pada mode lainnya).

---

### C. Data & Config (`scripts/data/`, `effect_defs.gd`, `game_modes.gd`, `gear_shop.gd`)

- **Data Unit & Animasi (Resource `.tres`)**:
  - Setiap unit disimpan sebagai file `.tres` bertipe `UnitData` di `assets/data/units/` dan `SpriteFrames` di `assets/sprites/Unit/`, yang dibangkitkan oleh skrip Python `tools/cocos_import/` dari data XML Cocos2d-x. File `.json` mentah hasil konversi juga tersimpan di folder yang sama.
- **Konfigurasi Hardcoded di Skrip**:
  - `GameModes` (`game_modes.gd`): Tabel `MODES` untuk `1v1`, `3v3`, `4v4`, `hardcore`, `clone`, `all_vs_all`, `deathmatch` serta `HEROES` (36 hero).
  - `GameData` (`game_data.gd`): Daftar konstanta unit, role, `GEAR_INFO` (9 gear), dan parameter arena.
  - `EffectDefs` (`effect_defs.gd`): Mapping nama efek (`n_hit`, `DarkFlame`, `Bagua`, aura buff seperti `jdBuff`, `hBuff`, `tBuff`, dll.) ke frame atlas.
  - `SkillLabels` (`skill_labels.gd`): Kamus teks deskripsi 5 skill untuk 41 entri hero/form.
  - `BattleOverrides` (`battle_overrides.gd`): Tabel perilaku spawn mon (`MON_SPAWN`), preferensi gear AI (`GEAR_BUY`), transformasi, dan `CHANGE_ACTIONS`.
- **Gear Shop (`gear_shop.gd`)**:
  - Menyediakan 9 item gear (indeks `0`–`8`), maksimal 3 gear per karakter, harga `500` koin (indeks `0, 3, 6` — item aktif: *Swift Ninja Shoes*, *Ninja Tool Trap*, *Substitution Log*) atau `1000` koin (item pasif: peningkat chakra, armor break, pengurang cooldown 5 detik, penguat ramen +3000 HP, dan +6000 Max HP + 25% damage reduction).
- **Audio & Terjemahan**:
  - `assets/data/audio_manifest.json` mengelompokkan seluruh file `.ogg` per karakter/grup untuk `AudioManager.preload_group()`.
  - `assets/data/strings.csv` dan file `.translation` (`en`, `zh`) untuk `Strings`.
- **Save Data (`save_game.gd`)**:
  - Disimpan lokal di `user://savegame.json` dengan obfuscation XOR `0x5A` + Base64.

---

### D. Map & UI (`map_loader.gd`, `hud.gd`, `ougi_cutin.gd`)

- **Sistem Map (`battle.gd` + `map_loader.gd`)**:
  - `battle.gd` selalu memuat JSON metadata dari `assets/maps/generated/<id>.json` via `MapLoader.load_map()` untuk membaca ukuran map (`map_pixel_size`), koordinat spawn (`object`: `SpawnPoint01..06`), dan posisi tower (`meta`: `KonohaCenter`, `KonohaTower*`, `Akatsuki*`).
  - Untuk visual tilemap, `battle.gd` memprioritaskan `res://assets/maps/<id>.tmx` (diimpor YATI menjadi `PackedScene` dengan `TileMapLayer`), sambil menyembunyikan layer `"tower"` karena tower di-spawn sebagai `BattleCharacter`. Jika file `.tmx` tidak ada (seperti map `6`), `battle.gd` fallback ke tekstur PNG layer komposit di `assets/maps/generated/` (`_build_map_layers_png`).
  - Latar belakang langit/paralaks (`map_bg1..5.png`) ditempatkan pada `CanvasLayer` terpisah (`layer = -1`).
- **Sistem UI & HUD (`hud.gd`, `ui_atlas.gd`, `ougi_cutin.gd`, `ougi_gauge.gd`, `hud_layout.gd`)**:
  - Semua elemen antarmuka dirakit melalui kode dengan koordinat Y-up bergaya Cocos2d-x yang dikonversi ke Y-down Godot melalui helper `_px()` / `_tl()` dan diskalakan dengan `vp.y / 320.0`.
  - `UiAtlas` memotong `AtlasTexture` secara lazy + ter-cache dari `assets/atlas/*.png` dan `*.frames.json`.
  - `BattleHUD` memperbarui UI dengan **polling** di `_process()` terhadap properti `player` dan `Battle` (HP, EXP%, koin, K/D, skor tim, jam, cooldown skill/item/gear, gauge radial `OugiGauge` di `ougi_gauge.gd`, dan ikon minimap).
  - Fitur HUD tambahan: `LayoutEditor` (drag-and-drop 11 kontrol HUD, tersimpan dinormalisasi di `SaveGame`), panel toggle **HyperCore** (`NO CD`, `ZERO RESPAWN`, `SPEED`), serta antrean banner kill & streak (`DoubleKill` hingga `MonsterKill` + announcer suara) di `Report`.
  - `OugiCutIn` (`ougi_cutin.gd`): Dipanggil dari `battle.play_ougi_cutin()` saat event `setOugis`. Menggelapkan layar di belakang caster (`OugiBlend`), memfokuskan kamera ke caster, menyembunyikan VFX lain sementara, mem-pause `SceneTree`, dan memutar animasi slide-in portrait `<unit>_CutIn.png` + suara `Audio/Ougis/<unit>_ougis.ogg` selama 1 detik.

---

## 5. Status Fitur Saat Ini (Implemented vs Placeholder / WIP)

### Fitur yang Sudah Berfungsi Penuh
- **Roster Lengkap**: Seluruh 36 hero yang dapat dipilih di `select.tscn` beserta 11 form lanjutan/Path, 3 clone, 7 kugutsu, 6 summon, 2 guardian, 6 frog, serta puluhan entitas skill/projectile memiliki `UnitData`, `SpriteFrames`, audio, dan integrasi gameplay/AI.
- **7 Mode Permainan**: `1v1`, `3v3`, `4v4`, `hardcore` (HyperCore dengan panel cheat opsional), `clone`, `all_vs_all` (36 vs 36 dengan 5x HP, -10s CD, guardian per tower, dan `AIDirector`), serta `deathmatch` (random hero swap tiap respawn, target 15 kill).
- **Sistem Pertarungan & Gear**: State machine combat, combo, air juggle, buff/debuff, transformasi, level 1–6, gear shop 9 item, minimap, kill feed/streak, dan layar hasil + penyimpanan rekor/koin ke `SaveGame`.
- **Audio & Pengaturan**: Volume BGM/SFX/Voice terpisah, mute, fullscreen (`F11`), rotasi 3 track musik per map di mode hardcore, kontrol sentuh + keyboard, skala tombol, dan editor posisi kontrol HUD.

### Fitur Setengah Jadi, Hardcoded, atau Placeholder
1. **Menu Online / News / Login (`start_menu.gd`, `strings.csv`, `game_data.gd`)**:
   - `news_btn` dan `login_btn` di `StartMenu` hanya memunculkan toast `CCTips` (`ComingSoon` karena key `Notice` di `strings.csv` bernilai kosong; dan `ServerMainten`).
   - Konstanta `GameData.SERVER = "https://game.naruto.re"` tidak pernah digunakan untuk koneksi jaringan.
2. **Pemilihan Faksi (`GameConfig.player_group`)**:
   - `battle.gd` sudah mendukung pemain berada di tim Akatsuki jika `GameConfig.player_group == "Akatsuki"`, tetapi tidak ada UI di `mode_select.gd` maupun `select_layer.gd` untuk mengganti nilai default `"Konoha"`.
3. **Map 6 (*Long Map* 192×10 untuk 36 vs 36)**:
   - `tools/make_long_map.py` telah menghasilkan `assets/maps/generated/6.json` beserta `6_floor.png` dan `6_tree.png` (dengan 6 tower per sisi). Namun `GameConfig.randomize_map()` hanya mengacak `MAP_MIN..MAP_MAX` (`1..5`), dan `battle.gd` (`_hardcore_playlist`) membatasi indeks BGM pada `0..4`. Akibatnya, Map 6 tidak pernah dipakai saat runtime termasuk di mode `all_vs_all`.
4. **Opsi `"preload"` di Pause Menu (`pause_layer.gd`, `save_game.gd`)**:
   - Toggle `preload` di `PauseLayer` membaca dan menyimpan setting `"preload"` ke `SaveGame`, namun fungsi `AudioManager.preload_group()` di `start_menu.gd`, `load_layer.gd`, `battle.gd`, dan `battle_character.gd` tidak pernah memeriksa nilai setting tersebut.
5. **Lokalisasi (`strings.gd`, `strings.csv`, `skill_labels.gd`, `load_layer.gd`)**:
   - `Strings` memiliki `ascii_fallback := true` (`en`) dan file `strings.zh.translation`, tetapi tidak ada UI di `settings.gd` untuk mengganti bahasa. Selain itu, `strings.csv` hanya memuat 7 entri, sedangkan seluruh deskripsi skill (`SkillLabels`), tip loading (`LoadLayer`), dan label HUD di-hardcode berbahasa Inggris.
6. **Node Placeholder di `battle.tscn` & `HUD/Status`**:
   - `battle.tscn` masih berisi node statis `MapFloor/Tree/Tower` dan dua `Kakashi` (`Player` dan `Enemy`) yang langsung dihapus/ditimpa saat `_ready()` di `battle.gd`. `battle.gd` juga mencari node opsional `HUD/Status` yang sudah tidak ada di `battle.tscn`.
7. **Aset Tidak Terpakai**:
   - `assets/gamemode/` (`6.png`, `chain_mask.png`, `chain_mask2.png`) tidak direferensikan oleh skrip atau scene mana pun. `test_preview.tscn` adalah scene preview statis untuk editor.

---

## 6. Potensi Masalah / Tech Debt & Area Pengembangan

1. **Skrip Monolitik & Logika Spesifik Karakter yang Menumpuk**:
   - `battle_character.gd` (**4.198 baris**) menyatukan terlalu banyak tanggung jawab: input player, state machine, timeline interpreter, physics/arc jump, deteksi hitbox, kalkulasi damage, AI unit/frog/mon, sistem level/gear, status efek, hingga pembuatan HP bar.
   - `battle_overrides.gd` (**4.909 baris**) memusatkan pengecualian dan AI khusus ~40+ karakter/form dalam satu file statis penuh `match` dan kondisi `if unit_name == ...`.
   - *Saran pengembangan*: Pisahkan komponen menjadi sub-node/modul (mis. `UnitCombat`, `UnitTimeline`, `UnitAI`, `UnitGear`, dan `HeroBehavior` berbasis Strategy/Resource per karakter) sebelum menambah hero atau mode baru.

2. **Bug Logika AI Terdeteksi (`_combat_point_contribution`)**:
   - Di `scripts/battle/battle_character.gd` (baris 1185–1191):
     ```gdscript
     if _can[1]: base += int(obs_cp[1])
     if _can[2]: base += int(obs_cp[2])
     if _can[2]: base += int(obs_cp[3])
     ```
     Kondisi ketiga memeriksa `_can[2]` lagi alih-alih `_can[3]`, sehingga perhitungan bobot *combat point* AI keliru saat skill 2 dan skill 3 memiliki status cooldown berbeda.

3. **Ketergantungan Path Absolut `/root/Battle`**:
   - `BattleCharacter`, `BattleHUD`, dan `GearShop` sering memanggil `get_node_or_null("/root/Battle")` dan `get_node_or_null("/root/Battle/BattleHUD")` secara langsung. Ini membuat scene `battle.tscn` tidak dapat di-instantiate sebagai sub-scene dengan nama node berbeda atau diuji secara terisolasi tanpa error/silent-fail.

4. **Deteksi Hitbox Manual `O(N)` Tanpa Physics / Spatial Partition**:
   - Setiap `_attack()` maupun proyektil (`_process_projectile`, `_bullet_broadcast`) melakukan iterasi seluruh node di grup `"characters"`. Pada mode `all_vs_all` (72 hero + summon + frog/proyektil), kompleksitas pengecekan tiap frame bisa menjadi bottleneck performa CPU, terutama di Android.

5. **Koordinasi AI Terbatas & HUD Polling**:
   - `AIDirector` hanya aktif pada mode `all_vs_all`, sehingga di mode tim standar (`3v3`, `4v4`, `hardcore`) unit AI bertindak secara individual tanpa arahan taktis tim.
   - `BattleHUD._process()` melakukan sinkronisasi label/bar/minimap setiap frame secara polling alih-alih sepenuhnya berbasis sinyal dari `BattleCharacter` dan `Battle`.
   - Seluruh UI dibuat secara prosedural dengan konversi koordinat manual Cocos (`DESIGN_H = 320.0`), yang mempersulit preview visual di editor Godot.

6. **Pipeline Tools Terikat Path Windows Lokal**:
   - Skrip di `tools/cocos_import/` (`convert_atlases.py`, `convert_units.py`, `gen_spriteframes.py`, `gen_unit_tres.py`), `tools/make_long_map.py`, dan `tools/audit_animation_timing.py` masih menanamkan path hardcoded seperti `C:\Users\LRX\Documents\...` dan menyimpan duplikasi data unit (`.json` + `.tres`) di `assets/data/units/`. Perlu parameterisasi CLI/env path jika pipeline aset ingin dijalankan ulang di lingkungan lain.
