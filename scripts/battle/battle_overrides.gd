class_name BattleOverrides
extends RefCounted

const STATIC_MONS := ["HiraishinMark", "CircleMark"]

const BASE_ARMOR := ["Kiba"]

const MON_SKIP_DEAD := ["BugTomado"]

const MON_ANCHOR := {
	"Bug": 0.6,
	"Tenmu": -0.1,
	"Kaiten": 0.25,
	"Hasan": 0.28,
	"Crash": 0.25,
	"Crash2": 0.25,
	"CircleMark": 0.5,
	"Wave": 0.1,
}

const MON_SPAWN := {
	"ThunderWave": {"dx": 0.0, "dy": 1.0, "attack": true, "ai": false},
	"Shenwei": {"dx": 96.0, "dy": 0.0, "attack": true, "ai": false},
	"Dogs": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"Paku": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"BugPillar": {"dx": 64.0, "dy": -1.0, "attack": true, "ai": false},
	"Bug": {"dx": 30.0, "dy": -44.0, "attack": false, "ai": true},
	"FakeShino": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"BugTomado": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"FutonSRK": {"dx": 48.0, "dy": 0.0, "attack": false, "ai": true},
	"FutonSRK2": {"dx": 48.0, "dy": 0.0, "attack": false, "ai": true},
	"Bikyu": {
		"dx": 52.0, "dy": 30.0, "attack": true, "ai": false,
		"armor_broken": true, "line": 320.0, "line_y": 64.0, "anchor_x": 0.0,
	},
	"SasukeSusano": {
		"attach": true, "dx": 0.0, "dy": 6.0, "z": -1,
		"attack": false, "ai": false,
	},
	"ItachiSusano": {
		"attach": true, "dx": 0.0, "dy": 40.0, "z": -1,
		"attack": false, "ai": false,
	},
	"Qilin": {"dx": 4.0, "dy": 6.0, "attack": true, "ai": false},
	"Tuji": {"dx": 64.0, "dy": 24.0, "attack": true, "ai": false},
	"Tuji2": {"dx": 64.0, "dy": 24.0, "attack": true, "ai": false},
	"DotonPillar": {"dx": 48.0, "dy": 4.0, "attack": true, "ai": false},
	"SakuraBom": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"InkBird": {"dx": 48.0, "dy": 0.0, "attack": true, "ai": false, "directional": true},
	"InkDragon": {
		"dx": 48.0, "dy": 0.0, "attack": true, "ai": false,
		"glide": {"speed": 100.0, "time": 2},
	},
	"Tiger": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"Snake": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"Mouse": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"DeidaraBom": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"FakeDeidara": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"ClayBird": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"ChuiDi": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"KageFeng": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"Kage": {
		"dx": 15.5, "dy": 0.0, "attack": true, "ai": true, "lock_caster": true,
		"anchor_x": 0.0, "catch_one": true,
	},
	"KageHand": {"dx": 48.0, "dy": 0.0, "attack": true, "ai": false},
	"KageHands": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false},
	"QuanRen": {"dx": 64.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"Tenmu": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"Kaiten": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false},
	"Hasan": {"dx": 24.0, "dy": 0.0, "attack": true, "ai": false},
	"Crash": {"dx": 32.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"Crash2": {"dx": 32.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"LeeBom": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false},
	"SandHand": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"SandBall": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"Sabaku": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"SandWave": {"dx": 48.0, "dy": 4.0, "attack": true, "ai": false},
	"Yataikuzu": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"Yominuma": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
		"z": -10,
	},
	"Tsukuyomi": {
		"dx": 48.0, "dy": 4.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"FakeTobirama": {"dx": 32.0, "dy": 0.0, "attack": true, "ai": false},
	"FakeItachi": {"dx": 0.0, "dy": 4.0, "attack": true, "ai": false},
	"FakeMinato": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"HiraishinMark": {
		"dx": 32.0, "dy": 0.0, "attack": false, "ai": false,
		"marker": true, "life": 999999.0,
	},
	"Shoryu": {"dx": 0.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"Mine": {
		"dx": 32.0, "dy": 0.0, "attack": false, "ai": true,
		"hidden_from_opponent": true,
	},
	"Traps": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"Rocket": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"Kuroari": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"Sanbao": {"dx": 48.0, "dy": 4.0, "attack": true, "ai": false},
	"CircleMark": {
		"dx": 0.0, "dy": 0.0, "attack": false, "ai": false,
		"marker": true, "life": 999999.0,
	},
	"Wave": {
		"dx": 120.0, "dy": 0.0, "attack": true, "ai": false, "delay": 0.6,
		"pull": {"radius": 220.0, "speed": 700.0},
	},
	"Shark": {"dx": 48.0, "dy": 4.0, "attack": true, "ai": false},
	"Shark2": {
		"dx": 32.0, "dy": 0.0, "attack": true, "ai": false,
		"glide": {"speed": 224.0, "time": 1.0},
	},
	"Steam": {"dx": 16.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"Kubi": {
		"dx": 32.0, "dy": 0.0, "attack": true, "ai": false,
		"glide": {"speed": 160.0, "time": 0.8, "reverse": true, "free": true},
	},
	"WaterBullet": {
		"dx": 32.0, "dy": 0.0, "attack": true, "ai": false,
		"glide": {"speed": 224.0, "time": 1.0},
	},
	"WaterBom": {
		"dx": 32.0, "dy": 0.0, "attack": true, "ai": false,
		"glide": {"speed": 224.0, "time": 1.0},
	},
	"TamaBomb": {"dx": 32.0, "dy": 0.0, "attack": true, "ai": false},
	"Shenwei2": {"dx": 32.0, "dy": 0.0, "attack": true, "ai": false},
	"FireRain": {
		"dx": 75.0, "dy": 1.0, "attack": true, "ai": false, "at_origin": true,
	},
	"SuiRyuDan": {"dx": 48.0, "dy": 4.0, "attack": true, "ai": false},
	"Suiji": {"dx": 64.0, "dy": 24.0, "attack": true, "ai": false},
	"Suijin": {"dx": 64.0, "dy": -1.0, "attack": true, "ai": false},
	"SmallSlug": {"dx": 32.0, "dy": 0.0, "attack": false, "ai": true},
	"PaperRain": {"dx": 16.0, "dy": 0.0, "attack": true, "ai": false, "at_origin": true},
	"SansyoBlue": {
		"dx": 48.0, "dy": 30.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"SansyoGreen": {
		"dx": 144.0, "dy": 31.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"SansyoRed": {
		"dx": 240.0, "dy": 32.0, "attack": true, "ai": false,
		"teleport_on_spawn": true,
	},
	"Jibaku": {"dx": 96.0, "dy": 0.0, "attack": true, "ai": false},
	"JibakuEX": {"dx": 96.0, "dy": 0.0, "attack": true, "ai": false},
}

const CLONE_SUMMON := {
	"Kakashi": {
		"name": "DogWall", "kind": "Kuchiyose", "anchor_y": 0.1,
		"nattack_value": 1060, "hp_from_master_max": true,
		"defense_from_master": true, "level_from_master": true,
	},
	"Kiba": {
		"name": "Akamaru", "kind": "Kuchiyose",
		"hp_from_master_max": true, "nattack_from_master": true,
	},
	"Deidara": {
		"name": "Centipede", "kind": "Kuchiyose",
		"hp_from_master_max": true, "nattack_from_master": true,
		"defense_from_master": true, "level_from_master": true,
	},
	"Tsunade": {
		"name": "Slug", "kind": "Kuchiyose",
		"hp_from_master_max": true, "nattack_from_master": true,
		"defense_from_master": true, "level_from_master": true,
	},
	"Chiyo": {
		"name": "Parents", "kind": "Kugutsu",
		"hp_from_master_max": true, "nattack_from_master": true,
		"defense_from_master": true, "level_from_master": true,
	},
	"Nagato": {"name": "NarakaPath", "kind": "Ninja"},
}

const CLONE_CYCLE := {
	"Kakuzu": {
		"names": ["MaskRaiton", "MaskFuton", "MaskKaton"], "kind": "Kugutsu",
		"hp_from_master_max": true, "nattack_from_master": true,
		"defense_from_master": true, "level_from_master": true,
	},
}

const CLONE_SUMMON_ON_ACTION := {
	"RikudoNaruto": {
		"action": "skill05", "name": "Kurama", "kind": "Kuchiyose",
		"defense": 5000, "walk_speed": 320, "armor_broken": true,
		"nattack_value": 1060, "hp_from_master_max": true, "hp_bar_y": -120.0,
	},
}

const CLONE_BY_INDEX := {
	"Kankuro": {
		"names": ["Karasu", "Sanshouuo", "Saso"], "kind": "Kugutsu", "offset": 0,
		"hp_from_master_max": true, "nattack_from_master": true,
		"defense_from_master": true, "level_from_master": true,
		"persistent": true,
	},
	"NarakaPath": {"names": ["AnimalPath", "AsuraPath", "PertaPath", "HumanPath"], "kind": "Ninja", "offset": 0},
}

const SURVIVING_SUMMONS := {
	"NarakaPath": ["AnimalPath", "AsuraPath", "PertaPath", "HumanPath"],
}

static func summon_survives_owner(owner_name: String, mon_name: String) -> bool:
	return mon_name in SURVIVING_SUMMONS.get(owner_name, [])

const GENERIC_CLONES := [
	"Naruto", "SageNaruto", "RikudoNaruto", "Chiyo", "Deidara", "Kankuro", "Sakura",
]

const BUFF_AURA := {
	"Kakuzu": "jdBuff",
}

static func buff_aura(unit_name: String) -> String:
	return String(BUFF_AURA.get(unit_name, ""))

const TRANSFORMS := {
	"Naruto": "SageNaruto",
	"SageNaruto": "RikudoNaruto",
	"Jiraiya": "SageJiraiya",
	"Sasuke": "ImmortalSasuke",
	"Lee": "RockLee",
	"RockLee": "Lee",
	"Pain": "Nagato",
}

const CHANGE_ACTIONS := {
	"Kakashi": {
		"slots": {"skill1": "skill10", "skill2": "skill11", "idle": "skill12"},
		"swap_skill1_spc": true,
	},
	"Choji": {
		"slots": {"idle": "skill09", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value_delta": 460, "nattack_from_spc3": true, "rx": 32, "ry": 48,
		"defense_add": 5000, "hp_bar_y": -108.0,
	},
	"Gaara": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true},
		"defense_add": 5000,
		"hp_bar_y": -134.0,
	},
	"Hidan": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true, "taunt": true},
	},
	"Hiruzen": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value": 560, "rx": 16, "ry": 48,
	},
	"Itachi": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11", "knock": "skill09"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value": 560, "walk_speed": 112, "rx": 128, "ry": 64, "defense_add": 5000,
	},
	"Jugo": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11"},
		"flags": {"only_skill_locked": true},
		"nattack_value": 1960, "walk_speed": 320, "rx": 16, "ry": 48,
	},
	"Kisame": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11"},
		"flags": {"only_skill_locked": true},
		"nattack_value": 660, "walk_speed": 112, "rx": 32, "ry": 48,
	},
	"Konan": {
		"slots": {"idle": "skill10", "walk": "skill11"},
		"flags": {"armor": true, "all_attack_locked": true},
		"walk_speed": 320, "hp_bar_y": -90.0,
	},
	"Naruto": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11", "knock": "skill09"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value": 960, "nattack_from_spc3": true, "walk_speed": 320, "defense_add": 5000,
	},
	"RikudoNaruto": {
		"slots": {"idle": "skill09", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true, "armor_broken": true},
		"nattack_value": 560, "walk_speed": 320, "defense_add": 5000,
	},
	"SageNaruto": {
		"slots": {"idle": "skill09", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true, "armor_broken": true},
		"walk_speed": 320, "defense_add": 5000,
	},
	"Sasuke": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11", "knock": "skill09"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value": 560, "nattack_from_spc3": true, "walk_speed": 320, "defense_add": 5000,
	},
	"ImmortalSasuke": {
		"slots": {"idle": "skill09", "nattack": "skill11", "walk": "skill12"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value": 1160, "walk_speed": 112, "rx": 156, "ry": 64, "defense_add": 5000,
	},
	"Suigetsu": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value": 1960, "rx": 16, "ry": 48,
	},
	"Tsunade": {
		"slots": {"idle": "skill10", "nattack": "skill12", "walk": "skill11"},
		"flags": {"armor": true, "only_skill_locked": true},
		"nattack_value_delta": 250, "nattack_from_spc3": true, "rx": 32, "ry": 48, "heal_buff": 3000,
	},
	"Shino": {"slots": {"nattack": "skill10"}},
	"Tenten": {"slots": {"nattack": "skill10"}},
	"Tobi": {"slots": {"walk": "skill10"}, "walk_speed": 320},
	"Akamaru": {
		"slots": {"idle": "skill10", "walk": "skill11", "nattack": "skill12"},
		"nattack_value_delta": 360,
	},
	"Parents": {
		"slots": {"walk": "skill10", "nattack": "skill11"},
		"flags": {"only_skill_locked": true},
		"nattack_value": 2460, "rx": 16, "ry": 48, "walk_speed": 460,
	},
	"Han": {
		"slots": {"idle": "skill12", "nattack": "skill11", "walk": "skill10"},
		"flags": {"armor": true, "armor_broken": true},
		"nattack_value_delta": 700, "nattack_from_spc2": true, "rx": 0, "ry": 48,
		"hp_bar_y": -120.0,
	},
	"Roshi": {
		"slots": {"idle": "skill12", "nattack": "skill11", "walk": "skill10"},
		"flags": {"armor": true, "armor_broken": true},
		"nattack_value_delta": 700, "nattack_from_spc2": true, "rx": 0, "ry": 48,
		"hp_bar_y": -120.0,
	},
}

const CHANGE_ACTIONS2 := {
	"Nagato": {"slots": {"hurt": "skill09"}},
}

