class_name LayoutEditor
extends CanvasLayer

const DESIGN_H := 320.0
const GOLD := Color("#f2d16b")
const HINT := "DRAG A CONTROL TO MOVE IT"
const CONFIRM_SOUND := "res://assets/audio/Menu/confirm.ogg"
const CANCEL_SOUND := "res://assets/audio/Menu/cancel.ogg"

var hud: BattleHUD
var _scale := 1.0
var _design_w := 570.0
var _root: Control
var _handles: Array = []
var _centers := {}
var _drag_id := ""
var _grab := Vector2.ZERO

func open(for_hud: BattleHUD) -> void:
	hud = for_hud
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 45
	visible = true
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	_design_w = vp.x / _scale
	_centers.clear()
	if hud != null:
		for id in hud.layout_ids():
			_centers[id] = _to_design(hud.layout_center_px(id))
	get_viewport().size_changed.connect(_build)
	_build()

func _to_design(px: Vector2) -> Vector2:
	return Vector2(px.x / _scale, DESIGN_H - px.y / _scale)

func _to_px(design: Vector2) -> Vector2:
	return Vector2(design.x * _scale, (DESIGN_H - design.y) * _scale)

func _build() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	_design_w = vp.x / _scale
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_handles.clear()
	_root = Control.new()
	_root.name = "LayoutRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var blocker := ColorRect.new()
	blocker.color = Color(0, 0, 0, 0.35)
	blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(blocker)

	_add_hint(vp)
	_add_actions(vp)
	_build_handles()

func _add_hint(vp: Vector2) -> void:
	var bar := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.08, 0.85)
	sb.border_color = GOLD
	sb.set_border_width_all(0)
	sb.border_width_bottom = maxi(1, int(2 * _scale))
	bar.add_theme_stylebox_override("panel", sb)
	bar.position = Vector2.ZERO
	bar.size = Vector2(vp.x, 26.0 * _scale)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bar)

	var lbl := Label.new()
	lbl.text = HINT
	lbl.add_theme_font_size_override("font_size", maxi(9, int(12 * _scale)))
	lbl.add_theme_color_override("font_color", GOLD)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	lbl.offset_bottom = 26.0 * _scale
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(lbl)

func _add_actions(vp: Vector2) -> void:
	_action_button("RESET", Vector2(vp.x * 0.5 - 84.0 * _scale, vp.y - 34.0 * _scale), _on_reset)
	_action_button("DONE", Vector2(vp.x * 0.5 + 20.0 * _scale, vp.y - 34.0 * _scale), _on_done)

func _action_button(text: String, pos: Vector2, cb: Callable) -> void:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.size = Vector2(64.0, 26.0) * _scale
	btn.position = pos
	btn.add_theme_font_size_override("font_size", maxi(9, int(13 * _scale)))
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", Color.BLACK)
	btn.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
	for state in ["normal", "hover", "pressed", "focus"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.10, 0.24, 0.10, 0.95) if text == "DONE" else Color(0.30, 0.10, 0.10, 0.95)
		st.border_color = GOLD
		st.set_border_width_all(maxi(1, int(2 * _scale)))
		st.set_corner_radius_all(maxi(1, int(3 * _scale)))
		btn.add_theme_stylebox_override(state, st)
	btn.pressed.connect(cb)
	_root.add_child(btn)

func _build_handles() -> void:
	_handles.clear()
	if hud == null:
		return
	for id in hud.layout_ids():
		var center := _to_px(_centers.get(id, hud.layout_default_design(id)))
		var size := hud.layout_size_px(id)
		var rect := Rect2(center - size * 0.5, size)

		var panel := Panel.new()
		panel.position = rect.position
		panel.size = rect.size
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_theme_stylebox_override("panel", _outline_style(GOLD))
		_root.add_child(panel)

		var lbl := Label.new()
		lbl.text = HudLayout.label(id)
		lbl.add_theme_font_size_override("font_size", maxi(8, int(10 * _scale)))
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl.add_theme_constant_override("outline_size", maxi(1, int(2 * _scale)))
		lbl.position = Vector2(rect.position.x + 2.0, maxf(0.0, rect.position.y - 13.0 * _scale))
		lbl.size = Vector2(160.0, 12.0) * _scale
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(lbl)

		_handles.append({"id": id, "rect": rect, "panel": panel, "label": lbl})

func _outline_style(color: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(color.r, color.g, color.b, 0.12)
	st.border_color = color
	st.set_border_width_all(maxi(1, int(2 * _scale)))
	st.set_corner_radius_all(maxi(1, int(3 * _scale)))
	return st

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_on_done()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin_drag(event.position)
		else:
			_end_drag()
		if _drag_id != "":
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_begin_drag(event.position)
		else:
			_end_drag()
		if _drag_id != "":
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion or event is InputEventScreenDrag:
		if _drag_id != "":
			_move_drag(event.position)
			get_viewport().set_input_as_handled()

func _begin_drag(pos: Vector2) -> void:
	_drag_id = ""
	for i in range(_handles.size() - 1, -1, -1):
		var h: Dictionary = _handles[i]
		if (h["rect"] as Rect2).has_point(pos):
			_drag_id = str(h["id"])
			_grab = pos - _to_px(_centers[_drag_id])
			_set_outline(_drag_id, Color.WHITE)
			return

func _move_drag(pos: Vector2) -> void:
	var center := _clamp_center(pos - _grab, hud.layout_size_px(_drag_id))
	_centers[_drag_id] = _to_design(center)
	hud.set_layout_center_px(_drag_id, center)
	_move_handle(_drag_id, center)

func _end_drag() -> void:
	if _drag_id != "":
		_set_outline(_drag_id, GOLD)
	_drag_id = ""

func _clamp_center(center: Vector2, size: Vector2) -> Vector2:
	var vp := get_viewport().get_visible_rect().size
	var half := size * 0.5
	var min_x := minf(half.x, vp.x * 0.5)
	var min_y := minf(half.y, vp.y * 0.5)
	return Vector2(
		clampf(center.x, min_x, maxf(min_x, vp.x - half.x)),
		clampf(center.y, min_y, maxf(min_y, vp.y - half.y)))

func _move_handle(id: String, center: Vector2) -> void:
	for h in _handles:
		if str(h["id"]) != id:
			continue
		var size: Vector2 = h["rect"].size
		var rect := Rect2(center - size * 0.5, size)
		h["rect"] = rect
		(h["panel"] as Control).position = rect.position
		(h["label"] as Control).position = Vector2(rect.position.x + 2.0, maxf(0.0, rect.position.y - 13.0 * _scale))
		return

func _set_outline(id: String, color: Color) -> void:
	for h in _handles:
		if str(h["id"]) != id:
			continue
		var panel: Panel = h["panel"]
		if is_instance_valid(panel):
			panel.add_theme_stylebox_override("panel", _outline_style(color))
		return

func _on_reset() -> void:
	if hud == null:
		return
	for id in hud.layout_ids():
		var d: Vector2 = hud.layout_default_design(id)
		_centers[id] = d
		hud.set_layout_center_px(id, _to_px(d))
		_move_handle(id, _to_px(d))
	_play(CANCEL_SOUND)

func _on_done() -> void:
	if hud != null:
		HudLayout.save_centers(_centers, _design_w)
	_play(CONFIRM_SOUND)
	_close()

func _close() -> void:
	visible = false
	queue_free()

func _play(path: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx(path)