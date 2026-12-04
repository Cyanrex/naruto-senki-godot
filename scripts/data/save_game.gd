extends Node

signal coin_changed(coin: int)
signal records_changed
signal settings_changed

const SAVE_PATH := "user://savegame.json"
const SAVE_VERSION := 1
const COIN_CAP := 99999
const WIN_BASE_HARDCORE := 2000
const WIN_BASE_REGULAR := 0
const WIN_BONUS := 500
const KILL_REWARD_WIN := 75
const KILL_REWARD_LOSE := 50
const FULLSCREEN_ACTION := "toggle_fullscreen"

var coin: int = 0
var records: Dictionary = {}
var settings: Dictionary = {
	"bgm": true,
	"voice": true,
	"preload": true,
	"bgm_volume": 0.8,
	"sfx_volume": 0.8,
	"muted": false,
	"fullscreen": false,
	"resolution": [],
	"hud_layout": {},
	"hud_button_scale": 1.0,
}

func _ready() -> void:
	load_game()
	_ensure_fullscreen_action()
	_apply_window_settings()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		_defaults()
		return
	var raw := FileAccess.get_file_as_string(SAVE_PATH)
	var data: Variant = _decode(raw)
	if not (data is Dictionary):
		_defaults()
		return
	var d: Dictionary = data
	coin = clampi(int(d.get("coin", 0)), 0, COIN_CAP)
	records = d.get("records", {}) if d.get("records", {}) is Dictionary else {}
	var s: Variant = d.get("settings", {})
	if s is Dictionary:
		var sd: Dictionary = s
		for key in settings.keys():
			if sd.has(key):
				settings[key] = sd[key]
	if int(d.get("version", 0)) < SAVE_VERSION:
		save_game()

func save_game() -> void:
	var payload := {
		"version": SAVE_VERSION,
		"coin": coin,
		"records": records,
		"settings": settings,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("SaveGame: cannot write %s" % SAVE_PATH)
		return
	f.store_string(_encode(payload))
	f.close()

func _defaults() -> void:
	coin = 0
	records = {}
	settings = {
		"bgm": true,
		"voice": true,
		"preload": true,
		"bgm_volume": 0.8,
		"sfx_volume": 0.8,
		"muted": false,
		"fullscreen": false,
		"resolution": [],
		"hud_layout": {},
		"hud_button_scale": 1.0,
	}

func _encode(data: Dictionary) -> String:
	var bytes := JSON.stringify(data).to_utf8_buffer()
	var out := PackedByteArray()
	out.resize(bytes.size())
	for i in bytes.size():
		out[i] = bytes[i] ^ 0x5A
	return Marshalls.raw_to_base64(out)

func _decode(text: String) -> Variant:
	if text.strip_edges() == "":
		return null
	var bytes := Marshalls.base64_to_raw(text)
	if bytes.is_empty():
		return null
	var out := PackedByteArray()
	out.resize(bytes.size())
	for i in bytes.size():
		out[i] = bytes[i] ^ 0x5A
	var parsed: Variant = JSON.parse_string(out.get_string_from_utf8())
	return parsed

func read_coin() -> int:
	return coin

func write_coin(value: int) -> void:
	coin = clampi(value, 0, COIN_CAP)
	save_game()
	coin_changed.emit(coin)

func add_coin(value: int) -> int:
	write_coin(coin + value)
	return coin

func read_wins(hero: String) -> int:
	var r: Variant = records.get(hero, {})
	if not (r is Dictionary):
		return 0
	return int((r as Dictionary).get("wins", 0))

func add_wins(hero: String, amount: int) -> int:
	var r: Dictionary = _record_for(hero)
	r["wins"] = int(r.get("wins", 0)) + amount
	records[hero] = r
	save_game()
	records_changed.emit()
	return int(r["wins"])

func read_best_time(hero: String) -> int:
	var r: Variant = records.get(hero, {})
	if not (r is Dictionary):
		return 0
	return int((r as Dictionary).get("best", 0))

func save_best_time(hero: String, seconds: int) -> bool:
	if seconds <= 0:
		return false
	var r: Dictionary = _record_for(hero)
	var best := int(r.get("best", 0))
	if best != 0 and best <= seconds:
		return false
	r["best"] = seconds
	records[hero] = r
	save_game()
	records_changed.emit()
	return true

func _record_for(hero: String) -> Dictionary:
	var r: Variant = records.get(hero, {})
	if r is Dictionary:
		return (r as Dictionary).duplicate()
	return {}

func canonical_hero(hero: String) -> String:
	match hero:
		"SageNaruto", "RikudoNaruto":
			return "Naruto"
		"SageJiraiya":
			return "Jiraiya"
		"ImmortalSasuke":
			return "Sasuke"
		"RockLee":
			return "Lee"
		"Nagato":
			return "Pain"
	return hero

func record_match(hero: String, won: bool, kills: int, _deaths: int, seconds: int, score: float, hardcore: bool) -> Dictionary:
	var reward := kills * (KILL_REWARD_WIN if won else KILL_REWARD_LOSE)
	if won:
		reward += WIN_BASE_HARDCORE if hardcore else WIN_BASE_REGULAR
	var extra := WIN_BONUS if won else 0
	var total := mini(coin + reward + extra, COIN_CAP)
	coin = total
	var result := {
		"reward": reward,
		"extra": extra,
		"total": total,
		"rank": rank_for(score, won, hardcore),
		"new_best": false,
		"wins": 0,
	}
	var key := canonical_hero(hero)
	if won:
		var inc := 1
		if score >= 140.0:
			inc = 3
		elif score >= 120.0:
			inc = 2
		result["wins"] = add_wins(key, inc)
		result["new_best"] = save_best_time(key, seconds)
	save_game()
	return result

func rank_for(score: float, won: bool, hardcore: bool) -> String:
	if not won:
		return "Defeat"
	if hardcore and score >= 140.0:
		return "SSSR"
	if hardcore and score >= 120.0:
		return "SSR"
	if hardcore and score >= 100.0:
		return "SR"
	if score >= 140.0:
		return "SSS"
	if score >= 120.0:
		return "SS"
	if score >= 100.0:
		return "S"
	if score >= 80.0:
		return "A"
	if score >= 60.0:
		return "B"
	return "C"

func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	save_game()
	settings_changed.emit()

func get_setting(key: String, fallback: Variant = false) -> Variant:
	return settings.get(key, fallback)

func _ensure_fullscreen_action() -> void:
	if not InputMap.has_action(FULLSCREEN_ACTION):
		InputMap.add_action(FULLSCREEN_ACTION)
		var ev := InputEventKey.new()
		ev.keycode = KEY_F11
		InputMap.action_add_event(FULLSCREEN_ACTION, ev)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(FULLSCREEN_ACTION):
		toggle_fullscreen()
		get_viewport().set_input_as_handled()

func toggle_fullscreen() -> void:
	var mode := DisplayServer.window_get_mode()
	var on := mode != DisplayServer.WINDOW_MODE_FULLSCREEN and mode != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	set_setting("fullscreen", on)
	set_fullscreen(on)

func set_fullscreen(on: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

func set_resolution(size: Vector2i) -> void:
	if DisplayServer.get_name() == "headless" or size.x <= 0 or size.y <= 0:
		return
	get_window().size = size

func _apply_window_settings() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if bool(settings.get("fullscreen", false)):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	var res: Variant = settings.get("resolution", [])
	if res is Array and (res as Array).size() == 2:
		var a: Array = res
		set_resolution(Vector2i(int(a[0]), int(a[1])))
