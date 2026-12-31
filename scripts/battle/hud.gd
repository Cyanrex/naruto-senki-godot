class_name BattleHUD
extends CanvasLayer

const DESIGN_H := 320.0
const BTN_SCALE := 0.8
const UI := "UI"
const MAP := "Map"
const HPBAR := "UI/hpBar/hpBar"
const FONT_DEFAULT := 36.0
const FONT_SCORE := 48.0
const FONT_COIN := 10.0
const SCORE_BLUE := Color("1177cc")
const SCORE_RED := Color("ff0000")
const GEAR_BG_SLOTS := [
	{"id": "gear_a", "x": 0.0, "y": 228.0},
	{"id": "gear_b", "x": 35.0, "y": 208.0},
	{"id": "gear_c", "x": 70.0, "y": 228.0},
]

const TRAIN_COG_PATH := "res://assets/ui/cogwheel.png"
const TRAIN_GOLD := Color("#ffd76a")
const TRAIN_CONTROLS := [
	{"key": "no_cd", "label": "NO CD", "toggle": true, "col": 0, "row": 0, "span": 1},
	{"key": "speed", "label": "SPEED", "toggle": true, "col": 1, "row": 0, "span": 1},
	{"key": "full_ckr", "label": "FULL CKR", "toggle": false, "col": 0, "row": 1, "span": 1},
	{"key": "max_lv", "label": "MAX LV", "toggle": false, "col": 1, "row": 1, "span": 1},
	{"key": "add_coin", "label": "+3000 COIN", "toggle": false, "col": 0, "row": 2, "span": 1},
	{"key": "heal_reset", "label": "HEAL / RESET", "toggle": false, "col": 1, "row": 2, "span": 1},
	{"key": "dummy_attack", "label": "DUMMY", "toggle": true, "col": 0, "row": 3, "span": 2},
]

var scale_s := 1.0
var design_w := 570.0
var player: BattleCharacter

var _root: Control
var _joy_region: Control
var _joy_base: Sprite2D
var _joy_thumb: Sprite2D
var _joy_thumb_home := Vector2.ZERO
var _joy_base_center := Vector2.ZERO
var _joy_active := false

var _hp_label: Label
var _exp_label: Label
var _coin_label: Label
var _kill_label: Label
var _dead_label: Label
var _kono_label: Label
var _aka_label: Label
var _clock: Label
var _pause_label: Label
var _pause_btn: TextureButton

var _mini_layer: Node2D
var _mini_units: Array = []

var _buttons := {}
var _paused := false
var _pause_layer: PauseLayer
var _shop: GearShop
var _layout_editor: LayoutEditor
var _movable := {}
var _joy_home_center := Vector2(68, 56)
var _gear_face: TextureButton
var _gear_slots := {}
var _face_unit := ""
var _action_form := ""
var _ougi_lock := {}
var _ougi_gauge := {}

var _training_btn: TextureButton
var _training_panel: Panel
var _training_rows := {}
var _training_panel_open := false

var _report_queue: Array = []
var _report_active := false
var _spc_shown := {}
var _spc: Sprite2D = null
var _suppress_opening := false

func _ready() -> void:
	layer = 10
	_build()
	get_viewport().size_changed.connect(_rebuild)

func _rebuild() -> void:
	if _root != null:
		_root.queue_free()
	_report_active = false
	_spc = null
	if _layout_editor != null and is_instance_valid(_layout_editor):
		_layout_editor.queue_free()
	_layout_editor = null
	_buttons.clear()
	_gear_slots.clear()
	_movable.clear()
	_ougi_lock.clear()
	_ougi_gauge.clear()
	_training_btn = null
	_training_panel = null
	_training_rows.clear()
	_mini_layer = null
	for entry in _mini_units:
		entry["sprite"] = null
	_build()
	if not _report_queue.is_empty():
		_show_next_report()

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * scale_s, (DESIGN_H - cy) * scale_s)

func _tl(x: float, y: float, _w: float, h: float) -> Vector2:
	return Vector2(x * scale_s, (DESIGN_H - y - h) * scale_s)

func _add_sprite(atlas: String, frame: String, top_left: Vector2, z: int, centered := false, center := Vector2.ZERO) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = centered
	sp.position = center if centered else top_left
	sp.scale = Vector2(scale_s, scale_s)
	sp.z_index = z
	_root.add_child(sp)
	return sp

func _add_label(text: String, x: float, y: float, w: float, h: float, font_px: float, align := "left", color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(8, int(round(font_px * scale_s))))
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", maxi(1, int(1.5 * scale_s)))
	var bx := x
	if align == "right":
		bx = x - w
	elif align == "center":
		bx = x - w * 0.5
	l.position = _tl(bx, y, w, h)
	l.size = Vector2(w * scale_s, h * scale_s)
	if align == "right":
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	elif align == "center":
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.z_index = 4000
	_root.add_child(l)
	return l

func _layout_center(id: String, cx: float, cy: float) -> Vector2:
	return HudLayout.center(id, Vector2(cx, cy), design_w)

func _build() -> void:
	var vp := get_viewport().get_visible_rect().size
	scale_s = vp.y / DESIGN_H
	design_w = vp.x / scale_s

	_root = Control.new()
	_root.name = "Root"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	player = get_node_or_null("/root/Battle/Player")
	var battle := get_node_or_null("/root/Battle")
	if battle != null and is_instance_valid(battle.player):
		player = battle.player

	_build_joystick(vp)
	_build_status_plate()
	_build_gear_ui()
	_build_buttons()
	_build_minimap()
	_build_training_tools()
	_build_pause()
	_schedule_opening()

func _schedule_opening() -> void:
	if _suppress_opening:
		_suppress_opening = false
		return
	var tree := get_tree()
	if tree == null:
		return
	var t := tree.create_timer(0.5)
	t.timeout.connect(func() -> void:
		if is_instance_valid(_root):
			play_opening())

