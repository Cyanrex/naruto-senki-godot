class_name Effect
extends AnimatedSprite2D

var _life := 0.0
var _t := 0.0
var _anchor_bottom := false

func _sync_bottom_anchor() -> void:
	if sprite_frames == null or sprite_frames.get_frame_count("fx") <= 0:
		return
	var idx := clampi(frame, 0, sprite_frames.get_frame_count("fx") - 1)
	var tex := sprite_frames.get_frame_texture("fx", idx)
	if tex != null:
		offset = Vector2(0.0, -tex.get_height() * 0.5)

func _ready() -> void:
	centered = true
	z_as_relative = false
	add_to_group("vfx")
	animation_finished.connect(_on_finished)

func apply(spec: Dictionary) -> void:
	var atlas := str(spec.get("atlas", EffectDefs.ATLAS))
	var sf := SpriteFrames.new()
	sf.add_animation("fx")
	sf.set_animation_speed("fx", float(spec.get("fps", 10)))
	sf.set_animation_loop("fx", bool(spec.get("loop", false)))
	if spec.has("frame"):
		var single := UiAtlas.texture(atlas, str(spec["frame"]))
		if single != null:
			sf.add_frame("fx", single)
	else:
		var names: Array = (spec["frames"] as Array).duplicate() if spec.has("frames") else []
		if names.is_empty():
			var root := str(spec.get("root", ""))
			var count := int(spec.get("count", 1))
			for i in range(1, count + 1):
				names.append("%s%02d" % [root, i])
		for frame_name in names:
			var tex := UiAtlas.texture(atlas, str(frame_name))
			if tex != null:
				sf.add_frame("fx", tex)
	sprite_frames = sf
	_anchor_bottom = bool(spec.get("anchor_bottom", false)) and sf.get_frame_count("fx") > 0
	if _anchor_bottom:
		_sync_bottom_anchor()
		frame_changed.connect(_sync_bottom_anchor)
	scale = Vector2.ONE * float(spec.get("scale", 1.0))
	if bool(spec.get("random_rotation", false)):
		rotation = deg_to_rad(randf_range(10.0, 40.0))
	z_index = int(spec.get("z", 300))
	_life = float(spec.get("lifetime", 0.0))
	play("fx")
	if sf.get_frame_count("fx") <= 1 and _life <= 0.0:
		_life = 0.3

func _process(delta: float) -> void:
	if _life > 0.0:
		_t += delta
		if _t >= _life:
			queue_free()

func _on_finished() -> void:
	if _life <= 0.0:
		queue_free()
