class_name CCTips
extends Control

const DESIGN_H := 320.0
const HOLD := 1.6
const FADE := 0.3
const RISE := 12.0

static func popup(parent: Node, key: String) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var text := key
	var strings := parent.get_node_or_null("/root/Strings")
	if strings != null:
		text = strings.text(key)

	var vp: Vector2 = parent.get_viewport().get_visible_rect().size
	var ui_scale := maxf(1.0, vp.y / DESIGN_H)

	var tips := CCTips.new()
	tips.name = "CCTips"
	tips.set_anchors_preset(Control.PRESET_FULL_RECT)
	tips.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", int(13 * ui_scale))
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", maxi(2, int(3 * ui_scale)))
	label.size = Vector2(vp.x, 24.0 * ui_scale)
	label.position = Vector2(0.0, vp.y - (50.0 + 12.0) * ui_scale)
	tips.add_child(label)

	parent.add_child(tips)
	tips._animate(label, ui_scale)

func _animate(label: Label, ui_scale: float) -> void:
	var start_y := label.position.y
	var tw := create_tween()
	tw.tween_interval(HOLD)
	tw.tween_property(label, "position:y", start_y - RISE * ui_scale, FADE)
	tw.parallel().tween_property(label, "modulate:a", 0.0, FADE)
	tw.tween_callback(queue_free)
