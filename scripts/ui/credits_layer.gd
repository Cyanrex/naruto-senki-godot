extends Control

const DESIGN_H := 320.0
const MENU_ATLAS := "Menu"
const RETURN_ATLAS := "Record"
const BG_PATH := "res://assets/ui/blue_bg.png"
const BAR_BOTTOM_PATH := "res://assets/ui/menu_bar2.png"
const BAR_TOP_PATH := "res://assets/ui/menu_bar3.png"
const MUSIC := "res://assets/audio/Music/credits_music.ogg"
const TITLE_FONT := "res://assets/fonts/1.fnt"
const DISCLAIMER := "Disclaimer: Naruto Senki is an individual, independent fan game made using resources strictly for non-commercial use. All characters, images, music, and designs belong to their respective owners, Bandai Namco, and Masashi Kishimoto. Unofficial engine additions are credited to Zakume and RE (Real- RE). No copyright infringement is intended. Made in Godot 4.7."

var _scale := 1.0
var _root: Control
var _title_font: Font

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_bgm(MUSIC)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	if ResourceLoader.exists(TITLE_FONT):
		_title_font = load(TITLE_FONT)
	get_viewport().size_changed.connect(_build)
	_build()

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _build() -> void:
	for c in _root.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	var design_w := vp.x / _scale

	_add_bg(BG_PATH)
	_add_cloud(true, design_w)
	_add_cloud(false, design_w)
	_add_bar(BAR_BOTTOM_PATH, false)
	_add_bar(BAR_TOP_PATH, true)

	_add_sprite(MENU_ATLAS, "staff_title.png", _px(2.0, DESIGN_H - 2.0), false)
	_add_disclaimer(design_w)

	var btn_size := UiAtlas.size(RETURN_ATLAS, "return_btn.png")
	if btn_size == Vector2.ZERO:
		btn_size = Vector2(72, 26)
	var center := _px(design_w - 38.0, 65.0)
	var ret := TextureButton.new()
	ret.texture_normal = UiAtlas.texture(RETURN_ATLAS, "return_btn.png")
	ret.ignore_texture_size = true
	ret.stretch_mode = TextureButton.STRETCH_SCALE
	ret.size = btn_size * _scale
	ret.position = center - ret.size * 0.5
	ret.pressed.connect(_on_return)
	_root.add_child(ret)

func _add_bg(path: String) -> void:
	if ResourceLoader.exists(path):
		var tex := TextureRect.new()
		tex.texture = load(path)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(tex)
	else:
		var bg := ColorRect.new()
		bg.color = Color("#16324f")
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		_root.add_child(bg)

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
		bar.offset_top = 0.0
		bar.offset_bottom = h
	else:
		bar.anchor_top = 1.0
		bar.anchor_bottom = 1.0
		bar.offset_top = -h
		bar.offset_bottom = 0.0
	_root.add_child(bar)

func _add_cloud(left: bool, design_w: float) -> void:
	var s := UiAtlas.size(MENU_ATLAS, "cloud.png")
	if s == Vector2.ZERO:
		return
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(MENU_ATLAS, "cloud.png")
	sp.centered = false
	sp.scale = Vector2(_scale, _scale)
	if left:
		sp.flip_h = true
		sp.flip_v = true
		sp.position = _px(0.0, 15.0 + s.y)
	else:
		sp.position = _px(design_w - s.x, DESIGN_H - 15.0)
	_root.add_child(sp)

	var tw := sp.create_tween().set_loops()
	var dx := (-15.0 if left else 15.0) * _scale
	tw.tween_property(sp, "position:x", sp.position.x + dx, 1.0)
	tw.tween_property(sp, "position:x", sp.position.x, 1.0)

func _add_sprite(atlas: String, frame: String, at: Vector2, centered: bool) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = centered
	sp.position = at
	sp.scale = Vector2(_scale, _scale)
	_root.add_child(sp)
	return sp

func _add_disclaimer(design_w: float) -> void:
	var margin := 40.0
	var top_cy := DESIGN_H - 36.0
	var bottom_cy := 82.0
	var l := Label.new()
	l.text = DISCLAIMER
	if _title_font != null:
		l.add_theme_font_override("font", _title_font)
	l.add_theme_font_size_override("font_size", maxi(8, int(round(15.0 * _scale))))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = Vector2(margin * _scale, (DESIGN_H - top_cy) * _scale)
	l.size = Vector2((design_w - margin * 2.0) * _scale, (top_cy - bottom_cy) * _scale)
	_root.add_child(l)

func _on_return() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx("res://assets/audio/Menu/cancel.ogg")
	ScreenFx.transition_to_scene("res://scenes/start_menu.tscn", 1.0)
