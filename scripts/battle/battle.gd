extends Node2D

@export var map_id: int = 1
@export var mode_id: String = "1v1"
@export var respawn_seconds: float = 5.0
@export var frog_enabled: bool = true
@export var frog_interval: float = 15.0
@export var frog_count: int = 6
@onready var player: BattleCharacter = $Player
@onready var enemy: BattleCharacter = $Enemy
@onready var status: Label = get_node_or_null("HUD/Status")
@onready var result: Label = $HUD/Result
@onready var _camera: Camera2D = get_node_or_null("Player/Camera")
var _cam_focus: BattleCharacter = null
var _cam_focus_t := 0.0

const TEAM_KONOHA := 1
const TEAM_AKATSUKI := 2
const TOWER_HP := 50000
const CENTER_HP := 80000
const UNIT_SCENE := "res://scenes/battle_unit.tscn"
const FROG_KONOHA := "KotetsuFrog"
const FROG_AKATSUKI := "FemalePainFrog"
const FROG_KONOHA_X := 13.0 * 32.0
const HYPERCORE_FROG_INTERVAL := 7.5
const CUSTOM_SPAWN_KONOHA := Vector2(432.0, 240.0)
const CUSTOM_SPAWN_AKATSUKI := Vector2(2608.0, 240.0)

const FORMATION_ROWS := 6
const FORMATION_ROW_GAP := 26.0
const FORMATION_COL_GAP := 54.0

const GUARDIAN_TRIGGER := 0.8
const GUARDIAN_LEFT_X := 272.0
const GUARDIAN_SPAWN_Y := 80.0

var _finished := false
var _elapsed := 0.0
var _scores := {1: 0, 2: 0}
var _towers := {1: [], 2: []}
var _tower_total := {1: 0, 2: 0}
var _map_size := Vector2(3072, 320)
var _frog_timer := 0.0
var _guardian_spawned := {1: false, 2: false}

var char_hp_mult := 1.0
var tower_hp_mult := 1.0
var skill_cd_cut := 0.0
var guardians_per_tower := false
var _tower_guardians: Dictionary = {}

var directors_enabled := false
var _directors := {}

var cutin_enabled := true

var _bgm_index := 0
var _bgm_rotate := false
var _bgm_list: Array = []

var _mode := {}
var _heroes: Array = []
var _team_heroes := {1: [], 2: []}
var _player_team := TEAM_KONOHA
var _enemy_team := TEAM_AKATSUKI
var exp_bound := 25
var k_frog_name := FROG_KONOHA
var a_frog_name := FROG_AKATSUKI
var k_exp_bound := 25
var a_exp_bound := 25
var hardcore := true
var ougi2_enabled := true
var cheats := 0

var hypercore_mode := false
var hypercore_no_cd := false
var hypercore_zero_respawn := false
var hypercore_speed := false

func _ready() -> void:
	_apply_config()
	_start_bgm()
	_build_backdrop()
	_setup_map()
	_setup_directors()
	get_viewport().size_changed.connect(_set_camera_zoom)
	if is_instance_valid(player):
		player.health_changed.connect(_update_hud)
	if is_instance_valid(enemy):
		enemy.health_changed.connect(_update_hud)
	if frog_enabled:
		_spawn_frog_wave()
		_frog_timer = frog_interval
	_update_hud(0, 0)

func _apply_config() -> void:
	var cfg := get_node_or_null("/root/GameConfig")
	if cfg != null:
		map_id = int(cfg.map_id)
		mode_id = str(cfg.mode)
		if not GameModes.has(mode_id):
			mode_id = "1v1"
	_mode = GameModes.get_mode(mode_id)
	hardcore = bool(_mode.get("hardcore", true))
	cheats = int(_mode.get("cheats", 0))
	hypercore_mode = mode_id == "hardcore"
	if hypercore_mode:
		frog_interval = HYPERCORE_FROG_INTERVAL
	respawn_seconds = float(_mode.get("respawn_seconds", respawn_seconds))
	ougi2_enabled = true
	if mode_id == "all_vs_all":
		char_hp_mult = 5.0
		skill_cd_cut = 10.0
		guardians_per_tower = true
		directors_enabled = true
		frog_enabled = false
		cutin_enabled = false

func set_hypercore_no_cd(on: bool) -> void:
	hypercore_no_cd = on

func set_hypercore_zero_respawn(on: bool) -> void:
	hypercore_zero_respawn = on

func set_hypercore_speed(on: bool) -> void:
	hypercore_speed = on
	for hero in _heroes:
		if hero != null and is_instance_valid(hero):
			hero.apply_hypercore_speed(on)

func _process(delta: float) -> void:
	_tick_camera_focus(delta)
	if _finished:
		return
	_elapsed += delta
	if frog_enabled:
		_frog_timer -= delta
		if _frog_timer <= 0.0:
			_frog_timer = frog_interval
			_spawn_frog_wave()
	for d in _directors.values():
		d.tick(delta)

