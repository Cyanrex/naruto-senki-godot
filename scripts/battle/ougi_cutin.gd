class_name OugiCutIn
extends Node2D

signal finished

const DESIGN_H := 320.0
const SLIDE := 0.3
var duration := 1.0
const ATLAS := "Ougis"
const CUTIN_ATLAS := "Ougis2"

var _unit_name := ""
var _voice_audible := true

func setup(unit_name: String, team: int, player_team: int, play_voice := true) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_unit_name = unit_name
	_voice_audible = play_voice
	var vp := get_viewport().get_visible_rect().size
	var s := vp.y / DESIGN_H
	var design_w := vp.x / s
	scale = Vector2(s, s)

	var player_is_konoha := player_team == 1
	var cut1 := "CutBg.png" if player_is_konoha else "CutBg2.png"
	var cut2 := "CutBg2.png" if player_is_konoha else "CutBg.png"
	var is_konoha := team == 1
	var bg_name := cut1 if is_konoha else cut2

	var bg := Sprite2D.new()
	bg.texture = UiAtlas.texture(ATLAS, bg_name)
	if bg.texture == null:
		bg.texture = UiAtlas.texture(ATLAS, "CutBg.png")
	bg.flip_h = not is_konoha
	add_child(bg)
	var bg_w := _tex_w(bg)
	var bg_h := _tex_h(bg)
	if is_konoha:
		_slide_in(bg, Vector2(0.0, DESIGN_H - bg_h), Vector2(-48.0, 0.0))
	else:
		_slide_in(bg, Vector2(design_w - bg_w, DESIGN_H * 0.5 - bg_h * 0.5), Vector2(48.0, 0.0))

	var line := AnimatedSprite2D.new()
	line.sprite_frames = _cutline_frames()
	line.play("cut")
	line.flip_h = not is_konoha
	add_child(line)
	if is_konoha:
		_slide_in(line, Vector2(0.0, DESIGN_H - _tex_h(line)), Vector2(-48.0, 0.0))
	else:
		_slide_in(line, Vector2(design_w - _tex_w(line), DESIGN_H * 0.5 - _tex_h(line) * 0.5), Vector2(48.0, 0.0))

	var up := Sprite2D.new()
	up.texture = UiAtlas.texture(ATLAS, "CutLineUP.png")
	up.flip_h = not is_konoha
	add_child(up)
	if is_konoha:
		_slide_in(up, Vector2(-1.0, DESIGN_H - 1.0 - _tex_h(up)), Vector2(-48.0, 0.0))
	else:
		_slide_in(up, Vector2(design_w - _tex_w(up), 161.0 - _tex_h(up) * 0.5), Vector2(48.0, -1.0))

	var portrait := Sprite2D.new()
	portrait.texture = UiAtlas.texture(CUTIN_ATLAS, "%s_CutIn.png" % unit_name)
	if portrait.texture != null:
		add_child(portrait)
		if is_konoha:
			_slide_in(portrait, Vector2(0.0, DESIGN_H - 10.0 - _tex_h(portrait)), Vector2(-200.0, 0.0))
		else:
			var cocos_y := 160.0 + 10.0 - bg_h * 0.5
			_slide_in(portrait, Vector2(design_w - _tex_w(portrait), DESIGN_H - cocos_y - _tex_h(portrait)), Vector2(200.0, 0.0))

	var down := Sprite2D.new()
	down.texture = UiAtlas.texture(ATLAS, "CutLineDown.png")
	down.flip_h = not is_konoha
	add_child(down)
	if is_konoha:
		_slide_in(down, Vector2(0.0, DESIGN_H - _tex_h(down)), Vector2(-48.0, 0.0))
	else:
		var cy := 160.0 - bg_h * 0.5
		_slide_in(down, Vector2(design_w - _tex_w(down), DESIGN_H - cy - _tex_h(down)), Vector2(48.0, 0.0))

	_play_voice()
	await get_tree().create_timer(duration).timeout
	finished.emit()

func _tex_w(n: Node) -> float:
	if n is Sprite2D and n.texture != null:
		return n.texture.get_width()
	if n is AnimatedSprite2D:
		var anim := n as AnimatedSprite2D
		var f: Texture2D = anim.sprite_frames.get_frame_texture("cut", 0)
		return float(f.get_width()) if f != null else 0.0
	return 0.0

func _tex_h(n: Node) -> float:
	if n is Sprite2D and n.texture != null:
		return n.texture.get_height()
	if n is AnimatedSprite2D:
		var anim := n as AnimatedSprite2D
		var f: Texture2D = anim.sprite_frames.get_frame_texture("cut", 0)
		return float(f.get_height()) if f != null else 0.0
	return 0.0

func _slide_in(n: Node2D, end_pos: Vector2, offset: Vector2) -> void:
	if n is Sprite2D:
		n.centered = false
	elif n is AnimatedSprite2D:
		n.centered = false
	n.position = end_pos + offset
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "position", end_pos, SLIDE)

func _cutline_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("cut")
	sf.set_animation_speed("cut", 10.0)
	sf.set_animation_loop("cut", true)
	for i in range(1, 9):
		var tex := UiAtlas.texture(ATLAS, "CutLine_%02d.png" % i)
		if tex != null:
			sf.add_frame("cut", tex)
	return sf

func _play_voice() -> void:
	play_voice_static(_unit_name, _voice_audible, self)

static func play_voice_static(unit_name: String, voice_audible: bool, host: Node) -> void:
	if not voice_audible or host == null:
		return
	var path := "res://assets/audio/Ougis/%s_ougis.ogg" % unit_name
	if not ResourceLoader.exists(path):
		return
	var am := host.get_node_or_null("/root/AudioManager")
	if am != null and not am.is_voice_enabled():
		return
	var ap := AudioStreamPlayer.new()
	ap.stream = load(path)
	ap.bus = "Voice"
	ap.process_mode = Node.PROCESS_MODE_ALWAYS
	if am != null:
		am.add_child(ap)
	else:
		host.add_child(ap)
	ap.finished.connect(ap.queue_free)
	ap.play()
