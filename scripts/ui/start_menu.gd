extends Control

const DESIGN_H := 320.0
const MENU_ATLAS := "Menu"
const MENU_DIR := "res://assets/ui/menu/"
const NOTICE_KEY := "Notice"
const SELECT_ATLAS := "Select"
const BG_PATH := "res://assets/ui/blue_bg.png"
const BAR_BOTTOM_PATH := "res://assets/ui/menu_bar2.png"
const BAR_TOP_PATH := "res://assets/ui/menu_bar3.png"

const POS_BOTTOM := 48.0
const POS_CENTER := 92.0
const POS_TOP := 150.0
const MENU_X := 105.0
const DRAG_THRESHOLD := 16.0

const MENU_ITEMS := [
	{"type": "play", "image": MENU_DIR + "play.png", "sound": "res://assets/audio/Menu/training.ogg"},
	{"type": "exit", "image": MENU_DIR + "exit.png", "sound": "res://assets/audio/Menu/exit.ogg"},
	{"type": "credits", "image": MENU_DIR + "credits.png", "sound": "res://assets/audio/Menu/credits.ogg"},
]

var _scale := 1.0
var _root: Control
var _notice_label: Label
var _menu_nodes: Dictionary = {}
var _center_index := 0
var _menu_tweens: Dictionary = {}
var _loop_tweens: Array = []
var _avatar_pool: Array = []
var _avatar_bag: Array = []

var _press_index := -1
var _press_pos := Vector2.ZERO
var _dragged := false
var _drag_down := false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_play_music()
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	get_viewport().size_changed.connect(_build)
	_build()

func _px(cx: float, cy: float) -> Vector2:
	return Vector2(cx * _scale, (DESIGN_H - cy) * _scale)

func _state_for(index: int) -> Dictionary:
	var n := MENU_ITEMS.size()
	if n == 0:
		return {"slot": 1, "selected": false, "visible": false, "scale": 0.5}
	var rel := posmod(index - _center_index, n)
	if rel == 0:
		return {"slot": 1, "selected": true, "visible": true, "scale": 1.0}
	if rel == 1:
		return {"slot": 0, "selected": false, "visible": true, "scale": 0.5}
	if rel == n - 1:
		return {"slot": 2, "selected": false, "visible": true, "scale": 0.5}
	return {"slot": 1, "selected": false, "visible": false, "scale": 0.5}

func _build() -> void:
	_stop_tweens()
	for c in _root.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	var design_w := vp.x / _scale

	_add_bg()
	_add_corner(MENU_ATLAS, "gold_left.png", true, design_w)
	_add_corner(MENU_ATLAS, "gold_right.png", false, design_w)
	_add_cloud(true, design_w)
	_add_cloud(false, design_w)
	_add_bar(BAR_BOTTOM_PATH, false)
	_add_bar(BAR_TOP_PATH, true)

	_add_sprite(MENU_ATLAS, "startmenu_title.png", _px(2.0, DESIGN_H - 2.0), false)

	_build_carousel()

	_build_notice(design_w)
	_build_news(design_w)
	_build_login(design_w)
	_build_settings(design_w)
	_build_avatar(design_w)

	var version := Label.new()
	version.text = GameData.VERSION_CODE
	version.add_theme_font_size_override("font_size", maxi(8, int(10 * _scale)))
	version.add_theme_color_override("font_color", Color.WHITE)
	version.add_theme_color_override("font_outline_color", Color.BLACK)
	version.add_theme_constant_override("outline_size", 2)
	var vw := 120.0
	var vh := 16.0
	version.size = Vector2(vw, vh) * _scale
	version.position = Vector2(
		(design_w - 25.0 - vw) * _scale,
		(DESIGN_H - 10.0) * _scale - vh * _scale * 0.5)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_root.add_child(version)

func _stop_tweens() -> void:
	for tw in _loop_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_loop_tweens.clear()
	for tw in _menu_tweens.values():
		if tw != null and tw.is_valid():
			tw.kill()
	_menu_tweens.clear()

func _build_carousel() -> void:
	_menu_nodes = {}
	for i in MENU_ITEMS.size():
		var item: Dictionary = MENU_ITEMS[i]
		var st := _state_for(i)
		var frame_size := _entry_size(item)
		if frame_size == Vector2.ZERO:
			continue
		var node := Sprite2D.new()
		node.texture = _entry_texture(item)
		node.centered = false
		node.offset = Vector2(-frame_size.x * 0.5, -frame_size.y)
		node.position = _px(MENU_X, _slot_y(int(st.slot)))
		node.scale = Vector2(_scale, _scale) * float(st.scale)
		node.modulate.a = 1.0 if st.visible else 0.0
		node.z_index = 3 if st.selected else 1
		_root.add_child(node)
		_menu_nodes[item.type] = node

func _entry_texture(item: Dictionary) -> Texture2D:
	return load(item.image) as Texture2D

func _entry_size(item: Dictionary) -> Vector2:
	var tex := _entry_texture(item)
	return tex.get_size() if tex != null else Vector2.ZERO