func play_opening() -> void:
	var sf := SpriteFrames.new()
	sf.add_animation("open")
	sf.set_animation_speed("open", 10.0)
	sf.set_animation_loop("open", false)
	for i in range(1, GameData.COM_COUNT):
		var tex := UiAtlas.texture("Ougis", "gameStart_%03d.png" % i)
		if tex != null:
			sf.add_frame("open", tex)
	if sf.get_frame_count("open") == 0:
		return
	var sp := AnimatedSprite2D.new()
	sp.sprite_frames = sf
	sp.scale = Vector2(scale_s, scale_s)
	var vp := get_viewport().get_visible_rect().size
	sp.position = vp * 0.5 + Vector2(32, 0) * scale_s
	sp.z_index = 4096
	_root.add_child(sp)
	sp.play("open")
	sp.animation_finished.connect(sp.queue_free)

func _build_joystick(_vp: Vector2) -> void:
	_joy_home_center = _layout_center("joystick", 68.0, 56.0)

	_joy_region = Control.new()
	_joy_region.name = "JoyRegion"
	_joy_region.mouse_filter = Control.MOUSE_FILTER_STOP
	_joy_region.gui_input.connect(_on_joy_input)
	_root.add_child(_joy_region)

	_joy_base = _add_sprite(UI, "JoyStickBg.png", Vector2.ZERO, 10)
	_joy_thumb = _add_sprite(UI, "JoyStick.png", Vector2.ZERO, 11)
	_movable["joystick"] = {"node": null, "default": Vector2(68, 56)}
	_apply_joystick_home()

func _apply_joystick_home() -> void:
	if _joy_base == null or not is_instance_valid(_joy_base):
		return
	var base_size := UiAtlas.size(UI, "JoyStickBg.png")
	if base_size == Vector2.ZERO:
		base_size = Vector2(80, 80)
	var thumb_size := UiAtlas.size(UI, "JoyStick.png")
	if thumb_size == Vector2.ZERO:
		thumb_size = Vector2(50, 50)
	var center := _px(_joy_home_center.x, _joy_home_center.y)
	_joy_base.position = center - base_size * scale_s * 0.5
	_joy_base_center = center
	_joy_thumb_home = center - thumb_size * scale_s * 0.5
	if _joy_thumb != null and is_instance_valid(_joy_thumb):
		_joy_thumb.position = _joy_thumb_home
	if _joy_region != null and is_instance_valid(_joy_region):
		var rsize := Vector2(maxf(150.0, base_size.x * 2.0), maxf(150.0, base_size.y * 2.0)) * scale_s
		_joy_region.position = center - rsize * 0.5
		_joy_region.size = rsize

func _build_status_plate() -> void:
	_add_sprite(UI, "status_bar_bg.png", _tl(0, 214, 159, 106), 0)

	var hp_font := FONT_DEFAULT * 0.35
	_hp_label = _add_label("0", 0.0, 266.0, 70.0, hp_font, hp_font)
	_exp_label = _add_label("0%", 94.0, 266.0, 44.0, hp_font, hp_font, "center")
	_coin_label = _add_label("0", 121.0, 259.0, 60.0, FONT_COIN, FONT_COIN)

	var count_font := FONT_DEFAULT * 0.26
	_add_sprite(UI, "kill_icon.png", _tl(design_w - 114, 252, 21, 22), 4000)
	_kill_label = _add_label("0", design_w - 98.5, 264.0 - count_font, 40.0, count_font, count_font)
	_add_sprite(UI, "dead_icon.png", _tl(design_w - 88, 256, 16, 17), 4000)
	_dead_label = _add_label("0", design_w - 75.0, 264.0 - count_font, 40.0, count_font, count_font)

	var score_font := FONT_SCORE * 0.35
	_kono_label = _add_label("0", design_w - 42.0, 274.0 - score_font, 40.0, score_font, score_font, "right", SCORE_BLUE)
	_aka_label = _add_label("0", design_w - 32.0, 274.0 - score_font, 40.0, score_font, score_font, "left", SCORE_RED)
	_add_label(":", design_w - 37.0, 276.0 - 18.0, 20.0, 18.0, 18.0, "center")

	_clock = _add_label("00:00", 25.0, 0.0, 60.0, 14.4, 14.4, "center")

func _build_buttons() -> void:
	var cx := design_w * 0.5
	_button("attack", "n_attack.png", design_w - 30, 30, 55, 1.0, "")
	_button("skill1", _skill_frame(1), cx - 82, 24, 44, BTN_SCALE, "skill_freeze.png", true)
	_button("skill2", _skill_frame(2), cx - 30, 24, 44, BTN_SCALE, "skill_freeze.png", true)
	_button("skill3", _skill_frame(3), cx + 22, 24, 44, BTN_SCALE, "skill_freeze.png", true)
	_button("ougi1", _skill_frame(4), cx + 74, 24, 44, BTN_SCALE, "skill_freeze.png")
	_button("ougi2", _skill_frame(5), cx + 126, 24, 44, BTN_SCALE, "skill_freeze.png")
	_ougi_lock["ougi1"] = _add_lock_label("ougi1", "LV2")
	_ougi_lock["ougi2"] = _add_lock_label("ougi2", "LV4")
	_button("item", "item1.png", 30, 129, 44, BTN_SCALE, "skill_freeze.png")
	_add_gear_slot("gear06", 6, "item2.png", 120, 95)
	_add_gear_slot("gear00", 0, "item3.png", 164, 95)
	_add_gear_slot("gear03", 3, "item4.png", 208, 95)

func _build_gear_ui() -> void:
	_gear_face = TextureButton.new()
	_gear_face.name = "gear_face"
	_gear_face.texture_normal = UiAtlas.texture(UI, "Kakashi_avator.png")
	_gear_face.ignore_texture_size = true
	_gear_face.stretch_mode = TextureButton.STRETCH_SCALE
	_gear_face.size = Vector2(100, 88) * scale_s
	_gear_face.position = _tl(0.0, DESIGN_H - 88.0, 100.0, 88.0)
	_gear_face.z_index = 100
	_gear_face.pressed.connect(_on_gear_face)
	_root.add_child(_gear_face)
	_face_unit = ""
	_sync_gear_face()

	for slot in GEAR_BG_SLOTS:
		_add_gear_bg_slot(str(slot["id"]), float(slot["x"]), float(slot["y"]))

func set_player(hero: BattleCharacter) -> void:
	if hero == null or not is_instance_valid(hero):
		return
	player = hero
	_face_unit = ""
	_sync_gear_face()