func _start_bgm() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio == null:
		return
	audio.preload_group("Effect")
	if not hardcore:
		audio.play_bgm("res://assets/audio/Music/Battle1.ogg")
		return
	_bgm_index = 0
	_bgm_list = []
	for track_name in _hardcore_playlist():
		var path := "res://assets/audio/Music/%s.ogg" % track_name
		if ResourceLoader.exists(path):
			_bgm_list.append(path)
	if _bgm_list.is_empty():
		_bgm_list = ["res://assets/audio/Music/Battle1.ogg"]
	_bgm_rotate = true
	_play_rotating_bgm()
	if not audio.bgm_finished.is_connected(_on_bgm_finished):
		audio.bgm_finished.connect(_on_bgm_finished)

func _hardcore_playlist() -> Array:
	var id := clampi(map_id - 1, 0, 4)
	return ["Battle%d" % (2 + id * 3), "Battle%d" % (3 + id * 3), "Battle%d" % (1 + id * 3)]

func _play_rotating_bgm() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio == null or _bgm_list.is_empty():
		return
	audio.play_bgm(_bgm_list[_bgm_index % _bgm_list.size()], 0.0, false)

func _on_bgm_finished() -> void:
	if not _bgm_rotate or _finished or _bgm_list.is_empty():
		return
	_bgm_index = (_bgm_index + 1) % _bgm_list.size()
	_play_rotating_bgm()

func elapsed_seconds() -> float:
	return _elapsed

func set_frozen(frozen: bool) -> void:
	process_mode = Node.PROCESS_MODE_DISABLED if frozen else Node.PROCESS_MODE_INHERIT

func team_score(team: int) -> int:
	return _scores.get(team, 0)

func team_tower_count(team: int) -> int:
	return _towers.get(team, []).size()

func _setup_map() -> void:
	var info := MapLoader.load_map(map_id)
	if info.is_empty():
		push_warning("Battle: map %d metadata not found" % map_id)
		return
	_build_map_layers(info)
	_set_arena(info)
	_set_camera_limits()
	_set_camera_zoom()
	_build_squads(info)
	if bool(_mode.get("towers", true)):
		_spawn_towers(info)
	_setup_minimap()

func _setup_minimap() -> void:
	var hud := _hud()
	if hud == null:
		return
	for team in _towers:
		for tower in _towers[team]:
			hud.track_minimap(tower, "tower")
	for hero in _heroes:
		hud.track_minimap(hero, "hero")

func _setup_directors() -> void:
	if not directors_enabled:
		return
	_directors[TEAM_KONOHA] = AIDirector.new(TEAM_KONOHA, self)
	_directors[TEAM_AKATSUKI] = AIDirector.new(TEAM_AKATSUKI, self)

func director_order_for(unit: BattleCharacter) -> Dictionary:
	if not directors_enabled or unit == null:
		return {}
	var d: AIDirector = _directors.get(unit.team)
	if d == null:
		return {}
	return d.directive_for(unit)

func director_state() -> Dictionary:
	var out := {}
	for t in _directors:
		out[t] = _directors[t].state()
	return out

func team_units(for_team: int) -> Array:
	return _team_heroes.get(for_team, [])

func towers(for_team: int) -> Array:
	return _towers.get(for_team, [])

func tower_count_for(for_team: int) -> int:
	return _towers.get(for_team, []).size()

func map_mid_x() -> float:
	return _map_size.x * 0.5

func base_guard_x(for_team: int) -> float:
	return 11.0 * 32.0 if for_team == TEAM_KONOHA else _map_size.x - 11.0 * 32.0

func _set_arena(info: Dictionary) -> void:
	_map_size = MapLoader.map_pixel_size(info)
	if _map_size.x <= 0.0:
		_map_size = Vector2(3072, 320)

func _apply_arena(c: BattleCharacter) -> void:
	c.arena_min_x = 32.0
	c.arena_max_x = _map_size.x - 32.0
	c.arena_min_y = _map_size.y * 0.45
	c.arena_max_y = _map_size.y

func _set_camera_limits() -> void:
	var cam := _camera
	if cam == null:
		return
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(_map_size.x)
	cam.limit_bottom = int(_map_size.y)

func _set_camera_zoom() -> void:
	var cam := _camera
	if cam == null:
		return
	var s := get_viewport().get_visible_rect().size.y / 320.0
	cam.zoom = Vector2(s, s)

func set_controlled_hero(hero: BattleCharacter) -> void:
	if hero == null or not is_instance_valid(hero) or hero == player:
		return
	player = hero
	if _camera != null and is_instance_valid(_camera):
		var old_parent := _camera.get_parent()
		if old_parent != null:
			old_parent.remove_child(_camera)
		hero.add_child(_camera)
		_camera.position = Vector2.ZERO
		_camera.make_current()
	var h := _hud()
	if h != null:
		h.set_player(hero)
	_cam_focus = null
	_cam_focus_t = 0.0

func focus_camera_on_caster(hero: BattleCharacter, duration := 6.0) -> void:
	if hero == null or not is_instance_valid(hero) or hero == player or hero.is_dead:
		return
	if _cam_focus == hero:
		_cam_focus_t = maxf(_cam_focus_t, clampf(duration, 0.2, 10.0))
		return
	if _cam_focus != null and is_instance_valid(_cam_focus):
		_attach_camera_to(player)
	_cam_focus = hero
	_cam_focus_t = clampf(duration, 0.2, 10.0)
	_attach_camera_to(hero)

