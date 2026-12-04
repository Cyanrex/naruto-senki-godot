@tool
class_name GameData
extends RefCounted

const CURRENT_VERSION := "V1.8"
const VERSION_CODE := "V1.8"
const GAMEOVER_VER := "V1.8"
const SERVER := "https://game.naruto.re"

const RES := Vector2(570.0, 320.0)
const SPEED_SCALE := 480.0 / 1280.0
const MAX_CHEATS := 7
const FROG_COUNT := 6
const COM_COUNT := 5
const MAP_POS_COUNT := 3

static func ui_offset_x(design_w: float) -> float:
	return maxf(0.0, (design_w - RES.x) * 0.5)

const Z_BG := 0
const Z_GAME := 1
const Z_HUD := 2

const Z_MAP := -5000
const Z_SHADOW := -4000
const Z_CHARACTER := 2
const Z_BULLET := 3
const Z_CUT := 1000
const Z_DAMAGE_EFFECT := 100
const Z_NUMBER := 200
const Z_SKILL_EFFECT := 300
const Z_FONT := 400

const TILE := 32.0
const HALF_TILE := TILE * 0.5
const ONE_HALF_TILE := TILE * 1.5
const DEFAULT_SPEED := 224.0
const ATTACK_RANGE := TILE * 9.0

const ROLE_COM := "Com"
const ROLE_PLAYER := "Player"
const ROLE_TOWER := "Tower"
const ROLE_BULLET := "Bullet"
const ROLE_HERO := "Hero"
const ROLE_CLONE := "Clone"
const ROLE_FROG := "Frog"
const ROLE_KUGUTSU := "Kugutsu"
const ROLE_MON := "Mon"
const ROLE_SUMMON := "Summon"

const ROLES := [
	"Com", "Player", "Hero", "Frog", "Tower",
	"Bullet", "Clone", "Kugutsu", "Mon", "Summon",
]

const GROUP_KONOHA := "Konoha"
const GROUP_AKATSUKI := "Akatsuki"
const GROUPS := ["Konoha", "Akatsuki"]

const FROGS_KONOHA := ["KotetsuFrog", "IzumoFrog", "KakashiFrog"]
const FROGS_AKATSUKI := ["FemalePainFrog", "PainFrog", "ObitoFrog"]
const GUARDIANS := ["Han", "Roshi"]

const ACTION_FLAGS := {
	"Dead": 1 << 0, "Idle": 1 << 1, "Walk": 1 << 2, "Hurt": 1 << 3,
	"AirHurt": 1 << 4, "Knockdown": 1 << 5, "Float": 1 << 6,
	"NAttack": 1 << 7, "Skill01": 1 << 8, "Skill02": 1 << 9,
	"Skill03": 1 << 10, "Skill04": 1 << 11, "Skill05": 1 << 12,
	"Spc01": 1 << 13, "Spc02": 1 << 14, "Spc03": 1 << 15,
	"Spc04": 1 << 16, "Spc05": 1 << 17, "Spc06": 1 << 18,
	"Spc07": 1 << 19, "Spc08": 1 << 20, "Spc09": 1 << 21,
	"Spc10": 1 << 22, "Spc11": 1 << 23, "Spc12": 1 << 24,
}

const HERO_LIST := [
	"Asuma", "Chiyo", "Choji", "Deidara", "Gaara", "Hidan", "Hinata",
	"Hiruzen", "Itachi", "Jiraiya", "Jugo", "Kakashi", "Kakuzu", "Kankuro",
	"Karin", "Kiba", "Kimimaro", "Kisame", "Konan", "Lee", "Minato", "Naruto",
	"Neji", "Ino", "Orochimaru", "Pain", "Sai", "Sakura", "Sasuke",
	"Shikamaru", "Shino", "Suigetsu", "Tenten", "Tobi", "Tobirama", "Tsunade",
]

const HERO_FORMS := [
	"SageJiraiya", "RockLee", "Nagato", "SageNaruto", "RikudoNaruto",
	"AnimalPath", "AsuraPath", "HumanPath", "PertaPath", "NarakaPath",
	"ImmortalSasuke",
]
const HERO_CLONES := ["NarutoClone", "SageNarutoClone", "RikudoNarutoClone"]