func _slot_y(slot: int) -> float:
	match slot:
		0:
			return POS_BOTTOM
		2:
			return POS_TOP
		_:
			return POS_CENTER

func _scroll_menu(direction: int) -> void:
	var n := MENU_ITEMS.size()
	if n == 0:
		return
	_center_index = posmod(_center_index - direction, n)
	for i in n:
		var item: Dictionary = MENU_ITEMS[i]
		var st := _state_for(i)
		_animate_menu(item, int(st.slot), float(st.scale), bool(st.visible), bool(st.selected))

func _animate_menu(item: Dictionary, slot: int, item_scale: float, shown: bool, selected: bool) -> void:
	var node: Sprite2D = _menu_nodes.get(item.type)
	if node == null or not is_instance_valid(node):
		return
	node.z_index = 3 if selected else 1
	var prev: Tween = _menu_tweens.get(item.type)
	if prev != null and prev.is_valid():
		prev.kill()
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(node, "position", _px(MENU_X, _slot_y(slot)), 0.5)
	tw.tween_property(node, "scale", Vector2(_scale, _scale) * item_scale, 0.5)
	tw.tween_property(node, "modulate:a", 1.0 if shown else 0.0, 0.3)
	_menu_tweens[item.type] = tw
	if selected:
		_play(item.sound)

func _add_bg() -> void:
	_root.add_child(_full_rect(Color("#0d141c")))
	if ResourceLoader.exists(BG_PATH):
		var tex := TextureRect.new()
		tex.texture = load(BG_PATH)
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

func _add_corner(atlas: String, frame: String, left: bool, design_w: float) -> void:
	var s := UiAtlas.size(atlas, frame)
	if s == Vector2.ZERO:
		return
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = false
	sp.scale = Vector2(_scale, _scale)
	if left:
		sp.position = _px(0.0, 20.0 + s.y)
	else:
		sp.position = _px(design_w - s.x - 20.0, DESIGN_H - 20.0)
	_root.add_child(sp)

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
	var tw := create_tween().set_loops()
	var dx := (-15.0 if left else 15.0) * _scale
	tw.tween_property(sp, "position:x", sp.position.x + dx, 1.0)
	tw.tween_property(sp, "position:x", sp.position.x, 1.0)
	_loop_tweens.append(tw)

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

func _build_notice(_design_w: float) -> void:
	var bg_size := UiAtlas.size(MENU_ATLAS, "notice_bg.png")
	if bg_size == Vector2.ZERO:
		return
	var bar := Control.new()
	bar.position = _px(15.0, 228.0 + bg_size.y)
	bar.size = bg_size * _scale
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bar)

	var bg := TextureRect.new()
	bg.texture = UiAtlas.texture(MENU_ATLAS, "notice_bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = bg_size * _scale
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bg)

	var clip := Control.new()
	clip.position = Vector2(20.0, 0.0) * _scale
	clip.size = Vector2(170.0, bg_size.y) * _scale
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(clip)

	_notice_label = Label.new()
	_notice_label.text = _notice_text()
	_notice_label.add_theme_font_size_override("font_size", maxi(6, int(12 * _scale)))
	_notice_label.add_theme_color_override("font_color", Color("#f6e3b0"))
	_notice_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notice_label.size = Vector2(0, bg_size.y * _scale)
	_notice_label.position = Vector2(170.0 * _scale, 0.0)
	clip.add_child(_notice_label)

func _build_news(_design_w: float) -> void:
	var b := _add_button(MENU_ATLAS, "news_btn.png", _px(15.0 + 18.5, DESIGN_H - 50.0), Vector2(37, 40), _on_news)
	b.z_index = 4

func _build_login(design_w: float) -> void:
	var b := _add_button(MENU_ATLAS, "login_btn.png", _px(design_w - 15.0 - 24.0, DESIGN_H - 50.0), Vector2(48, 49), _on_login)
	b.z_index = 4

func _build_settings(design_w: float) -> void:
	var btn := TextureButton.new()
	btn.texture_normal = UiAtlas.texture(MENU_ATLAS, "input_bg.png")
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_SCALE
	btn.size = Vector2(96, 22) * _scale
	btn.position = _px(design_w - 60.0, 220.0) - btn.size * 0.5
	btn.z_index = 4
	btn.pressed.connect(_on_settings)
	_root.add_child(btn)

	var lbl := Label.new()
	lbl.text = "SETTINGS"
	lbl.add_theme_font_size_override("font_size", maxi(7, int(10 * _scale)))
	lbl.add_theme_color_override("font_color", Color("#f6e3b0"))
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", maxi(1, int(1.5 * _scale)))
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(lbl)

func _build_avatar(design_w: float) -> void:
	_avatar_pool = _collect_avatar_pool()
	if _avatar_pool.is_empty():
		return
	_avatar_bag.clear()
	var av := Sprite2D.new()
	av.centered = false
	av.scale = Vector2(_scale, _scale)
	av.modulate.a = 0.0
	_root.add_child(av)
	var tw := av.create_tween().set_loops()
	tw.tween_callback(_place_avatar.bind(av, design_w))
	tw.tween_property(av, "modulate:a", 1.0, 0.8)
	tw.tween_interval(1.0)
	tw.tween_property(av, "modulate:a", 0.0, 0.5)