const GEAR_BUY := {
	"Asuma": [6, 5, 2], "Chiyo": [6, 7, 4], "Choji": [6, 1, 4],
	"Deidara": [0, 1, 5], "Gaara": [6, 2, 5], "Hidan": [6, 1, 7],
	"Hinata": [0, 1, 2], "Hiruzen": [0, 2, 8], "Ino": [6, 5, 1],
	"Itachi": [6, 2, 5], "Jiraiya": [6, 1, 2], "Jugo": [6, 1, 2],
	"Kakashi": [6, 5, 2], "Kakuzu": [3, 8, 4], "Kankuro": [6, 4, 8],
	"Karin": [6, 1, 7], "Kiba": [0, 4, 8], "Kimimaro": [6, 5, 7],
	"Kisame": [0, 1, 5], "Konan": [3, 5, 2], "Lee": [6, 7, 2],
	"RockLee": [6, 7, 2],
	"Minato": [6, 5, 2], "Naruto": [3, 7, 2], "Neji": [0, 1, 7],
	"Orochimaru": [6, 8, 1], "Pain": [6, 5, 1], "Sai": [6, 5, 1],
	"Sakura": [0, 4, 8], "Sasuke": [6, 1, 2], "Shikamaru": [0, 7, 8],
	"Shino": [0, 1, 2], "Suigetsu": [0, 5, 1], "Tenten": [0, 5, 2],
	"Tobi": [3, 2, 5], "Tobirama": [6, 1, 7], "Tsunade": [3, 2, 4],
	"SageNaruto": [3, 7, 2], "RikudoNaruto": [3, 7, 2],
	"ImmortalSasuke": [6, 1, 2], "SageJiraiya": [6, 1, 2], "Nagato": [6, 5, 7],
}

const GEAR_BUY_DEFAULT := [8, 4, 6]

static func gear_prefs(unit_name: String) -> Array:
	return GEAR_BUY.get(unit_name, GEAR_BUY_DEFAULT)

static func change_action(unit_name: String, buff: int) -> Dictionary:
	if unit_name == "Sasuke" and buff == 17:
		return {"slots": {"hurt": "skill08"}, "flags": {"taunt": true}}
	if unit_name == "ImmortalSasuke" and buff == 17:
		return {"slots": {"hurt": "skill10"}, "flags": {"taunt": true}}
	if unit_name == "Sakura" and buff == 17:
		return {"slots": {"nattack": "skill10"}}
	if unit_name == "Sai" and buff == 17:
		return {"slots": {"nattack": "skill10"}}
	if unit_name == "Sai" and buff == 18:
		return {
			"slots": {"idle": "skill11", "walk": "skill12"},
			"flags": {"armor": true, "all_attack_locked": true},
			"walk_speed": 320,
			"mon_per": {
				"name": "Mouse", "interval": 0.5, "dx": 32.0,
				"sound": "Audio/Sai/ink_mouse.ogg",
			},
		}
	if unit_name == "Deidara" and buff == 17:
		return {"slots": {"nattack": "skill10"}}
	if unit_name == "Deidara" and buff == 18:
		return {
			"slots": {"idle": "skill11", "walk": "skill12"},
			"flags": {"armor": true, "all_attack_locked": true},
			"walk_speed": 320,
			"mon_per": {"name": "Spider", "interval": 0.5, "dx": 32.0},
		}
	if unit_name == "Kiba" and buff == 18:
		return {"slots": {"nattack": "skill09"}, "nattack_value_delta": 360}
	if unit_name == "Minato" and buff == 17:
		return {"slots": {"skill1": "skill10"}}
	if unit_name == "Minato" and buff == 18:
		return {
			"slots": {"nattack": "skill12"},
			"nattack_value_delta": 200, "rx": 16.0, "ry": 48.0,
		}
	return CHANGE_ACTIONS.get(unit_name, {})

static func change_action2(unit_name: String, _buff: int) -> Dictionary:
	return CHANGE_ACTIONS2.get(unit_name, {})

const OUGI_LOCK_CHANGE_ACTIONS := [
	"Naruto", "SageNaruto", "RikudoNaruto", "Sasuke", "ImmortalSasuke",
	"Choji", "Gaara", "Hidan", "Hiruzen", "Itachi", "Jugo", "Kisame",
	"Konan", "Suigetsu", "Tsunade",
]

static func locks_ougis(unit_name: String, buff: int) -> bool:
	if unit_name in ["Sasuke", "ImmortalSasuke"]:
		return buff == 18
	if unit_name in ["Sai", "Deidara"]:
		return buff == 18
	return unit_name in OUGI_LOCK_CHANGE_ACTIONS

static func change_action_persists(unit_name: String, buff: int) -> bool:
	if unit_name == "Kiba" and buff == 17:
		return true
	if unit_name == "Minato" and buff == 17:
		return true
	return unit_name in ["Kankuro", "Chiyo", "Parents", "Hiruzen", "Kisame", "Suigetsu", "Jugo"]

static func is_static_mon(mon_name: String) -> bool:
	return mon_name in STATIC_MONS

static func mon_spawn(mon_name: String) -> Dictionary:
	return MON_SPAWN.get(mon_name, {})

static func mon_anchor(mon_name: String) -> float:
	return float(MON_ANCHOR.get(mon_name, -1.0))

static func skip_dead_action(unit_name: String) -> bool:
	return unit_name in MON_SKIP_DEAD

static func can_clone(unit_name: String) -> bool:
	return CLONE_SUMMON.has(unit_name) or CLONE_SUMMON_ON_ACTION.has(unit_name) \
		or CLONE_BY_INDEX.has(unit_name) or CLONE_CYCLE.has(unit_name) \
		or unit_name in GENERIC_CLONES

static func clone_summon_spec(owner: BattleCharacter) -> Dictionary:
	if CLONE_SUMMON.has(owner.unit_name):
		return CLONE_SUMMON[owner.unit_name]
	if CLONE_SUMMON_ON_ACTION.has(owner.unit_name):
		var spec: Dictionary = CLONE_SUMMON_ON_ACTION[owner.unit_name]
		if owner._action == String(spec["action"]):
			return spec
	return {}

static func transform_target(unit_name: String) -> String:
	return TRANSFORMS.get(unit_name, "")

static func transform_resume_action(unit_name: String, buff: int) -> String:
	match unit_name:
		"Naruto":
			return "skill09" if buff == 17 else ""
		"SageNaruto":
			return "skill08" if buff == 17 else ""
		"Sasuke":
			return "skill09" if buff == 18 else ""
		"Itachi":
			return "skill09" if buff == 17 else ""
	return ""

static func create_clone(owner: BattleCharacter, clone_time: int) -> BattleCharacter:
	if owner == null:
		return null
	var unit: BattleCharacter = null
	var summon_spec := clone_summon_spec(owner)
	var stat_spec := summon_spec
	var is_summon := not summon_spec.is_empty()
	var is_cycle := false

	if CLONE_CYCLE.has(owner.unit_name):
		var cyc: Dictionary = CLONE_CYCLE[owner.unit_name]
		if owner.hearts <= 0:
			return null
		var cycle_names: Array = cyc["names"]
		var mask_name := ""
		for nm in cycle_names:
			if not owner._has_mon(String(nm)):
				mask_name = String(nm)
				break
		if mask_name == "":
			return null
		unit = owner._spawn(mask_name, cyc["kind"], "Clone")
		if unit == null:
			unit = owner._spawn(mask_name, "Mon", "Clone")
		if unit == null:
			return null
		unit.is_armored = true
		stat_spec = cyc
		is_summon = true
		is_cycle = true
		owner.hearts -= 1
	elif CLONE_BY_INDEX.has(owner.unit_name):
		var by_index: Dictionary = CLONE_BY_INDEX[owner.unit_name]
		var names: Array = by_index["names"]
		var idx: int = clone_time if clone_time >= 0 else -clone_time
		idx = clampi(idx, 0, names.size() - 1)
		unit = owner._spawn(names[idx], by_index["kind"], "Clone")
		if unit == null:
			unit = owner._spawn(names[idx], "Mon", "Clone")
		if unit == null:
			return null
		unit.is_armored = true
		stat_spec = by_index
	elif not summon_spec.is_empty():
		unit = owner._spawn(summon_spec["name"], summon_spec["kind"], "Clone")
		if unit == null:
			unit = owner._spawn(summon_spec["name"], "Mon", "Clone")
		if unit == null:
			return null
		unit.is_armored = true
	else:
		if not (owner.unit_name in GENERIC_CLONES):
			return null
		unit = owner._spawn(owner.unit_name, "Ninja", "Clone")
		if unit == null:
			return null
		unit.max_hp = owner.max_hp
		unit.hp = owner.hp
		unit._update_hp_bar()
		unit.n_attack = owner.n_attack.duplicate()
		if owner.unit_name == "SageNaruto":
			unit.skill_action[1] = "skill10"

	var offset := 56.0 if is_summon and not is_cycle else 32.0
	unit.team = owner.team
	unit.master_unit = owner
	unit.ai_enabled = true
	unit.allow_skills = false
	if not stat_spec.is_empty():
		if stat_spec.has("defense"):
			unit.defense = int(stat_spec["defense"])
		if stat_spec.has("walk_speed"):
			unit.walk_speed = float(stat_spec["walk_speed"])
		if bool(stat_spec.get("armor_broken", false)):
			unit.has_armor_broken = true
		if stat_spec.has("nattack_value"):
			unit.n_attack.value = int(stat_spec["nattack_value"])
		if bool(stat_spec.get("nattack_from_master", false)):
			unit.n_attack.value = int(owner.n_attack.value)
		if bool(stat_spec.get("hp_from_master_max", false)):
			unit.max_hp = owner.max_hp
			unit.hp = owner.max_hp
			unit._update_hp_bar()
		if bool(stat_spec.get("defense_from_master", false)):
			unit.defense = owner.defense
		if bool(stat_spec.get("level_from_master", false)):
			unit.level = owner.level
		if stat_spec.has("hp_bar_y") and unit._hp_bar != null:
			unit._hp_bar.position.y = float(stat_spec["hp_bar_y"])
	if stat_spec.has("anchor_y"):
		unit.sprite_anchor_y = float(stat_spec["anchor_y"])
		unit._sync_sprite_offset()
	unit._set_facing(owner.facing)
	unit.global_position = Vector2(
		clampf(owner.global_position.x + (offset if owner.facing > 0 else -offset), owner.arena_min_x, owner.arena_max_x),
		owner.global_position.y)
	unit._spawn_effect("smk")
	if clone_time > 0 and not bool(stat_spec.get("persistent", false)):
		var tw: Tween = unit.create_tween()
		tw.tween_interval(float(clone_time))
		tw.tween_callback(func() -> void:
			if not unit.is_dead:
				unit._die())
	return unit

static func mon_ai(owner: BattleCharacter, delta: float) -> bool:
	if owner == null:
		return false
	match owner.unit_name:
		"Kage":
			_kage_ai(owner, delta)
			return true
		"BugTomado", "FutonSRK", "FutonSRK2":
			_seek_forward_ai(owner, delta)
			return true
	return false

static func _forward_detonate(owner: BattleCharacter, delta: float) -> void:
	if owner == null or owner.is_dead:
		return
	if owner.state != BattleCharacter.St.NATTACK:
		owner.start_attack(0)
	var dir := 1.0 if owner.facing > 0 else -1.0
	owner.global_position.x = clampf(
		owner.global_position.x + dir * owner.walk_speed * BattleCharacter.SPEED_SCALE * delta,
		owner.arena_min_x, owner.arena_max_x)

static func _seek_forward_ai(owner: BattleCharacter, delta: float) -> void:
	if owner == null or owner.is_dead:
		return
	var target := owner._mon_find_target(["Hero", "Clone"])
	if target == null:
		target = owner._mon_find_target(["Frog"])
	if target == null:
		_forward_detonate(owner, delta)
		return
	if not owner._is_move_free():
		return
	var sp := target.global_position - owner.global_position
	sp.y = (target.origin_y if target.origin_y != 0.0 else target.global_position.y) \
		- (owner.origin_y if owner.origin_y != 0.0 else owner.global_position.y)
	if absf(sp.x) > 32.0 or absf(sp.y) > 16.0:
		owner._face_towards(sp)
		var next := owner.global_position + sp.normalized() * owner.walk_speed \
			* BattleCharacter.SPEED_SCALE * delta
		next.x = clampf(next.x, owner.arena_min_x, owner.arena_max_x)
		next.y = clampf(next.y, owner.arena_min_y, owner.arena_max_y)
		owner.global_position = next
		if owner._action != "nAttack" or not owner._looping:
			owner._play_loop("nAttack")
		return
	owner._face_towards(sp)
	owner.start_attack(0)

static func _kage_ai(owner: BattleCharacter, _delta: float) -> void:
	if owner == null or owner.is_dead:
		return
	var target := _kage_capture_target(owner)
	if target == null:
		return
	var caster: BattleCharacter = owner.master_unit
	if caster == null or not is_instance_valid(caster):
		caster = owner
	var tip := _kage_frame_width(owner)
	var hand_x := owner.global_position.x + (tip if owner.facing > 0 else -tip)
	var hand: BattleCharacter = caster.spawn_mon_at("KageHand", Vector2(hand_x, owner.global_position.y))
	if hand == null:
		return
	hand._set_facing(owner.facing)
	hand.start_attack(0)
	owner._action = ""
	owner._timeline = []
	owner.ai_enabled = false
	hand.died.connect(func(_h: BattleCharacter) -> void:
		if is_instance_valid(owner) and not owner.is_dead:
			owner._die())

static func _kage_frame_width(owner: BattleCharacter) -> float:
	if owner.sprite != null and owner.sprite.sprite_frames != null \
			and owner.sprite.sprite_frames.has_animation(owner._action):
		var tex := owner.sprite.sprite_frames.get_frame_texture(owner._action, owner.sprite.frame)
		if tex != null:
			return float(tex.get_width())
	return 51.0

