@tool
class_name MapLoader
extends RefCounted

const DIR := "res://assets/maps/generated/"

static func load_map(id: int) -> Dictionary:
	var path := "%s%d.json" % [DIR, id]
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	return {}

static func layer_texture(id: int, layer_name: String) -> Texture2D:
	var path := "%s%d_%s.png" % [DIR, id, _safe(layer_name)]
	if ResourceLoader.exists(path):
		return load(path)
	return null

static func map_pixel_size(info: Dictionary) -> Vector2:
	var w := float(info.get("width", 0)) * float(info.get("tilewidth", 32))
	var h := float(info.get("height", 0)) * float(info.get("tileheight", 32))
	return Vector2(w, h)

static func objects(info: Dictionary, group: String) -> Array:
	var objs = info.get("objects", {})
	if objs is Dictionary:
		return objs.get(group, [])
	return []

static func _safe(n: String) -> String:
	var re := RegEx.new()
	re.compile("[^A-Za-z0-9_.-]")
	return re.sub(n, "_", true)
