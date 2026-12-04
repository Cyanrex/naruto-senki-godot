class_name ResultScreen
extends CanvasLayer

const RESULT_ATLAS := "Result"
const MENU_ATLAS := "Menu"
const SELECT_ATLAS := "Select"
const GEAR_ATLAS := "Gears"
const DESIGN_H := 320.0

const RESULT_UI := "res://assets/ui/result/"
const LIST_X := 152.0
const LIST_W := 170.0
const LIST_HEADER_H := 18.0
const LIST_ROW_H := 68.0 / 3.0
const LIST_LINE_H := 2.0
const LIST_MIN_ROWS := 3
const TOP_SLOTS := 4
const LIST_GEAR_X := 116.0
const LIST_GEAR_STEP := 19.0
const LIST_GEAR_SLOTS := 3

signal closed

var _root: Control
var _scale := 1.0
var _design_w := 570.0
var _stage_x := 0.0
var _data: Dictionary = {}

func setup(data: Dictionary) -> void:
	_data = data
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	_build()
	_play_sting()
	_set_frozen(true)

func _build() -> void:
	for c in get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	_scale = vp.y / DESIGN_H
	_design_w = vp.x / _scale
	_stage_x = GameData.ui_offset_x(_design_w)

	_root = Control.new()
	_root.name = "ResultRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var panel := _sprite(RESULT_ATLAS, "gameover_bg.png", _px(285, 154), true)
	panel.scale = Vector2(_scale, _scale) * 0.5
	var tw := panel.create_tween()
	tw.tween_property(panel, "scale", Vector2(_scale, _scale), 0.2)

	_sprite(MENU_ATLAS, "result_title.png", _tl(2, 318, 52, 19), false).z_index = 2

	_label(GameData.GAMEOVER_VER, _px(379, 57), Vector2(60, 16), 6, true, 5)

	var rank := str(_data.get("rank", "Defeat"))
	var rank_frame := "result_%s.png" % rank
	var rsz := UiAtlas.size(RESULT_ATLAS, rank_frame)
	if rsz == Vector2.ZERO:
		rsz = Vector2(82, 26)
	_sprite(RESULT_ATLAS, rank_frame, _tl(420.0 - rsz.x - 12.0, 139.0 + rsz.y, rsz.x, rsz.y), false).z_index = 3

	var hero := _data.get("player") as BattleCharacter
	if hero != null:
		var half := _half_frame(hero.unit_name)
		if half != "":
			var hsz := UiAtlas.size(SELECT_ATLAS, half)
			if hsz == Vector2.ZERO:
				hsz = Vector2(140, 192)
			_sprite(SELECT_ATLAS, half, _tl(420.0 - hsz.x, 60.0 + hsz.y, hsz.x, hsz.y), false).z_index = 1

	_sprite(RESULT_ATLAS, "time_bg.png", _tl(330, 125, 79, 28), false).z_index = 3
	_label(_format_time(int(_data.get("seconds", 0))), _px(369.5, 114), Vector2(79, 28), 9, true, 3)

	_build_list()

	_sprite(RESULT_ATLAS, "coin_bg.png", _tl(318, 90, 91, 27), false).z_index = 3
	var reward: Dictionary = _data.get("reward", {})
	_label("+%d" % int(reward.get("reward", 0)), _px(346, 79.5), Vector2(58, 27), 8, true, 4)
	_label("+%d" % int(reward.get("extra", 0)), _px(386, 79.5), Vector2(32, 27), 7, true, 4)

	var close := TextureButton.new()
	close.texture_normal = UiAtlas.texture(RESULT_ATLAS, "close_btn1.png")
	close.ignore_texture_size = true
	close.stretch_mode = TextureButton.STRETCH_SCALE
	close.size = Vector2(36, 35) * _scale
	close.position = _tl(390, 262.5, 36, 35)
	close.z_index = 10
	close.pressed.connect(_on_close)
	_root.add_child(close)

func _is_listed(hero: Variant) -> bool:
	if hero == null or not is_instance_valid(hero):
		return false
	return hero.role == "Hero" or hero.role == "Clone"

