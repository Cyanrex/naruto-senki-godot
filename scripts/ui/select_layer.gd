extends Control

const DESIGN_H := 320.0
const SELECT := "Select"
const MENU := "Menu"
const RECORD := "Record"
const SMALL_ATLAS := "Result"

const CELL := Vector2(35.0, 65.0)
const CURSOR_FRAME := {"player": "1p.png", "enemy": "com.png"}

const TITLE_FONT := "res://assets/fonts/1.fnt"
const TITLE_FS := 18.0
const TITLE_H := 19.0

const SELECT_MUSIC := "res://assets/audio/Music/select_music.ogg"
const SELECT_SOUND := "Audio/Menu/select.ogg"
const CONFIRM_SOUND := "Audio/Menu/confirm2.ogg"
const CANCEL_SOUND := "Audio/Menu/cancel.ogg"

const SLOT_SCALE := 0.85
const SLOT_BOX := Vector2(32.0, 26.0)
const SLOT_LABEL_GAP := 2.0
const SLOT_LABEL := Vector2(36.0, 14.0)
const SLOT_PITCH := 61.0
const SLOT_X := 20.5
const STRIP_X := 0.0
const STRIP_W := 206.0
const PLAYER_STRIP_Y := 228.0
const ENEMY_STRIP_Y := 185.0
const TAG_SCALE := 0.45

const PAGES := [
	[
		"Naruto", "Sakura", "Sai", "Kakashi", "None", "None", "None",
		"Shikamaru", "Ino", "Choji", "Asuma", "Kiba", "Hinata", "Shino",
		"Neji", "Tenten", "Lee", "None", "None", "None", "None",
	],
	[
		"None", "Tobirama", "Hiruzen", "Minato", "Jiraiya", "Tsunade", "Orochimaru",
		"Gaara", "None", "Kankuro", "Chiyo", "None", "None", "None",
		"Sasuke", "Karin", "Suigetsu", "Jugo", "None", "None", "None",
	],
	[
		"None", "Tobi", "Konan", "None", "Pain", "None", "None",
		"None", "Deidara", "Kakuzu", "Hidan", "Kimimaro", "None", "None",
		"Itachi", "Kisame", "None", "None", "None", "None", "None",
	],
]

var _scale := 1.0
var _root: Control
var _page := 0
var _stage_x := 0.0
var _preview := ""
var _target := "player"
var _slots := {"player": 0, "enemy": 0}
var _cells := {}
var _pins := {}
var _cursor: Sprite2D
var _half: Sprite2D
var _name_art: Sprite2D
var _p1_btn: TextureButton
var _com_btn: TextureButton
var _page_buttons: Array[TextureButton] = []
var _slot_views := {"player": [], "enemy": []}

func _ready() -> void:
	if bool(GameModes.get_mode(str(GameConfig.mode)).get("no_pick", false)):
		GameConfig.randomize_map()
		ScreenFx.transition_to_scene("res://scenes/load.tscn", 0.5)
		return
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_bgm(SELECT_MUSIC)
	GameConfig.resize_rosters(str(GameConfig.mode))
	for side in GameConfig.SIDES:
		_slots[side] = 0 if _is_clone() or _solo_pick() \
			else maxi(0, GameConfig.first_empty_slot(side))
	if not _side_needs_pick(_target):
		var other := "enemy" if _target == "player" else "player"
		if _side_needs_pick(other):
			_target = other
	_preview = str(GameConfig.view_name)
	if not _known_hero(_preview):
		_preview = str(GameConfig.player_name)
	if not _known_hero(_preview):
		_preview = _first_hero(0)
	_page = _page_of(_preview)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	get_viewport().size_changed.connect(_build)
	_build()

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _art(atlas: String, frame: String, x: float, y: float,
		flip_h := false, flip_v := false) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = false
	sp.flip_h = flip_h
	sp.flip_v = flip_v
	sp.scale = Vector2(_scale, _scale)
	sp.position = _px(x, y + UiAtlas.size(atlas, frame).y)
	_root.add_child(sp)
	return sp

