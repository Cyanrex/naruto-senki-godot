extends Control

const DESIGN_H := 320.0
const MENU_ATLAS := "Menu"
const BATTLE_SCENE := "res://scenes/battle.tscn"
const BG_GEAR := "res://assets/ui/blue_bg.png"
const BG_NOGEAR := "res://assets/ui/red_bg.png"
const LOADING_MUSIC := "res://assets/audio/Music/loading_music.ogg"
const MIN_SECONDS := 1.5
const MAX_SECONDS := 4.0

const TIPS := [
	"Tap attack repeatedly to chain a combo.",
	"Skills spend CKR - watch the gauge under your HP bar.",
	"Buy gear from the shop button to boost your hero.",
	"Destroy every enemy tower to win the match.",
]

var _scale := 1.0
var _root: Control
var _loading_label: Label
var _elapsed := 0.0
var _finished := false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_bgm(LOADING_MUSIC)
	_start_preload()
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	get_viewport().size_changed.connect(_build)
	_build()

func _start_preload() -> void:
	if ResourceLoader.exists(BATTLE_SCENE):
		ResourceLoader.load_threaded_request(BATTLE_SCENE)
	var cfg := get_node_or_null("/root/GameConfig")
	if cfg != null:
		for side in cfg.SIDES:
			for hero in cfg.roster(side):
				if str(hero) != "":
					UnitLoader.resolve(str(hero))

func _process(delta: float) -> void:
	if _finished:
		return
	_elapsed += delta
	if _elapsed >= MAX_SECONDS:
		_finish()
		return
	if _elapsed < MIN_SECONDS:
		return
	if not ResourceLoader.exists(BATTLE_SCENE):
		_finish()
		return
	var status := ResourceLoader.load_threaded_get_status(BATTLE_SCENE)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_finish()
	elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_finish()

func _finish() -> void:
	if _finished:
		return
	_finished = true
	if ResourceLoader.exists(BATTLE_SCENE):
		var status := ResourceLoader.load_threaded_get_status(BATTLE_SCENE)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			ResourceLoader.load_threaded_get(BATTLE_SCENE)
	ScreenFx.transition_to_scene(BATTLE_SCENE, 0.5)

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _build() -> void:
	for c in _root.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	var design_w := vp.x / _scale

	_add_bg(design_w)
	_add_cloud(true, design_w)
	_add_cloud(false, design_w)
	_add_bar("res://assets/ui/menu_bar2.png", false)
	_add_bar("res://assets/ui/menu_bar3.png", true)

	_add_sprite(MENU_ATLAS, "loading_title.png", _px(2.0, DESIGN_H - 2.0), false)

	_build_avatar(design_w)

	var tip := Label.new()
	tip.text = TIPS[randi() % TIPS.size()]
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_font_size_override("font_size", maxi(8, int(13 * _scale)))
	tip.add_theme_color_override("font_color", Color.WHITE)
	tip.add_theme_color_override("font_outline_color", Color.BLACK)
	tip.add_theme_constant_override("outline_size", maxi(2, int(3 * _scale)))
	tip.size = Vector2(design_w, 20.0 * _scale)
	tip.position = _px(0.0, DESIGN_H * 0.5 + 10.0)
	_root.add_child(tip)

	_loading_label = Label.new()
	_loading_label.text = "Loading..."
	_loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_loading_label.add_theme_font_size_override("font_size", maxi(8, int(12 * _scale)))
	_loading_label.add_theme_color_override("font_color", Color.WHITE)
	_loading_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_loading_label.add_theme_constant_override("outline_size", maxi(2, int(3 * _scale)))
	_loading_label.size = Vector2(150.0, 18.0) * _scale
	_loading_label.position = _px(design_w - 158.0, 50.0)
	_root.add_child(_loading_label)
	var tw := _loading_label.create_tween().set_loops()
	tw.tween_property(_loading_label, "modulate:a", 0.2, 1.0)
	tw.tween_property(_loading_label, "modulate:a", 1.0, 1.0)

func _build_avatar(design_w: float) -> void:
	var cfg := get_node_or_null("/root/GameConfig")
	if cfg == null:
		return
	var resolved := UnitLoader.resolve(_avatar_hero())
	var frames: SpriteFrames = resolved.get("frames")
	if frames == null or not frames.has_animation("Walk"):
		return
	var av := AnimatedSprite2D.new()
	av.sprite_frames = frames
	av.animation = "Walk"
	av.flip_h = true
	av.scale = Vector2(_scale, _scale)
	av.position = _px(design_w - 70.0, 55.0)
	_root.add_child(av)
	av.play()

func _avatar_hero() -> String:
	var cfg := get_node_or_null("/root/GameConfig")
	if cfg == null:
		return "Naruto"
	if str(cfg.player_name) != "":
		return str(cfg.player_name)
	if str(cfg.view_name) != "":
		return str(cfg.view_name)
	return "Naruto"

func _add_bg(_design_w: float) -> void:
	var cfg := get_node_or_null("/root/GameConfig")
	var gear := true
	if cfg != null:
		gear = bool(GameModes.get_mode(str(cfg.mode)).get("gear", true))
	var path := BG_GEAR if gear else BG_NOGEAR
	_root.add_child(_full_rect(Color("#16324f")))
	if ResourceLoader.exists(path):
		var tex := TextureRect.new()
		tex.texture = load(path)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(tex)

func _full_rect(color: Color) -> ColorRect:
	var bg := ColorRect.new()
	bg.color = color
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bg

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

func _add_cloud(left: bool, design_w: float) -> void:
	var s := UiAtlas.size(MENU_ATLAS, "cloud.png")
	if s == Vector2.ZERO:
		return
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(MENU_ATLAS, "cloud.png")
	sp.centered = false
	sp.scale = Vector2(_scale, _scale)
	if left:
		sp.flip_h = true
		sp.flip_v = true
		sp.position = _px(0.0, 15.0 + s.y)
	else:
		sp.position = _px(design_w - s.x, DESIGN_H - 15.0)
	_root.add_child(sp)
	var tw := sp.create_tween().set_loops()
	var dx := (-15.0 if left else 15.0) * _scale
	tw.tween_property(sp, "position:x", sp.position.x + dx, 1.0)
	tw.tween_property(sp, "position:x", sp.position.x, 1.0)

func _add_sprite(atlas: String, frame: String, at: Vector2, centered: bool) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = centered
	sp.position = at
	sp.scale = Vector2(_scale, _scale)
	_root.add_child(sp)
	return sp