static func _kage_capture_target(owner: BattleCharacter) -> BattleCharacter:
	var reach := _kage_frame_width(owner)
	var ahead := 1.0 if owner.facing > 0 else -1.0
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var hero := node as BattleCharacter
		if hero == null or hero == owner or hero.is_dead or hero.team == owner.team:
			continue
		if hero.role != "Hero" and hero.role != "Clone":
			continue
		if hero.is_invincible or hero.is_armored or not hero.is_shown:
			continue
		if hero.state == BattleCharacter.St.O2ATTACK:
			continue
		var distance_x: float = (hero.global_position.x - owner.global_position.x) * ahead - reach
		if absf(distance_x) >= 32.0:
			continue
		var hero_ground: float = hero.origin_y if hero.origin_y != 0.0 else hero.global_position.y
		if absf(owner.global_position.y - hero_ground) < 48.0:
			return hero
	return null

static func shikamaru_catch_master(unit: BattleCharacter) -> BattleCharacter:
	var m := unit.master_unit if unit != null else null
	while m != null and is_instance_valid(m):
		if m.unit_name == "Shikamaru":
			return m
		m = m.master_unit
	return null

static func start_lost_blood(victim: BattleCharacter, master: BattleCharacter, duration: float) -> void:
	if victim == null or master == null or not is_instance_valid(victim):
		return
	var ticks := int(duration)
	if ticks <= 0:
		return
	var tw := victim.create_tween()
	for _i in ticks:
		tw.tween_callback(func() -> void:
			if is_instance_valid(victim) and not victim.is_dead \
					and is_instance_valid(master) and not master.is_dead:
				victim.apply_damage(master, 400, "c_hit"))
		tw.tween_interval(1.0)

static func summon_ai(owner: BattleCharacter, delta: float) -> bool:
	if owner == null:
		return false
	match owner.unit_name:
		"DogWall":
			if owner.is_free():
				owner.start_attack(0)
			return true
		"Akamaru":
			_akamaru_ai(owner, delta)
			return true
		"MaskRaiton", "MaskFuton", "MaskKaton":
			_mask_ai(owner, delta)
			return true
		"Karasu":
			_karasu_ai(owner, delta)
			return true
		"Sanshouuo":
			_sanshouuo_ai(owner, delta)
			return true
		"Saso":
			_saso_ai(owner, delta)
			return true
		"Parents":
			_parents_ai(owner, delta)
			return true
		"Slug":
			_slug_ai(owner, delta)
			return true
		"Centipede":
			_centipede_ai(owner, delta)
			return true
		"Kurama":
			_kurama_ai(owner, delta)
			return true
	return false

static func _live_master(owner: BattleCharacter) -> BattleCharacter:
	var m: BattleCharacter = owner.master_unit
	if m == null or not is_instance_valid(m) or m.is_dead:
		return null
	return m

static func _master_active(master: BattleCharacter) -> bool:
	if master == null or not is_instance_valid(master):
		return false
	match master.state:
		BattleCharacter.St.WALK, BattleCharacter.St.NATTACK, \
		BattleCharacter.St.SATTACK, BattleCharacter.St.OATTACK:
			return true
	return false

static func _mask_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	var raiton := owner.unit_name == "MaskRaiton"
	if raiton:
		if not owner._find_enemy_2(["Frog"]):
			owner._find_enemy_2(["Hero", "Mon"])
	else:
		if not owner._find_enemy_2(["Hero", "Mon"]):
			owner._find_enemy_2(["Frog"])
	if owner.main_target == null:
		owner._find_enemy_2(["Tower"])

	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		var dir := 1.0 if owner.team == 1 else -1.0
		owner._move_towards(Vector2(dir, 0.0), delta)
		return

	var sp := owner._distance_to_target()
	if tgt.role == "Tower":
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		elif owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return

	if absf(sp.x) > 96.0 or absf(sp.y) > 16.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if (absf(sp.x) > 48.0 or absf(sp.y) > 16.0) and not owner._can[1]:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if owner.is_free():
		owner._face_towards(sp)
		if owner._can[1] and tgt.defense < 5000:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)

static func _slug_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Frog"]):
		if not owner._find_enemy_2(["Tower"]):
			owner.main_target = null
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		var dir := 1.0 if owner.team == 1 else -1.0
		owner._move_towards(Vector2(dir, 0.0), delta)
		return
	var sp := owner._distance_to_target()
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	var small := 0
	for mo in owner.monster_array:
		if mo != null and is_instance_valid(mo) and not mo.is_dead and mo.unit_name == "SmallSlug":
			small += 1
	if owner._can[1] and small < 3:
		owner.cast_skill(1)
	elif owner._can[2]:
		owner.cast_skill(2)
	else:
		owner.start_attack(0)

static func _centipede_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Frog"]):
		if not owner._find_enemy_2(["Tower"]):
			owner.main_target = null
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		var dir := 1.0 if owner.team == 1 else -1.0
		owner._move_towards(Vector2(dir, 0.0), delta)
		return
	var sp := tgt.global_position - owner.global_position
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	owner.start_attack(0)

static func _kurama_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Hero", "Mon"]):
		if not owner._find_enemy_2(["Frog"]):
			owner._find_enemy_2(["Tower"])
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		var dir := 1.0 if owner.team == 1 else -1.0
		owner._move_towards(Vector2(dir, 0.0), delta)
		return
	var sp := owner._distance_to_target()
	if absf(sp.x) > 156.0 or absf(sp.y) > 48.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	owner.start_attack(0)

static func _akamaru_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	var reach := BattleCharacter.ATTACK_RANGE - 32.0
	if not owner._find_enemy_2(["Hero", "Mon"], reach, true):
		if not owner._find_enemy_2(["Frog"], reach, true):
			owner._find_enemy_2(["Tower"], reach, true)
	var master: BattleCharacter = owner.master_unit
	var has_master := master != null and is_instance_valid(master) and not master.is_dead
	if has_master:
		var md := master.global_position - owner.global_position
		if absf(md.x) > BattleCharacter.ATTACK_RANGE - 48.0:
			if owner.is_free():
				owner._face_towards(md)
				owner._move_towards(md.normalized(), delta)
			return
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		if has_master:
			var md2 := master.global_position - owner.global_position
			if absf(md2.x) > BattleCharacter.ATTACK_RANGE - 64.0:
				owner._face_towards(md2)
				owner._move_towards(md2.normalized(), delta)
				return
		if owner.state == BattleCharacter.St.WALK:
			owner._play_loop(owner.idle_action)
		return
	var sp := owner._distance_to_target()
	if absf(sp.x) > 48.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	if tgt.role != "Frog" and has_master and master._can[2] and tgt.defense < 5000.0 \
			and (master.is_controlled or not master.is_player) and master.is_free():
		master.cast_skill(2)
	else:
		owner.start_attack(0)

static func _karasu_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	var reach := BattleCharacter.ATTACK_RANGE - 32.0
	if not owner._find_enemy_2(["Hero", "Mon"], reach, true):
		owner._find_enemy_2(["Frog"], reach, true)
	var master := _live_master(owner)
	var tgt: BattleCharacter = owner.main_target
	if tgt != null:
		if master != null:
			var md := master.global_position - owner.global_position
			if absf(md.x) > BattleCharacter.ATTACK_RANGE - 48.0 and owner.is_free():
				owner._face_towards(md)
				owner._move_towards(md.normalized(), delta)
				return
		var sp := owner._distance_to_target()
		if tgt.role == "Frog":
			if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
				if owner.is_free():
					owner._face_towards(sp)
					owner._move_towards(sp.normalized(), delta)
			elif owner.is_free():
				owner._face_towards(sp)
				owner.start_attack(0)
			return
		if absf(sp.x) > 32.0 or absf(sp.y) > 16.0:
			if owner.is_free():
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
			return
		if not owner.is_free():
			return
		owner._face_towards(sp)
		if master != null and master.is_free() and master._can[2] and tgt.defense < 5000 \
				and (master.is_controlled or master.ai_enabled):
			master.cast_skill(2)
		else:
			owner.start_attack(0)
		return
	if master != null:
		var md2 := master.global_position - owner.global_position
		if absf(md2.x) > BattleCharacter.ATTACK_RANGE - 64.0:
			if owner.is_free():
				owner._face_towards(md2)
				owner._move_towards(md2.normalized(), delta)
			return
	if _master_active(master):
		var fwd := 1.0 if owner.team == 1 else -1.0
		owner._move_towards(Vector2(fwd, 0.0), delta)
	elif owner.state in [BattleCharacter.St.WALK, BattleCharacter.St.NATTACK]:
		owner._play_loop(owner.idle_action)

static func _sanshouuo_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	var reach := BattleCharacter.ATTACK_RANGE - 32.0
	if not owner._find_enemy_2(["Hero", "Mon"], reach, true):
		owner._find_enemy_2(["Frog"], reach, true)
	var master := _live_master(owner)
	var tgt: BattleCharacter = owner.main_target
	if tgt != null and master != null:
		var md := master.global_position - owner.global_position
		if absf(md.x) > BattleCharacter.ATTACK_RANGE - 64.0 and owner.is_free():
			owner._face_towards(md)
			owner._move_towards(md.normalized(), delta)
			return
	if tgt == null:
		if master != null:
			var md2 := master.global_position - owner.global_position
			if absf(md2.x) > BattleCharacter.ATTACK_RANGE - 64.0:
				if owner.is_free():
					owner._face_towards(md2)
					owner._move_towards(md2.normalized(), delta)
				return
		if _master_active(master):
			var fwd := 1.0 if owner.team == 1 else -1.0
			owner._move_towards(Vector2(fwd, 0.0), delta)
		elif owner.state in [BattleCharacter.St.WALK, BattleCharacter.St.NATTACK]:
			owner._play_loop(owner.idle_action)
		return
	var sp := owner._distance_to_target()
	if tgt.role == "Frog":
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			if owner.is_free():
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
		elif owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return
	var close := absf(sp.x) <= 96.0 and absf(sp.y) <= 32.0
	var mid: bool = (absf(sp.x) > 32.0 or absf(sp.y) > 32.0) and not bool(owner._can[1])
	if not close or mid:
		if owner.is_free():
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	if owner._can[1] and tgt.defense < 5000:
		owner.cast_skill(1)
	else:
		owner.start_attack(0)

static func _saso_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	var reach := BattleCharacter.ATTACK_RANGE - 32.0
	if not owner._find_enemy_2(["Hero", "Mon"], reach, true):
		owner._find_enemy_2(["Frog"], reach, true)
	var master := _live_master(owner)
	if master != null:
		var md := master.global_position - owner.global_position
		if absf(md.x) > 64.0 and owner.is_free():
			owner._face_towards(md)
			owner._move_towards(md.normalized(), delta)
			return
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		if owner.state == BattleCharacter.St.WALK:
			owner._play_loop(owner.idle_action)
		return
	var sp := owner._distance_to_target()
	if tgt.role == "Frog":
		if absf(sp.x) > 48.0 or absf(sp.y) > 16.0:
			if owner.is_free():
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
		elif owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return
	if absf(sp.x) > 48.0 or absf(sp.y) > 16.0:
		if owner.is_free():
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	if owner._can[1] and tgt.defense < 5000:
		owner.cast_skill(1)
	else:
		owner.start_attack(0)

static func _parents_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Hero", "Mon"], BattleCharacter.ATTACK_RANGE - 32.0, true):
		if not owner._find_enemy_2(["Frog"], 48.0, true):
			owner._find_enemy_2(["Tower"], 48.0, true)
	var master := _live_master(owner)
	var buffed := owner._skill_change_buff != 0
	if master != null and not buffed:
		var md := master.global_position - owner.global_position
		if absf(md.x) > 9.0 and owner.is_free():
			owner._face_towards(md)
			owner._move_towards(md.normalized(), delta)
			return
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		if master != null:
			var md2 := master.global_position - owner.global_position
			if absf(md2.x) > 9.0 \
					and owner.state in [BattleCharacter.St.IDLE, BattleCharacter.St.WALK]:
				owner._face_towards(md2)
				owner._move_towards(md2.normalized(), delta)
				return
		if owner.state == BattleCharacter.St.WALK:
			owner._play_loop(owner.idle_action)
		return
	var sp := owner._distance_to_target()
	if tgt.role == "Frog" or tgt.role == "Tower":
		if (absf(sp.x) > 48.0 or absf(sp.y) > 32.0) or buffed:
			return
		if owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return
	if not owner.is_free():
		return
	if master != null and master.is_free():
		if master._can[3] and tgt.defense < 5000 and not buffed \
				and (master.is_controlled or master.ai_enabled):
			owner._face_towards(sp)
			master.cast_skill(3)
		elif (absf(sp.x) > 48.0 or absf(sp.y) > 32.0) and buffed \
				and owner.state != BattleCharacter.St.NATTACK:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		elif master._can[2] and tgt.defense < 5000 and not buffed \
				and (master.is_controlled or master.ai_enabled):
			owner._face_towards(sp)
			master.cast_skill(2)
		else:
			owner._face_towards(sp)
			owner.start_attack(0)
	else:
		owner._face_towards(sp)
		owner.start_attack(0)

static func clone_ai(owner: BattleCharacter, delta: float) -> bool:
	if owner == null:
		return false
	match owner.unit_name:
		"Naruto":
			_naruto_clone_ai(owner, delta, 0)
			return true
		"SageNaruto":
			_naruto_clone_ai(owner, delta, 1)
			return true
		"RikudoNaruto":
			_naruto_clone_ai(owner, delta, 2)
			return true
		"NarakaPath":
			_naraka_path_ai(owner, delta)
			return true
		"AnimalPath":
			_animal_path_ai(owner, delta)
			return true
		"AsuraPath":
			_asura_path_ai(owner, delta)
			return true
	return false

static func _naruto_clone_ai(owner: BattleCharacter, delta: float, mode: int) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Hero", "Mon"]):
		if not owner._find_enemy_2(["Frog"]):
			owner._find_enemy_2(["Tower"])

	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		var dir := 1.0 if owner.team == 1 else -1.0
		owner._move_towards(Vector2(dir, 0.0), delta)
		return

	var sp := owner._distance_to_target()
	if tgt.role == "Tower" or tgt.role == "Frog":
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		elif owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return

	if mode == 0:
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return
		if owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return

	if absf(sp.x) > 128.0 or absf(sp.y) > 16.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if (absf(sp.x) > 48.0 or absf(sp.y) > 8.0) and not owner._can[1]:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if owner.is_free():
		owner._face_towards(sp)
		if mode == 1 and owner._can[1] and absf(sp.x) < 32.0:
			owner._step_back(delta)
		elif owner._can[1] and tgt.defense < 5000:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)