func _rect(atlas: String, frame: String, x: float, y: float,
		art_size: Vector2, art_scale: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = UiAtlas.texture(atlas, frame)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size = art_size * art_scale * _scale
	r.position = _px(x, y + art_size.y * art_scale)
	_root.add_child(r)
	return r

func _button(atlas: String, frame: String, cx: float, cy: float,
		cb: Callable) -> TextureButton:
	var frame_size := UiAtlas.size(atlas, frame)
	var b := TextureButton.new()
	b.texture_normal = UiAtlas.texture(atlas, frame)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = frame_size * _scale
	b.position = _px(cx - frame_size.x * 0.5, cy + frame_size.y * 0.5)
	b.pressed.connect(cb)
	_root.add_child(b)
	return b

func _label(text: String, x: float, y: float, width: float,
		align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(8, int(12 * _scale)))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 2)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(width, 16.0) * _scale
	l.position = _px(x, y + 16.0)
	_root.add_child(l)
	return l

func _header_title(text: String) -> Label:
	var l := Label.new()
	l.text = text
	if ResourceLoader.exists(TITLE_FONT):
		l.add_theme_font_override("font", load(TITLE_FONT))
	l.add_theme_font_size_override("font_size", maxi(8, int(TITLE_FS * _scale)))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(280.0, TITLE_H) * _scale
	l.position = _px(2.0, DESIGN_H - 2.0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(l)
	return l

func _build() -> void:
	for c in _root.get_children():
		c.queue_free()
	_cells.clear()
	_pins.clear()
	_page_buttons.clear()
	_slot_views = {"player": [], "enemy": []}
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	var w := vp.x / _scale
	_stage_x = GameData.ui_offset_x(w)

	_add_bg()
	_art(MENU, "gold_left.png", 0.0, 20.0)
	var gold_r := UiAtlas.size(MENU, "gold_right.png")
	_art(MENU, "gold_right.png", w - gold_r.x - 20.0, DESIGN_H - gold_r.y - 20.0)
	var cloud_top := UiAtlas.size(SELECT, "cloud_top.png")
	_art(SELECT, "cloud_top.png", w * 0.5 - cloud_top.x * 0.5,
		DESIGN_H - cloud_top.y - 12.0)

	_half = _art(SELECT, "%s_half.png" % _preview, 10.0, 10.0)

	_add_cloud(true, w)
	_add_cloud(false, w)
	_add_bar("res://assets/ui/menu_bar2.png", false)
	_add_bar("res://assets/ui/menu_bar3.png", true)
	_name_art = _art(SELECT, "%s_font.png" % _preview, 0.0, 0.0)
	_place_portrait()

	_header_title(GameModes.title(str(GameConfig.mode)))

	_build_grid(w)
	_build_page_tabs(w)
	_build_cursors()
	_build_team_strips()
	_build_target_toggles()

	_button(SELECT, "start_btn.png", w - 40.0, 36.0, _on_start)
	_button(SELECT, "skill_btn.png", w - 35.0, 96.0, _on_skill)
	_button(RECORD, "return_btn.png", w - 35.0, 135.0, _on_back)

	_apply_page()

func _add_bg() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0d141c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)
	var gear := bool(GameModes.get_mode(str(GameConfig.mode)).get("gear", true))
	var path := "res://assets/ui/blue_bg.png" if gear else "res://assets/ui/red_bg.png"
	if ResourceLoader.exists(path):
		var tex := TextureRect.new()
		tex.texture = load(path)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(tex)