func _attach_camera_to(hero: BattleCharacter) -> void:
	if _camera == null or not is_instance_valid(_camera) \
			or hero == null or not is_instance_valid(hero):
		return
	var old_parent := _camera.get_parent()
	if old_parent != null:
		old_parent.remove_child(_camera)
	hero.add_child(_camera)
	_camera.position = Vector2.ZERO
	_camera.make_current()

func _restore_camera_focus() -> void:
	_cam_focus = null
	_cam_focus_t = 0.0
	if is_instance_valid(player):
		_attach_camera_to(player)

func _tick_camera_focus(delta: float) -> void:
	if _cam_focus == null:
		return
	_cam_focus_t -= delta
	var caster := _cam_focus
	var done := _cam_focus_t <= 0.0 or not is_instance_valid(caster) or caster.is_dead
	if not done:
		done = caster.state != BattleCharacter.St.OATTACK \
			and caster.state != BattleCharacter.St.O2ATTACK
	if done:
		_restore_camera_focus()

const BACKDROP_H := 128.0
const BACKDROP_Y := 192.0

var _backdrop_layer: CanvasLayer
var _backdrop: Sprite2D

func _build_backdrop() -> void:
	var path := "res://assets/maps/map_bg%d.png" % map_id
	if not ResourceLoader.exists(path):
		path = "res://assets/maps/map_bg1.png"
	if not ResourceLoader.exists(path):
		return
	_backdrop_layer = CanvasLayer.new()
	_backdrop_layer.name = "Backdrop"
	_backdrop_layer.layer = -1
	add_child(_backdrop_layer)
	_backdrop = Sprite2D.new()
	_backdrop.name = "MapBackdrop"
	_backdrop.texture = load(path)
	_backdrop.centered = false
	_backdrop_layer.add_child(_backdrop)
	_place_backdrop()
	get_viewport().size_changed.connect(_place_backdrop)

func _place_backdrop() -> void:
	if _backdrop == null:
		return
	var s := get_viewport().get_visible_rect().size.y / 320.0
	_backdrop.scale = Vector2(s, s)
	_backdrop.position = Vector2(0.0, (320.0 - BACKDROP_Y - BACKDROP_H) * s)

func _build_map_layers(info: Dictionary) -> void:
	for old_name in ["MapFloor", "MapTree", "MapTower"]:
		var old := get_node_or_null(old_name)
		if old != null:
			old.free()

	var packed := _map_scene()
	if packed != null:
		_spawn_tilemap_layers(packed)
		return
	_build_map_layers_png(info)

func _map_scene() -> PackedScene:
	var path := "res://assets/maps/%d.tmx" % map_id
	if ResourceLoader.exists(path):
		return load(path) as PackedScene
	return null

func _spawn_tilemap_layers(packed: PackedScene) -> void:
	var map_root := packed.instantiate() as Node2D
	if map_root == null:
		return
	map_root.name = "Map"
	add_child(map_root)
	var z := -100
	for child in map_root.get_children():
		if not (child is TileMapLayer):
			continue
		var layer_name := str(child.name)
		if layer_name == "tower":
			child.visible = false
			continue
		child.add_to_group("map_layer")
		child.z_index = z
		z += 10

func _build_map_layers_png(info: Dictionary) -> void:
	var center := MapLoader.map_pixel_size(info) * 0.5
	var z := -100
	for layer in info.get("layers", []):
		var layer_name := str(layer.get("name", ""))
		if layer_name == "tower":
			continue
		var tex := MapLoader.layer_texture(map_id, layer_name)
		if tex == null:
			continue
		var sprite := Sprite2D.new()
		sprite.name = "Map_" + layer_name
		sprite.texture = tex
		sprite.position = center
		sprite.z_index = z
		sprite.add_to_group("map_layer")
		add_child(sprite)
		z += 10

func _build_squads(info: Dictionary) -> void:
	_heroes.clear()
	_team_heroes = {1: [], 2: []}
	var cfg := get_node_or_null("/root/GameConfig")
	_player_team = TEAM_AKATSUKI if cfg != null and str(cfg.player_group) == "Akatsuki" else TEAM_KONOHA
	_enemy_team = 3 - _player_team

	var p_count := int(_mode.get("players", 1))
	var e_count := int(_mode.get("enemies", 1))
	var used: Array = []
	var p_names := _roster_for(_player_team, p_count, used)
	var e_names := _roster_for(_enemy_team, e_count, used)
	var p_points := _spawn_points(info, _player_team)
	var e_points := _spawn_points(info, _enemy_team)
	var p_pos := _squad_positions(_player_team, p_points, p_names.size())
	var e_pos := _squad_positions(_enemy_team, e_points, e_names.size())

	_configure_hero(player, p_names[0], _player_team, p_pos[0], true)
	_configure_hero(enemy, e_names[0], _enemy_team, e_pos[0], false)
	for i in range(1, p_names.size()):
		_spawn_hero(p_names[i], _player_team, p_pos[i])
	for i in range(1, e_names.size()):
		_spawn_hero(e_names[i], _enemy_team, e_pos[i])