static func _clone_step_on(owner: BattleCharacter, delta: float) -> void:
	var fwd := Vector2(1.0 if owner.team == 1 else -1.0, 0.0)
	owner._face_towards(fwd)
	owner._move_towards(fwd, delta)

static func _naraka_path_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Hero"]):
		if not owner._find_enemy_2(["Frog"]):
			owner._find_enemy_2(["Tower"])

	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		_clone_step_on(owner, delta)
		return

	var sp := owner._distance_to_target()
	if tgt.role == "Tower" or tgt.role == "Frog":
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		elif owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return

	if absf(sp.x) > 256.0 or absf(sp.y) > 16.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	if owner._has_living_mon():
		owner.start_attack(0)
		return
	var order := [1, 2]
	var cursor := int(owner.get_meta("naraka_path_cursor", 0)) % order.size()
	for k in order.size():
		var idx: int = order[(cursor + k) % order.size()]
		if owner._can[idx]:
			owner.set_meta("naraka_path_cursor", (cursor + k + 1) % order.size())
			owner.cast_skill(idx)
			return
	owner.start_attack(0)

static func _animal_path_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Frog"]):
		if not owner._find_enemy_2(["Tower"]):
			owner._find_enemy_2(["Hero"])

	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		_clone_step_on(owner, delta)
		return

	var sp := owner._distance_to_target()
	if tgt.role == "Tower" or tgt.role == "Frog":
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		elif owner.is_free():
			owner._face_towards(sp)
			if owner._can[1] and tgt.role != "Tower":
				owner.cast_skill(1)
			else:
				owner.start_attack(0)
		return

	if absf(sp.x) > 256.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if owner.is_free():
		owner._face_towards(sp)
		if owner._can[1]:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)

static func _asura_path_ai(owner: BattleCharacter, delta: float) -> void:
	owner.main_target = null
	if not owner._find_enemy_2(["Hero"]):
		if not owner._find_enemy_2(["Frog"]):
			owner._find_enemy_2(["Tower"])

	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		_clone_step_on(owner, delta)
		return

	var sp := owner._distance_to_target()
	if tgt.role == "Tower" or tgt.role == "Frog":
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
		elif owner.is_free():
			owner._face_towards(sp)
			owner.start_attack(0)
		return

	if absf(sp.x) > 256.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if (absf(sp.x) > 32.0 or absf(sp.y) > 32.0) and not owner._can[1]:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._face_towards(sp)
	if owner._can[1]:
		if absf(sp.x) < 64.0 and owner.global_position.x > 64.0 \
				and owner.global_position.x < 95.0 * 32.0 - 64.0:
			if owner._step_back(delta):
				return
		owner.cast_skill(1)
	else:
		owner.start_attack(0)

static func on_hit(owner: BattleCharacter, attacker: BattleCharacter) -> bool:
	if owner == null or attacker == null:
		return true
	if owner.unit_name == "Kakuzu":
		if owner._skill_change_buff >= 0:
			if attacker.master_unit == null and not attacker.is_dead:
				attacker.apply_damage(owner, int(attacker._cur_atk.value / 2.0), str(attacker._cur_atk.type))
	elif owner.unit_name == "Hidan":
		return _hidan_counter(owner, attacker, false)
	return true

static func on_bullet_hit(owner: BattleCharacter, attacker: BattleCharacter) -> bool:
	if owner == null or attacker == null:
		return true
	if owner.unit_name == "Hidan":
		return _hidan_counter(owner, attacker, true)
	return true

static func on_set_trap(owner: BattleCharacter, trap_name: String) -> bool:
	if owner == null:
		return false
	match owner.unit_name:
		"Shikamaru":
			return _shikamaru_trap(owner, trap_name)
		"Karin":
			return _karin_trap(owner, trap_name)
		"Itachi":
			return _itachi_trap(owner, trap_name)
		"ImmortalSasuke":
			return _immortal_sasuke_trap(owner, trap_name)
	return false

static func on_mon_attack(owner: BattleCharacter, skill_num: int) -> bool:
	if owner == null:
		return false
	match owner.unit_name:
		"Kankuro":
			for mo in owner.monster_array:
				if mo == null or mo.is_dead or mo.role == "Trap":
					continue
				if mo.unit_name == "Karasu" and skill_num == 2:
					mo.cast_skill(2)
			return true
		"Kiba":
			for mo in owner.monster_array:
				if mo != null and not mo.is_dead and mo.role != "Trap":
					mo.cast_skill(1)
			return true
		"Chiyo":
			for mo in owner.monster_array:
				if mo == null or mo.is_dead or mo.role == "Trap" or mo.unit_name != "Parents":
					continue
				if skill_num == 1 and mo._skill_change_buff == 0:
					mo.cast_skill(1)
				elif skill_num == 2:
					mo.cast_skill(2)
			return true
		"Itachi", "ImmortalSasuke":
			if owner.state != BattleCharacter.St.NATTACK:
				return false
			for mo in owner.monster_array:
				if mo != null and not mo.is_dead and mo.role != "Trap":
					mo.start_attack(0)
			return true
	return false

static func on_restore_tick(owner: BattleCharacter) -> void:
	if owner == null or owner.is_dead:
		return
	if owner.unit_name in ["Lee", "RockLee"]:
		var lv: int = owner.hachimon
		var drain := 0
		if lv >= 5:
			drain = 200
		elif lv >= 4:
			drain = 150
		elif lv >= 3:
			drain = 100
		if drain > 0:
			owner.set_hp(owner.hp - drain if owner.hp > drain else 100)

static func on_death(owner: BattleCharacter) -> void:
	if owner == null:
		return
	if owner.unit_name in ["Lee", "RockLee"]:
		_hachimon_death(owner)

static func apply_char_stats(owner: BattleCharacter) -> void:
	if owner == null:
		return
	if owner.unit_name in ["Lee", "RockLee"]:
		_apply_hachimon_stats(owner)

static func change_action_special(owner: BattleCharacter, buff: int) -> Dictionary:
	if owner == null:
		return {}
	if owner.unit_name in ["Lee", "RockLee"]:
		return _hachimon_up(owner)
	if owner.unit_name == "Kiba":
		return _kiba_change_action(owner, buff)
	return {}

static func _kiba_change_action(owner: BattleCharacter, buff: int) -> Dictionary:
	if buff != 17:
		return {}
	owner._set_slot("idle", "skill10")
	owner._set_slot("walk", "skill11")
	owner._set_slot("nattack", "skill12")
	owner.is_armored = false
	if owner._hp_bar != null:
		owner._hp_bar.position.y = -65.0
	owner._skill_change_buff = 0
	return {"auto_resume": false}

static func hero_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if owner == null:
		return 0
	if owner.main_target == null and owner.unit_name != "Hidan":
		return 0
	match owner.unit_name:
		"Naruto":
			return _naruto_priority(owner, sp, delta, 0)
		"SageNaruto":
			return _naruto_priority(owner, sp, delta, 1)
		"RikudoNaruto":
			return _naruto_priority(owner, sp, delta, 2)
		"Neji":
			return _neji_priority(owner, sp, delta)
		"Shikamaru":
			return _shikamaru_priority(owner, sp, delta)
		"Choji":
			return _choji_priority(owner, sp, delta)
		"Sakura":
			return _sakura_priority(owner, sp, delta)
		"Tenten":
			return _tenten_priority(owner, sp, delta)
		"Hinata":
			return _hinata_priority(owner, sp, delta)
		"Kiba":
			return _kiba_priority(owner, sp, delta)
		"Shino":
			return _shino_priority(owner, sp, delta)
		"Ino":
			return _ino_priority(owner, sp, delta)
		"Gaara":
			return _gaara_priority(owner, sp, delta)
		"Asuma":
			return _asuma_priority(owner, sp, delta)
		"Sai":
			return _sai_priority(owner, sp, delta)
		"Sasuke":
			return _sasuke_priority(owner, sp, delta)
		"ImmortalSasuke":
			return _immortal_sasuke_priority(owner, sp, delta)
		"Karin":
			return _karin_priority(owner, sp, delta)
		"Konan":
			return _konan_priority(owner, sp, delta)
		"Deidara":
			return _deidara_priority(owner, sp, delta)
		"Hiruzen":
			return _hiruzen_priority(owner, sp, delta)
		"Itachi":
			return _itachi_priority(owner, sp, delta)
		"Jugo":
			return _jugo_priority(owner, sp, delta)
		"Orochimaru":
			return _orochimaru_priority(owner, sp, delta)
		"Pain":
			return _pain_priority(owner, sp, delta)
		"Nagato":
			return _nagato_priority(owner, sp, delta)
		"Suigetsu":
			return _suigetsu_priority(owner, sp, delta)
		"Tobi":
			return _tobi_priority(owner, sp, delta)
		"Tobirama":
			return _tobirama_priority(owner, sp, delta)
		"Tsunade":
			return _tsunade_priority(owner, sp, delta)
		"Minato":
			return _minato_priority(owner, sp, delta)
		"Kakuzu":
			return _kakuzu_priority(owner, sp, delta)
		"Hidan":
			return _hidan_priority(owner, sp, delta)
		"Lee":
			return _lee_priority(owner, sp, delta, false)
		"RockLee":
			return _lee_priority(owner, sp, delta, true)
		"Jiraiya":
			return _jiraiya_priority(owner, sp, delta, false)
		"SageJiraiya":
			return _jiraiya_priority(owner, sp, delta, true)
		"Kankuro":
			return _kankuro_priority(owner, sp, delta)
		"Chiyo":
			return _chiyo_priority(owner, sp, delta)
		"Kimimaro":
			return _kimimaro_priority(owner, sp, delta)
		"Kisame":
			return _kisame_priority(owner, sp, delta)
		"Kakashi":
			return _kakashi_priority(owner, sp, delta)
	return 0

static func hero_fallback(owner: BattleCharacter, delta: float) -> int:
	if owner == null:
		return 0
	match owner.unit_name:
		"Naruto":
			return _naruto_frog_tower(owner, delta, 0)
		"SageNaruto":
			return _naruto_frog_tower(owner, delta, 1)
		"RikudoNaruto":
			return _naruto_frog_tower(owner, delta, 2)
		"Neji":
			return _neji_frog_tower(owner, delta)
		"Shikamaru":
			return _shikamaru_frog_tower(owner, delta)
		"Choji":
			return _choji_frog_tower(owner, delta)
		"Sakura":
			return _sakura_frog_tower(owner, delta)
		"Tenten":
			return _tenten_frog_tower(owner, delta)
		"Hinata":
			return _frog_tower_common(owner, delta, "hinata")
		"Kiba":
			return _frog_tower_common(owner, delta, "kiba")
		"Shino":
			return _frog_tower_common(owner, delta, "shino")
		"Ino":
			return _ino_frog_tower(owner, delta)
		"Gaara":
			return _frog_tower_common(owner, delta, "gaara")
		"Asuma":
			return _frog_tower_common(owner, delta, "asuma")
		"Sai":
			return _frog_tower_common(owner, delta, "sai")
		"Sasuke":
			return _frog_tower_common(owner, delta, "sasuke")
		"ImmortalSasuke":
			return _frog_tower_common(owner, delta, "immortal")
		"Karin":
			return _frog_tower_common(owner, delta, "karin")
		"Konan":
			return _konan_frog_tower(owner, delta)
		"Deidara":
			return _deidara_frog_tower(owner, delta)
		"Hiruzen":
			return _frog_tower_common(owner, delta, "hiruzen")
		"Itachi":
			return _frog_tower_common(owner, delta, "itachi")
		"Jugo":
			return _frog_tower_common(owner, delta, "jugo")
		"Orochimaru":
			return _frog_tower_common(owner, delta, "orochimaru")
		"Pain":
			return _frog_tower_common(owner, delta, "pain")
		"Nagato":
			return _frog_tower_common(owner, delta, "nagato")
		"Suigetsu":
			return _frog_tower_common(owner, delta, "suigetsu")
		"Tobi":
			return _frog_tower_common(owner, delta, "tobi")
		"Tobirama":
			return _frog_tower_common(owner, delta, "tobirama")
		"Tsunade":
			return _frog_tower_common(owner, delta, "tsunade")
		"Minato":
			return _minato_frog_tower(owner, delta)
		"Kakuzu":
			return _kakuzu_frog_tower(owner, delta)
		"Hidan":
			return _hidan_frog_tower(owner, delta)
		"Kakashi":
			return _kakashi_frog_tower(owner, delta)
	return 0

static func guardian_perform(owner: BattleCharacter, delta: float) -> void:
	if owner == null:
		return
	var target := _guardian_find_target(owner)
	owner.main_target = target
	if target == null:
		var home := owner.spawn_point - owner.global_position
		if absf(home.x) > 32.0 or absf(home.y) > 32.0:
			owner._move_towards(home.normalized(), delta)
		elif owner.state != BattleCharacter.St.IDLE:
			owner._play_loop(owner.idle_action)
		return
	var sp := target.global_position - owner.global_position
	if absf(sp.x) > 128.0 or absf(sp.y) > 16.0:
		owner._move_towards(sp.normalized(), delta)
		return
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._move_towards(sp.normalized(), delta)
		return
	if not owner.is_free():
		return
	owner._set_facing(1 if sp.x > 0.0 else -1)
	var low_hp := float(owner.hp) / maxf(1.0, float(owner.max_hp)) < 0.5
	if owner._can[1] and owner._skill_change_buff == 0 and (low_hp or _guardian_tower_pressured(owner)):
		owner.cast_skill(1)
	elif owner._can[2] and owner._skill_change_buff != 0:
		owner.cast_skill(2)
	else:
		owner.start_attack(0)

static func _guardian_find_target(owner: BattleCharacter) -> BattleCharacter:
	var right_side := owner.team == 2
	var zone_x := 81.0 * 32.0 if right_side else 14.0 * 32.0
	var frog := _guardian_nearest(owner, ["Frog"], zone_x, right_side)
	if frog != null:
		return frog
	return _guardian_nearest(owner, ["Hero", "Clone", "Mon"], zone_x, right_side)