const KUGUTSU := [
	"Karasu", "Sanshouuo", "Saso",
	"MaskRaiton", "MaskFuton", "MaskKaton", "Parents",
]

const SUMMONS := ["Akamaru", "Centipede", "DogWall", "Kurama", "Slug", "SmallSlug"]

const PROJECTILES := ["Amaterasu", "SusanoTama", "HiraishinKunai", "Shintenshin"]

const SKILLS := [
	"Bikyu", "Bug", "BugPillar", "BugTomado", "ChuiDi", "CircleMark",
	"ClayBird", "Crash", "Crash2", "DeidaraBom", "Dogs", "DotonPillar",
	"FakeDeidara", "FakeItachi", "FakeMinato", "FakeShino", "FakeTobirama",
	"FireRain", "FutonSRK", "FutonSRK2", "Hasan", "HiraishinMark", "InkBird",
	"InkDragon", "ItachiSusano", "Jibaku", "JibakuEX", "Kage", "KageBom",
	"KageFeng", "KageHand", "KageHands", "Kaiten", "Kubi", "Kuroari",
	"LeeBom", "Mine", "Mouse", "Paku", "PaperRain", "Qilin", "QuanRen",
	"Rocket", "Sabaku", "SakuraBom", "Sanbao", "SandBall", "SandHand",
	"SandWave", "SansyoBlue", "SansyoGreen", "SansyoRed", "SasukeSusano",
	"Shark", "Shark2", "Shenwei", "Shenwei2", "Shoryu", "Snake", "Spider",
	"Steam", "Suiji", "Suijin", "SuiRyuDan", "TamaBomb", "Tenmu",
	"ThunderWave", "Tiger", "Traps", "Tsukuyomi", "Tuji", "Tuji2",
	"WaterBom", "WaterBullet", "Wave", "Yataikuzu", "Yominuma",
]

const TOWERS := ["KonohaCenter", "AkatsukiCenter"]

const GEAR_INFO := [
	{"name": "Swift Ninja Shoes",
	"desc": "Temporarily boosts movement speed and turns you invisible for 3s."},
	{"name": "Chakra Bracer",
	"desc": "Raises the chakra gained when taking damage by 25%."},
	{"name": "Chakra Shuriken",
	"desc": "Gain 15% of your damage as chakra on every hit. Works on guardians."},
	{"name": "Ninja Tool Trap",
	"desc": "Places a kunai trap that knocks down and damages the first enemy hit."},
	{"name": "Military Ration Pill",
	"desc": "Basic attacks gain armor break and deal extra damage. Works on summons."},
	{"name": "Ninjutsu Compendium",
	"desc": "Reduces every skill's cooldown by 5s."},
	{"name": "Substitution Log",
	"desc": "Instantly recovers from a hurt state and turns briefly invisible."},
	{"name": "Special Rice Ball",
	"desc": "Ramen restores an extra 3000 HP."},
	{"name": "Chain Ninja Armor",
	"desc": "Raises max HP by 6000 and reduces damage taken by 25%."},
]

const HIT_TYPES := [
	"n_hit", "b_hit", "l_hit", "f_hit", "f2_hit", "c_hit", "o_hit",
	"o2_hit", "ob_hit", "ab_hit", "ac_hit", "ct_hit", "ts_hit", "s_hit",
	"bl_hit", "bc_hit", "bf_hit", "sl_hit",
]

const FONTS := {
	"Default": "res://assets/fonts/1.fnt",
	"Arial": "res://assets/fonts/arial.fnt",
	"Blue": "res://assets/fonts/blue.fnt",
	"Red": "res://assets/fonts/red.fnt",
	"White": "res://assets/fonts/white.fnt",
	"Yellow": "res://assets/fonts/yellow.fnt",
}

const ANIM_REGULAR := {"fps": 10, "loop": false, "return_to_idle": false}
const ANIM_IDLE := {"fps": 5, "loop": true, "return_to_idle": false}
const ANIM_WALK := {"fps": 10, "loop": true, "return_to_idle": false}
const ANIM_KNOCKDOWN := {"fps": 10, "loop": false, "return_to_idle": true}
const ANIM_SKILL := {"fps": 10, "loop": false, "return_to_idle": true}