func _configure_hero(hero: BattleCharacter, unit_name: String, team: int, pos: Vector2, is_controlled: bool) -> void:
	if hero == null:
		return
	hero.team = team
	hero.is_player = is_controlled
	hero.ai_enabled = not is_controlled
	hero.load_unit(unit_name)
	hero.reborn_enabled = true
	hero.reborn_time = respawn_seconds
	hero._base_reborn = respawn_seconds
	hero.gear_enabled = bool(_mode.get("gear", true))
	hero.respawn_swap = bool(_mode.get("respawn_swap", false))
	hero.fixed_reborn = bool(_mode.get("fixed_reborn", false))
	hero.spawn_point = pos
	hero.global_position = pos
	hero._set_facing(1 if team == TEAM_KONOHA else -1)
	_apply_arena(hero)
	if mode_id == "1v1":
		hero.coin = 3000
		hero.set_experience(2500.0)
		hero._increase_ckr(25000)
		hero.set_hp(hero.max_hp)
	if not hero.died.is_connected(_on_died):
		hero.died.connect(_on_died)
	_heroes.append(hero)
	_team_heroes[team].append(hero)

func _spawn_hero(unit_name: String, team: int, pos: Vector2) -> BattleCharacter:
	var hero := _spawn_unit(unit_name, "Ninja", "Hero", team, pos)
	if hero == null:
		return null
	hero.is_player = false
	hero.ai_enabled = true
	hero.reborn_enabled = true
	hero.reborn_time = respawn_seconds
	hero._base_reborn = respawn_seconds
	hero.gear_enabled = bool(_mode.get("gear", true))
	hero.respawn_swap = bool(_mode.get("respawn_swap", false))
	hero.fixed_reborn = bool(_mode.get("fixed_reborn", false))
	hero.spawn_point = pos
	hero._set_facing(1 if team == TEAM_KONOHA else -1)
	_apply_arena(hero)
	if mode_id == "1v1":
		hero.coin = 3000
		hero.set_experience(2500.0)
		hero._increase_ckr(25000)
	if not hero.died.is_connected(_on_died):
		hero.died.connect(_on_died)
	_heroes.append(hero)
	_team_heroes[team].append(hero)
	return hero

func swap_respawn_unit(hero: BattleCharacter) -> void:
	if hero == null or not is_instance_valid(hero):
		return
	var excluded := {hero.unit_name: true}
	var form := BattleOverrides.transform_target(hero.unit_name)
	if form != "":
		excluded[form] = true
	for base in BattleOverrides.TRANSFORMS:
		if str(BattleOverrides.TRANSFORMS[base]) == hero.unit_name:
			excluded[base] = true
	var pool: Array = []
	for h in GameModes.HEROES:
		if not excluded.has(h):
			pool.append(h)
	if pool.is_empty():
		return
	hero.hachimon = 0
	hero.hearts = 0
	hero.load_unit(str(pool[randi() % pool.size()]))
	hero.reapply_gear_passives()

func _roster_for(team: int, count: int, used: Array) -> Array:
	var cfg := get_node_or_null("/root/GameConfig")
	var side := "player" if team == _player_team else "enemy"
	var configured: Array = []
	if cfg != null:
		for n in cfg.roster(side):
			n = str(n)
			configured.append(n if GameModes.HEROES.has(n) else "")

	if bool(_mode.get("clone", false)):
		var base: String = str(configured[0]) if not configured.is_empty() else ""
		if base == "" or used.has(base):
			base = _pick_unused(used)
		if base != "":
			used.append(base)
		var clone_names: Array = []
		for i in count:
			clone_names.append(base)
		return clone_names

	if bool(_mode.get("all_heroes", false)):
		return _all_heroes_team(configured, count)

	var names: Array = []
	for i in count:
		var n := str(configured[i]) if i < configured.size() else ""
		if n != "" and not used.has(n):
			names.append(n)
			used.append(n)
		else:
			names.append("")
	for i in names.size():
		if str(names[i]) == "":
			names[i] = _pick_unused(used)
			if str(names[i]) != "":
				used.append(names[i])
	return names

func _all_heroes_team(configured: Array, count: int) -> Array:
	var names: Array = []
	for n in configured:
		var hero := str(n)
		if hero != "" and not names.has(hero):
			names.append(hero)
	var pool: Array = []
	for h in GameModes.HEROES:
		if not names.has(h):
			pool.append(h)
	pool.shuffle()
	for h in pool:
		if names.size() >= count:
			break
		names.append(h)
	while names.size() < count:
		names.append(GameModes.HEROES[randi() % GameModes.HEROES.size()])
	names.resize(count)
	return names