func _sync_gear_face() -> void:
	if _gear_face == null or not is_instance_valid(player):
		return
	var av_name := _ui_unit_name()
	if av_name == "" or av_name == _face_unit:
		return
	var frame := "%s_avator.png" % av_name
	var tex := UiAtlas.texture(UI, frame)
	if tex == null:
		return
	_face_unit = av_name
	_gear_face.texture_normal = tex
	_refresh_action_icons()
	var face_size := UiAtlas.size(UI, frame)
	if face_size == Vector2.ZERO:
		face_size = Vector2(100, 88)
	_gear_face.size = face_size * scale_s
	_gear_face.position = _tl(0.0, DESIGN_H - face_size.y, face_size.x, face_size.y)

func _refresh_action_icons() -> void:
	var slots := {"skill1": 1, "skill2": 2, "skill3": 3, "ougi1": 4, "ougi2": 5}
	for id in slots:
		var e: Dictionary = _buttons.get(id, {})
		if e.is_empty():
			continue
		var node: TextureButton = e["node"]
		node.texture_normal = UiAtlas.texture(UI, _skill_frame(slots[id]))

func _add_gear_bg_slot(id: String, x: float, y: float) -> void:
	var frame_size := UiAtlas.size(UI, "gearbg.png")
	if frame_size == Vector2.ZERO:
		frame_size = Vector2(36, 36)
	var btn := TextureButton.new()
	btn.name = id
	btn.texture_normal = UiAtlas.texture(UI, "gearbg.png")
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_SCALE
	btn.size = frame_size * scale_s
	btn.position = _tl(x, y, frame_size.x, frame_size.y)
	btn.z_index = 200
	btn.pressed.connect(_on_gear_slot.bind(id))
	_root.add_child(btn)

	var cd := TextureProgressBar.new()
	var freeze_tex := UiAtlas.texture(UI, "gear_freeze.png")
	cd.texture_progress = freeze_tex
	cd.fill_mode = TextureProgressBar.FILL_CLOCKWISE
	cd.max_value = 100.0
	cd.value = 0.0
	var freeze_size := freeze_tex.get_size() if freeze_tex != null else Vector2(36, 36)
	freeze_size.x = maxf(freeze_size.x, 1.0)
	freeze_size.y = maxf(freeze_size.y, 1.0)
	cd.size = freeze_size
	cd.scale = Vector2(btn.size.x / freeze_size.x, btn.size.y / freeze_size.y)
	cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cd.z_index = 201
	btn.add_child(cd)

	var plus := Sprite2D.new()
	plus.texture = UiAtlas.texture(UI, "gearsign.png")
	plus.centered = true
	plus.position = btn.size * 0.5
	plus.scale = Vector2(scale_s, scale_s)
	plus.z_index = 202
	btn.add_child(plus)

	var icon := Sprite2D.new()
	icon.centered = true
	icon.position = btn.size * 0.5
	icon.scale = Vector2(scale_s, scale_s) * 0.85
	icon.z_index = 203
	icon.visible = false
	btn.add_child(icon)

	_gear_slots[id] = {"node": btn, "cd": cd, "plus": plus, "icon": icon, "gear": -1}

func _on_gear_face() -> void:
	if is_instance_valid(player) and player.gear_enabled:
		_open_shop()

func _on_gear_slot(_id: String) -> void:
	if is_instance_valid(player) and player.gear_enabled:
		_open_shop()

func _add_gear_slot(id: String, gear_type: int, frame: String, cx: float, cy: float) -> void:
	_button(id, frame, cx, cy, 40, BTN_SCALE, "gear_freeze.png", true)
	var e: Dictionary = _buttons.get(id, {})
	if e.is_empty():
		return
	e["gear"] = gear_type
	e.node.visible = false

func _ui_unit_name() -> String:
	var n := player.unit_name if player != null else "Kakashi"
	if n == "RockLee":
		return "Lee"
	return n

func _skill_frame(idx: int) -> String:
	var unit_name := _ui_unit_name()
	var f := "%s_skill%d.png" % [unit_name, idx]
	if player != null:
		if unit_name == "Kakashi" and player._skill_change_buff != 0:
			if idx == 1:
				f = "Kakashi_skill1_1.png"
			elif idx == 2:
				f = "Kakashi_skill2_1.png"
		elif unit_name == "Minato" and player._skill_change_buff == 17 and idx == 1:
			f = "Minato_skill1_1.png"
	if UiAtlas.texture(UI, f) == null:
		f = "n_attack.png"
	return f

func _button(id: String, frame: String, cx: float, cy: float, size: int, bscale: float, freeze: String, number := false) -> void:
	var b := TextureButton.new()
	b.name = id
	b.texture_normal = UiAtlas.texture(UI, frame)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	var btn_scale := HudLayout.button_scale()
	var w := float(size) * bscale * btn_scale
	var d := _layout_center(id, cx, cy)
	b.size = Vector2(w, w) * scale_s
	b.position = _px(d.x, d.y) - Vector2(w, w) * scale_s * 0.5
	b.pivot_offset = b.size * 0.5
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.z_index = 100
	_root.add_child(b)

	var cd: TextureProgressBar = null
	if freeze != "":
		cd = TextureProgressBar.new()
		var freeze_tex := UiAtlas.texture(UI, freeze)
		cd.texture_progress = freeze_tex
		cd.fill_mode = TextureProgressBar.FILL_CLOCKWISE
		cd.max_value = 100.0
		cd.value = 0.0
		cd.nine_patch_stretch = false
		var tex_size := freeze_tex.get_size() if freeze_tex != null else Vector2(42, 42)
		tex_size.x = maxf(tex_size.x, 1.0)
		tex_size.y = maxf(tex_size.y, 1.0)
		cd.size = tex_size
		cd.scale = Vector2(b.size.x / tex_size.x, b.size.y / tex_size.y)
		cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cd.z_index = 101
		b.add_child(cd)

	var entry := {"node": b, "cd": cd, "timer": 0.0, "max": 0.0}
	if number:
		var lbl := Label.new()
		lbl.text = ""
		lbl.add_theme_font_size_override("font_size", maxi(8, int(11.0 * scale_s * btn_scale)))
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl.add_theme_constant_override("outline_size", maxi(1, int(2.0 * scale_s)))
		lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.z_index = 102
		b.add_child(lbl)
		entry["label"] = lbl
	_buttons[id] = entry
	_movable[id] = {"node": b, "default": Vector2(cx, cy)}
	if id == "attack":
		b.button_down.connect(_on_attack_down)
		b.button_up.connect(_on_attack_up)
	else:
		b.pressed.connect(_on_button_pressed.bind(id))

