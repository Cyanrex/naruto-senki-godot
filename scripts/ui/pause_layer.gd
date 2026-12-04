class_name PauseLayer
extends CanvasLayer

const MENU_ATLAS := "Menu"
const RESULT_ATLAS := "Result"
const DESIGN_H := 320.0

signal resumed

var _root: Control
var _scale := 1.0
var _design_w := 570.0
var _confirm: Control
var _toggles := {}
var _size_label: Label

func open() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	_build()
	_set_frozen(true)

func _build() -> void:
	for c in get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	_design_w = vp.x / _scale

	_root = Control.new()
	_root.name = "PauseRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var cx := _design_w * 0.5
	_sprite(MENU_ATLAS, "pause_title.png", _tl(cx - 23, 300, 46, 19), false)

	_button(RESULT_ATLAS, "resume.png", _px(cx, 175), Vector2(95, 36), _on_resume)
	_layout_button(cx, 210.0)
	_size_row(cx, 250.0)
	_button(RESULT_ATLAS, "btm.png", _px(cx, 135), Vector2(126, 27), _on_back_to_menu)

	_sprite(RESULT_ATLAS, "surrender_tips.png", _px(cx, 108), true)

	_toggle("bgm", RESULT_ATLAS, "bgm_on.png", "bgm_off.png", _px(cx - 45, 70), Vector2(40, 21))
	_toggle("voice", RESULT_ATLAS, "voice_on.png", "voice_off.png", _px(cx + 25, 70), Vector2(59, 21))
	_toggle("preload", RESULT_ATLAS, "preload_on.png", "preload_off.png", _px(cx, 40), Vector2(57, 18))

func _toggle(id: String, atlas: String, on_frame: String, off_frame: String, center: Vector2, size: Vector2) -> void:
	var b := TextureButton.new()
	b.texture_normal = UiAtlas.texture(atlas, off_frame)
	b.texture_pressed = UiAtlas.texture(atlas, on_frame)
	b.texture_hover = UiAtlas.texture(atlas, on_frame)
	b.toggle_mode = true
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = size * _scale
	b.position = center - b.size * 0.5
	b.z_index = 4
	var save := get_node_or_null("/root/SaveGame")
	b.button_pressed = bool(save.get_setting(id, true)) if save != null else true
	b.toggled.connect(_on_toggle.bind(id, b))
	_root.add_child(b)
	_toggles[id] = b

func _on_toggle(pressed: bool, id: String, _btn: TextureButton) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	match id:
		"bgm":
			if audio != null:
				audio.set_bgm_enabled(pressed)
		"voice":
			if audio != null:
				audio.set_voice_enabled(pressed)
		"preload":
			var save := get_node_or_null("/root/SaveGame")
			if save != null:
				save.set_setting("preload", pressed)
	_play("res://assets/audio/Menu/chang_btn.ogg")

func _layout_button(cx: float, cy: float) -> void:
	var b := Button.new()
	b.text = "CONTROL LAYOUT"
	b.focus_mode = Control.FOCUS_NONE
	b.size = Vector2(140, 26) * _scale
	b.position = _px(cx, cy) - b.size * 0.5
	b.z_index = 4
	b.add_theme_font_size_override("font_size", maxi(9, int(12 * _scale)))
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_outline_color", Color.BLACK)
	b.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	for state in ["normal", "hover", "pressed", "focus"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.10, 0.16, 0.24, 0.92)
		st.border_color = Color("#f2d16b")
		st.set_border_width_all(maxi(1, int(2 * _scale)))
		st.set_corner_radius_all(maxi(1, int(3 * _scale)))
		b.add_theme_stylebox_override(state, st)
	b.pressed.connect(_on_layout)
	_root.add_child(b)

func _on_layout() -> void:
	_play("res://assets/audio/Menu/select.ogg")
	var hud := get_parent()
	if hud != null and hud.has_method("open_layout_editor"):
		hud.open_layout_editor()

func _size_row(cx: float, cy: float) -> void:
	var h := 24.0
	var base := cx - 114.0
	var title := Label.new()
	title.text = "SKILL SIZE"
	title.add_theme_font_size_override("font_size", maxi(8, int(11 * _scale)))
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.position = _px(base, cy + h * 0.5)
	title.size = Vector2(90.0, h) * _scale
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(title)

	_size_button("-", _px(cx + 3.0, cy), _nudge_size.bind(-1))
	_size_label = Label.new()
	_size_label.add_theme_font_size_override("font_size", maxi(8, int(11 * _scale)))
	_size_label.add_theme_color_override("font_color", Color("#f2d16b"))
	_size_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_size_label.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	_size_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_size_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_size_label.position = _px(cx + 25.0, cy + h * 0.5)
	_size_label.size = Vector2(50.0, h) * _scale
	_size_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_size_label)
	_update_size_label()
	_size_button("+", _px(cx + 97.0, cy), _nudge_size.bind(1))

