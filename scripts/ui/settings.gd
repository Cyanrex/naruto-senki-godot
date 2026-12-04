extends Control

const DESIGN_H := 320.0
const MENU_ATLAS := "Menu"
const RETURN_ATLAS := "Record"
const BG_PATH := "res://assets/ui/blue_bg.png"
const BAR_BOTTOM_PATH := "res://assets/ui/menu_bar2.png"
const BAR_TOP_PATH := "res://assets/ui/menu_bar3.png"
const MENU_MUSIC := "res://assets/audio/Music/menu_music.ogg"
const TITLE_FONT := "res://assets/fonts/1.fnt"

var _scale := 1.0
var _root: Control
var _design_w := 570.0
var _title_font: Font

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_bgm(MENU_MUSIC)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var theme := Theme.new()
	theme.default_font = ThemeDB.get_fallback_font()
	_root.theme = theme
	if ResourceLoader.exists(TITLE_FONT):
		_title_font = load(TITLE_FONT)
	get_viewport().size_changed.connect(_build)
	_build()

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _fs(px: float) -> int:
	return maxi(6, int(px * _scale))

func _build() -> void:
	for c in _root.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	_design_w = vp.x / _scale

	_add_bg()
	_add_bar(BAR_BOTTOM_PATH, false)
	_add_bar(BAR_TOP_PATH, true)
	_add_title()
	_add_return_button()

	var panel := _panel()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", _fs(6))
	panel.add_child(col)

	_section(col, "Audio")
	_slider_row(col, "BGM", "bgm_volume", ["Music"])
	_slider_row(col, "Sound", "sfx_volume", ["SFX", "Voice"])
	_check_row(col, "Mute", "muted", _on_muted)

	_section(col, "Battle")
	_scale_row(col)

	_add_version()

func _section(col: VBoxContainer, text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", _fs(12))
	lbl.add_theme_color_override("font_color", Color("#f6e3b0"))
	col.add_child(lbl)

func _slider_row(col: VBoxContainer, text: String, key: String, buses: Array) -> void:
	var row := _row(col)
	var lbl := _label(text)
	lbl.custom_minimum_size.x = 70.0 * _scale
	row.add_child(lbl)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(150.0, 18.0) * _scale
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var save := get_node_or_null("/root/SaveGame")
	slider.value = float(save.get_setting(key, 0.8)) if save != null else 0.8
	row.add_child(slider)

	var value := _label("%d%%" % roundi(slider.value * 100.0))
	value.custom_minimum_size.x = 42.0 * _scale
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)

	slider.value_changed.connect(_on_volume.bind(value, buses))
	slider.drag_ended.connect(_on_volume_commit.bind(key, slider))

func _check_row(col: VBoxContainer, text: String, key: String, cb: Callable) -> void:
	var row := _row(col)
	row.add_child(_label(text))
	var check := CheckButton.new()
	check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var save := get_node_or_null("/root/SaveGame")
	check.button_pressed = bool(save.get_setting(key, false)) if save != null else false
	row.add_child(check)
	check.toggled.connect(cb)

func _scale_row(col: VBoxContainer) -> void:
	var row := _row(col)
	var lbl := _label("Button size")
	lbl.custom_minimum_size.x = 70.0 * _scale
	row.add_child(lbl)

	var slider := HSlider.new()
	slider.min_value = HudLayout.SCALE_MIN
	slider.max_value = HudLayout.SCALE_MAX
	slider.step = HudLayout.SCALE_STEP
	slider.custom_minimum_size = Vector2(150.0, 18.0) * _scale
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value = HudLayout.button_scale()
	row.add_child(slider)

	var value := _label("%d%%" % roundi(slider.value * 100.0))
	value.custom_minimum_size.x = 42.0 * _scale
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)

	slider.value_changed.connect(_on_scale_changed.bind(value))
	slider.drag_ended.connect(_on_scale_commit.bind(slider))
	slider.gui_input.connect(_on_scale_input.bind(slider))

func _on_scale_changed(scale_value: float, label: Label) -> void:
	label.text = "%d%%" % roundi(scale_value * 100.0)