func _squad_positions(team: int, points: Array, count: int) -> Array:
	var out: Array = []
	if not bool(_mode.get("all_heroes", false)):
		for i in count:
			out.append(_point_at(points, i))
		return out
	var anchor := Vector2.ZERO
	for p in points:
		anchor += p
	anchor /= float(maxi(1, points.size()))
	var dir := 1.0 if team == TEAM_KONOHA else -1.0
	var y_min := _map_size.y * 0.45 + 10.0
	var y_max := _map_size.y - 10.0
	for i in count:
		var row := i % FORMATION_ROWS
		@warning_ignore("integer_division")
		var col := int(i / FORMATION_ROWS)
		var y := anchor.y \
			+ (float(row) - (FORMATION_ROWS - 1) * 0.5) * FORMATION_ROW_GAP
		out.append(Vector2(anchor.x + dir * float(col) * FORMATION_COL_GAP,
			clampf(y, y_min, y_max)))
	return out

func _pick_unused(used: Array) -> String:
	var pool: Array = []
	for h in GameModes.HEROES:
		if not used.has(h):
			pool.append(h)
	if pool.is_empty():
		return GameModes.HEROES[randi() % GameModes.HEROES.size()]
	return pool[randi() % pool.size()]

func _spawn_points(info: Dictionary, team: int) -> Array:
	var names: Array = []
	if team == TEAM_KONOHA:
		names = ["SpawnPoint01", "SpawnPoint02", "SpawnPoint03"]
	else:
		names = ["SpawnPoint04", "SpawnPoint05", "SpawnPoint06"]
	var points: Array = []
	for n in names:
		var p := _spawn_point(info, n)
		if p != Vector2.ZERO:
			points.append(p)
	if points.is_empty():
		points.append(Vector2(352.0, 160.0) if team == TEAM_KONOHA else Vector2(_map_size.x - 384.0, 160.0))
	if bool(_mode.get("spawn_4v4", false)):
		points.push_front(CUSTOM_SPAWN_KONOHA if team == TEAM_KONOHA else CUSTOM_SPAWN_AKATSUKI)
	return points

func _point_at(points: Array, index: int) -> Vector2:
	if points.is_empty():
		return Vector2.ZERO
	return points[mini(index, points.size() - 1)]

func _spawn_point(info: Dictionary, wanted: String) -> Vector2:
	for ob in MapLoader.objects(info, "object"):
		if str(ob.get("name", "")) == wanted:
			return Vector2(float(ob.get("x", 0)), float(ob.get("y", 0)))
	return Vector2.ZERO

func _spawn_towers(info: Dictionary) -> void:
	for meta in MapLoader.objects(info, "meta"):
		var tower_name := str(meta.get("name", ""))
		if tower_name == "":
			continue
		var team := TEAM_KONOHA if tower_name.begins_with("Konoha") else TEAM_AKATSUKI
		var tower := _spawn_tower(meta, team)
		if tower != null:
			_towers[team].append(tower)
	_tower_total[1] = _towers[1].size()
	_tower_total[2] = _towers[2].size()

func _spawn_tower(meta: Dictionary, team: int) -> BattleCharacter:
	var tower_name := str(meta.get("name", ""))
	var is_center := tower_name.ends_with("Center")
	var pos := Vector2(
		float(meta.get("x", 0)) + float(meta.get("width", 0)) * 0.5,
		float(meta.get("y", 0)) + float(meta.get("height", 0)) * 0.5)
	var tower := _spawn_unit("CenterData" if is_center else "TowerData", "Tower", "Tower", team, pos)
	if tower == null:
		return null
	tower.sprite_anchor_y = 0.5
	var map_frames := _tower_frames(is_center)
	if map_frames != null:
		tower.frames = map_frames
		tower.sprite.sprite_frames = map_frames
	tower._sync_sprite_offset()
	tower.name = tower_name
	tower.max_hp = int(float(CENTER_HP if is_center else TOWER_HP) * tower_hp_mult)
	tower.hp = tower.max_hp
	tower._set_facing(-1 if team == TEAM_AKATSUKI else 1)
	tower._update_hp_bar()
	if tower._hp_bar != null:
		tower._hp_bar.visible = false
	tower.health_changed.connect(_on_tower_damaged.bind(tower))
	tower.died.connect(_on_tower_died)
	return tower

func _tower_frames(is_center: bool) -> SpriteFrames:
	var atlas := "Unit/Tower/Tower%d" % map_id
	var frame_name := "htower" if is_center else "tower"
	var tex := UiAtlas.texture(atlas, frame_name)
	if tex == null:
		return null
	var sf := SpriteFrames.new()
	sf.add_animation(&"Idle")
	sf.set_animation_loop(&"Idle", true)
	sf.set_animation_speed(&"Idle", 5.0)
	sf.add_frame(&"Idle", tex)
	sf.add_animation(&"Dead")
	sf.set_animation_loop(&"Dead", false)
	sf.set_animation_speed(&"Dead", 10.0)
	sf.add_frame(&"Dead", tex)
	return sf

