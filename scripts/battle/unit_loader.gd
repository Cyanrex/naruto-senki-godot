@tool
class_name UnitLoader
extends RefCounted

const NESTED_DATA := "res://assets/data/units/Unit/%s/%s/%s.tres"
const NESTED_SPRITE := "res://assets/sprites/Unit/%s/%s/%s.tres"
const FLAT_DATA := "res://assets/data/units/Unit/%s/%s.tres"
const FLAT_SPRITE := "res://assets/sprites/Unit/%s/%s.tres"

const KINDS := ["Ninja", "Kuchiyose", "Kugutsu", "Guardian", "Mon", "Projectile", "Tower", "Frog"]

static var _cache: Dictionary = {}

static func resolve(unit_name: String, preferred_kind: String = "") -> Dictionary:
	var key := preferred_kind + "/" + unit_name
	if _cache.has(key):
		return _cache[key]

	var kinds: Array = KINDS.duplicate()
	if preferred_kind != "":
		kinds.erase(preferred_kind)
		kinds.push_front(preferred_kind)

	for kind in kinds:
		var nested := NESTED_DATA % [kind, unit_name, unit_name]
		if ResourceLoader.exists(nested):
			_cache[key] = _build(kind, unit_name, nested, NESTED_SPRITE % [kind, unit_name, unit_name])
			return _cache[key]
		var flat := FLAT_DATA % [kind, unit_name]
		if ResourceLoader.exists(flat):
			_cache[key] = _build(kind, unit_name, flat, FLAT_SPRITE % [kind, unit_name])
			return _cache[key]

	_cache[key] = {"data": null, "frames": null, "data_path": "", "frames_path": "", "kind": "", "name": unit_name}
	return _cache[key]

static func _build(kind: String, unit_name: String, data_path: String, frames_path: String) -> Dictionary:
	var data: UnitData = null
	var loaded := load(data_path)
	if loaded is UnitData:
		data = loaded
	var frames: SpriteFrames = null
	if ResourceLoader.exists(frames_path):
		var ff := load(frames_path)
		if ff is SpriteFrames:
			frames = ff
	return {
		"data": data,
		"frames": frames,
		"data_path": data_path,
		"frames_path": frames_path,
		"kind": kind,
		"name": unit_name,
	}

static func clear_cache() -> void:
	_cache.clear()