func _add_bar(path: String, top: bool) -> void:
	if not ResourceLoader.exists(path):
		return
	var tex := load(path) as Texture2D
	if tex == null:
		return
	var bar := TextureRect.new()
	bar.texture = tex
	bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bar.stretch_mode = TextureRect.STRETCH_SCALE
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := float(tex.get_height()) * _scale
	bar.anchor_left = 0.0
	bar.anchor_right = 1.0
	if top:
		bar.anchor_top = 0.0
		bar.anchor_bottom = 0.0
		bar.offset_bottom = h
	else:
		bar.anchor_top = 1.0
		bar.anchor_bottom = 1.0
		bar.offset_top = -h
	_root.add_child(bar)

func _add_cloud(left: bool, w: float) -> void:
	var cloud := UiAtlas.size(MENU, "cloud.png")
	if cloud == Vector2.ZERO:
		return
	var sp := _art(MENU, "cloud.png", 0.0 if left else w - cloud.x, 15.0,
		left, true)
	var tw := sp.create_tween().set_loops()
	var dx := (-15.0 if left else 15.0) * _scale
	tw.tween_property(sp, "position:x", sp.position.x + dx, 1.0)
	tw.tween_property(sp, "position:x", sp.position.x, 1.0)

func _grid_col(c: int, w: float) -> float:
	return w * 0.5 - 36.0 + (c - 1) * 27.0 + int(c / 4.0) * 10.0

func _build_grid(w: float) -> void:
	for page in PAGES.size():
		for i in 21:
			var hero: String = PAGES[page][i]
			var col := i % 7
			var row := int(i / 7.0)
			var x := _grid_col(col, w)
			var y := DESIGN_H - 112.0 - 72.0 * row
			var b := TextureButton.new()
			b.texture_normal = UiAtlas.texture(SELECT, "%s_select.png" % hero)
			b.ignore_texture_size = true
			b.stretch_mode = TextureButton.STRETCH_SCALE
			b.size = CELL * _scale
			b.position = _px(x, y + CELL.y)
			b.visible = page == _page
			if _cells_disabled(hero):
				b.disabled = true
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			else:
				b.pressed.connect(_on_cell.bind(hero))
			_root.add_child(b)
			var key := hero if not _cells_disabled(hero) \
				else "%s@%d_%d" % [hero, page, i]
			_cells[key] = {
				"hero": hero, "btn": b, "overlay": null, "x": x, "y": y,
				"page": page, "armed": hero == _preview,
			}

func _build_page_tabs(w: float) -> void:
	var cx := w * 0.5 + 48.0
	for i in PAGES.size():
		var b := TextureButton.new()
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_SCALE
		b.size = Vector2(40, 40) * _scale
		b.position = _px(cx + (i - 1) * 60.0 - 20.0, 32.0 + 40.0)
		b.pressed.connect(_on_page.bind(i))
		_root.add_child(b)
		_page_buttons.append(b)

func _cursor_sprite_tex(tex: Texture2D) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_scale, _scale)
	_root.add_child(sp)
	return sp

func _cursor_sprite(frame: String) -> Sprite2D:
	return _cursor_sprite_tex(UiAtlas.texture(SELECT, frame))

func _build_cursors() -> void:
	_pins["player"] = _cursor_sprite_tex(_cursor_bracket("player"))
	_pins["enemy"] = _cursor_sprite_tex(_cursor_bracket("enemy"))
	_cursor = _cursor_sprite(CURSOR_FRAME[_target])
	var blink := _cursor.create_tween().set_loops()
	blink.tween_interval(0.3)
	blink.tween_callback(func() -> void: _cursor.modulate.a = 0.0)
	blink.tween_interval(0.3)
	blink.tween_callback(func() -> void: _cursor.modulate.a = 1.0)

func _build_target_toggles() -> void:
	if _solo_pick():
		_p1_btn = null
		_com_btn = null
		return
	_p1_btn = _side_tag("player", PLAYER_STRIP_Y)
	_com_btn = _side_tag("enemy", ENEMY_STRIP_Y)
	_refresh_toggles()