static func _guardian_nearest(owner: BattleCharacter, roles: Array, zone_x: float, right_side: bool) -> BattleCharacter:
	var best: BattleCharacter = null
	var best_d := INF
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == owner or c.is_dead or not c.is_shown or c.is_invincible:
			continue
		if c.team == owner.team or not (c.role in roles):
			continue
		var in_zone := c.global_position.x >= zone_x if right_side else c.global_position.x <= zone_x
		if not in_zone:
			continue
		var d := owner.global_position.distance_squared_to(c.global_position)
		if d < best_d:
			best_d = d
			best = c
	return best

static func _guardian_tower_pressured(owner: BattleCharacter) -> bool:
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c.is_dead or c.team != owner.team or c.role != "Tower":
			continue
		if c.name.ends_with("Center") and float(c.hp) / maxf(1.0, float(c.max_hp)) < 0.5:
			return true
	return false

static func ougi2_target_ok(owner: BattleCharacter, target: BattleCharacter) -> bool:
	if owner == null or target == null:
		return true
	if owner.unit_name == "Hiruzen":
		return target.hp < 10000 and not target.can_gear06
	return true

const AUTO_OUGI2 := ["Kakuzu"]

static func ougi2_is_auto(unit_name: String) -> bool:
	return unit_name in AUTO_OUGI2

static func skill_locked(owner: BattleCharacter, idx: int, is_ougi: bool) -> bool:
	if owner == null:
		return false
	if owner.unit_name in ["Lee", "RockLee"]:
		if is_ougi:
			if idx == 1:
				return owner.hachimon < 1
			if idx == 2:
				return owner.hachimon < 3
		elif idx == 3:
			return owner.hachimon < 3
	elif owner.unit_name == "Kakuzu":
		if is_ougi and idx == 1:
			var masks := 0
			for mo in owner.monster_array:
				if mo != null and not mo.is_dead \
						and mo.unit_name in ["MaskRaiton", "MaskFuton", "MaskKaton"]:
					masks += 1
			return owner.hearts <= 0 or masks >= 3
		if is_ougi and idx == 2:
			return true
	elif owner.unit_name == "Kankuro":
		if is_ougi:
			return owner._has_mon("Sanshouuo") if idx == 1 else owner._has_mon("Saso")
		if owner._skill_change_buff != 0:
			return idx == 1
		return idx == 2
	elif owner.unit_name == "Nagato":
		if is_ougi and idx == 2:
			return owner._has_mon("NarakaPath")
	elif owner.unit_name == "Chiyo":
		if is_ougi:
			return false
		if owner._skill_change_buff != 0:
			return idx == 1 or (idx == 2 and _chiyo_puppet_holding(owner))
		return idx == 2 or idx == 3
	elif owner.unit_name == "Kiba":
		if is_ougi:
			return false
		if owner.is_armored:
			return idx == 2 or idx == 3
		return idx == 1
	elif owner.unit_name == "Hidan":
		if is_ougi:
			return false
		if owner._skill_change_buff != 0:
			return true
		if idx == 1:
			return _hidan_has_mark(owner)
		return false
	return false

static func _hidan_has_mark(owner: BattleCharacter) -> bool:
	for mo in owner.monster_array:
		if mo != null and is_instance_valid(mo) and not mo.is_dead and mo.unit_name == "CircleMark":
			return true
	return false

static func on_accept_attack(owner: BattleCharacter, _attacker: BattleCharacter) -> bool:
	if owner == null:
		return true
	if owner.unit_name == "Tobi":
		if owner._skill_change_buff != 0 and owner.state in [
				BattleCharacter.St.IDLE, BattleCharacter.St.WALK, BattleCharacter.St.NATTACK]:
			owner.modulate.a = 150.0 / 255.0
			owner._phase_t = 0.2
			return false
	return true

static func damage_reduction(owner: BattleCharacter) -> float:
	if owner == null:
		return 0.0
	var extra := 0.0
	if owner.unit_name == "Kakuzu":
		if owner._skill_change_buff != 0:
			extra += 0.25
	elif owner.unit_name == "Chiyo":
		for mo in owner.monster_array:
			if mo == null or mo.is_dead:
				continue
			var idle_parents: bool = mo.unit_name == "Parents" and mo._skill_change_buff == 0 and mo.state != BattleCharacter.St.SATTACK
			if idle_parents:
				if mo.global_position.x - owner.global_position.x <= 48.0:
					extra += 0.25
					break
	return extra

static func hurt_immune(owner: BattleCharacter) -> bool:
	if owner == null:
		return false
	if owner.role != "Hero" and owner.role != "Clone":
		return false
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var hero := node as BattleCharacter
		if hero == null or hero.is_dead or hero.team != owner.team:
			continue
		if hero.unit_name == "Chiyo" and hero._buff_start_time > 0.0:
			if absf(hero.global_position.x - owner.global_position.x) <= BattleCharacter.ATTACK_RANGE:
				return true
	if owner.unit_name == "Chiyo":
		for mo in owner.monster_array:
			if mo == null or mo.is_dead:
				continue
			var idle_parents: bool = mo.unit_name == "Parents" and mo._skill_change_buff == 0 and mo.state != BattleCharacter.St.SATTACK
			if idle_parents:
				if mo.global_position.x - owner.global_position.x <= 48.0:
					return true
	return false

static func on_c_hit(owner: BattleCharacter, attacker: BattleCharacter) -> void:
	if owner == null or attacker == null:
		return
	if owner.role != "Hero" and owner.role != "Clone":
		return
	var st := owner.sticker
	if st == null or st.is_dead:
		return
	if attacker.unit_name == "Kakuzu":
		if st.unit_name == "Kakuzu" and st.hearts <= 4:
			_gain_heart(attacker)
	elif attacker.unit_name == "Nagato":
		if st.unit_name == "Nagato" and st.hearts <= 2:
			_gain_heart(attacker)

static func on_kill(victim: BattleCharacter, slayer: BattleCharacter) -> void:
	if victim == null or slayer == null or slayer.is_dead:
		return
	if victim.role != "Hero":
		return
	if slayer.unit_name == "Kakuzu" and slayer.hearts <= 4:
		_gain_heart(slayer)

static func on_lethal(owner: BattleCharacter) -> bool:
	if owner == null or owner.unit_name != "Kakuzu":
		return false
	if not owner._ougi2_game_enabled():
		return false
	if not owner.ougi2_unlocked:
		return false
	if owner.hearts <= 0:
		return false
	if owner.state == BattleCharacter.St.O2ATTACK:
		return false
	if owner.is_invincible:
		return false
	owner.is_sticking = false
	if owner.state in [BattleCharacter.St.FLOAT, BattleCharacter.St.AIRHURT]:
		owner.global_position.y = owner.origin_y
		owner.origin_y = 0.0
	owner.hearts -= 1
	owner.set_hp(1)
	owner.state = BattleCharacter.St.IDLE
	owner.cast_ougi(2, true)
	return true

static func on_mon_dealloc(master: BattleCharacter, monster: BattleCharacter) -> void:
	if master == null or monster == null:
		return
	if monster.unit_name == "Parents":
		if master.unit_name == "Chiyo":
			master.resume_action()
	elif monster.unit_name == "Karasu":
		if master.unit_name == "Kankuro":
			master.resume_action()
	elif monster.unit_name == "Kage":
		master._summon_lock_release()
	elif monster.unit_name == "Akamaru" and master.unit_name == "Kiba":
		master.resume_action()
		master._ca_timer = 0.0
		master._set_slot("idle", "Idle")
		master._set_slot("walk", "Walk")
		master._set_slot("nattack", "nAttack")
		master.is_armored = true
		if master._hp_bar != null:
			master._hp_bar.position.y = -master.body_h - 14.0
		master._skill_change_buff = 0
	elif monster.unit_name == "HiraishinMark" and master.unit_name == "Minato":
		master.resume_action()
		master._can[1] = false
		master._cd[1] = master._cd_max[1]
		for mo in master.monster_array.duplicate():
			if mo != null and is_instance_valid(mo) and not mo.is_dead \
					and mo.unit_name == "HiraishinMark":
				mo._die()
	elif monster.unit_name == "HiraishinKunai" and master.unit_name == "Minato" \
			and not master.is_dead:
		if master.state == BattleCharacter.St.SATTACK:
			master.state = BattleCharacter.St.NATTACK
			master.mark_point = Vector2(
				monster.global_position.x, monster._bullet_ground_y)
			master._minato_rasengan_begin()
			master._can[2] = true
			master._cd[2] = 0.0
			master.cast_skill(2)

static func on_change_action(owner: BattleCharacter) -> void:
	if owner == null:
		return
	if owner.unit_name == "Tobi" or owner.unit_name == "Kakashi" \
			or (owner.unit_name in ["Sasuke", "ImmortalSasuke"] and owner._skill_change_buff == 17):
		_reveal_invisible(owner)
	if owner.unit_name == "Kiba" and owner._skill_change_buff == 18:
		for mo in owner.monster_array:
			if mo != null and not mo.is_dead and mo.unit_name == "Akamaru":
				mo.cast_skill(2)

static func _reveal_invisible(owner: BattleCharacter) -> void:
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var hero := node as BattleCharacter
		if hero == null or hero.team == owner.team or hero.is_dead:
			continue
		if absf(hero.global_position.x - owner.global_position.x) >= BattleCharacter.ATTACK_RANGE:
			continue
		if not hero.is_shown:
			hero._invis_t = 0.0
			hero._set_visible(true)

static func on_resume(owner: BattleCharacter, buff: int) -> void:
	if owner == null:
		return
	if owner.unit_name == "ImmortalSasuke" and buff == 18:
		for mo in owner.monster_array:
			if mo != null and is_instance_valid(mo):
				mo.queue_free()
		owner.monster_array.clear()
	if owner.unit_name == "Itachi" and buff == 17:
		for mo in owner.monster_array:
			if mo != null and is_instance_valid(mo):
				mo.queue_free()
		owner.monster_array.clear()
	if owner.unit_name == "Hidan" and buff == 18:
		owner._cleanup_monsters()

static func _gain_heart(hero: BattleCharacter) -> void:
	hero.hearts += 1

static func _hidan_counter(owner: BattleCharacter, attacker: BattleCharacter, bullet: bool) -> bool:
	if owner._skill_change_buff <= 0:
		return true
	if not _hidan_ready(owner):
		return true
	if not bullet and attacker.is_guardian():
		return true
	var atk_type := str(attacker._cur_atk.type)
	var value := int(attacker._cur_atk.value)
	if attacker.master_unit != null:
		if not attacker.master_unit.is_dead:
			attacker.master_unit.apply_damage(owner, value, atk_type)
	elif not bullet and not attacker.is_dead:
		attacker.apply_damage(owner, value, atk_type)
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var hero := node as BattleCharacter
		if hero == null or hero.is_dead or hero.team == owner.team:
			continue
		if hero.role != "Hero" and hero.role != "Clone":
			continue
		hero.apply_damage(owner, int(value / 2.0), atk_type)
	return false

static func _hidan_ready(owner: BattleCharacter) -> bool:
	for mo in owner.monster_array:
		if mo == null or mo.is_dead or mo.unit_name != "CircleMark":
			continue
		var d: Vector2 = mo.global_position - owner.global_position
		if absf(d.x) < 40.0 and absf(d.y) < 15.0:
			return true
	return false

static func on_counter(owner: BattleCharacter) -> void:
	if owner == null:
		return
	if owner.unit_name != "Hidan":
		return
	for mo in owner.monster_array.duplicate():
		if mo != null and is_instance_valid(mo) and mo.unit_name == "CircleMark":
			mo.despawn()
	if owner._skill_change_buff != 0:
		owner._ca_timer = 0.01

static func _shikamaru_trap(owner: BattleCharacter, trap_name: String) -> bool:
	if trap_name != "KageBom":
		return false
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var hero := node as BattleCharacter
		if hero == null or hero.is_dead or hero.team == owner.team:
			continue
		if hero.role != "Hero" and hero.role != "Clone":
			continue
		if not hero.is_shown or hero.is_sticking:
			continue
		if absf(hero.global_position.x - owner.global_position.x) > BattleCharacter.ATTACK_RANGE:
			continue
		var trap: BattleCharacter = owner.spawn_mon_at("KageBom", hero.global_position)
		if trap != null:
			trap.start_attack(0)
	return true

static func _karin_trap(owner: BattleCharacter, trap_name: String) -> bool:
	if trap_name != "Kusuri":
		return false
	var f: int = owner.facing
	var base: Vector2 = owner.global_position
	var offsets := [
		Vector2(24.0 if f > 0 else -24.0, 24.0),
		Vector2(-24.0 if f > 0 else 24.0, 24.0),
		Vector2(0.0, -24.0),
	]
	for off in offsets:
		var trap: BattleCharacter = owner.spawn_trap_at("Kusuri", base + off, "Mon")
		if trap != null:
			trap.is_invincible = true
			trap.start_attack(0)
	return true

static func _amaterasu_field(trap: BattleCharacter, life: float) -> void:
	if trap == null:
		return
	trap._bullet_life = life
	trap._bullet_hit_once = false
	trap._bullet_tick_interval = 0.3
	trap._bullet_tick_t = 0.0
	trap._cur_hit = "a_hit"
	trap._cur_atk = trap.n_attack.duplicate()
	trap._play_loop("nAttack")

static func _itachi_trap(owner: BattleCharacter, trap_name: String) -> bool:
	if trap_name != "Amaterasu":
		return false
	_reveal_invisible(owner)
	var sign_x := 1.0 if owner.facing > 0 else -1.0
	var base: Vector2 = owner.global_position
	var offsets := [
		Vector2(112.0, -48.0), Vector2(112.0, -24.0), Vector2(112.0, 0.0),
		Vector2(80.0, -32.0), Vector2(80.0, -8.0),
		Vector2(48.0, -22.0),
	]
	for off in offsets:
		var trap: BattleCharacter = owner.spawn_trap_at(
			"Amaterasu", base + Vector2(sign_x * off.x, off.y))
		_amaterasu_field(trap, 2.5)
	return true

