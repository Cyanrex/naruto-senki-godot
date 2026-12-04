class_name GearShop
extends CanvasLayer

const DESIGN_H := 320.0
const GEAR_COUNT := 9
const PANEL := Vector2(262, 227)
const CLIP := Vector2(160, 131)
const TAG := Vector2(41, 51)
const TAG_PITCH := Vector2(46, 60)
const SCROLL_MAX := 44.0
const SCROLL_STEP := 22.0
const CLOSE_SOUND := "Audio/Menu/cancel.ogg"
const DETAIL_X := 147.0
const DETAIL_TOP := 45.5
const DETAIL_BOTTOM := 186.5
const DETAIL_W := 112.0
const DETAIL_INNER := 104.0
const DETAIL_PAD := 3.0
const DETAIL_ICON := 30.0

var player: BattleCharacter
var _scale := 1.0
var _root: Control
var _panel := Vector2.ZERO
var _clip: Control
var _content: Control
var _scroll_bar: Sprite2D
var _name_label: Label
var _desc_label: Label
var _detail_box: Panel
var _big_icon: Sprite2D
var _buy_btn: TextureButton
var _coin_label: Label
var _owned_root: Control
var _grid := {}
var _scroll := 0.0
var _dragging := false
var _drag_from := 0.0
var _drag_scroll := 0.0
var _clip_rect := Rect2()
var _current := -1
var _built := false

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visible = false
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	get_viewport().size_changed.connect(_rebuild)

func open(for_player: BattleCharacter) -> void:
	player = for_player
	_rebuild()
	visible = true
	get_tree().paused = true
	_refresh()

func close() -> void:
	visible = false
	get_tree().paused = false

func is_open() -> bool:
	return visible

func _rebuild() -> void:
	if _built:
		for c in _root.get_children():
			c.queue_free()
	_grid.clear()
	_built = true
	_scroll = 0.0
	_dragging = false

	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	_panel = Vector2(vp.x * 0.5, vp.y * 0.5 - 12 * _scale) - PANEL * _scale * 0.5

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var bg := Sprite2D.new()
	bg.texture = UiAtlas.texture("Gears", "gears_bg.png")
	bg.centered = false
	bg.position = _panel
	bg.scale = Vector2(_scale, _scale)
	_root.add_child(bg)

	_build_grid()

	_scroll_bar = Sprite2D.new()
	_scroll_bar.texture = UiAtlas.texture("Gears", "screwBar.png")
	_scroll_bar.centered = false
	_scroll_bar.scale = Vector2(_scale, _scale)
	_root.add_child(_scroll_bar)
	_update_scroll_bar()

	_detail_box = Panel.new()
	_detail_box.position = _panel + Vector2(DETAIL_X, DETAIL_TOP) * _scale
	_detail_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box_style := StyleBoxFlat.new()
	box_style.bg_color = Color(0.03, 0.04, 0.08, 0.72)
	box_style.border_color = Color(0.5, 0.4, 0.18, 0.9)
	box_style.set_border_width_all(1)
	box_style.set_corner_radius_all(3)
	_detail_box.add_theme_stylebox_override("panel", box_style)
	_root.add_child(_detail_box)

	_name_label = _make_label(maxi(9, int(12 * _scale)), Color("#f2d16b"))
	_detail_box.add_child(_name_label)
	_desc_label = _make_label(maxi(8, int(10 * _scale)), Color.WHITE)
	_detail_box.add_child(_desc_label)

	_big_icon = Sprite2D.new()
	_big_icon.centered = false
	_big_icon.scale = Vector2(_scale, _scale)
	_detail_box.add_child(_big_icon)

	_owned_root = Control.new()
	_owned_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_owned_root.position = _panel
	_root.add_child(_owned_root)

	var buy := TextureButton.new()
	buy.texture_normal = UiAtlas.texture("Gears", "gearBuy_btn.png")
	buy.texture_pressed = UiAtlas.texture("Gears", "gearBuy_btn2.png")
	buy.ignore_texture_size = true
	buy.stretch_mode = TextureButton.STRETCH_SCALE
	buy.size = Vector2(50, 20) * _scale
	buy.position = _panel + Vector2(184, 186.5) * _scale
	buy.pressed.connect(_on_buy)
	_root.add_child(buy)
	_buy_btn = buy

	var close_btn := TextureButton.new()
	close_btn.texture_normal = UiAtlas.texture("Result", "close_btn1.png")
	close_btn.texture_pressed = UiAtlas.texture("Result", "close_btn2.png")
	close_btn.ignore_texture_size = true
	close_btn.stretch_mode = TextureButton.STRETCH_SCALE
	close_btn.size = Vector2(36, 35) * _scale
	close_btn.position = _panel + Vector2(234, -2) * _scale
	close_btn.pressed.connect(_on_close)
	_root.add_child(close_btn)

	_coin_label = Label.new()
	_coin_label.add_theme_color_override("font_color", Color.WHITE)
	_coin_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_coin_label.add_theme_constant_override("outline_size", 3)
	_coin_label.add_theme_font_size_override("font_size", maxi(9, int(12 * _scale)))
	_coin_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_coin_label.size = Vector2(60, 15) * _scale
	_coin_label.position = _panel + Vector2(131, 189) * _scale
	_root.add_child(_coin_label)

