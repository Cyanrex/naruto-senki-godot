extends Control

const DESIGN_H := 320.0
const MENU := "Menu"
const SELECT := "Select"
const RECORD := "Record"
const UI := "UI"

const BG_SIZE := Vector2(234.0, 252.0)
const CLIP_WIDTH := 232.0
const CLIP_HEIGHT := 20.0
const ICON_PITCH := 46.0
const SCROLL_SPEED := 36.0

const SELECT_MUSIC := "res://assets/audio/Music/select_music.ogg"
const SELECT_SOUND := "Audio/Menu/select.ogg"
const CHANGE_SOUND := "Audio/Menu/chang_btn.ogg"
const CANCEL_SOUND := "Audio/Menu/cancel.ogg"

const TRANSFORM := {
	"Naruto": "SageNaruto",
	"SageNaruto": "RikudoNaruto",
	"Jiraiya": "SageJiraiya",
	"Sasuke": "ImmortalSasuke",
	"Pain": "Nagato",
}
const FULL2 := ["Hinata", "Sakura", "Ino", "Tsunade", "Tenten", "Konan", "Karin"]

var _scale := 1.0
var _root: Control
var _clip: Control
var _explain: Label
var _explain_w := 0.0
var _hero := ""
var _level := 1

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_bgm(SELECT_MUSIC)
	_hero = str(GameConfig.view_name)
	if _hero == "":
		_hero = str(GameConfig.player_name)
	if _hero == "":
		_hero = "Naruto"
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	get_viewport().size_changed.connect(_build)
	_build()

func _process(delta: float) -> void:
	if _explain == null or not is_instance_valid(_explain):
		return
	_explain.position.x -= SCROLL_SPEED * _scale * delta
	if _explain.position.x <= -_explain_w:
		_explain.position.x = CLIP_WIDTH * _scale

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _art(atlas: String, frame: String, x: float, y: float,
		flip_h := false, flip_v := false) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = false
	sp.flip_h = flip_h
	sp.flip_v = flip_v
	sp.scale = Vector2(_scale, _scale)
	sp.position = _px(x, y + UiAtlas.size(atlas, frame).y)
	_root.add_child(sp)
	return sp

func _button(atlas: String, frame: String, cx: float, cy: float,
		cb: Callable) -> TextureButton:
	var frame_size := UiAtlas.size(atlas, frame)
	var b := TextureButton.new()
	b.texture_normal = UiAtlas.texture(atlas, frame)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = frame_size * _scale
	b.position = _px(cx - frame_size.x * 0.5, cy + frame_size.y * 0.5)
	b.pressed.connect(cb)
	_root.add_child(b)
	return b

func _label(text: String, x: float, y: float, width: float,
		align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(8, int(11 * _scale)))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 2)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(width, 16.0) * _scale
	l.position = _px(x, y + 16.0)
	_root.add_child(l)
	return l

func _play(path: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx(path)

func _build() -> void:
	for c in _root.get_children():
		c.queue_free()
	_explain = null
	_explain_w = 0.0
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	var w := vp.x / _scale

	_add_bg()
	_art(MENU, "gold_left.png", 0.0, 20.0)
	var gold_r := UiAtlas.size(MENU, "gold_right.png")
	_art(MENU, "gold_right.png", w - gold_r.x - 20.0, DESIGN_H - gold_r.y - 20.0)
	var cloud_top := UiAtlas.size(SELECT, "cloud_top.png")
	_art(SELECT, "cloud_top.png", w * 0.5 - cloud_top.x * 0.5,
		DESIGN_H - cloud_top.y - 12.0)
	_add_cloud(true, w)
	_add_cloud(false, w)
	_add_bar("res://assets/ui/menu_bar2.png", false)
	_add_bar("res://assets/ui/menu_bar3.png", true)
	_art(MENU, "record_title.png", 2.0, DESIGN_H - 19.0 - 2.0)

	_build_content(w)
	_button(RECORD, "return_btn.png", w - 38.0, 86.0, _on_back)

func _add_bg() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0d141c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)
	var path := "res://assets/ui/blue_bg.png"
	if ResourceLoader.exists(path):
		var tex := TextureRect.new()
		tex.texture = load(path)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(tex)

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
		bar.offset_bottom = h
	else:
		bar.anchor_top = 1.0
		bar.anchor_bottom = 1.0
		bar.offset_top = -h
	_root.add_child(bar)