func _spawn_unit(unit_name: String, kind: String, spawn_role: String, unit_team: int, pos: Vector2) -> BattleCharacter:
	var resolved := UnitLoader.resolve(unit_name, kind)
	if resolved.data == null:
		push_warning("Battle: cannot spawn %s (kind %s)" % [unit_name, kind])
		return null
	var packed: PackedScene = load(UNIT_SCENE)
	if packed == null:
		return null
	var unit: BattleCharacter = packed.instantiate()
	unit.unit_data = resolved.data
	unit.frames = resolved.frames
	unit.role = spawn_role
	unit.team = unit_team
	unit.is_player = false
	unit.ai_enabled = false
	unit.reborn_enabled = false
	add_child(unit)
	unit.global_position = pos
	return unit

func _spawn_frog_wave() -> void:
	_spawn_frog_side(TEAM_KONOHA, k_frog_name, FROG_KONOHA_X)
	_spawn_frog_side(TEAM_AKATSUKI, a_frog_name, _map_size.x - FROG_KONOHA_X)

func _spawn_frog_side(team: int, frog_name: String, base_x: float) -> void:
	for i in frog_count:
		var lane := ((5.5 - float(i) / 1.5) * 32.0) if i < int(frog_count / 2.0) else ((3.5 - float(i) / 1.5) * 32.0)
		var y := _map_size.y - lane
		var frog := _spawn_unit(frog_name, "Frog", "Frog", team, Vector2(base_x, y))
		if frog == null:
			continue
		frog.main_pos_y = y
		frog.allow_skills = false
		frog.ai_enabled = true
		frog.arena_min_y = player.arena_min_y
		frog.arena_max_y = player.arena_max_y
		frog._set_facing(1 if team == TEAM_KONOHA else -1)

func _on_tower_damaged(_hp: int, _max_hp: int, tower: BattleCharacter) -> void:
	if tower == null:
		return
	if tower._hp_bar != null:
		tower._hp_bar.visible = true
	if float(tower.hp) / maxf(1.0, float(tower.max_hp)) > GUARDIAN_TRIGGER:
		return
	if guardians_per_tower:
		if not _tower_guardians.has(tower.name):
			_tower_guardians[tower.name] = true
			_spawn_guardian_garrison(tower)
		return
	if hardcore and not _guardian_spawned.get(tower.team, false) and _is_center_tower(tower):
		_spawn_guardian(tower.team)

func _is_center_tower(tower: BattleCharacter) -> bool:
	return tower.name.ends_with("Center")

func _tower_rank(tower: BattleCharacter) -> int:
	var ahead := 0
	var tower_list: Array = _towers.get(tower.team, [])
	for node in tower_list:
		var t := node as BattleCharacter
		if t == null or not is_instance_valid(t) or t == tower:
			continue
		var closer := false
		if tower.team == TEAM_KONOHA:
			closer = t.global_position.x > tower.global_position.x
		else:
			closer = t.global_position.x < tower.global_position.x
		if closer:
			ahead += 1
	return ahead + 1

func _spawn_guardian_garrison(tower: BattleCharacter) -> void:
	var count := clampi(_tower_rank(tower), 1, 6)
	for i in count:
		_spawn_guardian(tower.team, i)

func _spawn_guardian(for_team := -1, slot := 0) -> void:
	if for_team < 0:
		for_team = _enemy_team
	_guardian_spawned[for_team] = true
	var guard_name := "Han" if (slot + randi()) % 2 == 0 else "Roshi"
	var home_x := (_map_size.x - GUARDIAN_LEFT_X) if for_team == TEAM_AKATSUKI else GUARDIAN_LEFT_X
	var pos := Vector2(home_x, _map_size.y - GUARDIAN_SPAWN_Y)
	if slot > 0:
		pos.x += float((slot % 3) - 1) * 48.0
	var guardian := _spawn_unit(guard_name, "Guardian", "Hero", for_team, pos)
	if guardian == null:
		return
	guardian.spawn_point = pos
	guardian.ai_enabled = true
	guardian.reborn_enabled = false
	guardian.gear_enabled = false
	guardian.main_pos_y = pos.y
	guardian.level = 6
	guardian._update_hp_bottom()
	guardian._set_facing(-1 if for_team == TEAM_AKATSUKI else 1)
	_apply_arena(guardian)
	var hud := _hud()
	if hud != null:
		hud.track_minimap(guardian, "guardian")

func _on_tower_died(tower: BattleCharacter) -> void:
	if not _towers.has(tower.team):
		return
	var hud := _hud()
	var s := tower.slayer
	if s != null and s.master_unit != null:
		s = s.master_unit
	if s != null and s.role != "Frog" and hud != null:
		hud.report_kill(s.unit_name, "Tower", s.kill_num, true)
	if hud != null:
		hud.mark_tower_destroyed(tower)
	_towers[tower.team].erase(tower)
	_check_towers()

func _check_towers() -> void:
	if _finished:
		return
	_update_frog_tiers()
	if _tower_total[1] == 0 and _tower_total[2] == 0:
		return
	if _towers[TEAM_KONOHA].is_empty():
		_end_match(TEAM_AKATSUKI)
	elif _towers[TEAM_AKATSUKI].is_empty():
		_end_match(TEAM_KONOHA)

