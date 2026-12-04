extends CanvasLayer

const MAX_LAYER := 128

var _transition: ColorRect
var _flash: ColorRect
var _transitioning := false
var _shakes: Array = []

func _ready() -> void:
	layer = MAX_LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_transition = _make_rect("Transition")
	_flash = _make_rect("Flash")

func _make_rect(rect_name: String) -> ColorRect:
	var r := ColorRect.new()
	r.name = rect_name
	r.color = Color(0, 0, 0, 0)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.visible = false
	add_child(r)
	return r

func is_transitioning() -> bool:
	return _transitioning

func transition_to_scene(path: String, duration := 1.0, color := Color.BLACK) -> void:
	if _transitioning:
		return
	_transitioning = true
	_transition.color = Color(color.r, color.g, color.b, 0.0)
	_transition.visible = true
	_transition.mouse_filter = Control.MOUSE_FILTER_STOP
	var half := maxf(0.01, duration)
	var out_tw := create_tween()
	out_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	out_tw.tween_property(_transition, "color:a", 1.0, half)
	await out_tw.finished
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_warning("ScreenFx: cannot change scene to %s (error %d)" % [path, err])
		_transition.visible = false
		_transition.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_transitioning = false
		return
	await get_tree().process_frame
	var in_tw := create_tween()
	in_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	in_tw.tween_property(_transition, "color:a", 0.0, half)
	await in_tw.finished
	_transition.visible = false
	_transition.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false

func flash(color := Color.WHITE, duration := 0.2, peak := 0.5) -> void:
	_flash.color = Color(color.r, color.g, color.b, clampf(peak, 0.0, 1.0))
	_flash.visible = true
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_flash, "color:a", 0.0, maxf(0.01, duration))
	await tw.finished
	_flash.visible = false

func shake_camera(camera: Camera2D, strength := 12.0, duration := 0.05, strength_y := -1.0) -> void:
	if camera == null:
		return
	var sy := strength if strength_y < 0.0 else strength_y
	_shake_item(camera, "offset", strength, sy, duration)

func shake_node(node: CanvasItem, strength := 2.0, duration := 0.1, strength_y := 0.0) -> void:
	if node == null:
		return
	_shake_item(node, "position", strength, strength_y, duration)

func _shake_item(node: Node, prop: String, sx: float, sy: float, dur: float) -> void:
	_shakes.append({
		"node": node,
		"prop": prop,
		"base": node.get(prop),
		"sx": sx,
		"sy": sy,
		"t": 0.0,
		"dur": maxf(0.001, dur),
	})

func _process(delta: float) -> void:
	if _shakes.is_empty():
		return
	var keep: Array = []
	for e in _shakes:
		if not is_instance_valid(e.node):
			continue
		e.t += delta
		var progress := clampf(e.t / e.dur, 0.0, 1.0)
		var off := Vector2(randf_range(-e.sx, e.sx), randf_range(-e.sy, e.sy)) * progress
		e.node.set(e.prop, e.base + off)
		if e.t < e.dur:
			keep.append(e)
		else:
			e.node.set(e.prop, e.base)
	_shakes = keep
