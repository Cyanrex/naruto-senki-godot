class_name EffectDefs
extends RefCounted

const ATLAS := "Effects/SkillEffect"
const DMG := "Effects/DamageEffect"

const HIT_MINOR := ["n_hit", "b_hit"]
const HIT_MAJOR := ["l_hit", "f_hit", "f2_hit", "c_hit", "o_hit", "o2_hit",
	"ob_hit", "ab_hit", "ac_hit", "ct_hit", "ts_hit", "s_hit"]
const HIT_BLUE := ["bl_hit", "bc_hit", "bf_hit", "sl_hit"]

const NAMED := {
	"Kagura": {"root": "Kagura_", "count": 8, "fps": 10, "on_body": true, "body_y": 0.5},
	"Hupo": {"root": "Hupo_", "count": 6, "fps": 10, "on_body": true, "body_y": 0.5},
	"hp_restore": {"root": "hp_restore_", "count": 4, "fps": 5, "on_body": true, "body_y": 1.0},
	"speedUp": {"root": "speedUp_", "count": 4, "fps": 5, "on_body": true, "body_y": 0.5},
	"smk": {"root": "smk_", "count": 4, "fps": 10},
	"tishen": {"root": "tishen_", "count": 6, "fps": 10},
	"stun": {
		"root": "stun_", "count": 4, "fps": 5,
		"anchor_bottom": true, "on_body": true, "body_y": 1.0, "offset_y": 2.0,
	},
	"DarkFlame": {"atlas": "Unit/Ninja/Itachi/Itachi_Skill", "root": "DarkFlame_Effect_", "count": 4, "fps": 10, "loop": true, "lifetime": 2.8, "offset_y": 25.0},
	"Bagua": {"root": "Bagua_", "count": 23, "fps": 10, "offset_x": 2.0, "offset_y": 3.5, "z": -80},
	"Kujiyose": {"frame": "Kujiyose", "lifetime": 0.3, "z": -80, "offset_y": 0.0},
	"kazi": {"frame": "kazi", "lifetime": 0.5},
	"sharingan": {"frame": "sharingan", "lifetime": 0.5},
	"sharingan2": {"frame": "sharingan2", "lifetime": 0.5},
	"sharingan3": {"frame": "sharingan3", "lifetime": 0.5},
	"sharingan4": {"frame": "sharingan4", "lifetime": 0.5},
	"Hiraishin": {"root": "Hiraishin_Effect_", "count": 3, "fps": 10},
	"Hiraishin2": {"root": "Hiraishin2_Effect_", "count": 3, "fps": 10},
	"TentenExtern": {
		"atlas": "Unit/Ninja/Tenten/Tenten", "anchor_bottom": true,
		"frames": ["Tenten_Extern_01", "Tenten_Extern_02", "Tenten_Extern_03",
			"Tenten_Extern_04", "Tenten_Extern_05", "Tenten_Extern_06",
			"Tenten_Extern_07", "Tenten_Extern_08", "Tenten_Extern_09",
			"Tenten_Extern_010"],
	},
	"jdBuff": {"atlas": "Unit/Ninja/Kakuzu/Kakuzu", "root": "jdBuff_Effect_", "count": 8, "fps": 10, "loop": true},
	"hBuff": {"atlas": "Unit/Ninja/Sakura/Sakura", "root": "hBuff_Effect_", "count": 3, "fps": 5, "loop": true},
	"sBuff": {"atlas": "Unit/Ninja/Pain/Pain", "root": "sBuff_Effect_", "count": 10, "fps": 10, "loop": true},
	"hsBuff": {"atlas": "Unit/Ninja/Hinata/Hinata", "root": "hsBuff_Effect_", "count": 12, "fps": 10, "loop": true, "offset_y": -14.0},
	"dcBuff": {"atlas": "Unit/Ninja/Choji/Choji", "root": "dcBuff_Effect_", "count": 10, "fps": 10, "loop": true},
	"tBuff": {"atlas": "Unit/Ninja/Sasuke/Sasuke", "root": "tBuff_Effect_", "count": 12, "fps": 10, "loop": true},
	"bmBuff": {"atlas": "Unit/Ninja/Lee/Lee", "root": "bmBuff_Effect_", "count": 8, "fps": 10, "loop": true},
	"dhBuff": {
		"root": "FireEffect_", "count": 4, "fps": 10, "loop": true,
		"sprite_offsets": [[10.0, 0.0], [-10.0, -18.0], [10.0, -34.0]],
	},
}

static func resolve(effect_name: String) -> Dictionary:
	if effect_name in HIT_MINOR:
		return {"atlas": DMG, "root": "red_damge_", "count": 3, "fps": 14, "scale": 0.6, "z": 3000}
	if effect_name == "a_hit":
		return {"atlas": DMG, "root": "bottom_damage_", "count": 5, "fps": 20, "z": 3000}
	if effect_name in HIT_BLUE:
		return {"atlas": DMG, "root": "blue_damge_", "count": 3, "fps": 14, "scale": 0.6, "random_rotation": true, "z": 3000}
	if effect_name in HIT_MAJOR:
		return {"atlas": DMG, "root": "red_damge_", "count": 3, "fps": 14, "scale": 0.8, "z": 3000}
	if NAMED.has(effect_name):
		var spec: Dictionary = NAMED[effect_name].duplicate()
		if not spec.has("atlas"):
			spec["atlas"] = ATLAS
		return spec
	return {}