func _update_frog_tiers() -> void:
	var konoha: int = _towers[TEAM_KONOHA].size()
	var akatsuki: int = _towers[TEAM_AKATSUKI].size()
	var k_t1 := int(ceil(float(maxi(1, _tower_total[TEAM_KONOHA])) * 2.0 / 3.0))
	var k_t2 := int(ceil(float(maxi(1, _tower_total[TEAM_KONOHA])) / 3.0))
	var a_t1 := int(ceil(float(maxi(1, _tower_total[TEAM_AKATSUKI])) * 2.0 / 3.0))
	var a_t2 := int(ceil(float(maxi(1, _tower_total[TEAM_AKATSUKI])) / 3.0))
	if konoha <= k_t1:
		a_frog_name = "PainFrog"
		k_exp_bound = 50
	if konoha <= k_t2:
		a_frog_name = "ObitoFrog"
		k_exp_bound = 100
	if akatsuki <= a_t1:
		k_frog_name = "IzumoFrog"
		a_exp_bound = 50
	if akatsuki <= a_t2:
		k_frog_name = "KakashiFrog"
		a_exp_bound = 100
	exp_bound = k_exp_bound
	for h in _heroes:
		if h == null or not is_instance_valid(h):
			continue
		if h.team == TEAM_KONOHA:
			h.battle_condition = konoha - akatsuki
			if konoha <= k_t2:
				h.is_base_danger = true
		else:
			h.battle_condition = akatsuki - konoha
			if akatsuki <= a_t2:
				h.is_base_danger = true

func _end_match(winner_team: int) -> void:
	if _finished:
		return
	_finished = true
	var won := winner_team == _player_team
	var seconds := int(_elapsed)
	var is_hardcore := bool(_mode.get("hardcore", true))
	var score := _result_score(player.kill_num - player.dead_num, seconds, is_hardcore)
	var reward: Dictionary = {}
	var save := get_node_or_null("/root/SaveGame")
	if save != null:
		reward = save.record_match(player.unit_name, won, player.kill_num, player.dead_num, seconds, score, is_hardcore)
	else:
		reward = {"reward": 0, "extra": 0, "total": 0, "rank": "Defeat" if not won else "C", "wins": 0, "new_best": false}
	if result:
		result.text = ""
	var screen := ResultScreen.new()
	screen.name = "ResultScreen"
	add_child(screen)
	screen.setup({
		"won": won,
		"rank": str(reward.get("rank", "C")),
		"reward": reward,
		"score": score,
		"seconds": seconds,
		"hardcore": is_hardcore,
		"player": player,
		"heroes": _heroes,
		"player_team": _player_team,
		"all_heroes": bool(_mode.get("all_heroes", false)),
	})

func _result_score(kill_dead: int, total_seconds: int, is_hardcore: bool) -> float:
	var minutes := total_seconds / 60.0
	if is_hardcore:
		if total_seconds > 900:
			return ((kill_dead / minutes) / 3.0) * 100.0
		return ((kill_dead - ((minutes - 15.0) * 3.0)) / 45.0) * 100.0
	if total_seconds > 600:
		return ((kill_dead / minutes) / 4.0) * 100.0
	return ((kill_dead - ((minutes - 10.0) * 4.0)) / 40.0) * 100.0

func _update_hud(_hp: int, _mx: int) -> void:
	if status == null:
		return
	status.text = "%s  HP %d/%d      %s  HP %d/%d" % [
		player.display_name, player.hp, player.max_hp,
		enemy.display_name, enemy.hp, enemy.max_hp]

func _hud() -> BattleHUD:
	return get_node_or_null("BattleHUD") as BattleHUD

func _report_kill(who: BattleCharacter) -> void:
	var s := who.slayer
	if s != null and s.master_unit != null:
		s = s.master_unit
	if s == null or s == who or s.role == "Frog":
		return
	var hud := _hud()
	if hud != null:
		hud.report_kill(s.unit_name, who.unit_name, s.kill_num, false)

func _on_died(who: BattleCharacter) -> void:
	if _finished or who == null:
		return
	var winner := 3 - who.team
	_scores[winner] = _scores.get(winner, 0) + 1
	_update_hud(0, 0)
	_report_kill(who)

	var target := int(_mode.get("kill_target", 0))
	if target > 0 and int(_scores.get(winner, 0)) >= target:
		_end_match(winner)
		return

	if who.reborn_enabled:
		return
	_end_match(winner)

func spawn_damage_text(pos: Vector2, value: int, critical: int, incoming := false) -> void:
	var label := Label.new()
	label.text = ("-%d" % value) if incoming else str(value)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color",
		Color(1.0, 0.42, 0.36) if incoming else _crit_color(critical))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 3)
	label.position = pos + Vector2(-8, -18)
	label.z_index = 200
	add_child(label)
	var tw := label.create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "position:y", label.position.y - 22.0, 0.5)
	tw.tween_property(label, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback(label.queue_free)

func spawn_coin_display(pos: Vector2, amount: int) -> void:
	var holder := Node2D.new()
	holder.position = pos
	holder.z_index = 200
	add_child(holder)
	var coin := Sprite2D.new()
	coin.texture = UiAtlas.texture("Effects/DamageEffect", "coin")
	if coin.texture != null:
		coin.position = Vector2(14, 0)
		holder.add_child(coin)
	var label := Label.new()
	label.text = "+%d" % amount
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 3)
	label.size = Vector2(40, 12)
	label.position = Vector2(-20, -6)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	holder.add_child(label)
	var tw := holder.create_tween()
	tw.set_parallel(true)
	tw.tween_property(holder, "position:y", holder.position.y - 12.0, 0.5)
	tw.tween_property(holder, "modulate:a", 0.0, 0.8)
	tw.chain().tween_callback(holder.queue_free)