func _add_cloud(left: bool, w: float) -> void:
	var cloud := UiAtlas.size(MENU, "cloud.png")
	if cloud == Vector2.ZERO:
		return
	var sp := _art(MENU, "cloud.png", 0.0 if left else w - cloud.x, 15.0,
		left, true)
	var tw := sp.create_tween().set_loops()
	var dx := (-15.0 if left else 15.0) * _scale
	tw.tween_property(sp, "position:x", sp.position.x + dx, 1.0)
	tw.tween_property(sp, "position:x", sp.position.x, 1.0)

func _rank() -> Dictionary:
	var wins := 0
	var save := get_node_or_null("/root/SaveGame")
	if save != null:
		wins = int(save.read_wins(str(save.canonical_hero(_hero))))
	if wins >= 300:
		return {"bg": "skill_bg6.png", "rank": "rank_sss.png", "blink": true}
	if wins >= 200:
		return {"bg": "skill_bg5.png", "rank": "rank_ss.png", "blink": true}
	if wins >= 100:
		return {"bg": "skill_bg4.png", "rank": "rank_s.png", "blink": true}
	if wins >= 50:
		return {"bg": "skill_bg3.png", "rank": "rank_a.png", "blink": false}
	if wins >= 25:
		return {"bg": "skill_bg2.png", "rank": "rank_b.png", "blink": false}
	return {"bg": "skill_bg1.png", "rank": "rank_c.png", "blink": false}

func _build_content(w: float) -> void:
	var info := _rank()
	var save := get_node_or_null("/root/SaveGame")
	var wins := 0
	var best := 0
	var coins := 0
	if save != null:
		var key := str(save.canonical_hero(_hero))
		wins = int(save.read_wins(key))
		best = int(save.read_best_time(key))
		coins = int(save.read_coin())
	var bg_left := w * 0.5 - BG_SIZE.x * 0.5
	var bg_bottom := 160.0 - BG_SIZE.y * 0.5

	_art(RECORD, str(info.bg), bg_left, bg_bottom)

	var full_frame := "%s_full.png" % _hero
	if FULL2.has(_hero) and wins >= 100:
		full_frame = "%s_full2.png" % _hero
	if UiAtlas.texture(RECORD, full_frame) == null:
		full_frame = "%s_full.png" % _hero
	var full_size := UiAtlas.size(RECORD, full_frame)
	_art(RECORD, full_frame, w * 0.5 - full_size.x * 0.5, bg_bottom + 23.0)

	_art(RECORD, "detail_bg.png", bg_left + 8.0, bg_bottom + 74.0)
	_art(RECORD, "detail_bg.png", bg_left + BG_SIZE.x - 109.0, bg_bottom + 74.0)
	_label(_time_text(best), bg_left + 16.0, bg_bottom + 81.0, 80.0)
	_label("%d bonds" % wins, bg_left + BG_SIZE.x - 97.0, bg_bottom + 81.0, 88.0)

	var gold_left := w * 0.5 + BG_SIZE.x * 0.25 + 25.0 - 31.0
	_art(RECORD, "gold_bg.png", gold_left, 203.0)
	_art(RECORD, "golds_1.png", gold_left + 5.5, 207.0)
	_label(str(coins), gold_left + 20.0, 208.0, 40.0,
		HORIZONTAL_ALIGNMENT_CENTER)
	var bar := TextureProgressBar.new()
	var bar_tex := UiAtlas.texture(RECORD, "golds_2.png")
	bar.texture_progress = bar_tex
	bar.fill_mode = TextureProgressBar.FILL_BOTTOM_TO_TOP
	bar.value = 100.0 if coins >= 99999 else (coins / 1000.0 if coins >= 80000 else 0.0)
	var bar_size := bar_tex.get_size() if bar_tex != null else Vector2(19, 19)
	bar.size = bar_size
	bar.scale = Vector2(_scale, _scale)
	bar.position = _px(gold_left + 5.5, 207.0 + 19.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bar)

	if bool(info.blink):
		_add_blink(bg_left, bg_bottom)

	_art(RECORD, "skill_frame.png", bg_left, bg_bottom)
	_art(RECORD, info.rank, bg_left + 5.0, bg_bottom + BG_SIZE.y - 20.0)

	_build_explain_strip(bg_left, bg_bottom)
	_build_icons(bg_left)

	if TRANSFORM.has(_hero):
		var frame := "change_btn.png" if _level < 2 else "change_btn2.png"
		var b := _button(RECORD, frame, w * 0.5, 154.0, _on_change)
		var tw := b.create_tween().set_loops()
		tw.tween_property(b, "modulate:a", 0.25, 1.0)
		tw.tween_property(b, "modulate:a", 1.0, 1.0)

