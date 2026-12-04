extends Control

const DESIGN_H := 320.0
const MENU_ATLAS := "Menu"
const RETURN_ATLAS := "Record"
const FONT_PATH := "res://njnaruto.ttf"
const TITLE_FONT := "res://assets/fonts/1.fnt"
const BG_PATH := "res://assets/ui/red_bg.png"

const SELECT_MUSIC := "res://assets/audio/Music/menu_music.ogg"
const SELECT_SOUND := "Audio/Menu/select.ogg"
const CONFIRM_SOUND := "Audio/Menu/confirm2.ogg"
const CANCEL_SOUND := "Audio/Menu/cancel.ogg"

const GOLD := Color("#ffd76a")

const CLONE_TEX := "res://assets/ui/clone.png"
const ALL_VS_ALL_TEX := "res://assets/ui/all vs all.png"
const HARDCORE_TEX := "res://assets/ui/hardcore.png"
const CARD_CANVAS_REGION := Rect2(220.0, 342.0, 620.0, 1209.0)

const CANVAS_MODES := ["clone", "all_vs_all", "hardcore"]

const CARD_LABELS := {
	"clone": "Clone",
	"all_vs_all": "36 vs 36",
	"hardcore": "HyperCore",
}

const BOX_UI_TEX := "res://assets/ui/box_ui.png"
const BOX_UI_REGION := Rect2(215.0, 581.0, 953.0, 664.0)

const BOX_MODES := ["1v1", "3v3", "4v4", "deathmatch"]

const BOX_LABELS := {
	"deathmatch": ["Deathmatch", 16],
}

const CARD_TEXTURE := {
	"1v1": BOX_UI_TEX,
	"3v3": BOX_UI_TEX,
	"4v4": BOX_UI_TEX,
	"hardcore": HARDCORE_TEX,
	"clone": CLONE_TEX,
	"deathmatch": BOX_UI_TEX,
	"all_vs_all": ALL_VS_ALL_TEX,
}

const LOCKED_MODES := {}

const CARDS := [
	{"mode": "1v1", "center": Vector2(87.0, 237.0), "size": Vector2(100, 55)},
	{"mode": "3v3", "center": Vector2(87.0, 160.0), "size": Vector2(100, 55)},
	{"mode": "4v4", "center": Vector2(87.0, 83.0), "size": Vector2(100, 55)},
	{"mode": "hardcore", "center": Vector2(197.0, 160.0), "size": Vector2(80, 180)},
	{"mode": "all_vs_all", "center": Vector2(285.0, 160.0), "size": Vector2(80, 180)},
	{"mode": "clone", "center": Vector2(373.0, 160.0), "size": Vector2(80, 180)},
	{"mode": "deathmatch", "center": Vector2(483.0, 160.0), "size": Vector2(100, 55)},
]

var _scale := 1.0
var _root: Control
var _caption: Label
var _selected := ""
var _cards := {}
var _font: Font
var _title_font: Font

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_bgm(SELECT_MUSIC)
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH)
	if ResourceLoader.exists(TITLE_FONT):
		_title_font = load(TITLE_FONT)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	get_viewport().size_changed.connect(_build)
	_build()

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _build() -> void:
	for c in _root.get_children():
		c.queue_free()
	_cards.clear()
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	var design_w := vp.x / _scale

	_add_bg()
	_add_decor(design_w)
	_add_card_grid(design_w)
	_add_title()
	_add_bottom_bar()
	_add_nav(design_w)
	_refresh()

func _add_bg() -> void:
	_root.add_child(_full_rect(Color("#2a0d12")))
	if ResourceLoader.exists(BG_PATH):
		var tex := TextureRect.new()
		tex.texture = load(BG_PATH)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(tex)

func _add_decor(design_w: float) -> void:
	_art(MENU_ATLAS, "gold_left.png", 0.0, 20.0)
	var gr := UiAtlas.size(MENU_ATLAS, "gold_right.png")
	_art(MENU_ATLAS, "gold_right.png", design_w - gr.x - 20.0,
		DESIGN_H - gr.y - 20.0)
	_add_cloud(true, design_w)
	_add_cloud(false, design_w)
	_add_bar("res://assets/ui/menu_bar2.png", false)