func _side_tag(side: String, strip_y: float) -> TextureButton:
	var full := UiAtlas.size(SELECT, CURSOR_FRAME[side])
	var tag_h := maxf(4.0, full.y - full.x)
	var b := TextureButton.new()
	b.texture_normal = _cursor_caption(side)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = Vector2(full.x, tag_h) * TAG_SCALE * _scale
	var cy := strip_y + 39.0 * 0.5
	b.position = _px(_stage_x + 2.0, cy + tag_h * TAG_SCALE * 0.5)
	b.pressed.connect(_set_target.bind(side))
	_root.add_child(b)
	return b

func _cursor_bracket(side: String) -> Texture2D:
	var full := UiAtlas.texture(SELECT, CURSOR_FRAME[side]) as AtlasTexture
	if full == null:
		return UiAtlas.texture(SELECT, CURSOR_FRAME[side])
	var at := AtlasTexture.new()
	at.atlas = full.atlas
	at.region = Rect2(full.region.position,
		Vector2(full.region.size.x, full.region.size.x))
	at.filter_clip = true
	return at

func _cursor_caption(side: String) -> Texture2D:
	var full := UiAtlas.texture(SELECT, CURSOR_FRAME[side]) as AtlasTexture
	if full == null:
		return UiAtlas.texture(SELECT, CURSOR_FRAME[side])
	var at := AtlasTexture.new()
	at.atlas = full.atlas
	at.region = Rect2(full.region.position + Vector2(0.0, full.region.size.x),
		Vector2(full.region.size.x, full.region.size.y - full.region.size.x))
	at.filter_clip = true
	return at

func _build_team_strips() -> void:
	_add_strip("player", PLAYER_STRIP_Y)
	_add_strip("enemy", ENEMY_STRIP_Y)

func _add_strip(side: String, y: float) -> void:
	var teammates := _teammate_count(side)
	if teammates > 0:
		_rect(SELECT, "team_bg.png", _stage_x + STRIP_X, y, Vector2(STRIP_W, 39.0), 1.0)
	for i in range(1, teammates + 1):
		_build_slot(side, i, y + 9.0)

func _is_clone() -> bool:
	return bool(GameModes.get_mode(str(GameConfig.mode)).get("clone", false))

func _solo_pick() -> bool:
	return bool(GameModes.get_mode(str(GameConfig.mode)).get("solo_pick", false))

func _teammate_count(side: String) -> int:
	if _is_clone() or _solo_pick():
		return 0
	return maxi(0, GameConfig.roster(side).size() - 1)

func _slot_box_frame(index: int) -> String:
	var n := index % 3 + 1
	return "unknow_select.png" if n == 1 else "unknow_select%d.png" % n

func _build_slot(side: String, index: int, y: float) -> void:
	var x := _stage_x + SLOT_X + (index - 1) * SLOT_PITCH
	var total_w := (SLOT_BOX.x + SLOT_LABEL_GAP + SLOT_LABEL.x) * SLOT_SCALE
	var btn := Button.new()
	btn.flat = true
	btn.size = Vector2(total_w, SLOT_BOX.y * SLOT_SCALE) * _scale
	btn.position = _px(x, y + SLOT_BOX.y * SLOT_SCALE)
	btn.add_theme_stylebox_override("hover", _panel_style(
		Color(0.12, 0.16, 0.24, 0.35), Color("#d9a53a")))
	btn.add_theme_stylebox_override("pressed", _panel_style(
		Color(0.22, 0.17, 0.06, 0.5), Color("#ffd76a")))
	btn.pressed.connect(_on_slot.bind(side, index))
	_root.add_child(btn)

	var box := TextureRect.new()
	box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.stretch_mode = TextureRect.STRETCH_SCALE
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size = SLOT_BOX * SLOT_SCALE * _scale
	box.texture = UiAtlas.texture(SELECT, _slot_box_frame(index))
	btn.add_child(box)

	var label := TextureRect.new()
	label.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	label.stretch_mode = TextureRect.STRETCH_SCALE
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.texture = UiAtlas.texture(SELECT, "com_label.png")
	_set_slot_label(label, "com_label.png")
	btn.add_child(label)

	_slot_views[side].append({"box": box, "label": label, "btn": btn})