static func _immortal_sasuke_trap(owner: BattleCharacter, trap_name: String) -> bool:
	if trap_name != "Amaterasu":
		return false
	_reveal_invisible(owner)
	var base: Vector2 = owner.global_position
	var target: BattleCharacter = owner.main_target
	if target != null and is_instance_valid(target) and not target.is_dead:
		base = target.global_position
	var offsets := [
		Vector2(0.0, -32.0),
		Vector2(-60.0, 0.0), Vector2(0.0, 0.0), Vector2(60.0, 0.0),
		Vector2(0.0, 32.0),
	]
	for off in offsets:
		var trap: BattleCharacter = owner.spawn_trap_at("Amaterasu", base + off)
		_amaterasu_field(trap, 4.0)
	return true

static func _hachimon_up(owner: BattleCharacter) -> Dictionary:
	if owner.hachimon >= 5:
		return {"auto_resume": false}
	owner.hachimon += 1
	owner._sync_bamen_avatar()
	if owner.hachimon == 3:
		if owner.unit_name == "Lee":
			owner.transform_form()
		if owner._buff_aura == null or not is_instance_valid(owner._buff_aura):
			owner._attach_buff_aura("bmBuff")
	else:
		owner._reapply_level()
	return {"auto_resume": false}

static func _hachimon_death(owner: BattleCharacter) -> void:
	if owner.hachimon <= 0:
		return
	var was: int = owner.hachimon
	owner.hachimon -= 1
	if was == 3 and owner.unit_name == "RockLee":
		owner.transform_form(false)
	else:
		owner._reapply_level()
	owner._sync_bamen_avatar()
	if owner.hachimon < 3:
		owner._remove_buff_aura()

static func _apply_hachimon_stats(owner: BattleCharacter) -> void:
	var lv: int = owner.hachimon
	owner.walk_speed = owner._base_walk_speed
	owner.walk_action = "Walk"
	if lv <= 0:
		return
	var na := 0
	if lv >= 1:
		na += 30
	if lv >= 5:
		na += 60
	owner.n_attack.value = int(owner.n_attack.value) + na
	var s2 := 0
	if lv >= 2:
		s2 += 100
	if lv >= 4:
		s2 += 100
	if lv >= 5:
		s2 += 100
	if owner.skills.has(2):
		owner.skills[2].value = int(owner.skills[2].value) + s2
	var s3 := 0
	if lv >= 4:
		s3 += 100
	if lv >= 5:
		s3 += 100
	if owner.skills.has(3):
		owner.skills[3].value = int(owner.skills[3].value) + s3
	if lv >= 5:
		owner.walk_speed = 320.0
		owner.walk_action = "skill10"

static func _jiraiya_priority(owner: BattleCharacter, sp: Vector2, delta: float, sage: bool) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense

	if sage:
		if owner._can[2] and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(2)
			return 1
	elif owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled():
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	elif owner._can[2] and tdef < 5000:
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1

	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1

	if ax < 128.0:
		if sage:
			if ax > 96.0 or ay > 32.0:
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
				return 1
			if (ax > 32.0 or ay > 32.0) and not owner._can_ougi2:
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
				return 1
		elif ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_ougi(2)
			return 1
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_ougi(1)
			return 1
		if owner._can[3] and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(3)
			return 1
		if owner._can[1] and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(1)
			return 1
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _naruto_priority(owner: BattleCharacter, sp: Vector2, delta: float, form: int) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	var ougi2_ok := owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled()

	if ougi2_ok and not armored:
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[2] and not armored:
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if form == 2:
		if owner._can[3] and not armored and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(3)
			return 1
		if owner._can[1] and not armored and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(1)
			return 1

	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not armored and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1

	if form == 2:
		if owner.can_gear03:
			owner.use_gear(3)
			return 2
		if ax < 128.0:
			if ax > 32.0 or ay > 32.0:
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
				return 1
			if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
				owner._face_towards(sp)
				owner.cast_ougi(1)
				return 1
			owner._face_towards(sp)
			owner.start_attack(0)
			return 1
		return 2

	if ax < 128.0:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if form == 0:
			if ax < 32.0 and (owner._can[1] or owner._can_ougi1 or owner._can[3]):
				owner._step_back(delta)
				return 1
		elif ax < 32.0 and owner._can[1]:
			owner._step_back(delta)
			return 1
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
			owner._face_towards(sp)
			owner.cast_ougi(1)
			return 1
		if owner.can_gear03:
			owner.use_gear(3)
			return 1
		if form == 0 and owner._can[3] and not armored and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(3)
			return 1
		if owner._can[1] and not armored and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(1)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _naruto_frog_tower(owner: BattleCharacter, delta: float, form: int) -> int:
	if owner.main_target == null:
		return 0
	var sp := owner._distance_to_target()
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if owner.is_free():
		owner._face_towards(sp)
		if form == 2:
			if owner._can[1] and not owner.is_armored and owner.main_target.role == "Frog":
				owner.cast_skill(1)
			elif owner._can[2] and not owner.is_armored:
				owner.cast_skill(2)
			else:
				owner.start_attack(0)
		elif owner._can[2] and not owner.is_armored:
			owner.cast_skill(2)
		else:
			owner.start_attack(0)
	return 1

static func _neji_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if ax >= 128.0 and not owner.can_gear00:
		return 2
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored and tgt.state != BattleCharacter.St.KNOCKDOWN \
			and not tgt.is_sticking:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[1]:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can[3] and tdef < 5000 and owner.is_armored:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2] and tdef < 5000:
			owner.cast_skill(2)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _neji_frog_tower(owner: BattleCharacter, delta: float) -> int:
	return _frog_tower_common(owner, delta, "neji")

static func _shikamaru_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored and not tgt.is_sticking:
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[2] and tdef < 5000:
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner.level >= 2 and owner._can[1]:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can[3] and tdef < 5000 and not tgt.is_armored and not tgt.is_sticking:
		if ax > 156.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax < 32.0:
			owner._step_back(delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _shikamaru_frog_tower(owner: BattleCharacter, delta: float) -> int:
	return _frog_tower_common(owner, delta, "shikamaru")

static func _choji_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can[1] and not armored:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can[3] and tdef < 5000 and not armored:
		if ax > 96.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled and not armored:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
			owner.cast_ougi(1)
		elif owner._can[2] and tdef < 5000 and not armored and owner._buff_skill_up != 0:
			owner.cast_skill(2)
		elif owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
				and tdef < 5000 and not armored:
			owner.cast_ougi(2)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _choji_frog_tower(owner: BattleCharacter, delta: float) -> int:
	return _frog_tower_common(owner, delta, "choji")

static func _sakura_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	if not (owner.battle_condition >= 0 or owner._can_ougi1 or owner._can_ougi2):
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var buffed := owner._skill_change_buff != 0
	var hp_pct := float(owner.hp) / maxf(1.0, float(owner.max_hp))
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and not buffed and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not buffed:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if hp_pct < 0.9 and owner._can[1]:
		owner.cast_skill(1)
		return 1
	if ax < 128.0:
		if (ax > 64.0 or ay > 32.0) and (not owner._can[2] or tdef < 5000):
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2] and not buffed and tdef < 5000:
			owner.cast_skill(2)
		elif owner._can[3] and not buffed and hp_pct > 0.5:
			owner.cast_skill(3)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _sakura_frog_tower(owner: BattleCharacter, delta: float) -> int:
	return _frog_tower_common(owner, delta, "sakura")

static func _tenten_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var buffed := owner._skill_change_buff != 0
	if owner._can[1]:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not buffed:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and not tgt.is_armored \
			and tdef < 5000 and not buffed:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not buffed and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if (ax > 96.0 or ay > 16.0) and not buffed:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner._can[2] and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(2)
			return 1
		if owner._can[3] and tdef < 5000:
			owner._face_towards(sp)
			owner.cast_skill(3)
			return 1
		if (ax > 32.0 or ay > 32.0) and not buffed:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _tenten_frog_tower(owner: BattleCharacter, delta: float) -> int:
	return _frog_tower_common(owner, delta, "tenten")

static func _hinata_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[1]:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if (owner._can[2] or owner._can[3]) and tdef < 5000 and owner._buff_skill_up != 0:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2]:
			owner.cast_skill(2)
		else:
			owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _kiba_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	if not (owner.battle_condition >= 0 or owner._can_ougi1 or owner._can_ougi2):
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var powerup := owner._skill_change_buff == 18
	var hp_pct := float(owner.hp) / maxf(1.0, float(owner.max_hp))
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and not powerup and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 32.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not powerup:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[1] and owner.is_armored:
		owner.cast_skill(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[3] and not powerup and not owner.is_armored and hp_pct > 0.5:
			owner.cast_skill(3)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _shino_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 64.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 64.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[2] and tdef < 5000:
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner._can[3] and tdef < 5000:
		if ax > 64.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		elif owner._skill_change_buff != 0:
			owner._face_towards(sp)
			owner.start_attack(0)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[1]:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if ax < 128.0:
		if owner.max_hp - owner.hp >= 3000 and owner.coin >= 50 \
				and not owner.is_healing and owner._can_item:
			owner.use_item()
		if (ax > 32.0 or ay > 32.0) and owner._skill_change_buff == 0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _ino_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if owner._skill_change_buff != 0:
		return 1
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner.max_hp - owner.hp >= 3000 and owner.coin >= 50 \
			and not owner.is_healing and owner._can_item and owner.is_armored:
		owner.use_item()
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled():
		if ax > 96.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if tdef < 5000 and (owner._can[3] or owner._can[2]):
		if ax > 96.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2]:
			owner.cast_skill(2)
		else:
			owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
			owner.cast_ougi(1)
		elif owner._can[1]:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _gaara_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and not armored and tdef < 5000:
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[3] and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can[2] and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled and not armored:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[1] and not armored:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _asuma_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[3] and tdef < 5000:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can[2] and tdef < 5000:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 32.0 or ay > 32.0) and not owner._can[2]:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
				and tdef < 5000 and not tgt.is_armored:
			owner.cast_ougi(2)
		elif owner._can[1] and tdef < 5000:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _sai_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and not armored and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 48.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[3] and tdef < 5000 and not armored:
		if ax > 64.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can[2] and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
			return 1
		if owner._skill_change_buff != 0 and not armored:
			owner._face_towards(sp)
			owner.start_attack(0)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[1] and not armored:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if ax < 128.0:
		if (ax > 8.0 or ay > 8.0) and armored:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 32.0 or ay > 32.0) and not owner._can[1] and owner._skill_change_buff == 0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if not armored:
			owner._face_towards(sp)
			owner.start_attack(0)
		return 1
	return 2

static func _sasuke_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() and not armored:
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not armored and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[3] and not owner.is_taunt and not armored:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if ax < 128.0:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 32.0 or ay > 32.0) and not owner._can[1] and not owner._can[2]:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
			if ax > 32.0 or ay > 32.0:
				owner._move_towards(sp.normalized(), delta)
				return 1
			owner.cast_ougi(1)
		elif owner._can[2] and not armored and tdef < 5000:
			owner.cast_skill(2)
		elif owner._can[1] and not armored and tdef < 5000:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _immortal_sasuke_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() and not armored:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not armored and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[3] and not armored and not owner.is_taunt:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if ax < 128.0 or armored:
		if ax > 196.0 or ay > 64.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 96.0 or ay > 32.0) and not armored:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 32.0 or ay > 32.0) and not owner._can[1] and not owner._can[2]:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2] and not armored and tdef < 5000:
			owner.cast_skill(2)
		elif owner._can[1] and not armored and tdef < 5000:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _karin_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var hp_pct := float(owner.hp) / maxf(1.0, float(owner.max_hp))
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 96.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if hp_pct < 0.9 and owner._can_ougi1 and not owner.is_controlled \
			and owner._buff_start_time <= 0.0 and not owner.is_healing:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[3] and tdef < 5000:
		if ax > 128.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2]:
			owner.cast_skill(2)
		elif owner._can[1]:
			owner.cast_skill(1)
		elif ax > 32.0 or ay > 32.0:
			owner._move_towards(sp.normalized(), delta)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _konan_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can[1] and not armored:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking and not armored:
		if ax > 48.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if tdef < 5000 and not owner.is_shown and not armored \
			and (owner._can[3] or owner._can[2]) \
			and tgt.state != BattleCharacter.St.KNOCKDOWN:
		if ax > 128.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax < 96.0:
			owner._step_back(delta)
			return 1
		owner._face_towards(sp)
		if owner._can[3]:
			owner.cast_skill(3)
		else:
			owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if (ax > 8.0 or ay > 8.0) and armored:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax < 32.0 and not armored:
			owner._step_back(delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
			owner.cast_ougi(1)
		elif owner._can[2] and not armored and tdef < 5000:
			owner.cast_skill(2)
		else:
			if owner.can_gear03:
				owner.use_gear(3)
			if not armored:
				owner.start_attack(0)
		return 1
	return 2

static func _konan_frog_tower(owner: BattleCharacter, delta: float) -> int:
	if owner.main_target == null:
		return 0
	var sp := owner._distance_to_target()
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	if (ax > 8.0 or ay > 8.0) and owner.is_armored:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if ax > 32.0 or ay > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if owner.is_free():
		owner._face_towards(sp)
		if owner.can_gear03:
			owner.use_gear(3)
		var tgt: BattleCharacter = owner.main_target
		if owner._can_ougi1 and not owner.is_controlled and not owner.is_armored \
				and tgt.role == "Frog" and owner.is_base_danger:
			owner.cast_ougi(1)
		elif owner._can[2] and not owner.is_armored and tgt.role == "Frog" and owner.is_base_danger:
			owner.cast_skill(2)
		elif not owner.is_armored:
			owner.start_attack(0)
	return 1

static func _deidara_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		return 2
	if not (owner.battle_condition >= 0 or owner._can[3] or owner._can_ougi1 or owner.is_armored):
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not armored:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[3] and tdef < 5000 and not armored:
		if ax > 64.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can[2] and not armored:
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
			return 1
		if owner._skill_change_buff != 0 and not armored:
			owner._face_towards(sp)
			owner.start_attack(0)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[1] and not armored:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if ax < 128.0:
		if (ax > 8.0 or ay > 8.0) and armored:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 32.0 or ay > 32.0) and not owner._can[1] and owner._skill_change_buff == 0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if not armored:
			owner._face_towards(sp)
			owner.start_attack(0)
		return 1
	return 2