func _add_lock_label(id: String, text: String) -> Label:
	var e: Dictionary = _buttons.get(id, {})
	if e.is_empty():
		return null
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", maxi(8, int(10.0 * scale_s * HudLayout.button_scale())))
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", maxi(1, int(2.0 * scale_s)))
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.z_index = 103
	e.node.add_child(lbl)
	return lbl

func _build_minimap() -> void:
	_pause_btn = TextureButton.new()
	_pause_btn.name = "Minimap"
	_pause_btn.texture_normal = UiAtlas.texture(MAP, "minimap_bg.png")
	_pause_btn.ignore_texture_size = true
	_pause_btn.stretch_mode = TextureButton.STRETCH_SCALE
	_pause_btn.size = Vector2(121, 65) * scale_s
	_pause_btn.position = _tl(design_w - 121, 320 - 65, 121, 65)
	_pause_btn.z_index = 100
	_root.add_child(_pause_btn)
	_pause_btn.pressed.connect(_on_pause_pressed)

	_mini_layer = Node2D.new()
	_mini_layer.name = "MiniIcons"
	_mini_layer.position = _px(design_w - 112.0, 320.0 - 38.0)
	_mini_layer.z_index = 500
	_root.add_child(_mini_layer)
	for entry in _mini_units:
		_spawn_mini_icon(entry)

func _is_training_match() -> bool:
	var cfg := get_node_or_null("/root/GameConfig")
	if cfg != null:
		return str(cfg.mode) == "training"
	var battle := get_node_or_null("/root/Battle")
	return battle != null and bool(battle.get("training_mode"))

func _build_training_tools() -> void:
	if not _is_training_match():
		return

	var cog_tex: Texture2D = null
	if ResourceLoader.exists(TRAIN_COG_PATH):
		cog_tex = load(TRAIN_COG_PATH)
	var cog_size := Vector2(36, 36)
	_training_btn = TextureButton.new()
	_training_btn.name = "TrainingTools"
	_training_btn.texture_normal = cog_tex
	_training_btn.ignore_texture_size = true
	_training_btn.stretch_mode = TextureButton.STRETCH_SCALE
	_training_btn.size = cog_size * scale_s
	_training_btn.position = _tl(design_w - 121.0 - cog_size.x - 6.0, 272.0,
		cog_size.x, cog_size.y)
	_training_btn.z_index = 102
	_training_btn.pressed.connect(_toggle_training_panel)
	_root.add_child(_training_btn)

	var pw := 196.0
	var ph := 128.0
	_training_panel = Panel.new()
	_training_panel.name = "TrainingPanel"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.09, 0.90)
	sb.border_color = TRAIN_GOLD
	sb.set_border_width_all(maxi(1, int(2 * scale_s)))
	sb.set_corner_radius_all(maxi(2, int(3 * scale_s)))
	_training_panel.add_theme_stylebox_override("panel", sb)
	_training_panel.size = Vector2(pw, ph) * scale_s
	_training_panel.position = _tl(design_w - pw - 6.0, 122.0, pw, ph)
	_training_panel.z_index = 103
	_training_panel.visible = _training_panel_open
	_root.add_child(_training_panel)

	var title := Label.new()
	title.text = "TRAINING"
	title.add_theme_font_size_override("font_size", maxi(9, int(11 * scale_s)))
	title.add_theme_color_override("font_color", TRAIN_GOLD)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", maxi(1, int(2 * scale_s)))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0.0, 3.0 * scale_s)
	title.size = Vector2(pw, 15.0) * scale_s
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_training_panel.add_child(title)

	var pad := 6.0
	var gap := 6.0
	var row_h := 22.0
	var row_gap := 4.0
	var top_y := 22.0
	var half_w := (pw - pad * 2.0 - gap) * 0.5
	var full_w := pw - pad * 2.0

	for spec in TRAIN_CONTROLS:
		var key := str(spec["key"])
		var label := str(spec["label"])
		var col := int(spec["col"])
		var row := int(spec["row"])
		var span := int(spec["span"])
		var bw := full_w if span >= 2 else half_w
		var bx := pad + float(col) * (half_w + gap)
		var by := top_y + float(row) * (row_h + row_gap)

		var btn := Button.new()
		btn.name = "Train_" + key
		btn.text = label
		btn.focus_mode = Control.FOCUS_NONE
		btn.size = Vector2(bw, row_h) * scale_s
		btn.position = Vector2(bx, by) * scale_s
		btn.add_theme_font_size_override("font_size", maxi(8, int(9 * scale_s)))
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_color_override("font_outline_color", Color.BLACK)
		btn.add_theme_constant_override("outline_size", maxi(1, int(1.5 * scale_s)))
		for state in ["normal", "hover", "pressed", "focus"]:
			var st := StyleBoxFlat.new()
			var base_bg := Color(0.12, 0.14, 0.18, 0.95)
			st.bg_color = base_bg.lightened(0.1) if state != "normal" else base_bg
			st.border_color = TRAIN_GOLD
			st.set_border_width_all(maxi(1, int(1.5 * scale_s)))
			st.set_corner_radius_all(maxi(1, int(2 * scale_s)))
			btn.add_theme_stylebox_override(state, st)
		btn.pressed.connect(_on_training_action.bind(key))
		_training_panel.add_child(btn)
		_training_rows[key] = {"button": btn, "label": label, "toggle": bool(spec["toggle"])}

	_refresh_training_controls()

func _toggle_training_panel() -> void:
	if _training_panel == null or not is_instance_valid(_training_panel):
		return
	_training_panel_open = not _training_panel.visible
	_training_panel.visible = _training_panel_open
	if _training_panel.visible:
		_refresh_training_controls()