func _collect_avatar_pool() -> Array:
	var pool: Array = []
	for frame in UiAtlas.frame_names(SELECT_ATLAS):
		if frame.ends_with("_half.png"):
			pool.append(frame)
	return pool

func _place_avatar(av: Sprite2D, design_w: float) -> void:
	if not is_instance_valid(av):
		return
	if _avatar_bag.is_empty():
		_avatar_bag = _avatar_pool.duplicate()
		_avatar_bag.shuffle()
	if _avatar_bag.is_empty():
		return
	var frame: String = _avatar_bag.pop_back()
	var tex := UiAtlas.texture(SELECT_ATLAS, frame)
	if tex == null:
		return
	var sz := UiAtlas.size(SELECT_ATLAS, frame)
	av.texture = tex
	av.position = _px(design_w - sz.x, 19.0 + sz.y)

func _strings_text(key: String) -> String:
	var strings := get_node_or_null("/root/Strings")
	if strings != null:
		return strings.text(key)
	return key

func _notice_text() -> String:
	var value := _strings_text(NOTICE_KEY)
	return "" if value == NOTICE_KEY else value

func _add_sprite(atlas: String, frame: String, at: Vector2, centered: bool) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = UiAtlas.texture(atlas, frame)
	sp.centered = centered
	sp.position = at
	sp.scale = Vector2(_scale, _scale)
	_root.add_child(sp)
	return sp

func _add_button(atlas: String, frame: String, center: Vector2, btn_size: Vector2, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = UiAtlas.texture(atlas, frame)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = btn_size * _scale
	b.position = center - b.size * 0.5
	b.pressed.connect(cb)
	_root.add_child(b)
	return b

func _input(event: InputEvent) -> void:
	if _menu_nodes.is_empty():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_menu_press(event.position)
		else:
			_menu_release()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_menu_press(event.position)
		else:
			_menu_release()
	elif event is InputEventMouseMotion and _press_index >= 0:
		_menu_drag(event.position)
	elif event is InputEventScreenDrag:
		_menu_drag(event.position)

func _menu_press(pos: Vector2) -> void:
	_press_index = _hit_menu(pos)
	_press_pos = pos
	_dragged = false
	_drag_down = false

func _menu_drag(pos: Vector2) -> void:
	if _press_index < 0:
		return
	var dy := pos.y - _press_pos.y
	if absf(dy) > DRAG_THRESHOLD * _scale:
		_dragged = true
		_drag_down = dy > 0.0

func _menu_release() -> void:
	var pressed := _press_index
	_press_index = -1
	if pressed < 0:
		return
	var st := _state_for(pressed)
	if not _dragged and st.selected:
		_activate(MENU_ITEMS[pressed].type)
		return
	var go_up := int(st.slot) == 2 or (_dragged and _drag_down)
	_scroll_menu(1 if go_up else -1)

func _hit_menu(pos: Vector2) -> int:
	var design := pos / _scale
	var point := Vector2(design.x, DESIGN_H - design.y)
	var best := -1
	var best_z := -1
	for i in MENU_ITEMS.size():
		var item: Dictionary = MENU_ITEMS[i]
		var st := _state_for(i)
		if not st.visible:
			continue
		var frame_size := _entry_size(item)
		var w: float = frame_size.x * float(st.scale)
		var h: float = frame_size.y * float(st.scale)
		var rect := Rect2(MENU_X - w * 0.5, _slot_y(int(st.slot)), w, h)
		if not rect.has_point(point):
			continue
		var z := 3 if st.selected else 1
		if z > best_z:
			best_z = z
			best = i
	return best

func _activate(item_type: String) -> void:
	_play("res://assets/audio/Menu/confirm.ogg")
	match item_type:
		"play":
			ScreenFx.transition_to_scene("res://scenes/mode_select.tscn", 1.25)
		"credits":
			ScreenFx.transition_to_scene("res://scenes/credits.tscn", 1.25)
		"exit":
			get_tree().quit()

func _on_news() -> void:
	_play("res://assets/audio/Menu/select.ogg")
	CCTips.popup(self, NOTICE_KEY if _notice_text() != "" else "ComingSoon")

func _on_login() -> void:
	_play("res://assets/audio/Menu/select.ogg")
	CCTips.popup(self, "ServerMainten")

func _on_settings() -> void:
	_play("res://assets/audio/Menu/select.ogg")
	ScreenFx.transition_to_scene("res://scenes/settings.tscn", 1.25)

func _process(delta: float) -> void:
	if _notice_label == null or not is_instance_valid(_notice_label):
		return
	var x := _notice_label.position.x - 36.0 * _scale * delta
	var width := _notice_label.get_minimum_size().x
	if width <= 0.0:
		width = _notice_label.size.x
	if x < -width:
		x = 170.0 * _scale
	_notice_label.position = Vector2(x, _notice_label.position.y)

func _play_music() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.preload_group("Menu")
		audio.play_bgm("res://assets/audio/Music/menu_music.ogg")

func _play(path: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.play_sfx(path)