func _set_slot_label(label: TextureRect, frame: String) -> void:
	label.texture = UiAtlas.texture(SELECT, frame)
	var art := UiAtlas.size(SELECT, frame) * SLOT_SCALE * _scale
	var area_x := (SLOT_BOX.x + SLOT_LABEL_GAP) * SLOT_SCALE * _scale
	var area_w := SLOT_LABEL.x * SLOT_SCALE * _scale
	var area_h := SLOT_BOX.y * SLOT_SCALE * _scale
	label.size = art
	label.position = Vector2(area_x + (area_w - art.x) * 0.5,
		(area_h - art.y) * 0.5)

func _panel_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	return sb

func _place_portrait() -> void:
	GameConfig.view_name = _preview
	var half := UiAtlas.size(SELECT, "%s_half.png" % _preview)
	if half != Vector2.ZERO:
		_half.texture = UiAtlas.texture(SELECT, "%s_half.png" % _preview)
		_half.position = _px(_stage_x + 10.0, 10.0 + half.y)
	var font := UiAtlas.size(SELECT, "%s_font.png" % _preview)
	if font != Vector2.ZERO:
		_name_art.texture = UiAtlas.texture(SELECT, "%s_font.png" % _preview)
		_name_art.position = _px(_stage_x + 100.0 - font.x * 0.5, 20.0 + font.y)

func _cursor_pos(cell: Dictionary) -> Vector2:
	return _px(float(cell.x) - 2.0, float(cell.y) + CELL.y + 4.0)

func _assigned_sides() -> Dictionary:
	var assigned := {}
	for side in GameConfig.SIDES:
		for hero in GameConfig.roster(side):
			var hero_name := str(hero)
			if hero_name != "" and not assigned.has(hero_name):
				assigned[hero_name] = side
	return assigned

func _refresh_rosters() -> void:
	var assigned := _assigned_sides()
	for key in _cells:
		var cell: Dictionary = _cells[key]
		var wanted: bool = assigned.has(str(cell.hero))
		if wanted and cell.overlay == null:
			_add_overlay(cell, str(assigned[str(cell.hero)]))
		elif not wanted and cell.overlay != null:
			(cell.overlay as Node).queue_free()
			cell.overlay = null
		if not _cells_disabled(str(cell.hero)):
			var btn := cell.btn as TextureButton
			btn.disabled = wanted
			btn.mouse_filter = Control.MOUSE_FILTER_IGNORE if wanted \
				else Control.MOUSE_FILTER_STOP
	_refresh_slots()
	for side in _pins:
		var pin: Sprite2D = _pins[side]
		var hero := str(GameConfig.roster(side)[0]) if not GameConfig.roster(side).is_empty() else ""
		if hero != "" and _cells.has(hero) and int(_cells[hero].page) == _page:
			pin.position = _cursor_pos(_cells[hero])
			pin.visible = true
		else:
			pin.visible = false
	_sync_cursor()
	if _cursor != null and _cursor.visible:
		_cursor.move_to_front()
	for side in _pins:
		if (_pins[side] as Sprite2D).visible:
			(_pins[side] as Sprite2D).move_to_front()

func _refresh_slots() -> void:
	for side in GameConfig.SIDES:
		var team: Array = GameConfig.roster(side)
		var views: Array = _slot_views[side]
		for i in views.size():
			var view: Dictionary = views[i]
			var index := i + 1
			var hero := str(team[index]) if index < team.size() else ""
			var small: Texture2D = null
			if hero != "":
				small = UiAtlas.texture(SMALL_ATLAS, "%s_small.png" % hero)
			(view.box as TextureRect).texture = small if small != null \
				else UiAtlas.texture(SELECT, _slot_box_frame(i))
			var active: bool = _target == side and int(_slots[side]) == index
			(view.btn as Control).modulate = Color.WHITE if active \
				else Color(0.62, 0.62, 0.62)
			var label := view.label as TextureRect
			_set_slot_label(label,
				"com_label2.png" if hero != "" else "com_label.png")
			label.set_meta("blink", hero == "" and active)
	_refresh_slot_blinks()