func _build_list() -> void:
	var heroes: Array = _data.get("heroes", [])
	var konoha: Array = []
	var akatsuki: Array = []
	for hero in heroes:
		if not _is_listed(hero):
			continue
		if int(hero.team) == 1:
			konoha.append(hero)
		else:
			akatsuki.append(hero)
	if bool(_data.get("all_heroes", false)):
		var lead := _data.get("player") as BattleCharacter
		var konoha_lead: BattleCharacter = lead if lead != null and lead.team == 1 else null
		var akatsuki_lead: BattleCharacter = lead if lead != null and lead.team == 2 else null
		konoha = _top_by_kd(konoha, konoha_lead)
		akatsuki = _top_by_kd(akatsuki, akatsuki_lead)
	var rows := maxi(LIST_MIN_ROWS, maxi(konoha.size(), akatsuki.size()))
	var block_h := LIST_ROW_H * float(rows)
	var list_h := 31.0 + 2.0 * block_h
	var top := 244.0
	if list_h > 167.0:
		top = 154.0 + list_h * 0.5

	var y := top
	_list_header(y)
	y -= LIST_HEADER_H
	y -= 1.0
	_list_block(y, block_h)
	_list_rows(konoha, y, rows)
	y -= block_h
	y -= 1.0
	_list_line("Result_yellow.png", y)
	y -= LIST_LINE_H
	y -= 2.0
	_list_line("Result_orange.png", y)
	y -= LIST_LINE_H
	y -= 1.0
	_list_block(y, block_h)
	_list_rows(akatsuki, y, rows)
	y -= block_h
	y -= 1.0
	_list_line("Result_orange.png", y)

func _top_by_kd(team_heroes: Array, must_include) -> Array:
	var sorted := team_heroes.duplicate()
	sorted.sort_custom(_kd_before)
	if must_include != null and not sorted.slice(0, TOP_SLOTS).has(must_include):
		var picked := sorted.slice(0, TOP_SLOTS - 1)
		picked.append(must_include)
		picked.sort_custom(_kd_before)
		return picked
	return sorted.slice(0, TOP_SLOTS)

func _kd_before(a, b) -> bool:
	var ra := _kd(a)
	var rb := _kd(b)
	if not is_equal_approx(ra, rb):
		return ra > rb
	if a.kill_num != b.kill_num:
		return a.kill_num > b.kill_num
	return a.dead_num < b.dead_num

func _kd(hero) -> float:
	return float(hero.kill_num) / maxf(1.0, float(hero.dead_num))

func _list_header(y_top: float) -> void:
	var src := UiAtlas.texture(RESULT_ATLAS, "list_bg.png") as AtlasTexture
	var sp := Sprite2D.new()
	if src != null:
		var sub := AtlasTexture.new()
		sub.atlas = src.atlas
		sub.region = Rect2(src.region.position, Vector2(src.region.size.x, LIST_HEADER_H))
		sp.texture = sub
	sp.centered = false
	sp.position = _tl(LIST_X, y_top, LIST_W, LIST_HEADER_H)
	sp.scale = Vector2(_scale, _scale)
	sp.z_index = 2
	_root.add_child(sp)

func _list_block(y_top: float, h: float) -> void:
	var tex := _result_tex("Result.png")
	if tex == null:
		return
	_stretch(tex, LIST_X, y_top, LIST_W, h, 2).modulate = Color(1, 1, 1, 0.8)

func _list_line(frame: String, y_top: float) -> void:
	var tex := _result_tex(frame)
	if tex == null:
		return
	_stretch(tex, LIST_X, y_top, LIST_W, LIST_LINE_H, 3)

func _list_rows(team_heroes: Array, block_top: float, _rows: int) -> void:
	for i in team_heroes.size():
		var cy := block_top - (float(i) + 0.5) * LIST_ROW_H
		_list_row(team_heroes[i], cy)