func _on_training_action(key: String) -> void:
	var battle := get_node_or_null("/root/Battle")
	if battle == null:
		return
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx("res://assets/audio/Menu/chang_btn.ogg")
	match key:
		"no_cd":
			battle.set_training_no_cd(not bool(battle.training_no_cd))
		"speed":
			battle.set_training_speed(not bool(battle.training_speed))
		"full_ckr":
			battle.training_full_ckr()
		"max_lv":
			battle.training_max_level()
		"add_coin":
			battle.training_add_coin(3000)
		"dummy_attack":
			battle.set_training_dummy_attack(not bool(battle.training_dummy_attack))
		"heal_reset":
			battle.training_heal_reset()
	_refresh_training_controls()

func _refresh_training_controls() -> void:
	var battle := get_node_or_null("/root/Battle")
	if battle == null:
		return
	for key in _training_rows:
		var row: Dictionary = _training_rows[key]
		var btn: Button = row.get("button")
		if btn == null or not is_instance_valid(btn):
			continue
		if not bool(row.get("toggle", false)):
			continue
		var on := false
		var text := ""
		match key:
			"no_cd":
				on = bool(battle.training_no_cd)
				text = "NO CD: %s" % ("ON" if on else "OFF")
			"speed":
				on = bool(battle.training_speed)
				text = "SPEED: %s" % ("ON" if on else "OFF")
			"dummy_attack":
				on = bool(battle.training_dummy_attack)
				text = "DUMMY: %s" % ("ATTACK" if on else "IDLE")
		btn.text = text
		var active_color := Color("#ff8d8d") if key == "dummy_attack" else Color("#8dff8d")
		btn.add_theme_color_override("font_color", active_color if on else Color.WHITE)
		var bg_on := Color(0.32, 0.10, 0.10, 0.95) if key == "dummy_attack" else Color(0.10, 0.24, 0.10, 0.95)
		var bg_off := Color(0.12, 0.14, 0.18, 0.95)
		for state in ["normal", "hover", "pressed", "focus"]:
			var sb := btn.get_theme_stylebox(state) as StyleBoxFlat
			if sb != null:
				var c := bg_on if on else bg_off
				sb.bg_color = c.lightened(0.1) if state != "normal" else c

func track_minimap(unit: BattleCharacter, kind: String) -> void:
	if unit == null or not is_instance_valid(unit):
		return
	for entry in _mini_units:
		if entry["unit"] == unit:
			return
	var entry := {"unit": unit, "kind": kind, "sprite": null, "frame": "", "pos": Vector2.ZERO}
	_mini_units.append(entry)
	if _mini_layer != null and is_instance_valid(_mini_layer):
		_spawn_mini_icon(entry)

func _spawn_mini_icon(entry: Dictionary) -> void:
	var sp := Sprite2D.new()
	var frame := _mini_frame(entry)
	sp.texture = UiAtlas.texture(MAP, frame)
	sp.scale = Vector2(scale_s, scale_s)
	sp.z_index = 500
	if str(entry["kind"]) == "tower":
		sp.centered = true
	else:
		sp.centered = false
		sp.offset = Vector2(-sp.texture.get_width() * 0.5, -float(sp.texture.get_height()))
	_mini_layer.add_child(sp)
	entry["sprite"] = sp
	entry["frame"] = frame
	if entry.get("unit") == null:
		sp.position = entry.get("pos", Vector2.ZERO)
	else:
		_update_mini_icon(entry)

func _mini_pos(unit) -> Vector2:
	var battle := get_node_or_null("/root/Battle")
	var map_h := float(battle._map_size.y) if battle != null else 320.0
	var map_w := float(battle._map_size.x) if battle != null else 3072.0
	var x_scale := 96.0 / maxf(1.0, map_w / 32.0)
	var pos: Vector2 = unit.global_position
	var source_y := map_h - pos.y
	var tile_x := floorf(pos.x / 32.0)
	var tile_y := floorf(source_y / 32.0)
	return Vector2(tile_x * x_scale, -tile_y * 5.0) * scale_s

func _mini_frame(entry: Dictionary) -> String:
	var unit = entry.get("unit")
	var kind := str(entry["kind"])
	if kind == "tower":
		if unit == null or unit.is_dead:
			return "tower_icon3.png"
		return "tower_icon1.png" if unit.team == _mini_player_team() else "tower_icon2.png"
	if kind == "guardian":
		return "guardian_icon.png"
	if unit == null:
		return "enemy_icon.png"
	if unit.is_player:
		return "player_icon.png"
	return "com_icon.png" if unit.team == _mini_player_team() else "enemy_icon.png"

func _mini_player_team() -> int:
	var battle := get_node_or_null("/root/Battle")
	return int(battle._player_team) if battle != null else 1

func mark_tower_destroyed(tower: BattleCharacter) -> void:
	for entry in _mini_units:
		if entry.get("unit") == tower:
			entry["unit"] = null
			entry["frame"] = "tower_icon3.png"
			var sp = entry.get("sprite")
			if sp != null and is_instance_valid(sp):
				sp.texture = UiAtlas.texture(MAP, "tower_icon3.png")
				sp.visible = true
			return

func _update_minimap() -> void:
	for i in range(_mini_units.size() - 1, -1, -1):
		var entry: Dictionary = _mini_units[i]
		var unit = entry.get("unit")
		if unit == null:
			continue
		if not is_instance_valid(unit):
			var dead_sprite = entry.get("sprite")
			if dead_sprite != null and is_instance_valid(dead_sprite):
				dead_sprite.queue_free()
			_mini_units.remove_at(i)
			continue
		_update_mini_icon(entry)

func _update_mini_icon(entry: Dictionary) -> void:
	var sp = entry.get("sprite")
	var unit = entry.get("unit")
	if sp == null or not is_instance_valid(sp) or unit == null:
		return
	var frame := _mini_frame(entry)
	if frame != entry["frame"]:
		entry["frame"] = frame
		sp.texture = UiAtlas.texture(MAP, frame)
	if str(entry["kind"]) == "tower":
		sp.visible = true
	else:
		sp.visible = not unit.is_dead and unit.is_shown
	if sp.visible:
		sp.position = _mini_pos(unit)
		entry["pos"] = sp.position