func _refresh_slot_blinks() -> void:
	for side in GameConfig.SIDES:
		for view in _slot_views[side]:
			var label := view.label as TextureRect
			var tw: Tween = view.get("tween")
			var want: bool = bool(label.get_meta("blink", false))
			if want and tw == null:
				tw = label.create_tween().set_loops()
				tw.tween_property(label, "modulate:a", 0.35, 0.7)
				tw.tween_property(label, "modulate:a", 1.0, 0.7)
				view["tween"] = tw
			elif not want and tw != null:
				if tw.is_valid():
					tw.kill()
				view["tween"] = null
				label.modulate.a = 1.0

func _sync_cursor() -> void:
	if _cursor == null:
		return
	_cursor.texture = UiAtlas.texture(SELECT, CURSOR_FRAME[_target])
	if _cells.has(_preview) and int(_cells[_preview].page) == _page:
		_cursor.position = _cursor_pos(_cells[_preview])
		_cursor.modulate.a = 1.0
		_cursor.visible = true
	else:
		_cursor.visible = false

func _add_overlay(cell: Dictionary, side: String) -> void:
	var ov := TextureRect.new()
	ov.texture = UiAtlas.texture(SELECT, "Black_select.png")
	ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ov.stretch_mode = TextureRect.STRETCH_SCALE
	ov.size = UiAtlas.size(SELECT, "Black_select.png") * _scale
	ov.position = (CELL * _scale - ov.size) * 0.5
	ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(cell.btn as Node).add_child(ov)
	var cap_full := UiAtlas.size(SELECT, CURSOR_FRAME[side])
	var cap_h := maxf(1.0, cap_full.y - cap_full.x)
	var cap := TextureRect.new()
	cap.texture = _cursor_caption(side)
	cap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cap.stretch_mode = TextureRect.STRETCH_SCALE
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.size = Vector2(cap_full.x, cap_h) * _scale
	cap.position = Vector2(-2.0, CELL.y - cap_h + 2.0) * _scale - ov.position
	ov.add_child(cap)
	(cell.btn as Control).move_to_front()
	cell.overlay = ov

func _apply_page() -> void:
	for hero in _cells:
		var cell: Dictionary = _cells[hero]
		(cell.btn as Control).visible = int(cell.page) == _page
	for i in _page_buttons.size():
		var state := "on" if i == _page else "off"
		_page_buttons[i].texture_normal = UiAtlas.texture(
			SELECT, "page%d_%s.png" % [i + 1, state])
	_refresh_rosters()

func _refresh_toggles() -> void:
	if _p1_btn != null:
		_p1_btn.modulate = Color.WHITE if _target == "player" \
			else Color(0.45, 0.45, 0.45)
	if _com_btn != null:
		_com_btn.modulate = Color.WHITE if _target == "enemy" \
			else Color(0.45, 0.45, 0.45)

func _cells_disabled(hero: String) -> bool:
	return hero == "None" or hero == "None2"

func _known_hero(hero: String) -> bool:
	for page in PAGES.size():
		if PAGES[page].has(hero):
			return not _cells_disabled(hero)
	return false

func _page_of(hero: String) -> int:
	for page in PAGES.size():
		if PAGES[page].has(hero):
			return page
	return 0

func _first_hero(page: int) -> String:
	for hero in PAGES[page]:
		if not _cells_disabled(hero):
			return hero
	return ""

func _play(path: String, voice := false) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio == null:
		return
	if voice:
		audio.play_voice(path)
	else:
		audio.play_sfx(path)