static func _deidara_frog_tower(owner: BattleCharacter, delta: float) -> int:
	if owner.main_target == null:
		return 0
	var sp := owner._distance_to_target()
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if owner.is_free():
		owner._face_towards(sp)
		var tgt: BattleCharacter = owner.main_target
		if tgt.role == "Tower" and owner._can_ougi2 and not owner.is_controlled \
				and owner._ougi2_game_enabled() and not owner.is_armored and owner.is_base_danger:
			owner.cast_ougi(2)
		elif owner._can[1] and not owner.is_armored and tgt.role == "Tower":
			owner.cast_skill(1)
		elif owner._can[2] and not owner.is_armored:
			owner.cast_skill(2)
		elif not owner.is_armored:
			owner.start_attack(0)
	return 1

static func _hiruzen_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and not armored and tgt.hp < 10000 and not tgt.can_gear06:
		if ax < 32.0:
			owner._step_back(delta)
			return 1
		if ax > 96.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[3] and tdef < 5000 and not armored and owner._skill_change_buff == 0:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner._can[1] and tdef < 5000 and not armored:
			if ax > 32.0 or ay > 32.0:
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
				return 1
			owner._face_towards(sp)
			owner.cast_skill(1)
		elif owner._can[2] and tdef < 5000 and not armored:
			if ax < 32.0:
				owner._step_back(delta)
				return 1
			owner._face_towards(sp)
			owner.cast_skill(2)
		else:
			if ax > 32.0 or ay > 32.0:
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
				return 1
			owner._face_towards(sp)
			owner.start_attack(0)
		return 1
	return 2

static func _itachi_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() and not armored:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking and not armored:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not armored and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0 or armored:
		if ax > 196.0 or ay > 64.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 56.0 or ay > 32.0) and not armored:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[3] and not armored and tdef < 5000:
			owner.cast_skill(3)
		elif owner._can[2] and not armored and tdef < 5000:
			owner.cast_skill(2)
		elif owner._can[1] and not armored and tdef < 5000:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _jugo_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var buffed := owner._skill_change_buff != 0
	if owner._can[3] and tdef < 5000 and not buffed:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
				and not buffed and tdef < 5000 and not tgt.is_armored \
				and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
			if ax > 32.0 or ay > 32.0:
				owner._move_towards(sp.normalized(), delta)
				return 1
			owner.cast_ougi(2)
		elif owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not buffed:
			if ax > 32.0 or ay > 32.0:
				owner._move_towards(sp.normalized(), delta)
				return 1
			owner.cast_ougi(1)
		elif owner._can[2] and tdef < 5000 and not buffed:
			owner.cast_skill(2)
		elif owner._can[1] and tdef < 5000 and not buffed:
			owner.cast_skill(1)
		elif ax > 48.0 or ay > 32.0:
			owner._move_towards(sp.normalized(), delta)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _orochimaru_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var hp_pct := float(owner.hp) / maxf(1.0, float(owner.max_hp))
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled():
		if ax > 128.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[2] and tdef < 5000:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner._can[3] and tdef < 5000:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can[1] and tdef < 5000:
		if ax > 96.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi1 and not owner.is_controlled and hp_pct < 0.9 and tdef < 5000:
			owner.cast_ougi(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _pain_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled():
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[1]:
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 196.0 or ay > 64.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if (owner._can[2] or owner._can[3]) and tdef < 5000 and owner._buff_skill_up != 0:
		if ax > 128.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2]:
			owner.cast_skill(2)
		else:
			owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _nagato_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner._can[1] and owner._buff_start_time <= 0.0:
		var vp := owner.get_viewport().get_visible_rect().size
		var count := 0
		for node in owner.get_tree().get_nodes_in_group("characters"):
			var h := node as BattleCharacter
			if h == null or h.team != owner.team or h.role != "Hero" or h.state != BattleCharacter.St.DEAD:
				continue
			var d := h.global_position - owner.global_position
			if absf(d.x) == vp.x or absf(d.y) == vp.y:
				count += 1
		if count >= 1:
			owner._face_towards(sp)
			owner.cast_skill(1)
			return 1
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled():
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 196.0 or ay > 64.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[2] and tdef < 5000:
		if ax > 128.0 or ay > 64.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner._can[3] and tdef < 5000:
		if ax > 128.0 or ay > 64.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _suigetsu_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and not armored and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
		if ax > 48.0 or ay > 16.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[3] and tdef < 5000 and not armored and owner._skill_change_buff == 0:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if (ax > 32.0 or ay > 32.0) and not armored:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2] and tdef < 5000 and not armored:
			owner.cast_skill(2)
		elif owner._can[1] and tdef < 5000 and not armored:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _tobi_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var buffed := owner._skill_change_buff != 0
	var low_target := float(tgt.hp) / maxf(1.0, float(tgt.max_hp)) < 0.5
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
		if ax > 48.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[3] and not buffed:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled and not buffed:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 64.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax < 32.0 and owner._can[2] and low_target:
			owner._step_back(delta)
			return 1
		owner._face_towards(sp)
		if owner._can[2] and tdef < 5000 and (low_target or not buffed):
			owner.cast_skill(2)
		elif owner._can[1] and tdef < 5000 and (low_target or not buffed):
			owner.cast_skill(1)
		else:
			if ax > 32.0 or ay > 32.0:
				owner._move_towards(sp.normalized(), delta)
				return 1
			if owner.can_gear03:
				owner.use_gear(3)
			owner.start_attack(0)
		return 1
	return 2

static func _tobirama_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() and tdef < 5000:
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[1] and not tgt.is_armored and tgt.is_free():
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can[2] and tdef < 5000:
		if ax > 64.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
			owner.cast_ougi(1)
		elif owner._can[3]:
			owner.cast_skill(3)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _tsunade_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not armored:
		if ax > 64.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[3] and tdef < 5000 and not armored:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled and not armored:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 64.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax > 32.0 or (ay > 32.0 and not owner._can[2] and not armored and not owner._can_ougi1):
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner.can_gear03:
			owner.use_gear(3)
		if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not armored:
			owner.cast_ougi(1)
		elif owner._can[2] and not armored:
			owner.cast_skill(2)
		elif owner._can[1] and not armored:
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
		return 1
	return 2

static func _minato_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var hp_pct := float(owner.hp) / maxf(1.0, float(owner.max_hp))
	if hp_pct < 0.3 and owner._can[1] and _minato_mark_behind(owner):
		owner.cast_skill(1)
		return 1
	if owner._can[1] and not _minato_has_mark(owner):
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() and tdef < 5000:
		if ax > 64.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 64.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[2] and tdef < 5000:
		if ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled and owner._skill_change_buff == 0:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[3]:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if ax > 352.0 or ay > 128.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if (ax > 32.0 or ay > 32.0) and owner.n_attack.value < 260:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	owner._face_towards(sp)
	owner.start_attack(0)
	return 1

static func _minato_has_mark(owner: BattleCharacter) -> bool:
	for mo in owner.monster_array:
		if mo != null and is_instance_valid(mo) and mo.unit_name == "HiraishinMark":
			return true
	return false

static func _minato_mark_behind(owner: BattleCharacter) -> bool:
	for mo in owner.monster_array:
		if mo != null and is_instance_valid(mo) and mo.unit_name == "HiraishinMark":
			if owner.team == 1 and mo.global_position.x < owner.global_position.x:
				return true
			if owner.team == 2 and mo.global_position.x > owner.global_position.x:
				return true
	return false

static func _minato_mark_forward(owner: BattleCharacter) -> bool:
	for mo in owner.monster_array:
		if mo != null and is_instance_valid(mo) and mo.unit_name == "HiraishinMark":
			if owner.team == 1 and mo.global_position.x > owner.global_position.x:
				return true
			if owner.team == 2 and mo.global_position.x < owner.global_position.x:
				return true
	return false

static func _minato_frog_tower(owner: BattleCharacter, delta: float) -> int:
	if owner.main_target != null:
		var sp := owner._distance_to_target()
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner.is_free():
			owner._face_towards(sp)
			if owner._can[3] and owner.main_target.role == "Frog":
				owner.cast_skill(3)
			else:
				owner.start_attack(0)
		return 1
	var hp_pct := float(owner.hp) / maxf(1.0, float(owner.max_hp))
	if owner.is_healing and hp_pct < 1.0:
		if owner.is_free():
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[1] and _minato_mark_forward(owner):
		if owner.is_free():
			owner.cast_skill(1)
		return 1
	owner._check_healing_state(delta)
	return 1

static func _kakuzu_soul_target(owner: BattleCharacter) -> BattleCharacter:
	if not (owner._can[1] and not owner.is_controlled):
		return null
	if float(owner.hp) / maxf(1.0, float(owner.max_hp)) <= 0.3:
		return null
	var best: BattleCharacter = null
	var best_d := 0.0
	for node in owner.get_tree().get_nodes_in_group("characters"):
		var t := node as BattleCharacter
		if t == null or t.role != "Hero" or t.state != BattleCharacter.St.DEAD:
			continue
		var sp := t.global_position - owner.global_position
		if absf(sp.x) >= BattleCharacter.ATTACK_RANGE:
			continue
		var d := sp.length()
		if t.is_taunt:
			best = t
			best_d = d
		elif best == null or (best_d != 0.0 and d < best_d):
			best = t
			best_d = d
	return best

static func _kakuzu_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var soul := _kakuzu_soul_target(owner)
	if soul != null:
		owner.main_target = soul
		var ssp := owner._distance_to_target()
		if absf(ssp.x) > 32.0 or absf(ssp.y) > 32.0:
			owner._face_towards(ssp)
			owner._move_towards(ssp.normalized(), delta)
			return 1
		owner._face_towards(ssp)
		owner.cast_skill(1)
		return 1
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var summon_able := owner.monster_array.size() < 3 and owner.hearts > 0
	if owner._can[3]:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and summon_able:
		owner.cast_ougi(1)
		return 1
	if owner._can[2]:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner.can_gear03:
			owner.use_gear(3)
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 5000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _kakuzu_frog_tower(owner: BattleCharacter, delta: float) -> int:
	var soul := _kakuzu_soul_target(owner)
	if soul != null:
		owner.main_target = soul
		var ssp := owner._distance_to_target()
		if absf(ssp.x) > 32.0 or absf(ssp.y) > 32.0:
			owner._face_towards(ssp)
			owner._move_towards(ssp.normalized(), delta)
			return 1
		owner._face_towards(ssp)
		owner.cast_skill(1)
		return 1
	if owner.main_target == null:
		return 0
	var sp := owner._distance_to_target()
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if owner.is_free():
		owner._face_towards(sp)
		var summon_able := owner.monster_array.size() < 3 and owner.hearts > 0
		if owner._can_ougi1 and not owner.is_controlled and not summon_able:
			owner.cast_ougi(1)
		else:
			owner.start_attack(0)
	return 1

static func _hidan_mark(owner: BattleCharacter) -> BattleCharacter:
	for mo in owner.monster_array:
		if mo != null and is_instance_valid(mo) and not mo.is_dead and mo.unit_name == "CircleMark":
			return mo
	return null

static func _hidan_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var mark := _hidan_mark(owner)
	var found := mark != null
	if mark != null:
		owner.main_target = mark
		var msp := mark.global_position - owner.global_position
		if absf(msp.x) > 8.0 or absf(msp.y) > 8.0:
			owner._face_towards(msp)
			owner._move_towards(msp.normalized(), delta)
			return 1
		if owner.is_armored:
			for node in owner.get_tree().get_nodes_in_group("characters"):
				var h := node as BattleCharacter
				if h != null and h.team != owner.team and h.hp < 2000 \
						and h.state != BattleCharacter.St.DEAD and h.role == "Hero":
					owner.start_attack(0)
					return 1
			owner._play_loop(owner.idle_action)
			return 1
		sp = msp
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var armored := owner.is_armored
	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() and not armored:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner._can[1] and not found:
			owner._face_towards(sp)
			owner.cast_skill(1)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[2] and tdef < 5000 and not armored:
		if ax > 56.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled and not armored and not found:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if (ax > 48.0 or ay > 32.0) and not armored:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		if owner._can_ougi1 and not armored and not owner.is_controlled and tdef < 5000:
			owner.cast_ougi(1)
		elif owner._can[3] and not armored:
			owner.cast_skill(3)
		elif not armored:
			owner.start_attack(0)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	return 2

static func _hidan_frog_tower(owner: BattleCharacter, delta: float) -> int:
	var mark := _hidan_mark(owner)
	if mark != null:
		owner.main_target = mark
		var msp := mark.global_position - owner.global_position
		if absf(msp.x) > 8.0 or absf(msp.y) > 8.0:
			owner._face_towards(msp)
			owner._move_towards(msp.normalized(), delta)
			return 1
		if owner.is_armored:
			for node in owner.get_tree().get_nodes_in_group("characters"):
				var h := node as BattleCharacter
				if h != null and h.team != owner.team and h.hp < 2000 \
						and h.state != BattleCharacter.St.DEAD and h.role == "Hero":
					owner.start_attack(0)
					return 1
			owner._play_loop(owner.idle_action)
			return 1
	if owner.main_target != null and owner.main_target.role != "Mon" and not owner.is_armored:
		var sp := owner._distance_to_target()
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner.is_free():
			owner._face_towards(sp)
			var tgt: BattleCharacter = owner.main_target
			if owner._can[3] and tgt.role == "Frog" and owner.is_base_danger and not owner.is_armored:
				owner.cast_skill(3)
			elif owner._can[2] and tgt.role == "Frog" and owner.is_base_danger and not owner.is_armored:
				owner.cast_skill(2)
			else:
				owner.start_attack(0)
		return 1
	if not owner.is_armored:
		owner._check_healing_state(delta)
	elif owner.is_free():
		owner._play_loop(owner.idle_action)
	return 1