func _on_scale_commit(changed: bool, slider: HSlider) -> void:
	if not changed:
		return
	HudLayout.set_button_scale(slider.value)
	_play("res://assets/audio/Menu/chang_btn.ogg")

func _on_scale_input(event: InputEvent, slider: HSlider) -> void:
	var released := false
	if event is InputEventMouseButton:
		released = event.button_index == MOUSE_BUTTON_LEFT and not event.pressed
	elif event is InputEventScreenTouch:
		released = not event.pressed
	if released:
		HudLayout.set_button_scale(slider.value)

func _row(col: VBoxContainer) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", _fs(8))
	col.add_child(row)
	return row

func _label(text: String) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", _fs(11))
	lbl.add_theme_color_override("font_color", Color.WHITE)
	return lbl

func _on_volume(value: float, label: Label, buses: Array) -> void:
	label.text = "%d%%" % roundi(value * 100.0)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		for bus in buses:
			audio.preview_volume(str(bus), value)

func _on_volume_commit(changed: bool, key: String, slider: HSlider) -> void:
	if not changed:
		return
	var save := get_node_or_null("/root/SaveGame")
	if save != null:
		save.set_setting(key, slider.value)
	_play("res://assets/audio/Menu/chang_btn.ogg")

func _on_muted(pressed: bool) -> void:
	var save := get_node_or_null("/root/SaveGame")
	if save != null:
		save.set_setting("muted", pressed)
	_play("res://assets/audio/Menu/chang_btn.ogg")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_return()
		get_viewport().set_input_as_handled()

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.1, 0.92)
	style.border_color = Color(0.85, 0.72, 0.35, 0.9)
	style.set_border_width_all(maxi(1, int(1.5 * _scale)))
	style.set_corner_radius_all(maxi(1, int(3 * _scale)))
	var pad := 10.0 * _scale
	style.content_margin_left = pad
	style.content_margin_right = pad
	style.content_margin_top = 8.0 * _scale
	style.content_margin_bottom = 8.0 * _scale
	panel.add_theme_stylebox_override("panel", style)

	var width := 320.0 * _scale
	panel.custom_minimum_size.x = width
	var vp := get_viewport().get_visible_rect().size
	panel.position = Vector2(vp.x * 0.5 - width * 0.5, 38.0 * _scale)
	_root.add_child(panel)
	return panel

func _add_title() -> void:
	var lbl := Label.new()
	lbl.text = "SETTINGS"
	if _title_font != null:
		lbl.add_theme_font_override("font", _title_font)
	lbl.add_theme_font_size_override("font_size", maxi(10, int(15 * _scale)))
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lbl.position = Vector2(6.0 * _scale, 0.0)
	lbl.size = Vector2(280.0, 25.0) * _scale
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.z_index = 2
	_root.add_child(lbl)

func _add_return_button() -> void:
	var btn_size := UiAtlas.size(RETURN_ATLAS, "return_btn.png")
	if btn_size == Vector2.ZERO:
		btn_size = Vector2(72, 26)
	var center := _px(_design_w - 38.0, DESIGN_H - 30.0)
	var btn := TextureButton.new()
	btn.texture_normal = UiAtlas.texture(RETURN_ATLAS, "return_btn.png")
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_SCALE
	btn.size = btn_size * _scale
	btn.position = center - btn.size * 0.5
	btn.pressed.connect(_on_return)
	_root.add_child(btn)

func _add_version() -> void:
	var lbl := Label.new()
	lbl.text = GameData.VERSION_CODE
	lbl.add_theme_font_size_override("font_size", _fs(9))
	lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	lbl.position = Vector2(8.0 * _scale, 27.0 * _scale)
	_root.add_child(lbl)

func _add_bg() -> void:
	if ResourceLoader.exists(BG_PATH):
		var tex := TextureRect.new()
		tex.texture = load(BG_PATH)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(tex)
	else:
		var bg := ColorRect.new()
		bg.color = Color("#0d141c")
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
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

func _play(path: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx(path)

func _on_return() -> void:
	_play("res://assets/audio/Menu/cancel.ogg")
	ScreenFx.transition_to_scene("res://scenes/start_menu.tscn", 1.0)