func _on_cell(hero: String) -> void:
	var cell: Dictionary = _cells[hero]
	if _preview == hero and bool(cell.armed):
		_confirm(hero)
		return
	for other in _cells.values():
		other.armed = false
	cell.armed = true
	_preview = hero
	_place_portrait()
	_sync_cursor()
	_play(SELECT_SOUND)
	_play("Audio/Intro/%s.ogg" % hero, true)

func _confirm(hero: String) -> void:
	if _assigned_sides().has(hero):
		return
	_cells[hero].armed = false
	var side := _target
	var index: int = int(_slots[side])
	GameConfig.set_slot(side, index, hero)
	_play(CONFIRM_SOUND)
	_advance(side)
	_refresh_toggles()
	_refresh_rosters()

func _advance(side: String) -> void:
	if _solo_pick():
		_target = "player"
		_slots["player"] = 0
		return
	if _is_clone():
		var other_side := "enemy" if side == "player" else "player"
		if _side_needs_pick(other_side):
			_target = other_side
			_slots[other_side] = 0
		else:
			_target = side
			_slots[side] = 0
		return
	var next := _empty_slot_from(side, int(_slots[side]) + 1)
	if next != -1:
		_slots[side] = next
		return
	var other := "enemy" if side == "player" else "player"
	var other_next := _empty_slot_from(other, 0)
	if other_next != -1:
		_target = other
		_slots[other] = other_next
		return
	_slots[side] = int(_slots[side])

func _empty_slot_from(side: String, start: int) -> int:
	var team: Array = GameConfig.roster(side)
	for i in range(start, team.size()):
		if str(team[i]) == "":
			return i
	for i in range(0, mini(start, team.size())):
		if str(team[i]) == "":
			return i
	return -1

func _side_needs_pick(side: String) -> bool:
	var team: Array = GameConfig.roster(side)
	if _solo_pick():
		return side == "player" and (team.is_empty() or str(team[0]) == "")
	if _is_clone():
		return team.is_empty() or str(team[0]) == ""
	return GameConfig.first_empty_slot(side) != -1

func _on_slot(side: String, index: int) -> void:
	var team: Array = GameConfig.roster(side)
	if _target == side and int(_slots[side]) == index \
			and index < team.size() and str(team[index]) != "":
		GameConfig.clear_slot(side, index)
		_play(CANCEL_SOUND)
	else:
		_target = side
		_slots[side] = index
		_play(SELECT_SOUND)
	_refresh_toggles()
	_refresh_rosters()

func _set_target(side: String) -> void:
	if _solo_pick() and side != "player":
		return
	_target = side
	_refresh_toggles()
	_sync_cursor()

func _on_page(index: int) -> void:
	if index == _page:
		return
	_page = index
	_play(SELECT_SOUND)
	if _page_of(_preview) != _page:
		var hero := _lead_of(_target)
		if not (_cells.has(hero) and int(_cells[hero].page) == _page):
			hero = _lead_of("enemy" if _target == "player" else "player")
		if not (_cells.has(hero) and int(_cells[hero].page) == _page):
			hero = _first_hero(_page)
		if hero != "":
			_preview = hero
			for cell in _cells.values():
				cell.armed = false
			_cells[hero].armed = true
			_place_portrait()
	_apply_page()

func _lead_of(side: String) -> String:
	var team: Array = GameConfig.roster(side)
	return str(team[0]) if not team.is_empty() else ""

func _on_start() -> void:
	GameConfig.randomize_map()
	ScreenFx.transition_to_scene("res://scenes/load.tscn", 0.5)

func _on_skill() -> void:
	ScreenFx.transition_to_scene("res://scenes/skill.tscn", 0.5)

func _on_back() -> void:
	_play(CANCEL_SOUND)
	ScreenFx.transition_to_scene("res://scenes/mode_select.tscn", 1.0)