func _list_row(hero: BattleCharacter, cy: float) -> void:
	var small := _small_frame(hero.unit_name)
	if small != "":
		_sprite(RESULT_ATLAS, small, _px(LIST_X + 16.0, cy), true).z_index = 4
	_label(str(hero.kill_num), _px(LIST_X + 44.0, cy), Vector2(22, 22), 9, true, 4)
	_label(str(hero.dead_num), _px(LIST_X + 68.0, cy), Vector2(22, 22), 9, true, 4)
	_label(str(hero.frog_num), _px(LIST_X + 94.0, cy), Vector2(22, 22), 9, true, 4)
	var slot := _result_tex("Result_gear.png")
	for j in LIST_GEAR_SLOTS:
		var gx := LIST_X + LIST_GEAR_X + float(j) * LIST_GEAR_STEP
		if j < hero.gear_array.size():
			_sprite(GEAR_ATLAS, "gear_%02d.png" % int(hero.gear_array[j]), _px(gx, cy), true, 0.62).z_index = 4
		elif slot != null:
			var box := _raw_sprite(slot, _px(gx, cy), true)
			box.z_index = 3

func _half_frame(unit_name: String) -> String:
	if UiAtlas.texture(SELECT_ATLAS, "%s_half.png" % unit_name) != null:
		return "%s_half.png" % unit_name
	var canon := _canonical(unit_name)
	if canon != unit_name and UiAtlas.texture(SELECT_ATLAS, "%s_half.png" % canon) != null:
		return "%s_half.png" % canon
	return ""

func _small_frame(unit_name: String) -> String:
	if UiAtlas.texture(RESULT_ATLAS, "%s_small.png" % unit_name) != null:
		return "%s_small.png" % unit_name
	var canon := _canonical(unit_name)
	if canon != unit_name and UiAtlas.texture(RESULT_ATLAS, "%s_small.png" % canon) != null:
		return "%s_small.png" % canon
	return "error_small.png"

func _canonical(unit_name: String) -> String:
	var save := get_node_or_null("/root/SaveGame")
	if save != null:
		return str(save.canonical_hero(unit_name))
	return unit_name

func _play_sting() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio == null:
		return
	var path := "res://assets/audio/Menu/battle_over1.ogg" if bool(_data.get("hardcore", false)) else "res://assets/audio/Menu/battle_over.ogg"
	audio.play_sfx(path)

func _on_close() -> void:
	_set_frozen(false)
	closed.emit()
	ScreenFx.transition_to_scene("res://scenes/start_menu.tscn", 1.0)

func _set_frozen(frozen: bool) -> void:
	var world := get_tree().current_scene
	if world != null and world.has_method("set_frozen"):
		world.set_frozen(frozen)

func _px(cx: float, cy: float) -> Vector2:
	return Vector2((_stage_x + cx) * _scale, (DESIGN_H - cy) * _scale)

func _tl(x: float, y_top: float, _w: float, _h: float) -> Vector2:
	return Vector2((_stage_x + x) * _scale, (DESIGN_H - y_top) * _scale)

func _sprite(atlas: String, frame: String, at: Vector2, centered: bool, sc := 1.0) -> Sprite2D:
	return _raw_sprite(UiAtlas.texture(atlas, frame), at, centered, sc)

func _raw_sprite(tex: Texture2D, at: Vector2, centered: bool, sc := 1.0) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.centered = centered
	sp.position = at
	sp.scale = Vector2(_scale, _scale) * sc
	sp.z_index = 1
	_root.add_child(sp)
	return sp

func _stretch(tex: Texture2D, x: float, y_top: float, w: float, h: float, z: int) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.position = _tl(x, y_top, w, h)
	var ts := tex.get_size()
	sp.scale = Vector2(_scale * w / maxf(ts.x, 1.0), _scale * h / maxf(ts.y, 1.0))
	sp.z_index = z
	_root.add_child(sp)
	return sp

func _result_tex(file_name: String) -> Texture2D:
	var path := RESULT_UI + file_name
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _label(text: String, at: Vector2, size: Vector2, font: float, centered: bool, z: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(8, int(font * _scale)))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 2)
	l.size = size * _scale
	l.position = at - size * _scale * 0.5 if centered else at
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.z_index = z
	_root.add_child(l)
	return l

func _format_time(total: int) -> String:
	return "%02d:%02d:%02d" % [int(total / 3600.0), int(total / 60.0) % 60, total % 60]
