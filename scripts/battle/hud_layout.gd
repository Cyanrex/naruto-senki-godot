class_name HudLayout
extends RefCounted

const DESIGN_H := 320.0
const SETTING_KEY := "hud_layout"
const SCALE_KEY := "hud_button_scale"
const SCALE_MIN := 0.75
const SCALE_MAX := 1.5
const SCALE_STEP := 0.05

const LABELS := {
	"joystick": "JOYSTICK",
	"attack": "ATTACK",
	"skill1": "SKILL 1",
	"skill2": "SKILL 2",
	"skill3": "SKILL 3",
	"ougi1": "OUGI 1",
	"ougi2": "OUGI 2",
	"item": "ITEM",
	"gear06": "GEAR 1",
	"gear00": "GEAR 2",
	"gear03": "GEAR 3",
}

static func order() -> Array:
	return [
		"joystick", "attack", "skill1", "skill2", "skill3", "ougi1", "ougi2",
		"item", "gear06", "gear00", "gear03",
	]

static func label(id: String) -> String:
	return str(LABELS.get(id, id.to_upper()))

static func _save_game() -> Node:
	var loop := Engine.get_main_loop()
	if loop is SceneTree:
		return (loop as SceneTree).root.get_node_or_null("SaveGame")
	return null

static func _table() -> Dictionary:
	var save := _save_game()
	if save == null:
		return {}
	var s: Variant = save.get("settings")
	if not (s is Dictionary):
		return {}
	var t: Variant = (s as Dictionary).get(SETTING_KEY, {})
	return t if t is Dictionary else {}

static func center(id: String, fallback: Vector2, design_w: float) -> Vector2:
	var t := _table()
	if not t.has(id):
		return fallback
	var v: Variant = t[id]
	if not (v is Array) or (v as Array).size() < 2:
		return fallback
	var a: Array = v
	if design_w <= 0.0:
		design_w = 570.0
	return Vector2(float(a[0]) * design_w, float(a[1]) * DESIGN_H)

static func normalize(center_pos: Vector2, design_w: float) -> Array:
	if design_w <= 0.0:
		design_w = 570.0
	return [center_pos.x / design_w, center_pos.y / DESIGN_H]

static func save_centers(centers: Dictionary, design_w: float) -> void:
	var save := _save_game()
	if save == null:
		return
	var out := {}
	for id in centers:
		out[id] = normalize(centers[id], design_w)
	save.call("set_setting", SETTING_KEY, out)

static func clear() -> void:
	var save := _save_game()
	if save != null:
		save.call("set_setting", SETTING_KEY, {})

static func button_scale() -> float:
	var save := _save_game()
	if save == null:
		return 1.0
	return clampf(float(save.call("get_setting", SCALE_KEY, 1.0)),
		SCALE_MIN, SCALE_MAX)

static func set_button_scale(value: float) -> void:
	var save := _save_game()
	if save == null:
		return
	save.call("set_setting", SCALE_KEY, clampf(value, SCALE_MIN, SCALE_MAX))