func _make_label(font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _wrapped_height(label: Label, width: float) -> float:
	if label.text == "":
		return 0.0
	label.size.x = width * _scale
	return label.get_minimum_size().y / _scale

func _layout_detail() -> void:
	var show_icon := _big_icon.texture != null
	if not (show_icon or _name_label.text != "" or _desc_label.text != ""):
		_detail_box.visible = false
		return
	_detail_box.visible = true

	var name_fs := maxi(9, int(12 * _scale))
	var desc_fs := maxi(8, int(10 * _scale))
	var name_h := 0.0
	var desc_h := 0.0
	var icon_h := (DETAIL_ICON + 3.0) if show_icon else 0.0
	var sep := 0.0
	for _attempt in 6:
		_name_label.add_theme_font_size_override("font_size", name_fs)
		_desc_label.add_theme_font_size_override("font_size", desc_fs)
		name_h = _wrapped_height(_name_label, DETAIL_INNER)
		desc_h = _wrapped_height(_desc_label, DETAIL_INNER)
		sep = 3.0 if name_h > 0.0 and desc_h > 0.0 else 0.0
		var total := DETAIL_PAD * 2.0 + icon_h + name_h + sep + desc_h
		if total <= DETAIL_BOTTOM - DETAIL_TOP or (name_fs <= 8 and desc_fs <= 7):
			break
		name_fs = maxi(8, name_fs - 1)
		desc_fs = maxi(7, desc_fs - 1)

	_detail_box.size = Vector2(DETAIL_W,
		DETAIL_PAD * 2.0 + icon_h + name_h + sep + desc_h) * _scale
	_big_icon.visible = show_icon
	if show_icon:
		var icon_scale := DETAIL_ICON / 34.0
		_big_icon.scale = Vector2.ONE * _scale * icon_scale
		_big_icon.position = Vector2((DETAIL_W - DETAIL_ICON) * 0.5, DETAIL_PAD) * _scale
	var y := DETAIL_PAD + icon_h
	_name_label.size = Vector2(DETAIL_INNER, name_h) * _scale
	_name_label.position = Vector2((DETAIL_W - DETAIL_INNER) * 0.5, y) * _scale
	y += name_h + sep
	_desc_label.size = Vector2(DETAIL_INNER, desc_h) * _scale
	_desc_label.position = Vector2((DETAIL_W - DETAIL_INNER) * 0.5, y) * _scale

func _build_grid() -> void:
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.position = _panel + Vector2(4, 45.5) * _scale
	_clip.size = CLIP * _scale
	_clip_rect = Rect2(_clip.position, _clip.size)
	_root.add_child(_clip)

	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.add_child(_content)

	for i in GEAR_COUNT:
		var col := i % 3
		var row := int(i / 3.0)
		var tag := TextureButton.new()
		tag.name = "Gear%d" % i
		tag.texture_normal = UiAtlas.texture("Gears",
			"value_500.png" if i % 3 == 0 else "value_1000.png")
		tag.ignore_texture_size = true
		tag.stretch_mode = TextureButton.STRETCH_SCALE
		tag.size = TAG * _scale
		tag.position = Vector2(6 + col * TAG_PITCH.x, 4 + row * TAG_PITCH.y) * _scale
		tag.pressed.connect(_on_select.bind(i))
		_content.add_child(tag)

		var icon := Sprite2D.new()
		icon.texture = UiAtlas.texture("Gears", "gear_%02d.png" % i)
		icon.position = Vector2(20, 21) * _scale
		icon.scale = Vector2(_scale, _scale)
		tag.add_child(icon)

		var so := Sprite2D.new()
		so.texture = UiAtlas.texture("Gears", "gear_so.png")
		so.position = TAG * 0.5 * _scale
		so.scale = Vector2(_scale, _scale)
		so.visible = false
		tag.add_child(so)

		_grid[i] = {"btn": tag, "so": so}

func _set_scroll(value: float) -> void:
	_scroll = clampf(value, -SCROLL_MAX, 0.0)
	_content.position.y = _scroll * _scale
	_update_scroll_bar()

func _update_scroll_bar() -> void:
	if _scroll_bar == null:
		return
	var t := -_scroll / SCROLL_MAX
	_scroll_bar.position = _panel + Vector2(152.5, 50.5 + t * 36.0) * _scale

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and _clip_rect.has_point(event.position):
				_dragging = true
				_drag_from = event.position.y
				_drag_scroll = _scroll
			elif not event.pressed:
				_dragging = false
		elif event.pressed and _clip_rect.has_point(event.position):
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_set_scroll(_scroll + SCROLL_STEP)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_set_scroll(_scroll - SCROLL_STEP)
			else:
				return
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragging:
		_set_scroll(_drag_scroll + (event.position.y - _drag_from))

func _refresh() -> void:
	if player == null:
		return
	_coin_label.text = str(player.coin)
	for i in _grid:
		var owned: bool = i in player.gear_array
		var cell: Dictionary = _grid[i]
		cell["so"].visible = owned
		(cell["btn"] as TextureButton).disabled = owned
	if _current < 0:
		for i in GEAR_COUNT:
			if not (i in player.gear_array):
				_current = i
				break
	_show_detail(_current)
	_rebuild_owned()

func _show_detail(index: int) -> void:
	if index < 0:
		_name_label.text = ""
		_desc_label.text = ""
		_big_icon.texture = null
		_buy_btn.modulate = Color(0.55, 0.55, 0.55)
		_layout_detail()
		return
	var info: Dictionary = GameData.GEAR_INFO[index]
	_name_label.text = str(info.name)
	_desc_label.text = str(info.desc)
	_big_icon.texture = UiAtlas.texture("Gears", "gear_%02d.png" % index)
	var affordable: bool = player != null \
		and not (index in player.gear_array) \
		and player.coin >= BattleCharacter.gear_cost(index)
	_buy_btn.modulate = Color.WHITE if affordable else Color(0.55, 0.55, 0.55)
	_layout_detail()

func _rebuild_owned() -> void:
	for c in _owned_root.get_children():
		c.queue_free()
	var j := 0
	for g in player.gear_array:
		var icon := TextureButton.new()
		icon.texture_normal = UiAtlas.texture("Gears", "gear_%02d.png" % int(g))
		icon.ignore_texture_size = true
		icon.stretch_mode = TextureButton.STRETCH_SCALE
		icon.size = Vector2(26, 26) * _scale
		icon.position = Vector2(10 + j * 32, 186) * _scale
		icon.pressed.connect(_on_select.bind(int(g)))
		_owned_root.add_child(icon)
		j += 1

func _on_select(index: int) -> void:
	if player != null and index in player.gear_array:
		_show_detail(index)
		return
	if index == _current:
		return
	_play("Audio/Menu/select.ogg")
	_current = index
	_show_detail(index)

func _on_buy() -> void:
	if player == null or _current < 0:
		return
	if _current in player.gear_array:
		return
	_play("Audio/Menu/confirm.ogg")
	if player.set_gear(_current):
		_current = -1
	_refresh()
	_sync_hud()

func _on_close() -> void:
	_play(CLOSE_SOUND)
	close()

func _play(path: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx(path)

func _sync_hud() -> void:
	var hud := get_node_or_null("/root/Battle/BattleHUD")
	if hud != null and hud.has_method("refresh_gears"):
		hud.refresh_gears()