func _build_pause() -> void:
	var vp := get_viewport().get_visible_rect().size
	_pause_label = Label.new()
	_pause_label.text = "PAUSED"
	_pause_label.add_theme_font_size_override("font_size", int(28 * scale_s))
	_pause_label.add_theme_color_override("font_color", Color.WHITE)
	_pause_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_pause_label.add_theme_constant_override("outline_size", 4)
	_pause_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_label.size = Vector2(240, 44) * scale_s
	_pause_label.position = Vector2(vp.x * 0.5 - 120 * scale_s, vp.y * 0.35)
	_pause_label.visible = false
	_pause_label.z_index = 4096
	_root.add_child(_pause_label)

func _on_joy_input(event: InputEvent) -> void:
	var origin := _joy_region.position
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_joy_begin()
				_joystick_dir(event.position + origin)
			else:
				_joy_release()
	elif event is InputEventMouseMotion and _joy_active:
		_joystick_dir(event.position + origin)
	elif event is InputEventScreenDrag and _joy_active:
		_joystick_dir(event.position + origin)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_joy_begin()
			_joystick_dir(event.position + origin)
		else:
			_joy_release()

func _joy_begin() -> void:
	_joy_active = true
	_joy_base_center = _px(_joy_home_center.x, _joy_home_center.y)
	if _joy_thumb != null and is_instance_valid(_joy_thumb):
		_joy_thumb.position = _joy_thumb_home

func _joystick_dir(local: Vector2) -> void:
	var sp := local - _joy_base_center
	var dist := sp.length()
	var dir := Vector2.ZERO
	if dist > 0.01:
		dir = _quantize(sp.angle())
	_joy_thumb.position = _joy_thumb_home + dir * minf(dist, 26.5 * scale_s)
	if player != null:
		player.virtual_dir = dir

func _quantize(ang: float) -> Vector2:
	var d := rad_to_deg(ang)
	if d >= -22.5 and d < 22.5:
		return Vector2(1, 0)
	elif d >= 22.5 and d < 67.5:
		return Vector2(1, 1)
	elif d >= 67.5 and d < 112.5:
		return Vector2(0, 1)
	elif d >= 112.5 and d < 157.5:
		return Vector2(-1, 1)
	elif d >= 157.5 or d < -157.5:
		return Vector2(-1, 0)
	elif d >= -157.5 and d < -112.5:
		return Vector2(-1, -1)
	elif d >= -112.5 and d < -67.5:
		return Vector2(0, -1)
	return Vector2(1, -1)

func _joy_release() -> void:
	_joy_active = false
	_joy_thumb.position = _joy_thumb_home
	if player != null:
		player.virtual_dir = Vector2.ZERO

func _on_button_pressed(id: String) -> void:
	if not is_instance_valid(player) or player.is_dead or _is_all_locked():
		return
	if player.is_controlled and not player._mc_player_body:
		return
	match id:
		"attack":
			player.start_attack(0)
		"skill1":
			player.cast_skill(1)
		"skill2":
			player.cast_skill(2)
		"skill3":
			player.cast_skill(3)
		"ougi1":
			player.cast_ougi(1)
		"ougi2":
			player.cast_ougi(2)
		"item":
			player.use_item()
		"gear06":
			player.use_gear(6)
		"gear00":
			player.use_gear(0)
		"gear03":
			player.use_gear(3)

func _on_attack_down() -> void:
	if not is_instance_valid(player) or player.is_dead or _is_all_locked():
		return
	if player.is_controlled and not player._mc_player_body:
		return
	player.press_attack()

func _on_attack_up() -> void:
	if not is_instance_valid(player):
		return
	player.release_attack()

func _open_shop() -> void:
	if not is_instance_valid(player):
		return
	if _shop == null:
		_shop = GearShop.new()
		_shop.name = "GearShop"
		add_child(_shop)
	_shop.open(player)

func refresh_gears() -> void:
	_update_gear_buttons()

func set_button_scale(value: float) -> void:
	HudLayout.set_button_scale(value)
	_suppress_opening = true
	_rebuild()
	if is_instance_valid(player):
		_process(0.0)

func open_layout_editor() -> void:
	if _layout_editor == null or not is_instance_valid(_layout_editor):
		_layout_editor = LayoutEditor.new()
		_layout_editor.name = "LayoutEditor"
		add_child(_layout_editor)
	_layout_editor.open(self)

func layout_ids() -> Array:
	var out: Array = []
	for id in HudLayout.order():
		if _movable.has(id):
			out.append(id)
	return out

func layout_default_design(id: String) -> Vector2:
	var e: Dictionary = _movable.get(id, {})
	return e.get("default", Vector2.ZERO)

func layout_center_px(id: String) -> Vector2:
	if id == "joystick":
		return _px(_joy_home_center.x, _joy_home_center.y)
	var node = _movable.get(id, {}).get("node")
	if node == null or not is_instance_valid(node):
		return Vector2.ZERO
	return (node as Control).position + (node as Control).size * 0.5

func layout_size_px(id: String) -> Vector2:
	if id == "joystick":
		var s := UiAtlas.size(UI, "JoyStickBg.png")
		return (s if s != Vector2.ZERO else Vector2(80, 80)) * scale_s
	var node = _movable.get(id, {}).get("node")
	if node == null or not is_instance_valid(node):
		return Vector2(44, 44) * scale_s
	return (node as Control).size

func set_layout_center_px(id: String, pos: Vector2) -> void:
	if id == "joystick":
		_joy_home_center = Vector2(pos.x / scale_s, DESIGN_H - pos.y / scale_s)
		_apply_joystick_home()
		return
	var node = _movable.get(id, {}).get("node")
	if node == null or not is_instance_valid(node):
		return
	(node as Control).position = pos - (node as Control).size * 0.5