func _size_button(text: String, center: Vector2, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size = Vector2(34, 24) * _scale
	b.position = center - b.size * 0.5
	b.z_index = 4
	b.add_theme_font_size_override("font_size", maxi(9, int(15 * _scale)))
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_outline_color", Color.BLACK)
	b.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	for state in ["normal", "hover", "pressed", "focus"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.10, 0.16, 0.24, 0.92)
		st.border_color = Color("#f2d16b")
		st.set_border_width_all(maxi(1, int(2 * _scale)))
		st.set_corner_radius_all(maxi(1, int(3 * _scale)))
		b.add_theme_stylebox_override(state, st)
	b.pressed.connect(cb)
	_root.add_child(b)

func _nudge_size(delta: int) -> void:
	var value := clampf(HudLayout.button_scale() + float(delta) * HudLayout.SCALE_STEP,
		HudLayout.SCALE_MIN, HudLayout.SCALE_MAX)
	var hud := get_parent()
	if hud != null and hud.has_method("set_button_scale"):
		hud.set_button_scale(value)
	_update_size_label()
	_play("res://assets/audio/Menu/chang_btn.ogg")

func _update_size_label() -> void:
	if _size_label == null or not is_instance_valid(_size_label):
		return
	_size_label.text = "%d%%" % roundi(HudLayout.button_scale() * 100.0)

func _on_resume() -> void:
	_play("res://assets/audio/Menu/select.ogg")
	_set_frozen(false)
	_close()
	resumed.emit()

func _set_frozen(frozen: bool) -> void:
	var world := get_tree().current_scene
	if world != null and world.has_method("set_frozen"):
		world.set_frozen(frozen)

func _close() -> void:
	queue_free()

func _on_back_to_menu() -> void:
	_show_confirm()

func _show_confirm() -> void:
	if _confirm != null and is_instance_valid(_confirm):
		return
	_play("res://assets/audio/Menu/select.ogg")
	var cx := _design_w * 0.5
	_confirm = Control.new()
	_confirm.name = "ConfirmRoot"
	_confirm.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_confirm)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm.add_child(dim)

	_confirm_sprite(MENU_ATLAS, "confirm_bg.png", _px(cx, 160), true)
	_confirm_sprite(MENU_ATLAS, "confirm_title.png", _px(cx, 198), true)
	_confirm_sprite(MENU_ATLAS, "surrender_text.png", _px(cx, 168), true)

	_confirm_button(MENU_ATLAS, "yes_btn1.png", "yes_btn2.png", _px(cx - 46, 128), Vector2(64, 32), _on_yes)
	_confirm_button(MENU_ATLAS, "no_btn1.png", "no_btn2.png", _px(cx + 46, 128), Vector2(64, 32), _on_no)

func _on_yes() -> void:
	_play("res://assets/audio/Menu/confirm.ogg")
	get_tree().paused = false
	ScreenFx.transition_to_scene("res://scenes/start_menu.tscn", 1.0)

func _on_no() -> void:
	_play("res://assets/audio/Menu/cancel.ogg")
	if _confirm != null and is_instance_valid(_confirm):
		_confirm.queue_free()
	_confirm = null

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _confirm != null and is_instance_valid(_confirm):
			_on_no()
		else:
			_on_resume()
		get_viewport().set_input_as_handled()

func _play(path: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx(path)

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _tl(x: float, y_top: float, _w: float, _h: float) -> Vector2:
	return Vector2(x * _scale, (DESIGN_H - y_top) * _scale)

func _sprite(atlas: String, frame: String, at: Vector2, centered: bool) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = centered
	sp.position = at
	sp.scale = Vector2(_scale, _scale)
	sp.z_index = 3
	_root.add_child(sp)
	return sp

func _button(atlas: String, frame: String, center: Vector2, size: Vector2, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = UiAtlas.texture(atlas, frame)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = size * _scale
	b.position = center - b.size * 0.5
	b.z_index = 4
	b.pressed.connect(cb)
	_root.add_child(b)
	return b

func _confirm_sprite(atlas: String, frame: String, at: Vector2, centered: bool) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = centered
	sp.position = at
	sp.scale = Vector2(_scale, _scale)
	sp.z_index = 5
	_confirm.add_child(sp)
	return sp

func _confirm_button(atlas: String, normal: String, pressed_frame: String, center: Vector2, size: Vector2, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = UiAtlas.texture(atlas, normal)
	b.texture_pressed = UiAtlas.texture(atlas, pressed_frame)
	b.texture_hover = UiAtlas.texture(atlas, pressed_frame)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = size * _scale
	b.position = center - b.size * 0.5
	b.z_index = 6
	b.pressed.connect(cb)
	_confirm.add_child(b)
	return b
