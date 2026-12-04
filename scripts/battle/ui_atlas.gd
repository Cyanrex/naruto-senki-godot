@tool
class_name UiAtlas
extends RefCounted

static var _frames_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}

static func texture(atlas: String, frame: String) -> Texture2D:
	var key := atlas + "|" + frame
	if _tex_cache.has(key):
		return _tex_cache[key]
	var rect: Variant = _region(atlas, frame)
	var result: Texture2D = null
	if rect != null:
		var png := "res://assets/atlas/%s.png" % atlas
		if ResourceLoader.exists(png):
			var src: Texture2D = load(png)
			if src != null:
				var at := AtlasTexture.new()
				at.atlas = src
				at.region = Rect2(rect[0], rect[1], rect[2], rect[3])
				at.filter_clip = true
				result = at
	_tex_cache[key] = result
	return result

static func size(atlas: String, frame: String) -> Vector2:
	var rect: Variant = _region(atlas, frame)
	if rect == null:
		return Vector2.ZERO
	return Vector2(rect[2], rect[3])

static func _region(atlas: String, frame: String) -> Variant:
	_ensure(atlas)
	var frames: Dictionary = _frames_cache[atlas]
	return frames.get(frame)

static func frame_names(atlas: String) -> PackedStringArray:
	_ensure(atlas)
	return PackedStringArray(_frames_cache[atlas].keys())

static func _ensure(atlas: String) -> void:
	if _frames_cache.has(atlas):
		return
	var path := "res://assets/atlas/%s.frames.json" % atlas
	if not FileAccess.file_exists(path):
		_frames_cache[atlas] = {}
	else:
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		_frames_cache[atlas] = parsed.get("frames", {}) if parsed is Dictionary else {}

static func clear_cache() -> void:
	_frames_cache.clear()
	_tex_cache.clear()