func _add_blink(bg_left: float, bg_bottom: float) -> void:
	var frames := SpriteFrames.new()
	frames.add_animation("blink")
	frames.set_animation_speed("blink", 10.0)
	frames.set_animation_loop("blink", true)
	for i in range(1, 7):
		var tex := UiAtlas.texture(RECORD, "skill_blink%d.png" % i)
		if tex != null:
			frames.add_frame("blink", tex)
	var an := AnimatedSprite2D.new()
	an.sprite_frames = frames
	an.animation = "blink"
	an.centered = false
	an.scale = Vector2(_scale, _scale)
	an.position = _px(bg_left, bg_bottom + BG_SIZE.y)
	_root.add_child(an)
	an.play()

func _build_explain_strip(bg_left: float, bg_bottom: float) -> void:
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.size = Vector2(CLIP_WIDTH, CLIP_HEIGHT) * _scale
	_clip.position = _px(bg_left + 2.0, bg_bottom + 4.0 + CLIP_HEIGHT)
	_root.add_child(_clip)

func _build_icons(bg_left: float) -> void:
	for i in range(1, 6):
		var frame := "%s_skill%d.png" % [_hero, i]
		if UiAtlas.texture(UI, frame) == null:
			continue
		var cx := bg_left + 2.0 + (i - 1) * ICON_PITCH + 22.0
		_button(UI, frame, cx, 82.0, _on_skill_icon.bind(i))

func _time_text(seconds: int) -> String:
	if seconds <= 0:
		return "00:00:00"
	return "%02d:%02d:%02d" % [int(seconds / 3600.0),
		int(seconds / 60.0) % 60, seconds % 60]

func _on_skill_icon(index: int) -> void:
	_play(SELECT_SOUND)
	if _explain != null and is_instance_valid(_explain):
		_explain.queue_free()
	_explain = null
	if _clip == null:
		return
	var text := SkillLabels.get_text(_hero, index)
	if text == "":
		return
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(8, int(11 * _scale)))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 2)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.add_child(l)
	var min_w := l.get_minimum_size().x
	l.size = Vector2(min_w, CLIP_HEIGHT * _scale)
	l.position = Vector2(10.0 * _scale, 0.0)
	_explain_w = min_w
	_explain = l

func _on_change() -> void:
	var next: Variant = TRANSFORM.get(_hero)
	if next == null:
		return
	_play(CHANGE_SOUND)
	_hero = str(next)
	_level = 2
	_build()

func _on_back() -> void:
	_play(CANCEL_SOUND)
	ScreenFx.transition_to_scene("res://scenes/select.tscn", 0.5)