func _add_cloud(left: bool, design_w: float) -> void:
	var cloud := UiAtlas.size(MENU_ATLAS, "cloud.png")
	if cloud == Vector2.ZERO:
		return
	var sp := _art(MENU_ATLAS, "cloud.png", 0.0 if left else design_w - cloud.x,
		15.0, left, true)
	var tw := sp.create_tween().set_loops()
	var dx := (-15.0 if left else 15.0) * _scale
	tw.tween_property(sp, "position:x", sp.position.x + dx, 1.0)
	tw.tween_property(sp, "position:x", sp.position.x, 1.0)

func _add_title() -> void:
	_add_bar("res://assets/ui/menu_bar3.png", true)

	var label := Label.new()
	label.text = "GAME MODE"
	if _title_font != null:
		label.add_theme_font_override("font", _title_font)
	label.add_theme_font_size_override("font_size", maxi(10, int(15 * _scale)))
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.position = Vector2(6.0 * _scale, 0.0)
	label.size = Vector2(280.0, 25.0) * _scale
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 2
	_root.add_child(label)

func _add_card_grid(design_w: float) -> void:
	var ox := GameData.ui_offset_x(design_w)
	for spec in CARDS:
		var mode := str(spec.mode)
		var center: Vector2 = spec.center
		var card_size: Vector2 = spec.size

		var cont := Control.new()
		cont.position = _px(ox + center.x - card_size.x * 0.5,
			center.y + card_size.y * 0.5)
		cont.size = card_size * _scale
		cont.pivot_offset = cont.size * 0.5
		cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(cont)

		var frame := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.0)
		sb.draw_center = false
		sb.border_color = GOLD
		sb.set_border_width_all(maxi(2, int(2.5 * _scale)))
		sb.set_corner_radius_all(maxi(2, int(3 * _scale)))
		frame.add_theme_stylebox_override("panel", sb)
		frame.position = Vector2(-4, -4) * _scale
		frame.size = card_size * _scale + Vector2(8, 8) * _scale
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.visible = false
		cont.add_child(frame)

		var btn := TextureButton.new()
		btn.texture_normal = _card_texture(mode)
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_SCALE
		btn.size = card_size * _scale
		btn.pivot_offset = btn.size * 0.5
		btn.pressed.connect(_on_mode.bind(mode))
		cont.add_child(btn)

		if CARD_LABELS.has(mode):
			cont.add_child(_card_label(CARD_LABELS[mode], card_size))
		elif BOX_MODES.has(mode):
			cont.add_child(_box_label(mode, card_size))

		_cards[mode] = {"container": cont, "button": btn, "frame": frame}

func _card_texture(mode: String) -> Texture2D:
	var path := str(CARD_TEXTURE.get(mode, ""))
	if path == "" or not ResourceLoader.exists(path):
		return null
	var src: Texture2D = load(path)
	if src == null:
		return null
	if CANVAS_MODES.has(mode) or BOX_MODES.has(mode):
		var at := AtlasTexture.new()
		at.atlas = src
		at.region = BOX_UI_REGION if BOX_MODES.has(mode) else CARD_CANVAS_REGION
		at.filter_clip = true
		return at
	return src