func _update_gear_buttons() -> void:
	if not is_instance_valid(player):
		return
	var gear_on: bool = player.gear_enabled
	var gears_owned: Array = player.gear_array
	var i := 0
	for id in _gear_slots:
		var e: Dictionary = _gear_slots[id]
		var node: Control = e["node"]
		var gear_type := -1
		if gear_on and i < gears_owned.size():
			gear_type = int(gears_owned[i])
		e["gear"] = gear_type
		i += 1
		node.visible = gear_on
		var has_gear := gear_type >= 0
		var plus: Sprite2D = e["plus"]
		var icon: Sprite2D = e["icon"]
		var cd: TextureProgressBar = e["cd"]
		plus.visible = gear_on and not has_gear
		icon.visible = has_gear
		cd.visible = has_gear
		if has_gear:
			icon.texture = UiAtlas.texture("Gears", "gear_%02d.png" % gear_type)
			cd.value = clampf(float(player._gear_cd.get(gear_type, 0.0)) / 15.0, 0.0, 1.0) * 100.0
		else:
			cd.value = 0.0

	var slot_types := {"gear06": 6, "gear00": 0, "gear03": 3}
	for id in slot_types:
		var gear_type: int = slot_types[id]
		var e: Dictionary = _buttons.get(id, {})
		if e.is_empty():
			continue
		if not gear_on:
			e.node.visible = false
			if e.cd != null:
				e.cd.visible = false
			_set_cd_label(e, 0.0)
			continue
		var owned: bool = gear_type in player.gear_array
		e.node.visible = owned
		var remaining := float(player._gear_cd.get(gear_type, 0.0))
		if e.cd != null:
			e.cd.visible = owned
			e.cd.value = clampf(remaining / 15.0, 0.0, 1.0) * 100.0
		_set_cd_label(e, remaining if owned else 0.0)

func _is_all_locked() -> bool:
	return _paused

func _on_pause_pressed() -> void:
	_toggle_pause()

func _toggle_pause() -> void:
	if _paused:
		return
	_paused = true
	if _pause_label != null:
		_pause_label.visible = false
	if _pause_layer == null or not is_instance_valid(_pause_layer):
		_pause_layer = PauseLayer.new()
		_pause_layer.name = "PauseLayer"
		add_child(_pause_layer)
		_pause_layer.resumed.connect(_on_resume)
	_pause_layer.open()

func _on_resume() -> void:
	_paused = false
	_pause_layer = null

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _pause_layer != null and is_instance_valid(_pause_layer):
			return
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		var battle := get_node_or_null("/root/Battle")
		player = battle.player if battle != null else get_node_or_null("/root/Battle/Player")
		if player == null:
			return
	_sync_gear_face()
	var form := "%s|%d" % [player.unit_name, player._skill_change_buff]
	if form != _action_form:
		_action_form = form
		_refresh_action_icons()
	var no_cd: bool = player.cooldown_bypass()
	_sync_button("skill1", player._cd[1], player._cd_max[1], player._can[1])
	_sync_button("skill2", player._cd[2], player._cd_max[2], player._can[2])
	_sync_button("skill3", player._cd[3], player._cd_max[3], player._can[3])
	var kankuro_ougi1_lock: bool = player.unit_name == "Kankuro" and player._has_mon("Sanshouuo")
	var kankuro_ougi2_lock: bool = player.unit_name == "Kankuro" and player._has_mon("Saso")
	var ougi2_auto: bool = BattleOverrides.ougi2_is_auto(player.unit_name)
	_sync_ougi("ougi1", player.ckr, false, false, no_cd, kankuro_ougi1_lock)
	_sync_ougi("ougi2", player.ckr2, true, ougi2_auto, no_cd, kankuro_ougi2_lock)
	_sync_button("item", player._item_cd, 3.0, player._can_item)
	_update_gear_buttons()
	var lock1: Label = _ougi_lock.get("ougi1")
	if lock1 != null:
		if kankuro_ougi1_lock:
			lock1.text = "LOCK"
			lock1.visible = not no_cd
		else:
			lock1.text = "LV2"
			lock1.visible = not no_cd and not player.ougi1_unlocked
	var lock2: Label = _ougi_lock.get("ougi2")
	if lock2 != null:
		if kankuro_ougi2_lock:
			lock2.text = "LOCK"
			lock2.visible = not no_cd
		elif ougi2_auto:
			if player.ougi2_unlocked:
				lock2.text = "AUTO"
				lock2.visible = true
			else:
				lock2.text = "LV4"
				lock2.visible = not no_cd
		else:
			lock2.text = "LV4"
			lock2.visible = not no_cd and not player.ougi2_unlocked

	_hp_label.text = str(player.hp)
	if player.level >= BattleCharacter.MAX_LEVEL:
		_exp_label.text = "MAX"
	else:
		var exp_pct: float = fmod(float(player.experience), 500.0) / 500.0 * 100.0
		_exp_label.text = "%d%%" % int(exp_pct)
	_coin_label.text = str(player.coin)
	_kill_label.text = str(player.kill_num)
	_dead_label.text = str(player.dead_num)
	_kono_label.text = str(_team_score(player.team))
	_aka_label.text = str(_team_score(3 - player.team))
	_clock.text = _format_time()
	_update_minimap()

func _sync_button(id: String, remaining: float, maxv: float, _ready_flag: bool) -> void:
	var e: Dictionary = _buttons.get(id, {})
	if e.is_empty() or e.cd == null:
		return
	if maxv <= 0.0:
		e.cd.value = 0.0
		_set_cd_label(e, 0.0)
		return
	e.cd.value = clampf(remaining / maxv, 0.0, 1.0) * 100.0
	_set_cd_label(e, remaining)

func _set_cd_label(e: Dictionary, remaining_seconds: float) -> void:
	var lbl: Label = e.get("label")
	if lbl == null:
		return
	lbl.text = "" if remaining_seconds <= 0.05 else str(maxi(1, ceili(remaining_seconds)))

func _sync_ougi(id: String, chakra: int, is_ougi2: bool, auto: bool, no_cd: bool, locked: bool) -> void:
	var e: Dictionary = _buttons.get(id, {})
	if e.is_empty():
		return
	if auto:
		_drop_gauge(id)
		_set_freeze(e, 0.0)
		return
	var unlocked: bool = no_cd or (player.ougi2_unlocked if is_ougi2 else player.ougi1_unlocked)
	var was_unlocked := bool(e.get("unlocked_seen", true))
	if not unlocked:
		_drop_gauge(id)
		e["unlocked_seen"] = false
		_set_freeze(e, 0.0 if no_cd else 100.0)
		return
	_set_freeze(e, 0.0)
	if not was_unlocked:
		e["unlocked_seen"] = true
		_pop_button(e.node)
	var g: OugiGauge = _ougi_gauge.get(id)
	if g == null or not is_instance_valid(g):
		g = OugiGauge.new()
		g.name = "OugiGauge_" + id
		g.setup(is_ougi2)
		e.node.add_child(g)
		g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_ougi_gauge[id] = g
	var threshold := 25000 if is_ougi2 else 15000
	g.set_state(chakra, no_cd or chakra >= threshold, locked or player.ougi_locked)