func _crit_color(critical: int) -> Color:
	if critical <= 20:
		return Color.WHITE
	elif critical <= 40:
		return Color(1.0, 0.9, 0.2)
	return Color(1.0, 0.3, 0.2)

var _ougi_layer: CanvasLayer
var _ougi_blend: Polygon2D = null
var _ougi_caster: BattleCharacter = null
var _ougi_caster_z := 0
var _ougi_caster_zrel := true
var _ougi_hidden_fx: Array[Node] = []

func play_ougi_cutin(unit_name: String, unit_team: int, play_voice := true,
		caster: BattleCharacter = null) -> void:
	if not cutin_enabled:
		OugiCutIn.play_voice_static(unit_name, play_voice, self)
		return
	if _ougi_layer != null or _finished:
		return
	if UiAtlas.texture("Ougis2", "%s_CutIn.png" % unit_name) == null:
		return
	ScreenFx.flash(Color.WHITE, 0.25, 0.5)
	focus_camera_on_caster(caster)
	_build_ougi_blend(caster)
	_ougi_layer = CanvasLayer.new()
	_ougi_layer.name = "OugiLayer"
	_ougi_layer.layer = 9
	_ougi_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ougi_layer)
	var cut := OugiCutIn.new()
	cut.name = "OugiCutIn"
	_ougi_layer.add_child(cut)
	cut.setup(unit_name, unit_team, _player_team, play_voice)
	cut.finished.connect(_on_ougi_finished)
	_set_world_fx_visible(false)
	get_tree().paused = true

func _set_world_fx_visible(show_fx: bool) -> void:
	if show_fx:
		for n in _ougi_hidden_fx:
			if is_instance_valid(n):
				n.visible = true
		_ougi_hidden_fx.clear()
		return
	_ougi_hidden_fx.clear()
	for n in get_tree().get_nodes_in_group("vfx"):
		if is_instance_valid(n) and n.visible:
			n.visible = false
			_ougi_hidden_fx.append(n)

func _build_ougi_blend(caster: BattleCharacter) -> void:
	_ougi_caster = caster if (caster != null and is_instance_valid(caster)) else null
	var center := Vector2.ZERO
	if _ougi_caster != null:
		center = _ougi_caster.global_position
	elif _camera != null and is_instance_valid(_camera):
		center = _camera.get_screen_center_position()
	var half := Vector2(4000.0, 4000.0)
	var poly := Polygon2D.new()
	poly.name = "OugiBlend"
	poly.polygon = PackedVector2Array([
		center + Vector2(-half.x, -half.y),
		center + Vector2(half.x, -half.y),
		center + Vector2(half.x, half.y),
		center + Vector2(-half.x, half.y)])
	poly.color = Color(0.0, 0.0, 0.0, 200.0 / 255.0)
	poly.z_as_relative = false
	poly.z_index = 1000
	add_child(poly)
	_ougi_blend = poly
	if _ougi_caster != null:
		_ougi_caster_z = _ougi_caster.z_index
		_ougi_caster_zrel = _ougi_caster.z_as_relative
		_ougi_caster.z_as_relative = false
		_ougi_caster.z_index = 2000

func _on_ougi_finished() -> void:
	get_tree().paused = false
	_set_world_fx_visible(true)
	_restore_camera_focus()
	if _ougi_blend != null and is_instance_valid(_ougi_blend):
		_ougi_blend.queue_free()
	_ougi_blend = null
	if _ougi_caster != null and is_instance_valid(_ougi_caster):
		_ougi_caster.z_index = _ougi_caster_z
		_ougi_caster.z_as_relative = _ougi_caster_zrel
	_ougi_caster = null
	if _ougi_layer != null and is_instance_valid(_ougi_layer):
		_ougi_layer.queue_free()
	_ougi_layer = null

func spawn_effect(effect_type: String, source: BattleCharacter) -> void:
	var spec := EffectDefs.resolve(effect_type)
	if spec.is_empty():
		return
	var fx := Effect.new()
	fx.name = "Fx_" + effect_type
	add_child(fx)
	if _ougi_layer != null:
		fx.visible = false
		_ougi_hidden_fx.append(fx)
	var off := Vector2(float(spec.get("offset_x", 0.0)), float(spec.get("offset_y", 0.0)))
	if source != null and bool(spec.get("on_body", false)):
		off.y -= source.body_h * float(spec.get("body_y", 0.5))
	fx.global_position = (source.global_position if source != null else Vector2.ZERO) + off
	fx.apply(spec)