static func _ino_frog_tower(owner: BattleCharacter, delta: float) -> int:
	if owner._skill_change_buff != 0:
		return 1
	return _frog_tower_common(owner, delta, "ino")

static func _frog_tower_common(owner: BattleCharacter, delta: float, which: String) -> int:
	if owner.main_target == null:
		return 0
	var sp := owner._distance_to_target()
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if owner.is_free():
		owner._face_towards(sp)
		var tgt: BattleCharacter = owner.main_target
		match which:
			"neji":
				if owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[3] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(3)
				else:
					owner.start_attack(0)
			"shikamaru":
				if owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				else:
					owner.start_attack(0)
			"choji":
				if owner._can[2] and not owner.is_armored and tgt.role == "Frog":
					owner.cast_skill(2)
				elif owner._can_ougi1 and not owner.is_controlled and owner.is_base_danger \
						and not owner.is_armored and tgt.role == "Frog":
					owner.cast_ougi(1)
				elif owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
						and tgt.role == "Tower" and not owner.is_armored:
					owner.cast_ougi(2)
				else:
					owner.start_attack(0)
			"sakura":
				var hp_pct := float(owner.hp) / maxf(1.0, float(owner.max_hp))
				if owner._can[1] and hp_pct < 0.9:
					owner.cast_skill(1)
				elif tgt.role == "Frog" and owner._can[2]:
					owner.cast_skill(2)
				elif tgt.role == "Tower" and owner._can[3] and owner._skill_change_buff == 0:
					owner.cast_skill(3)
				else:
					owner.start_attack(0)
			"tenten":
				if tgt.role == "Frog" and owner._can[1]:
					owner.cast_skill(1)
				elif tgt.role == "Frog" and owner._can[3]:
					owner.cast_skill(3)
				elif tgt.role == "Frog" and owner._can[2] and owner.is_base_danger:
					owner.cast_skill(2)
				else:
					owner.start_attack(0)
			"hinata":
				if owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[3] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(3)
				else:
					owner.start_attack(0)
			"kiba":
				if owner._can[1] and owner.is_armored:
					owner.cast_skill(1)
				elif tgt.role == "Tower" and owner._can[3] \
						and owner._skill_change_buff != 18 and not owner.is_armored:
					owner.cast_skill(3)
				else:
					owner.start_attack(0)
			"shino":
				if owner._can[3] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(3)
				elif owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[1] and tgt.role == "Frog":
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			"ino":
				if tgt.role == "Frog" and owner._can[1]:
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			"gaara":
				if tgt.role == "Frog" and owner._can[1] and not owner.is_armored:
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			"asuma":
				if owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[1] and tgt.role == "Frog":
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			"sai":
				if tgt.role == "Frog" and owner._can[1] and not owner.is_armored:
					owner.cast_skill(1)
				elif owner._can[2] and tgt.defense < 5000 and not owner.is_armored \
						and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif not owner.is_armored:
					owner.start_attack(0)
			"sasuke":
				if owner._can[1] and not owner.is_armored and tgt.role == "Frog":
					owner.cast_skill(1)
				elif owner._can[2] and owner.is_base_danger and not owner.is_armored and tgt.role == "Frog":
					owner.cast_skill(2)
				elif owner._can[3] and not owner.is_armored and tgt.role == "Frog":
					owner.cast_skill(3)
				else:
					owner.start_attack(0)
			"immortal":
				if owner._can[1] and not owner.is_armored and tgt.role == "Frog":
					owner.cast_skill(1)
				elif owner._can[2] and owner.is_base_danger and not owner.is_armored and tgt.role == "Frog":
					owner.cast_skill(2)
				else:
					owner.start_attack(0)
			"karin":
				if owner._can[1] and tgt.role == "Frog":
					owner.cast_skill(1)
				elif owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				else:
					owner.start_attack(0)
			"hiruzen":
				if tgt.role == "Frog" and owner._can[1] and not owner.is_armored:
					owner.cast_skill(1)
				elif owner._can[2] and tgt.defense < 5000 and not owner.is_armored \
						and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				else:
					owner.start_attack(0)
			"itachi":
				if owner._can[3] and not owner.is_armored and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(3)
				elif owner._can[2] and not owner.is_armored and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[1] and not owner.is_armored and tgt.role == "Frog":
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			"jugo":
				if tgt.role == "Frog" and owner._can[1] and owner._skill_change_buff == 0:
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			"orochimaru":
				if owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[1] and tgt.role == "Frog":
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			"pain":
				if owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[3] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(3)
				else:
					owner.start_attack(0)
			"nagato":
				if owner._can[2] and tgt.role != "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[3] and tgt.role != "Frog" and owner.is_base_danger:
					owner.cast_skill(3)
				else:
					owner.start_attack(0)
			"suigetsu":
				if tgt.role == "Frog" and owner._can[1] and not owner.is_armored:
					owner.cast_skill(1)
				elif owner._can[2] and tgt.defense < 5000 and not owner.is_armored \
						and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				else:
					owner.start_attack(0)
			"tobi":
				if owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				elif owner._can[1] and tgt.role == "Frog":
					owner.cast_skill(1)
				else:
					if owner.can_gear03:
						owner.use_gear(3)
					owner.start_attack(0)
			"tobirama":
				if owner._can[3] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(3)
				elif owner._can[2] and tgt.role == "Frog" and owner.is_base_danger:
					owner.cast_skill(2)
				else:
					owner.start_attack(0)
			"tsunade":
				if owner.can_gear03:
					owner.use_gear(3)
				if tgt.role == "Frog" and owner._can[1] and not owner.is_armored and owner.is_base_danger:
					owner.cast_skill(1)
				else:
					owner.start_attack(0)
			_:
				owner.start_attack(0)
	return 1

static func _lee_priority(owner: BattleCharacter, sp: Vector2, delta: float, rock: bool) -> int:
	if not owner.is_free():
		return 2
	var lv: int = owner.hachimon
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		return 2
	var open_target: bool = not tgt.is_armored and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking

	if ax < 128.0 or (rock and lv >= 5):
		if owner._can[1] and lv < 5:
			owner._face_towards(sp)
			owner.cast_skill(1)
			return 1
		if rock and owner._can_ougi2 and owner._ougi2_game_enabled() and tgt.defense < 5000 and open_target and lv >= 3:
			owner._face_towards(sp)
			owner.cast_ougi(2)
			return 1
		if owner.enemy_combat_point > owner.friend_combat_point \
				and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
				and not owner.is_healing:
			if ax < 160.0:
				owner._step_back2(delta)
			else:
				owner._play_loop(owner.idle_action)
			return 1
		if ax < 128.0 or (rock and lv >= 5):
			var walk_threshold := 46.0 if rock else 48.0
			if ax > walk_threshold or ay > 32.0:
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
				return 1
			if owner._can_ougi1 and tgt.defense < 5000 and open_target and lv >= 1:
				owner._face_towards(sp)
				owner.cast_ougi(1)
				return 1
			if owner._can[2]:
				owner._face_towards(sp)
				owner.cast_skill(2)
				return 1
			if rock and owner._can[3] and lv >= 3:
				owner._face_towards(sp)
				owner.cast_skill(3)
				return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _kimimaro_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense

	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can[2] and tdef < 5000:
		if ax > 128.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax < 96.0:
			owner._step_back(delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if owner._can[1] and tdef < 5000:
		if ax > 128.0 or ay > 16.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if ax < 96.0:
			owner._step_back(delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(1)
		return 1
	if owner._can[3] and tdef < 5000:
		if ax > 48.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if ax < 128.0:
		if ax > 32.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _kisame_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null or tgt.role == "Frog":
		return 2
	var ax := absf(sp.x)
	var ay := absf(sp.y)
	var tdef := tgt.defense
	var buffed := owner._skill_change_buff != 0
	if not (ax < 128.0 or owner.can_gear00):
		return 2

	if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
			and tdef < 5000 and not tgt.is_armored \
			and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking \
			and not buffed:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can_ougi1 and not owner.is_controlled and tdef < 5000 and not buffed:
		if ax > 48.0 or ay > 32.0:
			if owner.can_gear00:
				owner.use_gear(0)
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
			and not owner.is_healing and not owner.is_controlled and not buffed:
		if ax < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if owner._can[3] and not buffed:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can[2] and tdef < 5000 and not buffed:
		if ax > 96.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.cast_skill(2)
		return 1
	if ax < 128.0:
		if ax > 64.0 or ay > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if owner._can[1] and tdef < 5000 and not buffed:
			owner._face_towards(sp)
			owner.cast_skill(1)
		else:
			owner._face_towards(sp)
			owner.start_attack(0)
		return 1
	return 2

static func _kakashi_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	var tgt: BattleCharacter = owner.main_target
	if tgt != null and tgt.role != "Frog" and owner.is_free():
		var ax := absf(sp.x)
		var ay := absf(sp.y)
		if owner._can[3]:
			owner._face_towards(sp)
			owner.cast_skill(3)
			return 1
		if owner._can[2] and tgt.defense < 5000:
			owner._face_towards(sp)
			owner.cast_skill(2)
			return 1
		if owner.enemy_combat_point > owner.friend_combat_point \
				and absi(owner.enemy_combat_point - owner.friend_combat_point) > 3000 \
				and not owner.is_healing and not owner.is_controlled:
			if ax < 160.0:
				owner._step_back2(delta)
			else:
				owner._play_loop(owner.idle_action)
			return 1
		if ax < 128.0:
			if ax > 64.0 or ay > 32.0:
				owner._face_towards(sp)
				owner._move_towards(sp.normalized(), delta)
				return 1
			if owner._can_ougi2 and not owner.is_controlled and owner._ougi2_game_enabled() \
					and tgt.defense < 5000 and not tgt.is_armored \
					and tgt.state != BattleCharacter.St.KNOCKDOWN and not tgt.is_sticking:
				owner._face_towards(sp)
				owner.cast_ougi(2)
			elif owner._can_ougi1 and not owner.is_controlled and tgt.defense < 5000:
				owner._face_towards(sp)
				owner.cast_ougi(1)
			elif owner._can[1] and tgt.defense < 5000:
				owner._face_towards(sp)
				owner.cast_skill(1)
			else:
				owner._face_towards(sp)
				owner.start_attack(0)
			return 1
	return _kakashi_frog_tower(owner, delta)

static func _kakashi_frog_tower(owner: BattleCharacter, delta: float) -> int:
	owner.main_target = null
	if not owner._find_enemy_2(["Frog"]):
		owner._find_enemy_2(["Tower"])
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		return 0
	var sp := owner._distance_to_target()
	if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
		owner._face_towards(sp)
		owner._move_towards(sp.normalized(), delta)
		return 1
	if owner.is_free():
		owner._face_towards(sp)
		if owner._can[3] and tgt.role == "Frog":
			owner.cast_skill(3)
		elif owner._can[1] and tgt.role == "Frog":
			owner.cast_skill(1)
		else:
			owner.start_attack(0)
	return 1

static func _kankuro_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var found1: bool = owner._has_mon("Karasu")
	var found2: bool = owner._has_mon("Sanshouuo")
	var found3: bool = owner._has_mon("Saso")
	if owner._can[3]:
		owner._face_towards(sp)
		owner.cast_skill(3)
		return 1
	if owner._can[1] and not found1:
		owner.cast_skill(1)
		return 1
	if owner._can_ougi1 and not found2:
		owner._face_towards(sp)
		owner.cast_ougi(1)
		return 1
	if owner._can_ougi2 and owner._ougi2_game_enabled() and not found3:
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 5000 \
			and not owner.is_healing:
		if absf(sp.x) < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if absf(sp.x) < 128.0:
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2

static func _chiyo_puppet_holding(owner: BattleCharacter) -> bool:
	for mo in owner.monster_array:
		if mo == null or not is_instance_valid(mo) or mo.is_dead:
			continue
		if mo.unit_name != "Parents":
			continue
		for node in owner.get_tree().get_nodes_in_group("characters"):
			var victim := node as BattleCharacter
			if victim != null and victim.is_sticking and victim.sticker == mo:
				return true
	return false

static func _chiyo_priority(owner: BattleCharacter, sp: Vector2, delta: float) -> int:
	if not owner.is_free():
		return 2
	var tgt: BattleCharacter = owner.main_target
	if tgt == null:
		return 2
	if owner._can_ougi1 and owner._buff_start_time <= 0.0:
		var count := 0
		for node in owner.get_tree().get_nodes_in_group("characters"):
			var h := node as BattleCharacter
			if h == null or h == owner or h.is_dead or h.team != owner.team:
				continue
			if h.role != "Hero" and h.role != "Clone":
				continue
			if h.unit_name == "Chiyo":
				continue
			if h.global_position.x - owner.global_position.x <= BattleCharacter.ATTACK_RANGE:
				count += 1
		if count >= 1:
			owner.cast_ougi(1)
			return 1
	if owner._can_ougi2 and owner._ougi2_game_enabled() and tgt.defense < 5000 \
			and not tgt.is_armored and tgt.state != BattleCharacter.St.KNOCKDOWN \
			and not tgt.is_sticking:
		if absf(sp.x) > 96.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		if absf(sp.x) < 48.0:
			owner._step_back(delta)
			return 1
		owner._face_towards(sp)
		owner.cast_ougi(2)
		return 1
	if owner._can[1] and not owner._has_mon("Parents"):
		owner.cast_skill(1)
		return 1
	if owner.enemy_combat_point > owner.friend_combat_point \
			and absi(owner.enemy_combat_point - owner.friend_combat_point) > 5000 \
			and not owner.is_healing:
		if absf(sp.x) < 160.0:
			owner._step_back2(delta)
		else:
			owner._play_loop(owner.idle_action)
		return 1
	if absf(sp.x) < 128.0:
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			owner._face_towards(sp)
			owner._move_towards(sp.normalized(), delta)
			return 1
		owner._face_towards(sp)
		owner.start_attack(0)
		return 1
	return 2
