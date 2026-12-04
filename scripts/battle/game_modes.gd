@tool
class_name GameModes
extends RefCounted

const HEROES := [
	"Naruto", "Sasuke", "Sakura", "Kakashi", "Sai", "Ino", "Shikamaru", "Choji",
	"Hinata", "Kiba", "Shino", "Neji", "Lee", "Tenten", "Gaara", "Kankuro",
	"Asuma", "Chiyo", "Deidara", "Hidan", "Hiruzen", "Itachi", "Jiraiya", "Jugo",
	"Kakuzu", "Karin", "Kimimaro", "Kisame", "Konan", "Minato", "Orochimaru", "Pain",
	"Suigetsu", "Tobi", "Tobirama", "Tsunade",
]

const HERO_COUNT := 36

const ORDER := [
	"1v1", "3v3", "4v4", "hardcore", "clone", "all_vs_all", "deathmatch",
]

const MODES := {
	"1v1": {
		"title": "1 VS 1", "desc": "",
		"players": 1, "enemies": 1,
		"gear": true, "hardcore": true, "spawn_4v4": false,
		"clone": false,
		"towers": true, "kill_target": 0,
	},
	"3v3": {
		"title": "3 VS 3", "desc": "Classic Mode",
		"players": 3, "enemies": 3,
		"gear": true, "hardcore": true, "spawn_4v4": false,
		"clone": false,
		"towers": true, "kill_target": 0,
	},
	"4v4": {
		"title": "4 VS 4", "desc": "",
		"players": 4, "enemies": 4,
		"gear": true, "hardcore": true, "spawn_4v4": true,
		"cheats": GameData.MAX_CHEATS,
		"clone": false,
		"towers": true, "kill_target": 0,
	},
	"hardcore": {
		"title": "HyperCore (4 VS 4)", "desc": "Gear enabled",
		"players": 4, "enemies": 4,
		"gear": true, "hardcore": true, "spawn_4v4": true,
		"cheats": GameData.MAX_CHEATS,
		"clone": false,
		"towers": true, "kill_target": 0,
	},
	"clone": {
		"title": "Clone (4 VS 4)", "desc": "",
		"players": 4, "enemies": 4,
		"gear": true, "hardcore": true, "spawn_4v4": true,
		"cheats": GameData.MAX_CHEATS,
		"clone": true,
		"towers": true, "kill_target": 0,
	},
	"all_vs_all": {
		"title": "36 VS 36", "desc": "Every character vs every character",
		"players": HERO_COUNT, "enemies": HERO_COUNT,
		"gear": true, "hardcore": true, "spawn_4v4": false,
		"clone": false, "all_heroes": true, "solo_pick": true,
		"towers": true, "kill_target": 0,
	},
	"deathmatch": {
		"title": "Deathmatch (4 VS 4)", "desc": "",
		"players": 4, "enemies": 4,
		"gear": true, "hardcore": true, "spawn_4v4": true,
		"cheats": GameData.MAX_CHEATS,
		"clone": false, "respawn_swap": true, "no_pick": true,
		"respawn_seconds": 5.0, "fixed_reborn": true,
		"towers": true, "kill_target": 15,
	},
}

static func get_mode(mode_id: String) -> Dictionary:
	if MODES.has(mode_id):
		return MODES[mode_id]
	return MODES["1v1"]

static func title(mode_id: String) -> String:
	return str(get_mode(mode_id).get("title", mode_id))

static func has(mode_id: String) -> bool:
	return MODES.has(mode_id)