func _card_label(text: String, card_size: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	if _font != null:
		l.add_theme_font_override("font", _font)
	var font_px := 17
	if _font != null:
		while font_px > 9 and _font.get_string_size(text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, int(font_px * _scale)).x \
				> card_size.x * _scale * 0.96:
			font_px -= 1
	l.add_theme_font_size_override("font_size", maxi(9, int(font_px * _scale)))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", maxi(2, int(3 * _scale)))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var h := 20.0
	l.position = Vector2(0.0, (card_size.y - h) * _scale)
	l.size = Vector2(card_size.x, h) * _scale
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _box_label(mode: String, card_size: Vector2) -> Label:
	var l := Label.new()
	var override: Array = BOX_LABELS.get(mode, [])
	l.text = str(override[0]) if not override.is_empty() else GameModes.title(mode)
	if _font != null:
		l.add_theme_font_override("font", _font)
	var box_font := int(override[1]) if override.size() > 1 else 22
	l.add_theme_font_size_override("font_size", maxi(10, int(box_font * _scale)))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", maxi(2, int(3 * _scale)))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = Vector2.ZERO
	l.size = card_size * _scale
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _add_bottom_bar() -> void:
	_caption = _bottom_label(HORIZONTAL_ALIGNMENT_LEFT, 6.0)

func _bottom_label(align: int, margin: float) -> Label:
	var l := Label.new()
	if _title_font != null:
		l.add_theme_font_override("font", _title_font)
	l.add_theme_font_size_override("font_size", maxi(9, int(12 * _scale)))
	l.add_theme_color_override("font_color", Color("#f6e3b0"))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	l.horizontal_alignment = align as HorizontalAlignment
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.anchor_top = 0.0
	l.anchor_bottom = 0.0
	l.offset_top = (DESIGN_H - 17.0) * _scale
	l.offset_bottom = (DESIGN_H - 3.0) * _scale
	if align == HORIZONTAL_ALIGNMENT_RIGHT:
		l.anchor_left = 1.0
		l.anchor_right = 1.0
		l.offset_left = -300.0 * _scale - margin * _scale
		l.offset_right = -margin * _scale
	else:
		l.anchor_left = 0.0
		l.anchor_right = 0.0
		l.offset_left = margin * _scale
		l.offset_right = (300.0 + margin) * _scale
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(l)
	return l

func _add_nav(design_w: float) -> void:
	var ret_scale := 1.3
	var ret_size := UiAtlas.size(RETURN_ATLAS, "return_btn.png") * ret_scale
	var ret := TextureButton.new()
	ret.texture_normal = UiAtlas.texture(RETURN_ATLAS, "return_btn.png")
	ret.ignore_texture_size = true
	ret.stretch_mode = TextureButton.STRETCH_SCALE
	ret.size = ret_size * _scale
	ret.position = _px(design_w - 16.0 - ret_size.x, 92.0 + ret_size.y * 0.5)
	ret.pressed.connect(_on_return)
	_root.add_child(ret)

func _on_mode(mode: String) -> void:
	if LOCKED_MODES.has(mode):
		if _selected != mode:
			_selected = mode
			_play(SELECT_SOUND)
			_refresh()
		else:
			_play(CONFIRM_SOUND)
			CCTips.popup(self, "ComingSoon")
		return
	if _selected == mode:
		GameConfig.start_mode(mode)
		_play(CONFIRM_SOUND)
		if bool(GameModes.get_mode(mode).get("no_pick", false)):
			GameConfig.randomize_map()
			ScreenFx.transition_to_scene("res://scenes/load.tscn", 1.25)
			return
		ScreenFx.transition_to_scene("res://scenes/select.tscn", 1.25)
		return
	_selected = mode
	GameConfig.mode = mode
	_play(SELECT_SOUND)
	_refresh()

func _refresh() -> void:
	for mode in _cards:
		var rec: Dictionary = _cards[mode]
		var on: bool = mode == _selected
		var cont: Control = rec.container
		if is_instance_valid(cont):
			cont.scale = Vector2(1.06, 1.06) if on else Vector2.ONE
		var btn: TextureButton = rec.button
		if is_instance_valid(btn):
			btn.modulate = Color.WHITE if on else Color(0.72, 0.72, 0.72)
		var frame: Panel = rec.frame
		if is_instance_valid(frame):
			frame.visible = on
	_refresh_caption()

func _refresh_caption() -> void:
	if _caption == null or not is_instance_valid(_caption):
		return
	if _selected == "":
		_caption.text = "SELECT A GAME MODE"
		return
	if LOCKED_MODES.has(_selected):
		_caption.text = str(LOCKED_MODES[_selected].get("title", _selected))
		return
	_caption.text = str(GameModes.get_mode(_selected).get("title", _selected))

func _on_return() -> void:
	_play(CANCEL_SOUND)
	ScreenFx.transition_to_scene("res://scenes/start_menu.tscn", 1.0)

func _full_rect(color: Color) -> ColorRect:
	var bg := ColorRect.new()
	bg.color = color
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bg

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

func _play(path: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx(path)