func _set_freeze(e: Dictionary, value: float) -> void:
	var cd: TextureProgressBar = e.get("cd")
	if cd == null:
		return
	cd.value = value

func _drop_gauge(id: String) -> void:
	var g: OugiGauge = _ougi_gauge.get(id)
	if g != null and is_instance_valid(g):
		g.queue_free()
	_ougi_gauge.erase(id)

func _pop_button(node: Control) -> void:
	if node == null or not is_instance_valid(node):
		return
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.1, 1.1), 0.2)
	tw.tween_property(node, "scale", Vector2.ONE, 0.2)

func _team_score(t: int) -> int:
	var b := get_node_or_null("/root/Battle")
	if b != null and b.has_method("team_score"):
		return b.team_score(t)
	return 0

func _format_time() -> String:
	var b := get_node_or_null("/root/Battle")
	if b != null and b.has_method("elapsed_seconds"):
		var t := int(b.elapsed_seconds())
		return "%02d:%02d" % [int(t / 60.0), t % 60]
	return "00:00"

func report_kill(slayer_name: String, dead_name: String, kill_num: int, is_tower: bool) -> void:
	if slayer_name == "":
		return
	_report_queue.append({"slayer": slayer_name, "dead": dead_name, "kills": kill_num, "tower": is_tower})
	if not _report_active:
		_show_next_report()

func _show_next_report() -> void:
	if _report_queue.is_empty():
		_report_active = false
		_spc_shown.clear()
		return
	_report_active = true
	var data: Dictionary = _report_queue.pop_front()
	var box := Node2D.new()
	_root.add_child(box)

	var frames: Array = [
		"%s_rp.png" % data.slayer,
		"%s_rpf.png" % data.slayer,
		"destroy.png" if data.tower else "slain.png",
		"%s_rpf.png" % data.dead,
	]
	if not data.tower:
		frames.append("%s_rp.png" % data.dead)

	var x := 0.0
	for frame in frames:
		var tex := UiAtlas.texture("Report", frame)
		if tex == null:
			continue
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(scale_s, scale_s)
		sp.position = Vector2(x, -tex.get_height() * scale_s * 0.5)
		box.add_child(sp)
		x += tex.get_width() * scale_s

	var vp := get_viewport().get_visible_rect().size
	box.position = Vector2((vp.x - x) * 0.5, _tl(0, 240, 0, 0).y)
	box.z_index = 500
	box.scale = Vector2(0.01, 0.01)
	var tw := box.create_tween()
	tw.tween_property(box, "scale", Vector2.ONE, 0.2)
	tw.tween_interval(2.0)
	tw.tween_property(box, "scale", Vector2(0.01, 0.01), 0.2)
	tw.tween_callback(box.queue_free)
	tw.tween_callback(_show_next_report)
	_maybe_spc(data)

func _maybe_spc(data: Dictionary) -> void:
	if data.tower:
		return
	var n := int(_spc_shown.get(data.slayer, 0))
	_spc_shown[data.slayer] = n + 1
	if n == 0:
		return
	var kill_num := int(data.kills)
	var frame := ""
	var sound := ""
	if n == 1:
		if kill_num < 10:
			frame = "DoubleKill_rpf.png"
			sound = "kill2_1.ogg"
		elif kill_num < 20:
			frame = "KillingSpree_rpf.png"
			sound = "kill2_2.ogg"
		elif kill_num < 30:
			frame = "Unstoppable_rpf.png"
			sound = "kill2_3.ogg"
		else:
			frame = "Godlike_rpf.png"
			sound = "kill2_4.ogg"
	elif n == 2:
		if kill_num < 10:
			frame = "TripeKill_rpf.png"
			sound = "kill3_1.ogg"
		elif kill_num < 20:
			frame = "Domination_rpf.png"
			sound = "kill3_2.ogg"
		elif kill_num < 30:
			frame = "Rampage_rpf.png"
			sound = "kill3_3.ogg"
		else:
			frame = "Holyshit_rpf.png"
			sound = "kill3_4.ogg"
	else:
		frame = "MonsterKill_rpf.png"
		sound = "kill4.ogg"

	if _spc != null and is_instance_valid(_spc):
		_spc.queue_free()
		_spc = null
	var tex := UiAtlas.texture("Report", frame)
	if tex == null:
		return
	_spc = Sprite2D.new()
	_spc.texture = tex
	var vp := get_viewport().get_visible_rect().size
	var base := Vector2(vp.x * 0.5, _tl(0, 205, 0, 0).y)
	_spc.position = base
	_spc.z_index = 500
	_root.add_child(_spc)
	if n >= 2:
		_spc.scale = Vector2(scale_s * 2.0, scale_s * 2.0)
		var tw2 := _spc.create_tween()
		tw2.tween_property(_spc, "scale", Vector2(scale_s, scale_s), 0.8)
		tw2.tween_interval(1.6)
		tw2.tween_callback(_clear_spc.bind(_spc))
		var shake := _spc.create_tween()
		shake.set_loops()
		shake.tween_property(_spc, "position:x", base.x + 4.0 * scale_s, 0.1)
		shake.tween_property(_spc, "position:x", base.x - 4.0 * scale_s, 0.1)
	else:
		_spc.scale = Vector2(scale_s, scale_s)
		_spc.modulate.a = 0.0
		var tw := _spc.create_tween()
		tw.set_parallel(true)
		tw.tween_property(_spc, "modulate:a", 1.0, 0.8)
		tw.tween_property(_spc, "position:y", base.y - 10.0 * scale_s, 0.8)
		tw.chain().tween_interval(1.6)
		tw.chain().tween_callback(_clear_spc.bind(_spc))
	_play_announce(sound)

func _clear_spc(node: Sprite2D = null) -> void:
	if node == null:
		node = _spc
	if node != null and is_instance_valid(node):
		node.queue_free()
	if _spc == node:
		_spc = null

func _play_announce(file: String) -> void:
	if file == "":
		return
	var save := get_node_or_null("/root/SaveGame")
	if save != null and not bool(save.get_setting("voice", true)):
		return
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx("res://assets/audio/Menu/%s" % file)
