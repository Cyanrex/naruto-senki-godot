extends Node2D
class_name BattleCharacter

signal health_changed(hp: int, max_hp: int)
signal died(character: BattleCharacter)

const SPEED_SCALE := 0.375
const DEFAULT_BODY_W := 64
const DEFAULT_BODY_H := 64
const CRIT_RANGE := 50
const CRIT_RANGE_GEAR := 60
const LEVEL_UP := [
	{"exp": 500, "maxhp": 500, "attack": 9, "reborn": 1},
	{"exp": 1000, "maxhp": 1000, "attack": 18, "reborn": 2},
	{"exp": 1500, "maxhp": 2000, "attack": 27, "reborn": 3},
	{"exp": 2000, "maxhp": 2500, "attack": 36, "reborn": 4},
	{"exp": 2500, "maxhp": 3000, "attack": 45, "reborn": 5},
]
const MAX_LEVEL := 6
const MAP_ANCHOR := 32.0
const GROUND_EPS := 0.5
const ATTACK_RANGE := 288.0
const TILE := 32.0
const AI_TICK := 0.1
const AI_RETREAT_THRESHOLD := {
	"Chiyo": 5000, "Kakuzu": 5000, "Kankuro": 5000,
}
const MON_NO_WALK := ["Dogs", "Mine", "Traps", "Yominuma", "Tsukuyomi"]
const MON_STEP_ON := ["Rocket", "Spider", "ClayBird"]
const MON_TARGETS := {
	"Mouse": [["Hero", "Clone"]],
	"Spider": [["Hero", "Clone"], ["Tower"]],
	"ClayBird": [["Hero", "Clone"], ["Tower"]],
}
const MON_TARGETS_DEFAULT := [["Hero", "Clone"], ["Frog"]]

enum St { DEAD, IDLE, WALK, NATTACK, SATTACK, OATTACK, O2ATTACK, HURT, KNOCKDOWN, FLOAT, JUMP, AIRHURT }

@export var unit_data: UnitData
@export var frames: SpriteFrames
@export var team: int = 1
@export var is_player: bool = false
@export var ai_enabled: bool = false
@export var role: String = "Hero"
@export var allow_skills: bool = true
@export var arena_min_x: float = 32.0
@export var arena_max_x: float = 3040.0
@export var arena_min_y: float = 32.0
@export var arena_max_y: float = 176.0
@export var reborn_enabled: bool = true
@export var reborn_time: float = 5.0
@export var respawn_swap: bool = false
@export var fixed_reborn: bool = false

var is_controlled := false
var controller: BattleCharacter = null
var _mc_saved := {}
var _mc_player_body := false
var _mc_left := 0.0
var _mc_handed := false
var _shintenshin_caught := false
var unit_name := ""
var display_name := ""
var state: int = St.IDLE
var facing := 1
var is_dead := false
var _ai_t := 0.0
var _ai_walk_dir := Vector2.ZERO

var max_hp := 100
var hp := 100
var defense := 0
var level := 1
var experience := 0.0
var walk_speed := 224.0
var body_w := float(DEFAULT_BODY_W)
var body_h := float(DEFAULT_BODY_H)
var combat_point := 0
var ckr := 0
var ckr2 := 0
var coin := 50
var kill_num := 0
var dead_num := 0
var frog_num := 0

var n_attack := _atk(0, "nAttack", 16, 48)
var skills := {}
var spc_skills := {}
var s_atk_cp := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
var enemy_combat_point := 0
var friend_combat_point := 0
var battle_condition := 0
var is_base_danger := false

var _base_max_hp := 100
var _base_attack := 0
var _base_attack2 := 0
var _base_attack3 := 0
var _base_reborn := 5.0
var _base_walk_speed := 224.0
var ougi1_unlocked := false
var ougi2_unlocked := false
var ougi_locked := false

var actions := {}
var master_unit: BattleCharacter = null
var main_target: BattleCharacter = null
var slayer: BattleCharacter = null
var monster_array: Array[BattleCharacter] = []
var main_pos_y := 0.0

var knock_length := 0
var knock_direction := false
var hurt_from_left := false
var hurt_from_right := false
var is_invincible := false
var is_armored := false
var is_sticking := false
var is_shown := true
var is_healing := false
var attack_held := false
var _nattack_cut := false
var _nattack_hits := 0
var hit_one := false
var catch_one := false
var _is_suicide := false
var _suicide_reborn := false
var origin_y := 0.0
var sprite_anchor_y := 0.0
var sprite_anchor_x := 0.5
var mark_point := Vector2.ZERO
var start_point := Vector2.ZERO
var gravity_scale := 1.0
var _back_y := 0.0
var _dir_y := 0.0
var virtual_dir := Vector2.ZERO

var idle_action := "Idle"
var walk_action := "Walk"
var nattack_action := "nAttack"
var hurt_action := "Hurt"
var knock_action := "KnockDown"
var only_skill_locked := false
var all_attack_locked := false
var is_taunt := false
var has_armor_broken := false
var skill_action := {1: "skill01", 2: "skill02", 3: "skill03", 4: "skill04", 5: "skill05"}
var _skill_change_buff := 0
var _ca_saved := {}
var _ca_active := false
var _ca_timer := 0.0
var _mon_per := {}
var _mon_per_t := 0.0
var hachimon := 0
var _restore_t := 0.0
var hearts := 0:
	set(value):
		hearts = value
		_sync_heart_effect()
var sticker: BattleCharacter = null
var _phase_t := 0.0

var _action := ""
var _looping := false
var _timeline: Array = []
var _ti := 0
var _frame_t := 0.0
var _wait_t := 0.0
var _move_vel := Vector2.ZERO
var _move_t := 0.0
var _glide_reverse := false
var _glide_free := false
var _glide_time := 0.0
var _charge_collide := false
var _dead_removed := false
var _hold_t := 0.0
var _absorb_tw: Tween = null

var spawn_point := Vector2.ZERO
var _reborn_t := 0.0
var _reborn_skull: Sprite2D
var _reborn_label: Label

var _cd := {1: 0.0, 2: 0.0, 3: 0.0}
var _cd_max := {1: 0.0, 2: 0.0, 3: 0.0}
var _can := {1: true, 2: true, 3: true}
var _can_ougi1 := false
var _can_ougi2 := false
var _can_item := true
var _item_cd := 0.0
var _buff_skill_up := 0
var _buff_skill_t := 0.0
var _buff_hp := 0
var _buff_hp_t := 0.0
var _heal_t := 0.0
var _heal_buff_value := 0
var _buff_start_time := 0.0
var _heal_buff_t := 0.0

var gear_array: Array[int] = []
var gear_ckr_value := 0
var is_attack_gain_ckr := false
var is_gear_cd := false
var gear_recover_value := 0
var has_armor := false
var can_gear00 := false
var can_gear03 := false
var can_gear06 := false
var gear_enabled := true
var _gear_cd := {0: 0.0, 3: 0.0, 6: 0.0}
var _gear_ai_t := 2.0

var _cur_atk := _atk(0, "nAttack", 16, 48)
var _cur_hit := "n_hit"
var _is_basic := false
var mon_force_hit := ""

var _arc_active := false
var _arc_from := Vector2.ZERO
var _arc_to := Vector2.ZERO
var _arc_h := 0.0
var _arc_t := 0.0
var _arc_dur := 0.0
var _arc_kind := ""
var _arc_prev_state: int = St.IDLE
var _arc_freeze_t := 0.0

var _invuln_t := 0.0
var _invis_t := 0.0
var _speed_buff_t := 0.0

var _bullet_speed := 0.0
var _bullet_life := 0.0
var _bullet_hit_once := false
var _bullet_hit_list := {}
var _bullet_dealloc_on_hero := false
var _bullet_hit_tl: Array = []
var _bullet_hit_ti := 0
var _bullet_hit_frame_t := 0.0
var _bullet_hit_wait_t := 0.0
var _bullet_ground_y := 0.0
var _minato_rasengan_active := false
var _minato_s2_action := ""
var _minato_s2_stats := {}
var _bullet_arm_t := 0.0
var _bullet_tick_interval := 0.0
var _bullet_tick_t := 0.0
var _is_marker := false
var _pull_radius := 0.0
var _pull_speed := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite

var _hp_bar: Node2D
var _hp_fill: Sprite2D
var _hp_bottom: Sprite2D
var _shadow: Sprite2D
var _heart_effect: Sprite2D
var _bamen_effect: Sprite2D
var _bamen_off := 0.0
var _buff_aura: AnimatedSprite2D
var _deheal_value := 0
var _deheal_ticks := 0
var _deheal_tick := 0.0
var _deheal_slayer: BattleCharacter
var _deheal_fx: Node2D

static func _atk(value: int, type: String, rx: float, ry: float) -> Dictionary:
	return {"value": value, "type": type, "rx": rx, "ry": ry}

func _ready() -> void:
	add_to_group("characters")
	if role == "Bullet" or role == "Trap":
		add_to_group("projectiles")

	if frames != null:
		sprite.sprite_frames = frames
	if sprite != null:
		sprite.centered = false
		if not sprite.frame_changed.is_connected(_sync_sprite_offset):
			sprite.frame_changed.connect(_sync_sprite_offset)
		if not sprite.animation_changed.is_connected(_sync_sprite_offset):
			sprite.animation_changed.connect(_sync_sprite_offset)
		_sync_sprite_offset()

	_parse_stats()
	hp = max_hp
	_build_hp_bar()
	_setup_shadow()
	health_changed.emit(hp, max_hp)
	if spawn_point == Vector2.ZERO:
		spawn_point = global_position

	if role == "Hero" or role == "Clone" or role == "Mon" or role == "Tower" or role == "Frog":
		_play_loop(idle_action)

func _parse_stats() -> void:
	if unit_data == null:
		push_warning("BattleCharacter '%s' has no unit_data" % name)
		return
	unit_name = unit_data.id
	display_name = unit_data.id
	for a in unit_data.actions:
		actions[a.name] = a

	var idle: Dictionary = actions.get("Idle", {})
	var d: Dictionary = idle.get("data", {})
	if not d.is_empty():
		max_hp = maxi(1, _to_int(d.get("attackValue"), 5500))
		body_w = float(_to_int(d.get("attackRangeX"), DEFAULT_BODY_W))
		body_h = float(_to_int(d.get("attackRangeY"), DEFAULT_BODY_H))
		walk_speed = float(_to_int(d.get("cd"), 224))
		combat_point = _to_int(d.get("combatPoint"), 0)
		display_name = str(d.get("attackType", unit_data.id))

	if unit_name in BattleOverrides.BASE_ARMOR:
		is_armored = true

	n_attack = _read_atk(actions.get("nAttack"), 60, "nAttack", 16, 48)
	skills[1] = _read_atk(actions.get("skill01"), 0, "aAttack", 32, 48)
	skills[2] = _read_atk(actions.get("skill02"), 0, "aAttack", 32, 48)
	skills[3] = _read_atk(actions.get("skill03"), 0, "aAttack", 32, 48)
	skills[4] = _read_atk(actions.get("skill04"), 0, "aAttack", 32, 48)
	skills[5] = _read_atk(actions.get("skill05"), 0, "aAttack", 32, 48)
	spc_skills[1] = _read_atk(actions.get("skill10"), 0, "aAttack", 32, 48)
	spc_skills[2] = _read_atk(actions.get("skill11"), 0, "aAttack", 32, 48)
	spc_skills[3] = _read_atk(actions.get("skill12"), 0, "aAttack", 32, 48)
	for i in range(1, 6):
		var sk: Variant = actions.get("skill%02d" % i)
		if sk is Dictionary:
			s_atk_cp[i] = _to_int((sk as Dictionary).get("data", {}).get("combatPoint"), 0)
	_cd_max[1] = maxf(1.0, float(_to_int(actions.get("skill01", {}).get("data", {}).get("cd"), 10)) - _battle_mode_float("skill_cd_cut", 0.0))
	_cd_max[2] = maxf(1.0, float(_to_int(actions.get("skill02", {}).get("data", {}).get("cd"), 10)) - _battle_mode_float("skill_cd_cut", 0.0))
	_cd_max[3] = maxf(1.0, float(_to_int(actions.get("skill03", {}).get("data", {}).get("cd"), 10)) - _battle_mode_float("skill_cd_cut", 0.0))
	_cd[1] = 0.0
	_cd[2] = 0.0
	_cd[3] = 0.0
	_can[1] = true
	_can[2] = true
	_can[3] = true

	if role == "Hero" or role == "Clone":
		var hp_mult: float = _battle_mode_float("char_hp_mult", 1.0)
		if hp_mult != 1.0:
			max_hp = maxi(1, int(round(float(max_hp) * hp_mult)))
	_base_max_hp = max_hp
	_base_attack = int(n_attack.value)
	_base_attack2 = int(skills[2].value)
	_base_attack3 = int(skills[3].value)
	_base_walk_speed = walk_speed
	_sync_heart_avatar()
	_sync_bamen_avatar()

func _sync_heart_avatar() -> void:
	if unit_name != "Kakuzu":
		if _heart_effect != null and is_instance_valid(_heart_effect):
			_heart_effect.queue_free()
		_heart_effect = null
		return
	if _heart_effect == null or not is_instance_valid(_heart_effect):
		_heart_effect = Sprite2D.new()
		_heart_effect.name = "HeartEffect"
		add_child(_heart_effect)
		_heart_effect.add_to_group("vfx")
	_heart_effect.position = Vector2(-22.0 if facing > 0 else 22.0, -70.0)
	_sync_heart_effect()

func _sync_heart_effect() -> void:
	if _heart_effect == null or not is_instance_valid(_heart_effect):
		return
	_heart_effect.texture = UiAtlas.texture(
		"Unit/Ninja/Kakuzu/Kakuzu", "Heart_Effect_%02d" % clampi(hearts, 0, 5))
	_heart_effect.visible = is_shown

func _sync_bamen_avatar() -> void:
	if unit_name not in ["Lee", "RockLee"] or hachimon <= 0:
		if _bamen_effect != null and is_instance_valid(_bamen_effect):
			_bamen_effect.queue_free()
		_bamen_effect = null
		return
	if _bamen_effect == null or not is_instance_valid(_bamen_effect):
		_bamen_effect = Sprite2D.new()
		_bamen_effect.name = "BamenEffect"
		add_child(_bamen_effect)
		_bamen_effect.add_to_group("vfx")
		var fw := body_w
		if sprite != null and sprite.sprite_frames != null \
				and sprite.sprite_frames.has_animation(sprite.animation):
			var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
			if tex != null:
				fw = float(tex.get_width())
		fw = minf(fw, body_w)
		_bamen_off = fw * 0.5 + 12.0
		_bamen_effect.position = Vector2(-_bamen_off if facing > 0 else _bamen_off, -60.0)
	_sync_bamen_effect()

func _sync_bamen_effect() -> void:
	if _bamen_effect == null or not is_instance_valid(_bamen_effect):
		return
	_bamen_effect.texture = UiAtlas.texture(
		"Unit/Ninja/Lee/Lee", "Bamen_Effect_%02d" % clampi(hachimon - 1, 0, 4))
	_bamen_effect.visible = is_shown

func _attach_buff_aura(aura_name: String) -> void:
	_remove_buff_aura()
	var spec := EffectDefs.resolve(aura_name)
	if spec.is_empty():
		return
	var sf := SpriteFrames.new()
	sf.add_animation("fx")
	sf.set_animation_speed("fx", float(spec.get("fps", 10)))
	sf.set_animation_loop("fx", true)
	var atlas := str(spec.get("atlas", EffectDefs.ATLAS))
	var root := str(spec.get("root", ""))
	for i in range(1, int(spec.get("count", 1)) + 1):
		var tex := UiAtlas.texture(atlas, "%s%02d" % [root, i])
		if tex != null:
			sf.add_frame("fx", tex)
	if sf.get_frame_count("fx") == 0:
		return
	_buff_aura = AnimatedSprite2D.new()
	_buff_aura.name = "BuffAura"
	_buff_aura.sprite_frames = sf
	_buff_aura.centered = false
	_buff_aura.z_index = 1
	_buff_aura.position = Vector2(0.0, float(spec.get("offset_y", 0.0)))
	add_child(_buff_aura)
	_buff_aura.add_to_group("vfx")
	_buff_aura.frame_changed.connect(_sync_buff_aura_offset)
	_buff_aura.animation_changed.connect(_sync_buff_aura_offset)
	_buff_aura.play("fx")
	_sync_buff_aura_offset()

func _sync_buff_aura_offset() -> void:
	if _buff_aura == null or not is_instance_valid(_buff_aura):
		return
	var tex := _buff_aura.sprite_frames.get_frame_texture("fx", _buff_aura.frame)
	if tex != null:
		_buff_aura.offset = Vector2(-tex.get_width() * 0.5, -tex.get_height())

func _remove_buff_aura() -> void:
	if _buff_aura != null and is_instance_valid(_buff_aura):
		if _buff_aura.get_parent() == self:
			remove_child(_buff_aura)
		_buff_aura.queue_free()
	_buff_aura = null

func _apply_deheal(attacker: BattleCharacter) -> void:
	if _deheal_value <= 0:
		_deheal_value = 1000
		_deheal_ticks = 0
		_deheal_tick = 0.0
		_deheal_slayer = attacker
		_attach_deheal_fx()
	else:
		_deheal_value += 1000

func _clear_deheal() -> void:
	_deheal_value = 0
	_deheal_ticks = 0
	_deheal_tick = 0.0
	_deheal_slayer = null
	_remove_deheal_fx()

func _tick_deheal(delta: float) -> void:
	if _deheal_value <= 0:
		return
	if is_dead:
		_clear_deheal()
		return
	_deheal_tick += delta
	if _deheal_tick < 1.0:
		return
	_deheal_tick -= 1.0
	_deheal_ticks += 1
	if _deheal_slayer != null and is_instance_valid(_deheal_slayer):
		apply_damage(_deheal_slayer, _deheal_value, "c_hit")
	if is_dead or _deheal_ticks >= 10:
		_clear_deheal()

func _attach_deheal_fx() -> void:
	_remove_deheal_fx()
	var spec := EffectDefs.resolve("dhBuff")
	if spec.is_empty():
		return
	var sf := SpriteFrames.new()
	sf.add_animation("fx")
	sf.set_animation_speed("fx", float(spec.get("fps", 10)))
	sf.set_animation_loop("fx", true)
	var atlas := str(spec.get("atlas", EffectDefs.ATLAS))
	var root := str(spec.get("root", ""))
	for i in range(1, int(spec.get("count", 1)) + 1):
		var tex := UiAtlas.texture(atlas, "%s%02d" % [root, i])
		if tex != null:
			sf.add_frame("fx", tex)
	if sf.get_frame_count("fx") == 0:
		return
	_deheal_fx = Node2D.new()
	_deheal_fx.name = "DehealFx"
	_deheal_fx.z_index = 1
	add_child(_deheal_fx)
	_deheal_fx.add_to_group("vfx")
	for off in spec.get("sprite_offsets", []):
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = sf
		spr.centered = false
		spr.position = Vector2(float(off[0]), float(off[1]))
		_deheal_fx.add_child(spr)
		spr.frame_changed.connect(_sync_deheal_sprite.bind(spr))
		spr.animation_changed.connect(_sync_deheal_sprite.bind(spr))
		spr.play("fx")
		_sync_deheal_sprite(spr)

func _sync_deheal_sprite(spr: AnimatedSprite2D) -> void:
	if spr == null or not is_instance_valid(spr) or spr.sprite_frames == null:
		return
	var tex := spr.sprite_frames.get_frame_texture("fx", spr.frame)
	if tex != null:
		spr.offset = Vector2(-tex.get_width() * 0.5, -tex.get_height())

func _remove_deheal_fx() -> void:
	if _deheal_fx != null and is_instance_valid(_deheal_fx):
		if _deheal_fx.get_parent() == self:
			remove_child(_deheal_fx)
		_deheal_fx.queue_free()
	_deheal_fx = null

func _apply_pull(delta: float) -> void:
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.is_dead or c.team == team:
			continue
		if c.role in ["Tower", "Bullet", "Trap"]:
			continue
		if c.is_invincible or not c.is_shown:
			continue
		var sp := global_position - c.global_position
		var d := sp.length()
		if d <= 1.0 or d > _pull_radius:
			continue
		var step := minf(_pull_speed * delta, d)
		c.global_position = Vector2(
			clampf(c.global_position.x + sp.x / d * step, c.arena_min_x, c.arena_max_x),
			clampf(c.global_position.y + sp.y / d * step, c.arena_min_y, c.arena_max_y))

func _reapply_level() -> void:
	max_hp = _base_max_hp
	n_attack.value = _base_attack
	skills[2].value = _base_attack2
	skills[3].value = _base_attack3
	reborn_time = _base_reborn
	ougi1_unlocked = false
	ougi2_unlocked = false
	var steps := clampi(level - 1, 0, LEVEL_UP.size())
	for i in steps:
		var d: Dictionary = LEVEL_UP[i]
		max_hp += int(d.maxhp)
		n_attack.value = int(n_attack.value) + int(d.attack)
		if not fixed_reborn:
			reborn_time += float(d.reborn)
		if i + 2 == 2:
			ougi1_unlocked = true
		elif i + 2 == 4:
			ougi2_unlocked = true
	BattleOverrides.apply_char_stats(self)
	hp = mini(hp, max_hp)
	_update_hp_bar()
	_update_hp_bottom()

func add_experience(value: int) -> void:
	if value <= 0 or role != "Hero":
		return
	experience += float(value)
	while level < MAX_LEVEL and level - 1 < LEVEL_UP.size():
		var d: Dictionary = LEVEL_UP[level - 1]
		if experience < float(d.exp):
			break
		_level_up_once(d)

func set_experience(value: float) -> void:
	experience = maxf(0.0, value)
	_reapply_level()
	while level < MAX_LEVEL and level - 1 < LEVEL_UP.size():
		var d: Dictionary = LEVEL_UP[level - 1]
		if experience < float(d.exp):
			break
		_level_up_once(d)

func _level_up_once(d: Dictionary) -> void:
	level += 1
	max_hp += int(d.maxhp)
	n_attack.value = int(n_attack.value) + int(d.attack)
	if not fixed_reborn:
		reborn_time += float(d.reborn)
	if level == 2:
		ckr = mini(ckr + 15000, 45000)
		ougi1_unlocked = true
	elif level == 4:
		ckr2 = mini(ckr2 + 25000, 50000)
		ougi2_unlocked = true
	_update_hp_bar()
	_update_hp_bottom()
	health_changed.emit(hp, max_hp)

func _read_atk(action, fallback_value: int, fallback_type: String, rx: int, ry: int) -> Dictionary:
	if action == null:
		return _atk(fallback_value, fallback_type, rx, ry)
	var d: Dictionary = action.get("data", {})
	if d.is_empty():
		return _atk(fallback_value, fallback_type, rx, ry)
	return _atk(
		_to_int(d.get("attackValue"), fallback_value),
		str(d.get("attackType", fallback_type)),
		float(_to_int(d.get("attackRangeX"), rx)),
		float(_to_int(d.get("attackRangeY"), ry)))

static func _to_int(v, fallback: int) -> int:
	if v == null or str(v) == "":
		return fallback
	if v is int:
		return v
	if v is float:
		return int(v)
	var s := str(v)
	return int(s) if s.is_valid_int() else fallback

static func _truthy(v) -> bool:
	var s := str(v).strip_edges().to_lower()
	return s != "" and s != "0" and s != "false"

func _process(delta: float) -> void:
	if not is_inside_tree():
		return
	_tick_timers(delta)
	_update_healing_flag()
	if is_player and not ai_enabled:
		if Input.is_action_just_pressed("attack"):
			press_attack()
		if Input.is_action_just_released("attack"):
			release_attack()
		if Input.is_action_just_pressed("item"):
			use_item()
	_tick_deheal(delta)
	if _pull_radius > 0.0 and not is_dead:
		_apply_pull(delta)
	_update_shadow()

	if state == St.DEAD and _reborn_t > 0.0:
		_tick_reborn(delta)
		return

	if role == "Bullet" or role == "Trap":
		if is_dead:
			_drive_timeline(delta)
		else:
			_process_projectile(delta)
		return

	if _arc_active:
		_process_arc(delta)

	if _move_t > 0.0:
		var step := minf(delta, _move_t)
		_move_t -= delta
		_move_vel_apply(step)
		if _move_t <= 0.0:
			_end_glide()

	if _charge_collide:
		_charge_stop_check()

	if state == St.DEAD:
		_drive_timeline(delta)
		return

	if is_dead:
		_drive_timeline(delta)
		return

	if state in [St.IDLE, St.WALK, St.NATTACK]:
		if is_player and not ai_enabled:
			_handle_input(delta)
		elif ai_enabled:
			_ai_throttled(delta)
	if ai_enabled and state == St.WALK and _ai_walk_dir != Vector2.ZERO:
		_walk_step(_ai_walk_dir, delta)
	else:
		_ai_walk_dir = Vector2.ZERO

	_drive_timeline(delta)

func _is_move_free() -> bool:
	return state == St.IDLE or state == St.WALK

func cooldown_bypass() -> bool:
	var b := get_node_or_null("/root/Battle")
	return b != null and bool(b.hypercore_no_cd)

func hypercore_speed_on() -> bool:
	var b := get_node_or_null("/root/Battle")
	return b != null and bool(b.hypercore_speed)

func hypercore_zero_respawn_on() -> bool:
	var b := get_node_or_null("/root/Battle")
	return b != null and bool(b.hypercore_zero_respawn)

func apply_hypercore_speed(on: bool) -> void:
	if role != "Hero":
		return
	if on:
		walk_speed = 320.0
	elif walk_speed == 320.0 and _speed_buff_t <= 0.0:
		walk_speed = 224.0

func _tick_timers(delta: float) -> void:
	if cooldown_bypass():
		for k in _cd.keys():
			_cd[k] = 0.0
			_can[k] = true
		_item_cd = 0.0
		_can_item = true
		for g in _gear_cd.keys():
			_gear_cd[g] = 0.0
		can_gear00 = 0 in gear_array
		can_gear03 = 3 in gear_array
		can_gear06 = 6 in gear_array
	for k in _cd.keys():
		if _cd[k] > 0.0:
			_cd[k] = maxf(0.0, _cd[k] - delta)
			if _cd[k] <= 0.0:
				_can[k] = true
	if _item_cd > 0.0:
		_item_cd -= delta
		if _item_cd <= 0.0:
			_can_item = true
	if _ca_timer > 0.0:
		_ca_timer -= delta
		if _ca_timer <= 0.0:
			var expired_buff := _skill_change_buff
			resume_action()
			_resume_transform(expired_buff)
			BattleOverrides.on_resume(self, expired_buff)
	if not _mon_per.is_empty() and not is_dead:
		_mon_per_t += delta
		var interval := maxf(0.1, float(_mon_per.get("interval", 0.5)))
		while _mon_per_t >= interval:
			_mon_per_t -= interval
			_spawn_mon_per()
	_can_ougi1 = ougi1_unlocked and ckr >= 15000
	_can_ougi2 = ougi2_unlocked and ckr2 >= 25000
	if _invuln_t > 0.0:
		_invuln_t -= delta
		if _invuln_t <= 0.0:
			is_invincible = false
	if _invis_t > 0.0:
		_invis_t -= delta
		if _invis_t <= 0.0:
			_set_visible(true)
	if _phase_t > 0.0:
		_phase_t -= delta
		if _phase_t <= 0.0 and modulate.a < 1.0:
			modulate.a = 1.0
	if _speed_buff_t > 0.0:
		_speed_buff_t -= delta
		if _speed_buff_t <= 0.0:
			if walk_speed == 320.0:
				walk_speed = 224.0
			elif walk_speed == 112.0 \
					and not (unit_name in ["Itachi", "ImmortalSasuke"] and is_armored):
				walk_speed = 224.0
	if role == "Hero" and hypercore_speed_on():
		walk_speed = 320.0
	if _mc_left > 0.0:
		_mc_left -= delta
		if _mc_left <= 0.0:
			_release_mind_control()
	if _hold_t > 0.0:
		_hold_t -= delta
		if _hold_t <= 0.0 and state == St.HURT and not is_dead:
			is_sticking = false
			catch_one = false
			state = St.IDLE
			_play_loop(idle_action)
	if _buff_hp > 0:
		_heal_t += delta
		if _heal_t >= 1.0:
			_heal_t = 0.0
			_heal(800)
		_buff_hp_t -= delta
		if _buff_hp_t <= 0.0:
			_buff_hp = 0
			_remove_buff_aura()
	if _buff_start_time > 0.0:
		_buff_start_time -= delta
		_heal_buff_t += delta
		if _heal_buff_t >= 1.0:
			_heal_buff_t -= 1.0
			_heal_buff_tick()
		if _buff_start_time <= 0.0:
			_heal_buff_value = 0
	if _buff_skill_t > 0.0:
		_buff_skill_t -= delta
		if _buff_skill_t <= 0.0 and _buff_skill_up != 0:
			skills[1].value = maxi(0, int(skills[1].value) - _buff_skill_up)
			skills[2].value = maxi(0, int(skills[2].value) - _buff_skill_up)
			skills[3].value = maxi(0, int(skills[3].value) - _buff_skill_up)
			_buff_skill_up = 0
			_remove_buff_aura()
			if unit_name == "Neji":
				is_armored = false
	_restore_t += delta
	if _restore_t >= 1.0:
		_restore_t -= 1.0
		BattleOverrides.on_restore_tick(self)
		_base_restore_tick()
	for g in _gear_cd.keys():
		if _gear_cd[g] > 0.0:
			_gear_cd[g] = maxf(0.0, _gear_cd[g] - delta)
			if _gear_cd[g] <= 0.0:
				_enable_gear(g)

func _move_vel_apply(delta: float) -> void:
	var next := global_position + _move_vel * delta
	next.x = clampf(next.x, arena_min_x, arena_max_x)
	global_position = next

func _end_glide() -> void:
	if _glide_reverse:
		_glide_reverse = false
		_move_vel = -_move_vel
		_move_t = _glide_time
		return
	if _glide_free:
		_glide_free = false
		despawn()

func _process_arc(delta: float) -> void:
	if _arc_dur <= 0.0:
		_arc_active = false
		return
	if _arc_freeze_t > 0.0:
		_arc_freeze_t -= delta
		return
	_arc_t += delta
	var p := clampf(_arc_t / _arc_dur, 0.0, 1.0)
	var pos := _arc_from.lerp(_arc_to, p)
	pos.y -= 4.0 * _arc_h * p * (1.0 - p)
	global_position = pos
	if p >= 1.0:
		_arc_active = false
		global_position = _arc_to
		_on_arc_done()

func _on_arc_done() -> void:
	if _arc_kind == "float":
		_knockdown()
	elif _arc_kind == "jump":
		if not _looping and _ti < _timeline.size():
			state = _arc_prev_state
		else:
			state = St.IDLE
			_play_loop(idle_action)

func _handle_input(delta: float) -> void:
	if is_dead:
		return
	if _is_move_free():
		var dir := Vector2(
			Input.get_axis("move_left", "move_right"),
			Input.get_axis("move_up", "move_down")) + virtual_dir
		if dir.length() > 0.01:
			_walk_step(dir, delta)
			if absf(dir.x) > 0.01:
				_set_facing(1 if dir.x > 0.0 else -1)
			if state != St.WALK:
				_play_loop(walk_action)
		else:
			if state != St.IDLE:
				_play_loop(idle_action)

	if Input.is_action_just_pressed("skill1"):
		cast_skill(1)
	elif Input.is_action_just_pressed("skill2"):
		cast_skill(2)
	elif Input.is_action_just_pressed("skill3"):
		cast_skill(3)
	elif Input.is_action_just_pressed("ougi1"):
		cast_ougi(1)
	elif Input.is_action_just_pressed("ougi2"):
		cast_ougi(2)

func _ai_throttled(delta: float) -> void:
	if role == "Mon" and BattleOverrides.mon_ai(self, delta):
		return
	_ai_t += delta
	if _ai_t < AI_TICK:
		return
	_ai_t = minf(_ai_t - AI_TICK, AI_TICK)
	if role == "Frog":
		_handle_frog_ai(delta)
	else:
		_handle_ai(delta)

func _handle_ai(delta: float) -> void:
	if is_dead or not is_inside_tree():
		return
	if role == "Mon":
		if not _is_move_free():
			return
		_mon_ai(delta)
		return
	if not _is_move_free():
		return
	if BattleOverrides.summon_ai(self, delta):
		return
	if role == "Clone" and BattleOverrides.clone_ai(self, delta):
		return
	_tick_gear_ai(delta)
	_perform_ai(delta)

func _mon_ai(delta: float) -> void:
	main_target = null
	for group in MON_TARGETS.get(unit_name, MON_TARGETS_DEFAULT):
		main_target = _mon_find_target(group)
		if main_target != null:
			break
	if main_target == null:
		if unit_name in MON_STEP_ON:
			_face_towards(Vector2(1.0 if team == 1 else -1.0, 0.0))
			_move_towards(Vector2(1.0 if team == 1 else -1.0, 0.0), delta)
			return
		if state == St.WALK:
			_play_loop(idle_action)
		return

	var sp := main_target.global_position - global_position
	sp.y = (main_target.origin_y if main_target.origin_y != 0.0 else main_target.global_position.y) \
		- (origin_y if origin_y != 0.0 else global_position.y)

	if absf(sp.x) > 32.0 or absf(sp.y) > 16.0:
		if not (unit_name in MON_NO_WALK):
			_face_towards(sp)
			_move_towards(sp.normalized(), delta)
		return

	_face_towards(sp)
	start_attack(0)

func _mon_find_target(role_list: Array) -> BattleCharacter:
	var best: BattleCharacter = null
	var best_d := 0.0
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.is_dead or c.team == team:
			continue
		if c.is_invincible or not c.is_shown:
			continue
		if not (c.role in role_list):
			continue
		var sp := c.global_position - global_position
		if absf(sp.x) >= ATTACK_RANGE:
			continue
		var d := sp.length()
		if best == null or d < best_d:
			best = c
			best_d = d
	return best

func _perform_ai(delta: float) -> void:
	if is_guardian():
		BattleOverrides.guardian_perform(self, delta)
		return
	main_target = null
	_find_enemy_2(["Hero", "Mon"])

	var hidan_mark := unit_name == "Hidan" and _has_mon("CircleMark")

	if not hidan_mark and (_need_back_to_tower_to_restore_hp(delta) or _need_back_to_defend_tower(delta)):
		return

	if main_target == null and not hidan_mark and not is_player and not is_controlled:
		var directive := _director_directive()
		if not directive.is_empty() and _apply_director_move(directive, delta):
			return

	if main_target != null or hidan_mark:
		var handled := BattleOverrides.hero_priority(self, _distance_to_target(), delta)
		if handled == 1:
			return
		if handled == 0 and main_target != null and _hero_priority(_distance_to_target(), delta):
			return

	main_target = null
	if not _find_enemy_2(["Frog"]):
		_find_enemy_2(["Tower"])
	if BattleOverrides.hero_fallback(self, delta) == 1:
		return
	if main_target != null:
		var sp := _distance_to_target()
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			_face_towards(sp)
			_move_towards(sp.normalized(), delta)
			return
		if is_free():
			_face_towards(sp)
			if _can[2] and main_target.role == "Frog" and is_base_danger:
				cast_skill(2)
			else:
				start_attack(0)
		return

	_check_healing_state(delta)

func _director_directive() -> Dictionary:
	var b := get_node_or_null("/root/Battle")
	if b == null or not b.has_method("director_order_for"):
		return {}
	return b.director_order_for(self)

func _apply_director_move(d: Dictionary, delta: float) -> bool:
	match str(d.get("mode", "")):
		"retreat":
			return _director_hold_x(_own_base_x(), delta)
		"defend":
			return _director_hold_x(float(d.get("x", _own_base_x())), delta)
		"clear_frogs":
			return _director_clear_frogs(delta)
	return false

func _director_hold_x(x: float, delta: float) -> bool:
	var dx := x - global_position.x
	if absf(dx) <= 24.0:
		if is_free() and state != St.IDLE:
			_play_loop(idle_action)
		return true
	var dir := Vector2(signf(dx), 0.0)
	_face_towards(dir)
	_move_towards(dir, delta)
	return true

func _director_clear_frogs(delta: float) -> bool:
	var frog := _nearest_enemy_role(["Frog"], 100000.0)
	if frog == null:
		return false
	var sp := frog.global_position - global_position
	if absf(sp.x) > 40.0:
		_face_towards(sp)
		_move_towards(sp, delta)
		return true
	if is_free():
		_face_towards(sp)
		start_attack(0)
	return true

func _own_base_x() -> float:
	var b := get_node_or_null("/root/Battle")
	if b != null and b.has_method("base_guard_x"):
		return float(b.base_guard_x(team))
	return 11.0 * TILE if team == 1 else arena_max_x + 32.0 - 11.0 * TILE

func _hero_priority(sp: Vector2, delta: float) -> bool:
	var tgt := main_target
	if tgt == null:
		return false
	var tdef := tgt.defense
	var t_armored := tgt.is_armored
	var t_sticking := tgt.is_sticking
	var can_ougi2 := _can_ougi2 and _ougi2_game_enabled() \
		and not BattleOverrides.ougi2_is_auto(unit_name)

	if can_ougi2 and tdef < 5000 and not t_armored and not t_sticking \
			and BattleOverrides.ougi2_target_ok(self, tgt):
		_face_towards(sp)
		cast_ougi(2)
		return true
	if _can[2] and tdef < 5000:
		_face_towards(sp)
		cast_skill(2)
		return true
	if _can_ougi1 and tdef < 5000:
		if absf(sp.x) > 48.0 or absf(sp.y) > 32.0:
			if can_gear00:
				use_gear(0)
			_move_towards(sp.normalized(), delta)
			return true
		_face_towards(sp)
		cast_ougi(1)
		return true
	if enemy_combat_point > friend_combat_point \
			and absi(enemy_combat_point - friend_combat_point) > _retreat_threshold() \
			and not is_healing:
		if absf(sp.x) < 160.0:
			_step_back2(delta)
		else:
			_play_loop(idle_action)
		return true
	if level >= 2 and _can[1]:
		_face_towards(sp)
		cast_skill(1)
		return true
	if _can[3] and tdef < 5000 and not t_armored and not t_sticking and not is_taunt:
		if absf(sp.x) > 156.0 or absf(sp.y) > 32.0:
			if can_gear00:
				use_gear(0)
			_move_towards(sp.normalized(), delta)
			return true
		if absf(sp.x) < 32.0:
			_step_back(delta)
			return true
		_face_towards(sp)
		cast_skill(3)
		return true
	if absf(sp.x) < 128.0:
		if absf(sp.x) > 32.0 or absf(sp.y) > 32.0:
			_move_towards(sp.normalized(), delta)
			return true
		_face_towards(sp)
		start_attack(0)
		return true
	return false

func _retreat_threshold() -> int:
	return int(AI_RETREAT_THRESHOLD.get(unit_name, 3000))

func _ougi2_game_enabled() -> bool:
	var b := get_node_or_null("/root/Battle")
	if b == null:
		return true
	var v: Variant = b.get("ougi2_enabled")
	return true if v == null else bool(v)

func _distance_to_target() -> Vector2:
	if main_target == null:
		return Vector2.ZERO
	var tp := main_target.global_position
	if main_target.origin_y != 0.0:
		tp.y = main_target.origin_y
	return tp - global_position

func _face_towards(sp: Vector2) -> void:
	if absf(sp.x) > 1.0:
		_set_facing(1 if sp.x > 0.0 else -1)

func _find_enemy_2(roles: Array, search_range := 0.0, from_master := false) -> bool:
	enemy_combat_point = 0
	friend_combat_point = 0
	if role in roles and role != "Clone" and not is_dead and is_shown \
			and not is_guardian():
		friend_combat_point += _combat_point_contribution(s_atk_cp)
	var cur_distance := 0.0
	var find_some := false
	var map_w := arena_max_x + 32.0
	var origin := global_position
	if from_master and master_unit != null and is_instance_valid(master_unit) and not master_unit.is_dead:
		origin = master_unit.global_position
	var search := search_range if search_range > 0.0 else ATTACK_RANGE
	for node in get_tree().get_nodes_in_group("characters"):
		var target := node as BattleCharacter
		if target == null or target == self or target.is_dead or not target.is_shown:
			continue
		if not (target.role in roles):
			continue
		if target.role == "Clone" or target.role == "Bullet" or target.role == "Trap" or target.role == "Kugutsu":
			continue
		var sp := target.global_position - origin
		var dist := sp.length()
		if absf(sp.x) >= search:
			continue
		if target.team == team:
			if absf(sp.x) < TILE * 3.0 and not target.is_guardian():
				friend_combat_point += target._combat_point_contribution(s_atk_cp)
		else:
			if not target.is_guardian():
				enemy_combat_point += target._combat_point_contribution(s_atk_cp)
			if not target.is_invincible \
					and target.global_position.x >= TILE * 3.0 \
					and target.global_position.x <= map_w - TILE * 3.0:
				if cur_distance == 0.0 or dist < cur_distance:
					cur_distance = dist
					main_target = target
					find_some = true
	return find_some

func _combat_point_contribution(obs_cp: Dictionary) -> int:
	var base := 0
	if _can[1]:
		base += int(obs_cp[1])
	if _can[2]:
		base += int(obs_cp[2])
	if _can[2]:
		base += int(obs_cp[3])
	return base + hp \
		+ int(ckr / 15000.0) * int(s_atk_cp[4]) \
		+ int(ckr2 / 25000.0) * int(s_atk_cp[5])

func is_guardian() -> bool:
	return unit_name == "Han" or unit_name == "Roshi"

func _check_retri() -> bool:
	if _can_item and coin >= 50:
		if _is_hardcore_game():
			if battle_condition >= 0:
				if not is_healing:
					if max_hp - hp >= 3000 + gear_recover_value and gear_array.size() > 1:
						use_item()
					elif hp < 5000 and gear_array.size() > 0:
						use_item()
					elif hp < 1500:
						use_item()
			else:
				if max_hp - hp >= 3000 + gear_recover_value and not is_healing and gear_array.size() > 0:
					use_item()
				elif hp < 3000:
					use_item()
		else:
			if hp < 1500 and team == 1:
				use_item()
			if hp < 500 and team == 2:
				use_item()

	if battle_condition >= 0:
		var gate := _push_gate_x()
		if team == 1 and global_position.x >= gate:
			return false
		if team == 2 and global_position.x <= gate:
			return false

	return hp < 1500

func _is_hardcore_game() -> bool:
	var b := get_node_or_null("/root/Battle")
	if b == null:
		return true
	var v: Variant = b.get("hardcore")
	return true if v == null else bool(v)

func _battle_mode_float(key: String, fallback: float) -> float:
	var b := get_node_or_null("/root/Battle")
	if b == null:
		return fallback
	var v: Variant = b.get(key)
	if v == null or not (v is float or v is int):
		return fallback
	return float(v)

func _cheats() -> int:
	var b := get_node_or_null("/root/Battle")
	if b == null:
		return 0
	var v: Variant = b.get("cheats")
	return 0 if v == null else int(v)

func _check_base() -> bool:
	for node in get_tree().get_nodes_in_group("characters"):
		var target := node as BattleCharacter
		if target == null or target.is_dead or target.team == team:
			continue
		if target.role not in ["Hero", "Clone", "Frog"]:
			continue
		var line := _own_base_line()
		if (team == 1 and target.global_position.x <= line) \
				or (team == 2 and target.global_position.x >= line):
			main_target = target
			return true
	return false

func _need_back_to_tower_to_restore_hp(delta: float) -> bool:
	if not _check_retri():
		return false
	if main_target != null:
		if _step_back2(delta):
			if can_gear00 and not is_armored:
				use_gear(0)
			return true
	else:
		if can_gear00:
			use_gear(0)
		if _step_back(delta):
			return true
	return false

func _need_back_to_defend_tower(delta: float) -> bool:
	if not (is_base_danger and _check_base()):
		return false
	var need_back := false
	var line := _own_base_line()
	if team == 2:
		need_back = global_position.x < line
	else:
		need_back = global_position.x > line
	if need_back:
		if can_gear00:
			use_gear(0)
		if _step_back2(delta):
			return true
	return false

func _step_back(delta: float) -> bool:
	var dir := Vector2(-1.0 if team == 1 else 1.0, 0.0)
	if team == 1:
		if global_position.x < TILE * 2.0:
			return false
	else:
		if global_position.x > arena_max_x + 32.0 - TILE * 2.0:
			return false
	_move_towards(dir, delta)
	return true

func _step_back2(delta: float) -> bool:
	if team == 1:
		if global_position.x < TILE * 2.0:
			return false
	else:
		if global_position.x > arena_max_x + 32.0 - TILE * 2.0:
			return false

	var y_top := arena_min_y + TILE * 0.5
	var y_bottom := arena_max_y
	if _back_y == 0.0:
		if randf() > 0.5:
			_dir_y = 1.0 if global_position.y + 96.0 < y_bottom else -1.0
		else:
			_dir_y = -1.0 if global_position.y - 96.0 > y_top else 1.0
		_back_y = global_position.y + _dir_y * 96.0
	else:
		var reached := (_dir_y == 1.0 and global_position.y >= _back_y) \
			or (_dir_y == -1.0 and global_position.y <= _back_y)
		if reached:
			_dir_y = -_dir_y
			_back_y = global_position.y + _dir_y * 96.0
	_back_y = clampf(_back_y, y_top, y_bottom)

	var dir := Vector2(-1.0 if team == 1 else 1.0, _dir_y)
	_move_towards(dir, delta)
	return true

func _check_healing_state(delta: float) -> void:
	if is_healing and float(hp) / maxf(1.0, float(max_hp)) < 1.0:
		if is_free():
			_play_loop(idle_action)
		return
	if can_gear00 and not is_armored:
		use_gear(0)
	_move_towards(Vector2(1.0 if team == 1 else -1.0, 0.0), delta)

func _map_width() -> float:
	return arena_max_x + 32.0

func _own_base_line() -> float:
	return TILE * 11.0 if team == 1 else _map_width() - TILE * 11.0

func _push_gate_x() -> float:
	return _map_width() - TILE * 36.0 if team == 1 else TILE * 36.0

func _in_own_base() -> bool:
	var line := _own_base_line()
	if team == 1:
		return global_position.x <= line
	return global_position.x >= line

func _in_enemy_base() -> bool:
	if team == 1:
		return global_position.x >= arena_max_x + 32.0 - TILE * 2.0
	return global_position.x <= TILE * 2.0

func _update_healing_flag() -> void:
	if is_dead or role != "Hero" or is_guardian() or is_controlled:
		is_healing = false
		return
	is_healing = _in_own_base() and hp < max_hp

func _base_restore_tick() -> void:
	if is_dead or role != "Hero" or is_guardian():
		return
	if _in_enemy_base():
		set_hp(hp - 1000 if hp > 1000 else 100)
	if state == St.IDLE and hp < max_hp:
		_heal(300)
	if is_healing and hp < max_hp:
		_heal(800)
		_spawn_effect("hp_restore")

func _tick_gear_ai(delta: float) -> void:
	_gear_ai_t -= delta
	if _gear_ai_t <= 0.0:
		_gear_ai_t = 4.0
		var prefs := BattleOverrides.gear_prefs(unit_name)
		try_buy_gear(prefs[0], prefs[1], prefs[2])
	try_use_gear6()
	if is_free():
		if can_gear00 and randf() < 0.01:
			use_gear(0)
		elif can_gear03 and randf() < 0.01:
			use_gear(3)

func _find_nearest_enemy() -> BattleCharacter:
	var best: BattleCharacter = null
	var best_d := INF
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.is_dead or c.team == team:
			continue
		if c.role == "Bullet" or c.role == "Trap":
			continue
		var d := global_position.distance_squared_to(c.global_position)
		if d < best_d:
			best_d = d
			best = c
	return best

func _handle_frog_ai(delta: float) -> void:
	if is_dead or not _is_move_free():
		return
	if main_target == null or main_target.is_dead:
		main_target = _find_frog_target()
	if main_target != null and not main_target.is_dead:
		var sp := main_target.global_position - global_position
		if absf(sp.x) > 64.0 and main_target.role != "Frog" and main_target.role != "Tower":
			main_target = null

	if main_target != null and not main_target.is_dead:
		var sp := main_target.global_position - global_position
		if absf(sp.x) > 1.0:
			_set_facing(1 if sp.x > 0.0 else -1)
		if absf(sp.x) > 40.0 or absf(sp.y) > 10.0:
			_move_towards(sp, delta)
		elif state != St.NATTACK:
			start_attack(0)
		return

	var dir_x := 1.0 if team == 1 else -1.0
	var dy := main_pos_y - global_position.y
	var dir := Vector2(dir_x, 0.0)
	if absf(dy) > 8.0:
		dir = Vector2(dir_x, signf(dy)).normalized()
	if state != St.WALK:
		_play_loop(walk_action)
	_move_towards(dir, delta)

func _move_towards(dir: Vector2, _delta: float = 0.0) -> void:
	if state != St.WALK:
		_play_loop(walk_action)
	var m := maxf(absf(dir.x), absf(dir.y))
	_ai_walk_dir = dir / m if m > 0.0001 else Vector2.ZERO

func _walk_step(dir: Vector2, delta: float) -> void:
	var step := walk_speed * SPEED_SCALE * delta
	var next := global_position + dir * step
	next.x = clampf(next.x, arena_min_x, arena_max_x)
	next.y = clampf(next.y, arena_min_y, arena_max_y)
	if ai_enabled and is_healing:
		var line := _own_base_line()
		if team == 1:
			next.x = minf(next.x, line)
		else:
			next.x = maxf(next.x, line)
	global_position = next
	if absf(dir.x) > 0.0001:
		_set_facing(1 if dir.x > 0.0 else -1)

func _find_frog_target() -> BattleCharacter:
	var frog := _nearest_enemy_role(["Frog"], GameData.ATTACK_RANGE)
	if frog != null:
		return frog
	var hero := _nearest_enemy_role(["Hero", "Clone"], 64.0)
	if hero != null:
		return hero
	return _nearest_enemy_role(["Tower"], GameData.ATTACK_RANGE)

func _nearest_enemy_role(role_list: Array, max_dist_x: float) -> BattleCharacter:
	var best: BattleCharacter = null
	var best_d := INF
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.is_dead or c.team == team:
			continue
		if not (c.role in role_list):
			continue
		var sp := c.global_position - global_position
		if absf(sp.x) > max_dist_x:
			continue
		var d := sp.length()
		if d <= best_d:
			best_d = d
			best = c
	return best

func _anim_info(action_name: String) -> Dictionary:
	match action_name:
		"Idle":
			return {"fps": 5.0, "loop": true, "to_idle": false}
		"Walk":
			return {"fps": 10.0, "loop": true, "to_idle": false}
		"KnockDown", "Hurt":
			return {"fps": 10.0, "loop": false, "to_idle": true}
		"AirHurt", "Float", "Dead":
			return {"fps": 10.0, "loop": false, "to_idle": false}
		_:
			return {"fps": 10.0, "loop": false, "to_idle": true}

func _idle_clear() -> void:
	hit_one = false
	catch_one = false
	is_sticking = false
	sticker = null
	knock_length = 0
	knock_direction = false
	hurt_from_left = false
	hurt_from_right = false
	origin_y = 0.0

func _play_loop(action_name: String) -> void:
	if not actions.has(action_name):
		return
	_action = action_name
	_looping = true
	_timeline = []
	_wait_t = 0.0
	if action_name == idle_action:
		state = St.IDLE
		_idle_clear()
	elif action_name == walk_action:
		state = St.WALK
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(action_name):
		sprite.sprite_frames.set_animation_loop(action_name, true)
		if action_name == idle_action:
			sprite.sprite_frames.set_animation_speed(action_name, 5.0)
		sprite.play(action_name)
	elif sprite.sprite_frames and sprite.sprite_frames.has_animation("Idle"):
		sprite.play("Idle")
	_sync_sprite_offset()

func _start_action(action_name: String, new_state: int = -1) -> void:
	if not actions.has(action_name):
		return
	_action = action_name
	_looping = false
	_frame_t = 0.0
	_wait_t = 0.0
	_arc_freeze_t = 0.0
	_ti = 0
	_timeline = _build_timeline(actions[action_name])
	if new_state >= 0:
		state = new_state
	sprite.stop()
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(action_name):
		sprite.animation = action_name
	sprite.frame = 0
	_sync_sprite_offset()

func _build_timeline(action: Dictionary) -> Array:
	var tl: Array = []
	var fi := 0
	for step in action.get("steps", []):
		if step.get("kind") == "frame":
			tl.append({"t": "frame", "i": fi})
			fi += 1
		else:
			tl.append({"t": "event", "type": step.get("type", ""), "value": step.get("value", "")})
	return tl

func _drive_timeline(delta: float) -> void:
	if _action == "":
		return
	if _looping:
		return
	var info := _anim_info(_action)
	if info.loop:
		return
	var fps: float = info.fps
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(_action):
		var sf_speed := sprite.sprite_frames.get_animation_speed(_action)
		if sf_speed > 0.0:
			fps = sf_speed
	var frame_time := 1.0 / maxf(fps, 0.001)
	if _wait_t > 0.0:
		_wait_t -= delta
		if _wait_t > 0.0:
			return
		delta = -_wait_t
		_wait_t = 0.0
		_ti += 1
	var action := _action
	var tl := _timeline
	var remaining := delta
	while true:
		if _action != action or not is_same(_timeline, tl):
			return
		if _ti >= _timeline.size():
			if _hold_t > 0.0:
				return
			_finish_action()
			return
		var item: Dictionary = _timeline[_ti]
		if item.t == "frame":
			if _arc_freeze_t > 0.0:
				return
			if sprite.sprite_frames and sprite.sprite_frames.has_animation(_action):
				if item.i >= sprite.sprite_frames.get_frame_count(_action):
					_ti += 1
					continue
				sprite.frame = item.i
				_sync_sprite_offset()
			_frame_t += remaining
			remaining = 0.0
			if _frame_t < frame_time:
				return
			_frame_t -= frame_time
			_ti += 1
			continue
		else:
			var wait := _dispatch_event(item.type, item.value)
			if wait > 0.0:
				if wait > remaining:
					_wait_t = wait - remaining
					return
				remaining -= wait
			_ti += 1
			continue

func _finish_action() -> void:
	match _action:
		"Dead":
			_finish_dead()
			return
		"Float":
			return
		"AirHurt":
			if _arc_active:
				return
	if is_player and not is_dead and attack_held \
			and state in [St.NATTACK, St.SATTACK, St.OATTACK, St.O2ATTACK] \
			and not (_action == nattack_action and _nattack_cut):
		state = St.IDLE
		start_attack(0)
		return
	if is_dead:
		return
	match _action:
		"Hurt", "KnockDown", "AirHurt":
			state = St.IDLE
			_play_loop(idle_action)
		_:
			if state == St.WALK:
				_play_loop(walk_action)
			else:
				state = St.IDLE
				_play_loop(idle_action)

func _finish_dead() -> void:
	if _dead_removed:
		return
	_dead_removed = true
	if reborn_enabled and role == "Hero":
		_start_reborn()
		return
	queue_free()

func _start_reborn() -> void:
	is_shown = false
	_invis_t = 0.0
	if sprite:
		sprite.visible = true
		sprite.modulate.a = 1.0
	if _hp_bar:
		_hp_bar.visible = false
	if _heart_effect != null and is_instance_valid(_heart_effect):
		_heart_effect.visible = false
	if _bamen_effect != null and is_instance_valid(_bamen_effect):
		_bamen_effect.visible = false
	_reborn_t = 3.0 if _suicide_reborn else maxf(0.5, reborn_time)
	_suicide_reborn = false
	if hypercore_zero_respawn_on():
		_reborn_t = 0.0
		_revive()
		return

	var corpse_y := _corpse_center_y()
	_reborn_skull = Sprite2D.new()
	_reborn_skull.texture = UiAtlas.texture("Report", "skull.png")
	_reborn_skull.position = Vector2(0, corpse_y)
	_reborn_skull.z_index = 120
	add_child(_reborn_skull)

	_reborn_label = Label.new()
	_reborn_label.text = str(int(ceil(_reborn_t)))
	_reborn_label.add_theme_font_size_override("font_size", 14)
	_reborn_label.add_theme_color_override("font_color", Color.WHITE)
	_reborn_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_reborn_label.add_theme_constant_override("outline_size", 3)
	_reborn_label.position = Vector2(9, corpse_y - 10.0)
	_reborn_label.z_index = 121
	add_child(_reborn_label)

func _corpse_center_y() -> float:
	var h := body_h
	if sprite != null and sprite.sprite_frames != null:
		var anim := sprite.animation
		if sprite.sprite_frames.has_animation(anim):
			var count := sprite.sprite_frames.get_frame_count(anim)
			if count > 0:
				var tex := sprite.sprite_frames.get_frame_texture(anim, clampi(sprite.frame, 0, count - 1))
				if tex != null:
					h = float(tex.get_height())
	return -h * 0.5

func _tick_reborn(delta: float) -> void:
	_reborn_t -= delta
	if _reborn_label != null:
		_reborn_label.text = str(maxi(0, int(ceil(_reborn_t))))
	if _reborn_t <= 0.0:
		_revive()

func _revive() -> void:
	is_dead = false
	state = St.IDLE
	_dead_removed = false
	hit_one = false
	catch_one = false
	is_sticking = false
	is_invincible = false
	is_armored = unit_name in BattleOverrides.BASE_ARMOR
	is_taunt = false
	has_armor_broken = false
	only_skill_locked = false
	all_attack_locked = false
	_hold_t = 0.0
	origin_y = 0.0
	_arc_active = false
	_arc_freeze_t = 0.0
	_move_t = 0.0
	_charge_collide = false
	_cur_hit = ""
	sticker = null
	_phase_t = 0.0
	modulate.a = 1.0
	resume_action()
	_reapply_gear_on_reborn()
	if respawn_swap:
		var battle := get_node_or_null("/root/Battle")
		if battle != null and battle.has_method("swap_respawn_unit"):
			battle.swap_respawn_unit(self)
	if _reborn_skull != null:
		_reborn_skull.queue_free()
		_reborn_skull = null
	if _reborn_label != null:
		_reborn_label.queue_free()
		_reborn_label = null
	global_position = spawn_point
	modulate.a = 1.0
	_set_visible(true)
	set_hp(max_hp)
	_set_facing(1 if team == 1 else -1)
	_play_loop(idle_action)
	health_changed.emit(hp, max_hp)
	if level < 4:
		add_experience(_exp_bound())

func _reapply_gear_on_reborn() -> void:
	walk_speed = 224.0
	_speed_buff_t = 0.0
	for g in [0, 3, 6]:
		_gear_cd[g] = 0.0
	can_gear00 = 0 in gear_array
	can_gear03 = 3 in gear_array
	can_gear06 = 6 in gear_array
	if 4 in gear_array:
		has_armor_broken = true

func reapply_gear_passives() -> void:
	for g in gear_array:
		_apply_gear_passive(int(g))

func _exp_bound() -> int:
	var b := get_node_or_null("/root/Battle")
	if b == null:
		return 25
	if team == 1:
		return int(b.k_exp_bound)
	return int(b.a_exp_bound)

func is_free() -> bool:
	return state == St.IDLE or state == St.WALK or state == St.NATTACK

func start_attack(_kind: int) -> void:
	if not _is_move_free() or is_dead:
		return
	if all_attack_locked and not only_skill_locked:
		return
	if not actions.has("nAttack"):
		return
	_cur_atk = n_attack.duplicate()
	_cur_atk.value = int(_cur_atk.value)
	_cur_hit = ""
	_nattack_hits = 0
	_nattack_cut = false
	_start_action(nattack_action, St.NATTACK)
	_swing_attached_susanoo()

func press_attack() -> void:
	attack_held = true
	start_attack(0)

func release_attack() -> void:
	attack_held = false
	if _action == nattack_action:
		_nattack_cut = true

func _nattack_detonates() -> bool:
	var act: Dictionary = actions.get(nattack_action, {})
	for step in act.get("steps", []):
		if str(step.get("type", "")) == "setDetonation":
			return true
	return false

func _ai_nattack_unreachable() -> bool:
	if is_player or not ai_enabled:
		return false
	if _nattack_detonates():
		return false
	var tgt := main_target
	if tgt == null:
		return false
	if not is_instance_valid(tgt) or tgt.is_dead:
		return true
	var sp := _distance_to_target()
	var a := n_attack
	var reach_x := float(a.rx) + (_hit_width() + tgt._hit_width()) * 0.5
	if str(a.type) == "aAttack":
		if absf(sp.x) > reach_x:
			return true
	else:
		if facing > 0 and sp.x <= 0.0:
			return true
		if facing < 0 and sp.x >= 0.0:
			return true
		if absf(sp.x) > reach_x:
			return true
	if tgt.role == "Tower":
		return false
	return absf(sp.y) > float(a.ry)

func _swing_attached_susanoo() -> void:
	if unit_name != "ImmortalSasuke":
		return
	for mo in monster_array:
		if mo != null and is_instance_valid(mo) and mo.unit_name == "SasukeSusano" \
				and not mo.is_dead:
			mo.start_attack(0)

func cast_skill(idx: int) -> void:
	if not is_free() or is_dead:
		return
	if all_attack_locked:
		return
	if is_player and only_skill_locked:
		return
	if idx < 1 or idx > 3:
		return
	var action_name: String = skill_action.get(idx, "skill%02d" % idx)
	if not actions.has(action_name):
		return
	if BattleOverrides.skill_locked(self, idx, false):
		return
	if not cooldown_bypass():
		if not _can[idx]:
			return
		_can[idx] = false
		_cd[idx] = _cd_max[idx]
	var atk: Dictionary = skills.get(idx, _atk(0, "aAttack", 32, 48)).duplicate()
	_cur_atk = atk
	_cur_hit = ""
	_reveal_on_cast()
	_start_action(action_name, St.SATTACK)

func cast_ougi(idx: int, force := false) -> void:
	if is_dead:
		return
	if not force:
		if not is_free():
			return
		if all_attack_locked:
			return
		if ougi_locked and is_player:
			return
		if BattleOverrides.skill_locked(self, idx, true):
			return
		if not cooldown_bypass():
			if idx == 1:
				if ckr < 15000 or not ougi1_unlocked:
					return
				ckr -= 15000
			else:
				if ckr2 < 25000 or not ougi2_unlocked:
					return
				ckr2 -= 25000
	var action_name: String = skill_action.get(idx + 3, "skill%02d" % (idx + 3))
	if not actions.has(action_name):
		return
	var atk: Dictionary = skills.get(idx + 3, _atk(0, "aAttack", 32, 48)).duplicate()
	_cur_atk = atk
	_cur_hit = ""
	_reveal_on_cast()
	_start_action(action_name, St.OATTACK if idx == 1 else St.O2ATTACK)

func use_item() -> void:
	if is_dead:
		return
	if not is_free() and not _can_item_while_hurt():
		return
	if not cooldown_bypass():
		if not _can_item:
			return
		_can_item = false
		_item_cd = 3.0
	_heal(3000 + gear_recover_value)
	_spawn_effect("hp_restore")
	if unit_name in ["Kankuro", "Chiyo", "Kiba", "Kakuzu"]:
		for mo in monster_array:
			if mo != null and not mo.is_dead and mo.role != "Trap":
				mo._heal(3000 + mo.gear_recover_value)

func _can_item_while_hurt() -> bool:
	if not is_player or ai_enabled:
		return false
	return state in [St.HURT, St.KNOCKDOWN, St.FLOAT, St.AIRHURT]

static func gear_cost(gear_type: int) -> int:
	return 500 if gear_type % 3 == 0 else 1000

static func gear_name(gear_type: int) -> String:
	return "Gear%02d" % gear_type

func set_gear(gear_type: int) -> bool:
	if not gear_enabled or gear_type < 0 or gear_type > 8:
		return false
	if gear_array.size() > 2:
		return false
	var cost := gear_cost(gear_type)
	if coin < cost:
		return false
	gear_array.append(gear_type)
	coin -= cost
	_apply_gear_passive(gear_type)
	return true

func _apply_gear_passive(gear_type: int) -> void:
	match gear_type:
		0:
			can_gear00 = true
		1:
			gear_ckr_value = 25
		2:
			is_attack_gain_ckr = true
		3:
			can_gear03 = true
		4:
			n_attack.value = int(n_attack.value) + 160
			has_armor_broken = true
		5:
			is_gear_cd = true
			for i in [1, 2, 3]:
				_cd_max[i] = maxf(1.0, float(_cd_max[i]) - 5.0)
		6:
			can_gear06 = true
		7:
			gear_recover_value = 3000
		8:
			max_hp += 6000
			has_armor = true
			_update_hp_bar()
			health_changed.emit(hp, max_hp)

func try_buy_gear(g1: int, g2: int, g3: int) -> void:
	if coin < 500 or gear_array.size() >= 3:
		return
	var pick := g1
	if gear_array.size() == 1:
		pick = g2
	elif gear_array.size() == 2:
		pick = g3
	set_gear(pick)

func try_use_gear6() -> void:
	if not can_gear06 or is_dead:
		return
	if state not in [St.FLOAT, St.HURT, St.KNOCKDOWN, St.AIRHURT]:
		return
	if float(hp) / maxf(1.0, float(max_hp)) >= 0.5:
		return
	if is_armored or is_invincible:
		return
	use_gear(6)

func use_gear(gear_type: int) -> void:
	if is_dead or not gear_enabled or is_controlled:
		return
	match gear_type:
		0:
			if not can_gear00 or walk_speed != 224.0:
				return
			if state not in [St.IDLE, St.WALK, St.NATTACK]:
				return
			can_gear00 = false
			_gear_cd[0] = 15.0
			walk_speed = 320.0
			_speed_buff_t = 6.0
			_cloak(3.0)
			_play_sound("Audio/Effect/suzou_effect.ogg")
		3:
			if not can_gear03:
				return
			can_gear03 = false
			_gear_cd[3] = 15.0
			spawn_mon("Traps")
		6:
			if not can_gear06:
				return
			can_gear06 = false
			_gear_cd[6] = 15.0
			if is_armored or is_invincible:
				return
			if state not in [St.IDLE, St.WALK, St.FLOAT, St.AIRHURT, St.HURT, St.KNOCKDOWN]:
				return
			_gear_escape()

func _enable_gear(gear_type: int) -> void:
	match gear_type:
		0:
			can_gear00 = true
		3:
			can_gear03 = true
		6:
			can_gear06 = true

func _gear_escape() -> void:
	is_sticking = false
	catch_one = false
	if state in [St.FLOAT, St.AIRHURT, St.JUMP] and origin_y != 0.0:
		global_position.y = origin_y
		origin_y = 0.0
	_arc_active = false
	_hold_t = 0.0
	state = St.IDLE
	_play_loop(idle_action)
	_spawn_effect("tishen")
	_play_sound("Audio/Effect/poof2.ogg")
	_cloak(1.0)

func _cloak(duration: float) -> void:
	_invis_t = maxf(_invis_t, duration)
	if team == _hp_player_team():
		is_shown = false
		if sprite:
			sprite.visible = true
			sprite.modulate.a = 0.5
		if _hp_bar:
			_hp_bar.visible = false
		if _heart_effect != null and is_instance_valid(_heart_effect):
			_heart_effect.visible = false
		if _bamen_effect != null and is_instance_valid(_bamen_effect):
			_bamen_effect.visible = false
		return
	_set_visible(false)

func _reveal_on_cast() -> void:
	if not is_shown:
		_invis_t = 0.0
		_set_visible(true)

func is_gear_cooling(gear_type: int) -> bool:
	return float(_gear_cd.get(gear_type, 0.0)) > 0.0

func _increase_ckr(value: int) -> void:
	if value <= 0:
		return
	ckr = mini(ckr + value, 45000)
	ckr2 = mini(ckr2 + value, 50000)

func _attack(hit_type: String) -> void:
	_cur_hit = hit_type
	if state == St.HURT and unit_name in ["Sasuke", "ImmortalSasuke", "NarakaPath"]:
		_heal(260)
		var s1: Dictionary = spc_skills.get(1, {})
		if not s1.is_empty():
			_cur_atk = s1.duplicate()
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.team == team or c.is_dead:
			continue
		if c.role == "Bullet" or c.role == "Trap":
			continue
		c.receive_attack(self)

func receive_attack(attacker: BattleCharacter) -> void:
	if attacker == null or is_dead:
		return
	if not BattleOverrides.on_accept_attack(self, attacker):
		return
	if not is_shown:
		return
	if is_invincible:
		return
	match role:
		"Tower":
			_receive_tower(attacker)
		_:
			_receive_hero(attacker)

func receive_bullet(attacker: BattleCharacter) -> void:
	if attacker == null or is_dead:
		return
	if not BattleOverrides.on_accept_attack(self, attacker):
		return
	if not is_shown:
		return
	if is_invincible:
		return
	slayer = attacker
	_react_to_hit(attacker, attacker._cur_hit)
	if BattleOverrides.on_bullet_hit(self, attacker):
		apply_damage(attacker)
	if attacker.unit_name == "Shintenshin":
		_apply_mind_control(attacker)

func _apply_mind_control(bullet: BattleCharacter) -> void:
	if bullet._shintenshin_caught:
		return
	if role != "Hero" or is_guardian() or is_dead or is_controlled:
		return
	var ino := bullet.master_unit
	if ino == null or not is_instance_valid(ino) or ino.is_dead:
		return
	bullet._shintenshin_caught = true
	is_controlled = true
	controller = ino
	_mc_saved = {"team": team, "ai": ai_enabled, "is_player": is_player}
	team = ino.team
	if ino.is_player:
		_mc_player_body = true
		is_player = true
		ai_enabled = false
		ino.is_player = false
		ino.ai_enabled = false
		ino._mc_handed = true
	else:
		_mc_player_body = false
		is_player = false
		ai_enabled = true
	if state != St.DEAD:
		state = St.IDLE
		_play_loop(idle_action)
	ino._begin_mind_control()
	if _mc_player_body:
		var battle := get_node_or_null("/root/Battle")
		if battle != null and battle.has_method("set_controlled_hero"):
			battle.set_controlled_hero(self)

func _begin_mind_control() -> void:
	if is_dead:
		return
	_mc_left = 15.0
	is_armored = true
	is_invincible = false
	_start_action("skill10")

func _release_mind_control() -> void:
	_mc_left = 0.0
	is_armored = false
	if _mc_handed:
		_mc_handed = false
		is_player = true
		ai_enabled = false
		var battle := get_node_or_null("/root/Battle")
		if battle != null and battle.has_method("set_controlled_hero"):
			battle.set_controlled_hero(self)
	if not is_dead:
		state = St.IDLE
		_play_loop(idle_action)
	for node in get_tree().get_nodes_in_group("characters"):
		var victim := node as BattleCharacter
		if victim != null and victim.is_controlled and victim.controller == self:
			victim._release_control()

func _release_control() -> void:
	is_controlled = false
	_mc_player_body = false
	team = int(_mc_saved.get("team", team))
	ai_enabled = bool(_mc_saved.get("ai", ai_enabled))
	is_player = bool(_mc_saved.get("is_player", is_player))
	controller = null
	_mc_saved = {}
	if state != St.DEAD:
		state = St.IDLE
		_play_loop(idle_action)

func _receive_tower(attacker: BattleCharacter) -> void:
	if attacker._cur_hit in ["f_hit", "c_hit", "o_hit", "b_hit", "bc_hit"]:
		return
	if _x_overlap(attacker):
		apply_damage(attacker)

func _receive_hero(attacker: BattleCharacter) -> void:
	if not _x_overlap(attacker):
		return
	if attacker._cur_hit == "":
		return
	attacker.hit_one = true
	slayer = attacker
	_react_to_hit(attacker, attacker._cur_hit)
	if BattleOverrides.on_hit(self, attacker):
		apply_damage(attacker)

func _hit_width() -> float:
	if sprite != null and sprite.sprite_frames != null \
			and sprite.sprite_frames.has_animation(sprite.animation):
		var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if tex != null:
			return maxf(body_w, float(tex.get_width()))
	return body_w

func _x_overlap(attacker: BattleCharacter) -> bool:
	var a := attacker._cur_atk
	var distance_x := attacker.global_position.x - global_position.x
	var atk_range_x := float(a.rx) + (attacker._hit_width() + _hit_width()) * 0.5
	var ax: float = absf(attacker.global_position.x - global_position.x)
	var hit_x := false
	if str(a.type) == "aAttack":
		hit_x = ax <= atk_range_x
	else:
		if attacker.facing > 0 and distance_x < 0.0 and -distance_x < atk_range_x:
			hurt_from_left = true
			hit_x = true
		elif attacker.facing < 0 and distance_x > 0.0 and distance_x < atk_range_x:
			hurt_from_right = true
			hit_x = true
	if not hit_x:
		return false
	if role == "Tower":
		return true
	var attacker_y := attacker.origin_y if attacker.state == St.JUMP and attacker.origin_y != 0.0 else attacker.global_position.y
	var my_y := origin_y if state in [St.FLOAT, St.JUMP, St.AIRHURT] and origin_y != 0.0 else global_position.y
	return absf(my_y - attacker_y) <= float(a.ry)

func _react_to_hit(attacker: BattleCharacter, hit_type: String) -> void:
	if role == "Frog":
		_react_frog_hit(attacker, hit_type)
		return
	match hit_type:
		"l_hit":
			if not is_armored:
				knock_length = 32
			_hurt()
		"c_hit", "bc_hit":
			if not is_armored:
				knock_length = 1
			BattleOverrides.on_c_hit(self, attacker)
			sticker = attacker
			_hurt()
		"sl_hit":
			if not is_armored:
				knock_length = 1
			_hurt()
			if walk_speed == 224.0:
				walk_speed = 112.0
				_speed_buff_t = 3.0
		"ts_hit":
			if not is_armored:
				knock_length = 1
			var ts_caught := _hurt()
			if ts_caught and (not attacker.catch_one or attacker.unit_name == "FakeMinato"):
				attacker.catch_one = true
				var ts_master := attacker.master_unit
				if ts_master != null and not ts_master.is_dead:
					var ts_off := 64.0 if attacker.unit_name == "FakeMinato" else 48.0
					var ts_oy := 2.0 if attacker.unit_name == "FakeMinato" else 0.0
					global_position = Vector2(
						ts_master.global_position.x + (-ts_off if ts_master.facing < 0 else ts_off),
						ts_master.global_position.y + ts_oy)
		"o_hit":
			if not is_armored:
				knock_length = 48
			knock_direction = attacker.facing < 0
			_hard_hurt(0.5, false, false)
		"o2_hit":
			if not is_armored:
				knock_length = 1
			knock_direction = attacker.facing < 0
			if _hard_hurt(1.0, false, false):
				_spawn_effect("stun")
		"ob_hit":
			if not is_armored:
				knock_length = 1
			knock_direction = attacker.facing < 0
			if _hard_hurt(2.0, false, false):
				_spawn_effect("stun")
			_apply_deheal(attacker)
		"ct_hit":
			if attacker.catch_one:
				return
			var shika := BattleOverrides.shikamaru_catch_master(attacker)
			if shika != null:
				var dur := 6.0 if attacker.unit_name == "KageHand" else 3.0
				if _hard_hurt(dur, false, true):
					attacker.catch_one = true
					global_position = Vector2(
						attacker.global_position.x, attacker.global_position.y - 1.0)
					if attacker.unit_name == "KageHand":
						attacker.latch(dur)
						BattleOverrides.start_lost_blood(self, shika, dur)
				return
			if attacker.unit_name == "Kakuzu" and attacker.master_unit == null:
				if not is_armored:
					knock_length = 1
				if _hard_hurt(1.5, false, true):
					attacker.catch_one = true
					global_position = Vector2(
						attacker.global_position.x + (-28.0 if attacker.facing < 0 else 28.0),
						attacker.global_position.y + 1.0)
					_set_facing(-attacker.facing)
				return
			if attacker.unit_name in ["Kuroari", "Shenwei", "Shenwei2", "Sabaku"]:
				if _hard_hurt(3.0, true, false):
					attacker.catch_one = true
					_schedule_re_catch(2.9)
				return
			if attacker.unit_name == "SandBall":
				if _hard_hurt(1.0, true, false):
					attacker.catch_one = true
					_schedule_re_catch(0.9)
				return
			if attacker.unit_name in ["Lee", "RockLee"]:
				if _hard_hurt(1.0, true, false):
					attacker.catch_one = true
					_schedule_re_catch(1.1)
				return
			if attacker.unit_name == "Parents":
				if _hard_hurt(2.0, false, true):
					attacker.catch_one = true
					global_position = Vector2(
						attacker.global_position.x + 2.0,
						attacker.global_position.y + 2.0)
				return
			var ct_master := attacker.master_unit
			if ct_master != null and is_instance_valid(ct_master) \
					and ct_master.unit_name == "Itachi":
				if _hard_hurt(3.0, false, true):
					attacker.catch_one = true
					global_position = Vector2(
						attacker.global_position.x + 2.0,
						attacker.global_position.y + 2.0)
				return
			_hard_hurt(0.6, false, true)
			attacker.catch_one = true
		"f_hit", "bf_hit":
			_auto_flip(attacker)
			_float_up(64.0, true)
		"f2_hit":
			_auto_flip(attacker)
			_float_up(128.0, true)
		"b_hit":
			_auto_flip(attacker)
			_float_up(16.0, false)
		"ab_hit":
			_absorb(attacker.global_position, true)
		"s_hit":
			_absorb(attacker.global_position, false)
		"ac_hit":
			if state == St.FLOAT or state == St.AIRHURT:
				_air_hurt()
			else:
				if not is_armored:
					knock_length = 1
				_hurt()

func _react_frog_hit(attacker: BattleCharacter, hit_type: String) -> void:
	match hit_type:
		"o_hit":
			if not is_armored:
				knock_length = 48
			knock_direction = attacker.facing < 0
			_hurt()
		"ac_hit":
			_air_hurt()
		"f_hit", "bf_hit":
			_auto_flip(attacker)
			_float_up(64.0, true)
		"f2_hit":
			_auto_flip(attacker)
			_float_up(128.0, true)
		"b_hit":
			_auto_flip(attacker)
			_float_up(16.0, false)
		"ab_hit":
			_absorb(attacker.global_position, true)
		"s_hit":
			_absorb(attacker.global_position, false)

func apply_damage(attacker: BattleCharacter, override_value: int = -1, effect_override: String = "") -> void:
	if is_dead:
		return
	if role == "Tower" and not _damages_tower(attacker):
		return
	slayer = attacker
	var attack_value := int(attacker._cur_atk.value) if override_value < 0 else override_value
	var hit_type := (attacker._cur_hit if effect_override == "" else effect_override)
	if hit_type == "":
		hit_type = "n_hit"

	var critical := randi_range(0, CRIT_RANGE - 1)
	var real := 0
	var cannot_miss := false
	if attacker.unit_name == "Hiruzen" and attacker.state == St.O2ATTACK:
		cannot_miss = true

	if cannot_miss:
		real = attack_value + critical
	elif attacker.has_armor_broken \
			and (attacker.master_unit != null or attacker.state == St.NATTACK):
		real = attack_value + critical
	elif attack_value <= defense:
		real = critical
	else:
		real = attack_value - defense + critical
		var decrease := 0.0
		if has_armor_meta():
			decrease += 0.25
		decrease += BattleOverrides.damage_reduction(self)
		if real < int(real * decrease):
			real = 0
		else:
			real = int(real * (1.0 - decrease))

	real = maxi(real, 0)
	set_hp(hp - real)
	_apply_hit_ckr(attacker, real)
	_spawn_damage_text(real, critical, attacker)
	if attacker.role != "Frog" and role != "Frog":
		_spawn_hit_spark(hit_type)
	if hp <= 0:
		if BattleOverrides.on_lethal(self):
			return
		_die()

func _damages_tower(attacker: BattleCharacter) -> bool:
	if attacker == null or not is_instance_valid(attacker):
		return false
	if attacker._is_basic:
		return true
	if attacker.state != St.NATTACK and attacker.state != St.SATTACK \
			and attacker.state != St.OATTACK and attacker.state != St.O2ATTACK:
		return false
	var hit := attacker._cur_hit
	if hit in ["f_hit", "c_hit", "o_hit", "b_hit", "bc_hit"]:
		return false
	if str(attacker._cur_atk.type) == "nAttack":
		return true
	return hit == "n_hit"

func _apply_hit_ckr(attacker: BattleCharacter, real: int) -> void:
	var current_attacker := attacker.master_unit if attacker.master_unit != null else attacker
	var gain_ckr := current_attacker.is_attack_gain_ckr
	var halve := _cheats() >= GameData.MAX_CHEATS

	if role == "Clone" and master_unit != null and not master_unit.is_controlled:
		var clone_gain := 0
		match unit_name:
			"Naruto":
				clone_gain = int(real * 15 / 100.0)
			"SageNaruto":
				clone_gain = int(real * 25 / 100.0)
			"RikudoNaruto":
				clone_gain = int(real * 35 / 100.0)
		if halve:
			clone_gain /= 2
		if gain_ckr:
			var clone_cut := int(clone_gain * 25 / 100.0)
			clone_gain = 0 if clone_gain <= clone_cut else clone_gain - clone_cut
		master_unit._increase_ckr(clone_gain)
	elif not is_controlled:
		var victim_gain := real
		if level == 5:
			victim_gain = real + int(real * 5 / 100.0)
		elif level == 6:
			victim_gain = real + int(real * 10 / 100.0)
		victim_gain += int(real * gear_ckr_value / 100.0)
		if halve:
			victim_gain /= 2
		if gain_ckr:
			var victim_cut := int(victim_gain * 25 / 100.0)
			victim_gain = 0 if victim_gain <= victim_cut else victim_gain - victim_cut
		var gainable := true
		if unit_name == "Tsunade" and _skill_change_buff != 0:
			gainable = false
		if attacker.unit_name == "Hinata" and attacker._buff_skill_up != 0:
			gainable = false
		if gainable:
			_increase_ckr(victim_gain)

	if role == "Hero" and not current_attacker.is_controlled:
		var attacker_gain := 0
		if attacker.unit_name == "Kisame" and attacker._skill_change_buff != 0:
			attacker_gain = int(real * (80 if attacker.is_attack_gain_ckr else 65) / 100.0)
		elif current_attacker.is_attack_gain_ckr:
			attacker_gain = int(real * 15 / 100.0)
		if attacker_gain != 0:
			current_attacker._increase_ckr(attacker_gain)

func _spawn_hit_spark(hit_type: String) -> void:
	var battle := get_node_or_null("/root/Battle")
	if battle == null:
		return
	if battle.has_method("spawn_effect"):
		battle.spawn_effect(hit_type, self)

func has_armor_meta() -> bool:
	return has_armor

func set_hp(value: int) -> void:
	hp = clampi(value, 0, max_hp)
	health_changed.emit(hp, max_hp)
	_update_hp_bar()

func _spawn_damage_text(value: int, critical: int, attacker: BattleCharacter) -> void:
	if value <= 0:
		return
	var outgoing := attacker != null and attacker.is_player_owned()
	var incoming := is_player and not outgoing
	if not outgoing and not incoming:
		return
	var node := get_node_or_null("/root/Battle")
	if node != null and node.has_method("spawn_damage_text"):
		node.spawn_damage_text(global_position + Vector2(0, -body_h), value,
			critical, incoming)

func _hurt() -> bool:
	if state in [St.SATTACK, St.JUMP, St.OATTACK, St.O2ATTACK, St.FLOAT, St.DEAD, St.KNOCKDOWN, St.AIRHURT]:
		return false
	if is_sticking or catch_one or is_armored:
		return false
	if BattleOverrides.hurt_immune(self):
		return false
	state = St.HURT
	_start_action(hurt_action, St.HURT)
	return true

func _hard_hurt(duration: float, catch_flag := false, stick := true) -> bool:
	if is_armored or is_sticking or catch_one:
		return false
	if state in [St.DEAD, St.AIRHURT]:
		return false
	if state == St.O2ATTACK:
		return false
	if BattleOverrides.hurt_immune(self):
		return false
	if state in [St.FLOAT, St.AIRHURT, St.JUMP]:
		global_position.y = origin_y
		origin_y = 0.0
	if catch_flag:
		is_shown = false
		_set_visible(false)
	if stick:
		is_sticking = true
		sticker = slayer
	if _absorb_tw != null and _absorb_tw.is_valid():
		_absorb_tw.kill()
	state = St.HURT
	_start_action(hurt_action, St.HURT)
	_wait_t = 0.0
	_hold_t = duration
	return true

func latch(duration: float) -> void:
	if duration <= 0.0 or is_dead:
		return
	_looping = true
	_timeline = []
	_wait_t = 0.0
	_latch_poll(duration, 0.0)

func _latch_poll(duration: float, elapsed: float) -> void:
	if is_dead:
		return
	var tree := get_tree()
	if tree == null:
		return
	var t := tree.create_timer(0.1)
	t.timeout.connect(func() -> void:
		if not is_instance_valid(self) or is_dead:
			return
		var next := elapsed + 0.1
		if next >= duration or not _has_sticking_victim():
			if not is_dead:
				_die()
			return
		_latch_poll(duration, next))

func _has_sticking_victim() -> bool:
	var tree := get_tree()
	if tree == null:
		return false
	for node in tree.get_nodes_in_group("characters"):
		var hero := node as BattleCharacter
		if hero == null or hero.is_dead:
			continue
		if hero.is_sticking and hero.sticker == self:
			return true
	return false

func _release_sticking_victims() -> void:
	if not is_inside_tree():
		return
	for node in get_tree().get_nodes_in_group("characters"):
		var hero := node as BattleCharacter
		if hero == null or hero == self or hero.is_dead:
			continue
		if hero.is_sticking and hero.sticker == self:
			hero._break_stick()

func _break_stick() -> void:
	is_sticking = false
	sticker = null
	_hold_t = 0.0
	if state == St.HURT and not is_dead:
		state = St.IDLE
		_play_loop(idle_action)

func _cast_lock() -> void:
	_action = ""
	_timeline = []
	_wait_t = 0.0
	_looping = true
	state = St.SATTACK

func _summon_lock_release() -> void:
	if is_dead:
		return
	state = St.IDLE
	catch_one = false
	_play_loop(idle_action)

func _air_hurt() -> void:
	if state != St.FLOAT and state != St.AIRHURT:
		return
	state = St.AIRHURT
	_start_action("AirHurt", St.AIRHURT)
	if _arc_active:
		_arc_freeze_t = 0.2

func _float_up(float_height: float, cancel_skill: bool) -> void:
	if state == St.SATTACK and not cancel_skill:
		return
	if state in [St.JUMP, St.FLOAT, St.O2ATTACK, St.OATTACK, St.AIRHURT, St.DEAD]:
		return
	if is_sticking or catch_one or is_armored:
		return
	if BattleOverrides.hurt_immune(self):
		return
	state = St.FLOAT
	origin_y = global_position.y
	var offset := 0.0
	var dur := 0.3
	var h := 16.0
	if float_height == 64.0:
		offset = 64.0 if facing < 0 else -64.0
		dur = 0.8
		h = 64.0
	elif float_height == 128.0:
		offset = 128.0 if facing < 0 else -128.0
		dur = 1.0
		h = 64.0
	else:
		offset = 8.0 if facing < 0 else -8.0
	_arc_from = global_position
	_arc_to = Vector2(clampf(global_position.x + offset, arena_min_x, arena_max_x), global_position.y)
	_arc_h = h
	_arc_dur = dur
	_arc_t = 0.0
	_arc_kind = "float"
	_arc_active = true
	_start_action("Float", St.FLOAT)

func _absorb(pos: Vector2, immediate: bool) -> void:
	if not is_free():
		return
	if is_armored or is_sticking:
		return
	state = St.HURT
	var target := pos
	if not immediate:
		var dir := global_position - pos
		target = global_position
		target.x = global_position.x - 16.0 if dir.x > 0.0 else global_position.x + 16.0
		target.y = global_position.y - 8.0 if dir.y > 0.0 else global_position.y + 8.0
	if _absorb_tw != null and _absorb_tw.is_valid():
		_absorb_tw.kill()
	_absorb_tw = create_tween()
	_absorb_tw.tween_property(self, "global_position", target, 0.2)
	_absorb_tw.tween_callback(func() -> void:
		if is_dead:
			return
		if state != St.HURT or _hold_t > 0.0 or is_sticking or catch_one:
			return
		state = St.IDLE
		_play_loop(idle_action))

func _knockdown() -> void:
	if state == St.KNOCKDOWN or state == St.DEAD:
		return
	state = St.KNOCKDOWN
	if actions.has("KnockDown"):
		_start_action(knock_action, St.KNOCKDOWN)
	else:
		state = St.IDLE
		_play_loop(idle_action)

func _die() -> void:
	if is_dead:
		_is_suicide = false
		return
	var suicide := _is_suicide
	_is_suicide = false
	_suicide_reborn = suicide
	var was_air := state == St.FLOAT or state == St.AIRHURT
	is_dead = true
	state = St.DEAD
	is_sticking = false
	catch_one = false
	hit_one = false
	is_invincible = false
	origin_y = 0.0
	_hold_t = 0.0
	_release_sticking_victims()
	_clear_deheal()
	if _mc_left > 0.0:
		_release_mind_control()
	resume_action()
	if role == "Hero" or role == "Clone":
		_cleanup_monsters()
	BattleOverrides.on_death(self)
	if hearts < 1:
		hearts += 1
	if not suicide:
		dead_num += 1
		if is_instance_valid(slayer) and not slayer.is_dead and slayer != self:
			var killer := _kill_owner(slayer)
			if role == "Hero" and killer != null and killer.role != "Frog":
				killer.kill_num += 1
			if role == "Frog":
				slayer.frog_num += 1
			_award_kill_xp(killer)
		_award_kill_coin()
		if is_instance_valid(slayer):
			BattleOverrides.on_kill(self, slayer)
	set_hp(0)
	if role == "Clone" and not was_air:
		_spawn_effect("smk")
		died.emit(self)
		queue_free()
		return
	if actions.has("Dead") and not BattleOverrides.skip_dead_action(unit_name):
		_start_action("Dead", St.DEAD)
	else:
		_finish_dead()
	died.emit(self)

func _award_kill_coin() -> void:
	if not is_instance_valid(slayer) or slayer == self or slayer.is_dead:
		return
	var killer := _kill_owner(slayer)
	if killer == null:
		return
	var hardcore := _is_hardcore_game()
	var display := 0
	match role:
		"Frog":
			var frog_amt := 30 if max_hp == 10000 else (20 if max_hp == 5000 else 10)
			killer.coin += frog_amt
			if killer.is_player:
				display = frog_amt
		"Tower":
			var tower_amt := (1000 if max_hp > 40000 else 500) if hardcore else 300
			var tower_team := (850 if max_hp > 40000 else 350) if hardcore else 150
			killer.coin += tower_amt
			if killer.is_player:
				display = tower_amt
			for h in _same_group_heroes(killer):
				h.coin += tower_team
				if h.is_player:
					display = tower_team
		"Hero":
			var guardian := is_guardian()
			var hero_amt := 1000 if guardian else ((50 + (level - 1) * 10) if hardcore else 50)
			var hero_team := 850 if guardian else ((25 + (level - 1) * 10) if hardcore else 25)
			killer.coin += hero_amt
			if killer.is_player:
				display = hero_amt
			for h in _same_group_heroes(killer):
				h.coin += hero_team
				if h.is_player:
					display = hero_team
	if display > 0:
		_spawn_coin_display(display)

func _spawn_coin_display(amount: int) -> void:
	var battle := get_node_or_null("/root/Battle")
	if battle != null and battle.has_method("spawn_coin_display"):
		battle.spawn_coin_display(global_position + Vector2(0, -body_h * 0.5), amount)

func _award_kill_xp(killer: BattleCharacter) -> void:
	if killer == null or killer.role != "Hero" or killer.is_dead:
		return
	var bonus := killer.unit_name in ["Naruto", "SageNaruto"]
	match role:
		"Frog":
			_grant_xp(killer, 12 if bonus else 10)
		"Tower":
			_grant_xp(killer, 625 if bonus else 500)
			for h in _same_group_heroes(killer):
				_grant_xp(h, 250)
		"Hero":
			_grant_xp(killer, 125 if bonus else 100)
			for h in _same_group_heroes(killer):
				_grant_xp(h, 25)

func _grant_xp(hero: BattleCharacter, value: int) -> void:
	if hero == null or hero.is_dead or hero.level >= MAX_LEVEL:
		return
	hero.add_experience(value)

func owner_hero() -> BattleCharacter:
	var hero := self
	var guard := 0
	while hero != null and is_instance_valid(hero.master_unit) and guard < 8:
		hero = hero.master_unit
		guard += 1
	return hero

func is_player_owned() -> bool:
	if is_player:
		return true
	var hero := owner_hero()
	return hero != null and hero.is_player

func _kill_owner(from: BattleCharacter) -> BattleCharacter:
	var hero: BattleCharacter = from.owner_hero() if from != null else null
	if hero != null and hero.is_controlled and is_instance_valid(hero.controller):
		return hero.controller
	return hero

func _same_group_heroes(killer: BattleCharacter) -> Array:
	var out: Array = []
	for node in get_tree().get_nodes_in_group("characters"):
		var h := node as BattleCharacter
		if h == null or h == killer or h.is_dead or h.role != "Hero" or h.team != killer.team:
			continue
		out.append(h)
	return out

func _auto_flip(attacker: BattleCharacter) -> void:
	if facing == attacker.facing:
		_set_facing(-facing)

func _set_facing(f: int) -> void:
	facing = f
	if sprite:
		sprite.flip_h = facing < 0
		if not is_equal_approx(sprite_anchor_x, 0.5):
			_sync_sprite_offset()
	for mo in monster_array:
		if mo != null and is_instance_valid(mo) \
				and mo.unit_name in ["SasukeSusano", "ItachiSusano"]:
			mo._set_facing(f)
	if _heart_effect != null and is_instance_valid(_heart_effect):
		_heart_effect.position.x = -22.0 if f > 0 else 22.0
	if _bamen_effect != null and is_instance_valid(_bamen_effect):
		_bamen_effect.position.x = -_bamen_off if f > 0 else _bamen_off

func _set_visible(v: bool) -> void:
	is_shown = v
	if sprite:
		sprite.visible = v
		if v:
			sprite.modulate.a = 1.0
	if _hp_bar:
		_hp_bar.visible = v
	if _heart_effect != null and is_instance_valid(_heart_effect):
		_heart_effect.visible = v
	if _bamen_effect != null and is_instance_valid(_bamen_effect):
		_bamen_effect.visible = v

func _schedule_re_catch(delay: float) -> void:
	if delay <= 0.0:
		return
	var tree := get_tree()
	if tree == null:
		return
	var t := tree.create_timer(delay)
	t.timeout.connect(func() -> void:
		if is_instance_valid(self) and not is_dead:
			_set_visible(true))

func _sync_sprite_offset() -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var anim := sprite.animation
	if not sprite.sprite_frames.has_animation(anim):
		return
	var count := sprite.sprite_frames.get_frame_count(anim)
	if count <= 0:
		return
	var tex := sprite.sprite_frames.get_frame_texture(anim, clampi(sprite.frame, 0, count - 1))
	if tex == null:
		return
	var ax := sprite_anchor_x if not sprite.flip_h else 1.0 - sprite_anchor_x
	sprite.offset = Vector2(-tex.get_width() * ax, -tex.get_height() * (1.0 - sprite_anchor_y))

func _heal(amount: int) -> void:
	if is_dead:
		return
	set_hp(hp + amount)

func _heal_buff_tick() -> void:
	if _heal_buff_value <= 0 or is_dead:
		return
	if unit_name == "Chiyo":
		for node in get_tree().get_nodes_in_group("characters"):
			var h := node as BattleCharacter
			if h == null or h == self or h.is_dead or h.team != team:
				continue
			if h.role != "Hero" and h.role != "Clone":
				continue
			if absf(h.global_position.x - global_position.x) > ATTACK_RANGE:
				continue
			h._increase_ckr(_heal_buff_value)
			h._spawn_effect("Hupo")
	elif unit_name == "Karin":
		for node in get_tree().get_nodes_in_group("characters"):
			var h := node as BattleCharacter
			if h == null or h.is_dead or h.team != team:
				continue
			if h.role != "Hero" and h.role != "Clone":
				continue
			if absf(h.global_position.x - global_position.x) > 128.0 + _hit_width() * 0.5:
				continue
			if absf(h.global_position.y - global_position.y) > 128.0:
				continue
			h._heal(_heal_buff_value)
			if h.is_shown:
				h._spawn_effect("Kagura")
	else:
		_heal(_heal_buff_value)

func _dispatch_event(type: String, value: String) -> float:
	match type:
		"setSound":
			_play_sound(value)
			return 0.0
		"setDSound":
			if hit_one:
				_play_sound(value, true)
			return 0.0
		"setDelay":
			return float(value) / 100.0
		"setMove":
			_do_move(value)
			return 0.0
		"setCharge":
			_charge_collide = true
			_do_move(value, 0.1, true)
			return 0.0
		"setChargeB":
			_do_move(value, 0.4 if state == St.OATTACK or state == St.O2ATTACK else 0.1, true)
			return 0.0
		"setAttackBox":
			var cut := _action == nattack_action and not only_skill_locked \
				and (_nattack_cut or _ai_nattack_unreachable())
			if _action == nattack_action:
				_nattack_hits += 1
			_attack(value if mon_force_hit == "" else mon_force_hit)
			if cut:
				_finish_action()
			return 0.0
		"setCommand":
			_command(value)
			return 0.0
		"setBuff":
			_apply_buff(int(float(value)))
			return 0.0
		"setJump":
			_do_jump(_truthy(value))
			return 0.0
		"stopJump":
			var stop_t := float(value) / 100.0
			if state == St.JUMP:
				_arc_freeze_t = stop_t
			return 0.0
		"setFlipped":
			_set_facing(-facing)
			return 0.0
		"setClone":
			spawn_clone(int(float(value)))
			return 0.0
		"setMon":
			spawn_mon(value)
			return 0.0
		"setMonAttack":
			_monster_attack(int(float(value)))
			return 0.0
		"setBullet":
			spawn_bullet(value)
			return 0.0
		"setTrap":
			spawn_trap(value)
			return 0.0
		"setSkillEffect":
			_spawn_effect(value)
			return 0.0
		"setDetonation":
			_detonate()
			return 0.0
		"setShadow":
			_spawn_afterimage()
			return 0.0
		"setTransform":
			transform_form()
			is_invincible = false
			return 0.0
		"setOugis":
			var battle_ougi := get_node_or_null("/root/Battle")
			if battle_ougi != null and battle_ougi.has_method("play_ougi_cutin"):
				battle_ougi.play_ougi_cutin(unit_name, team, _sound_audible(), self)
			return 0.0
		"setActionResume", "setActionResume2", "resumeSkill":
			if unit_name == "Minato" and _minato_rasengan_active:
				_minato_rasengan_end()
			else:
				resume_action()
				_buff_skill_up = 0
			return 0.0
		"setFont":
			return 0.0
		_:
			return 0.0

func _do_move(value: String, duration: float = 0.1, scaled := false) -> void:
	var length := int(float(value))
	if knock_length != 0:
		if knock_length == 1:
			return
		length = knock_length
	var dir := 1.0
	if state == St.HURT:
		if not knock_direction:
			dir = -1.0 if hurt_from_right else 1.0
		else:
			dir = -1.0 if knock_direction else 1.0
	else:
		dir = -1.0 if facing < 0 else 1.0
	var dist := (float(length) * SPEED_SCALE) if scaled else float(length)
	_move_vel = Vector2(dir * dist / duration, 0.0)
	_move_t = duration

func _charge_stop_check() -> void:
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.is_dead or c.team == team:
			continue
		if c.role == "Bullet" or c.role == "Trap":
			continue
		var dx := absf(c.global_position.x - global_position.x)
		if dx <= float(_cur_atk.rx) + body_w * 0.5 and absf(c.global_position.y - global_position.y) <= float(_cur_atk.ry):
			_move_t = 0.0
			_charge_collide = false
			return
	if _move_t <= 0.0:
		_charge_collide = false

func _do_jump(forward: bool) -> void:
	if state in [St.FLOAT, St.AIRHURT, St.HURT, St.DEAD]:
		return
	_arc_prev_state = state
	state = St.JUMP
	origin_y = global_position.y
	var offset := 64.0 if forward else -64.0
	if facing < 0:
		offset = -offset
	_arc_from = global_position
	_arc_to = Vector2(clampf(global_position.x + offset, arena_min_x, arena_max_x), global_position.y)
	_arc_h = 64.0
	_arc_dur = 0.8
	_arc_t = 0.0
	_arc_kind = "jump"
	_arc_active = true
	_arc_freeze_t = 0.0

func _apply_buff(buff_value: int) -> void:
	var atype := str(_cur_atk.type)
	if atype == "hBuff":
		_buff_hp = buff_value
		_buff_hp_t = 15.0 if unit_name == "Tsunade" else 10.0
		_attach_buff_aura("hBuff")
	elif atype in ["sBuff", "rsBuff", "hsBuff", "dcBuff"]:
		_buff_skill_up = buff_value
		skills[1].value = int(skills[1].value) + buff_value
		skills[2].value = int(skills[2].value) + buff_value
		skills[3].value = int(skills[3].value) + buff_value
		_buff_skill_t = maxf(0.1, float(_cur_atk.ry))
		_attach_buff_aura(atype)
		if atype == "hsBuff":
			BattleOverrides._reveal_invisible(self)
			if unit_name == "Neji":
				is_armored = true
	elif atype == "stBuff":
		_cloak(maxf(0.1, float(_cur_atk.ry)))
	elif atype in ["cBuff", "tBuff"]:
		_skill_change_buff = buff_value
		var aura := BattleOverrides.buff_aura(unit_name)
		if aura == "" and atype == "tBuff":
			aura = "tBuff"
		_attach_buff_aura(aura)
		var special := BattleOverrides.change_action_special(self, buff_value)
		if special.is_empty():
			if BattleOverrides.change_action_persists(unit_name, buff_value):
				_ca_timer = 0.0
			else:
				_ca_timer = 0.0 if is_guardian() else maxf(0.1, float(_cur_atk.ry))
			change_action()
		elif bool(special.get("auto_resume", true)):
			_ca_timer = maxf(0.1, float(_cur_atk.ry))
	elif atype in ["GroupHeal", "GroupBuff"]:
		_heal_buff_value += buff_value
		_buff_start_time = 10.0
		_heal_buff_t = 0.0
	elif atype == "gBuff":
		_skill_change_buff = buff_value
		change_action2()

func change_action() -> void:
	var spec: Dictionary = BattleOverrides.change_action(unit_name, _skill_change_buff)
	if spec.is_empty():
		return
	_ca_active = true
	_apply_change_spec(spec)
	if BattleOverrides.locks_ougis(unit_name, _skill_change_buff):
		if not _ca_saved.has("flag:lock_ougis"):
			_ca_saved["flag:lock_ougis"] = ougi_locked
		ougi_locked = true
	if unit_name in ["Sasuke", "ImmortalSasuke"] and _skill_change_buff == 18:
		is_taunt = false
		if actions.has("Hurt"):
			hurt_action = "Hurt"
	BattleOverrides.on_change_action(self)

func change_action2() -> void:
	var spec: Dictionary = BattleOverrides.change_action2(unit_name, _skill_change_buff)
	if not spec.is_empty():
		_apply_change_spec(spec)

func _apply_change_spec(spec: Dictionary) -> void:
	for slot in spec.get("slots", {}):
		var act: String = spec["slots"][slot]
		if act == "":
			continue
		if not _ca_saved.has("slot:" + slot):
			_ca_saved["slot:" + slot] = _get_slot(slot)
		_set_slot(slot, act)
	for f in spec.get("flags", {}):
		if not _ca_saved.has("flag:" + f):
			_ca_saved["flag:" + f] = _get_flag(f)
		_set_flag(f, bool(spec["flags"][f]))
	if spec.has("defense_add"):
		if not _ca_saved.has("defense"):
			_ca_saved["defense"] = defense
		defense += int(spec["defense_add"])
	if spec.has("walk_speed"):
		if not _ca_saved.has("walk_speed"):
			_ca_saved["walk_speed"] = walk_speed
		walk_speed = float(spec["walk_speed"])
	if spec.has("heal_buff"):
		_heal_buff_value = int(spec["heal_buff"])
		_buff_start_time = 15.0
		_heal_buff_t = 0.0
	if spec.has("nattack_value") or spec.has("nattack_value_delta") or spec.get("nattack_from_spc3", false) \
			or spec.get("nattack_from_spc2", false):
		if not _ca_saved.has("nattack"):
			_ca_saved["nattack"] = n_attack.duplicate()
		var atk: Dictionary = n_attack.duplicate()
		if spec.has("nattack_value"):
			atk.value = int(spec["nattack_value"])
		elif spec.has("nattack_value_delta"):
			atk.value = int(atk.value) + int(spec["nattack_value_delta"])
		var spc_idx := 0
		if spec.get("nattack_from_spc3", false):
			spc_idx = 3
		elif spec.get("nattack_from_spc2", false):
			spc_idx = 2
		if spc_idx != 0:
			var s: Dictionary = spc_skills.get(spc_idx, {})
			if not s.is_empty():
				atk.type = s.get("type", atk.type)
				atk.rx = s.get("rx", atk.rx)
				atk.ry = s.get("ry", atk.ry)
		if spec.has("rx"):
			atk.rx = float(spec["rx"])
		if spec.has("ry"):
			atk.ry = float(spec["ry"])
		n_attack = atk
	if spec.has("hp_bar_y") and _hp_bar != null:
		if not _ca_saved.has("hp_bar_y"):
			_ca_saved["hp_bar_y"] = _hp_bar.position.y
		_hp_bar.position.y = float(spec["hp_bar_y"])
	if spec.get("swap_skill1_spc", false):
		if not _ca_saved.has("skill1"):
			_ca_saved["skill1"] = skills[1].duplicate()
		var s1: Dictionary = skills[1].duplicate()
		var spc1: Dictionary = spc_skills.get(1, {})
		if not spc1.is_empty():
			s1.value = spc1.get("value", s1.value)
			s1.type = spc1.get("type", s1.type)
			s1.rx = spc1.get("rx", s1.rx)
			s1.ry = spc1.get("ry", s1.ry)
		skills[1] = s1
	if spec.has("mon_per"):
		_mon_per = (spec["mon_per"] as Dictionary).duplicate()
		_mon_per_t = 0.0

func _minato_rasengan_begin() -> void:
	_minato_rasengan_active = true
	_minato_s2_action = skill_action.get(2, "")
	_minato_s2_stats = skills[2].duplicate()
	skill_action[2] = "skill11"
	var spc2: Dictionary = spc_skills.get(2, {})
	if not spc2.is_empty():
		var s2: Dictionary = skills[2].duplicate()
		s2.value = spc2.get("value", s2.value)
		s2.type = spc2.get("type", s2.type)
		s2.rx = spc2.get("rx", s2.rx)
		s2.ry = spc2.get("ry", s2.ry)
		skills[2] = s2

func _minato_rasengan_end() -> void:
	if not _minato_rasengan_active:
		return
	_minato_rasengan_active = false
	if _minato_s2_action != "":
		skill_action[2] = _minato_s2_action
	if not _minato_s2_stats.is_empty():
		skills[2] = _minato_s2_stats
	_minato_s2_action = ""
	_minato_s2_stats = {}

func resume_action() -> void:
	_minato_rasengan_end()
	_skill_change_buff = 0
	_remove_buff_aura()
	_mon_per.clear()
	_mon_per_t = 0.0
	if not _ca_active:
		return
	for key in _ca_saved:
		var v = _ca_saved[key]
		if key.begins_with("slot:"):
			_set_slot(key.substr(5), v)
		elif key.begins_with("flag:"):
			_set_flag(key.substr(5), bool(v))
		elif key == "defense":
			defense = int(v)
		elif key == "walk_speed":
			walk_speed = float(v)
		elif key == "nattack":
			n_attack = v
		elif key == "skill1":
			skills[1] = v
		elif key == "hp_bar_y" and _hp_bar != null:
			_hp_bar.position.y = float(v)
	_ca_saved.clear()
	_ca_active = false
	_skill_change_buff = 0

func _resume_transform(buff: int) -> void:
	if state == St.DEAD:
		return
	var anim := BattleOverrides.transform_resume_action(unit_name, buff)
	if anim != "" and actions.has(anim):
		_start_action(anim, St.KNOCKDOWN)

func _get_slot(slot: String) -> String:
	match slot:
		"idle":
			return idle_action
		"walk":
			return walk_action
		"nattack":
			return nattack_action
		"hurt":
			return hurt_action
		"knock":
			return knock_action
		_:
			if slot.begins_with("skill"):
				return skill_action.get(int(slot.substr(5)), "")
	return ""

func _set_slot(slot: String, act: String) -> void:
	var prev := _get_slot(slot)
	match slot:
		"idle":
			idle_action = act
		"walk":
			walk_action = act
		"nattack":
			nattack_action = act
		"hurt":
			hurt_action = act
		"knock":
			knock_action = act
		_:
			if slot.begins_with("skill"):
				skill_action[int(slot.substr(5))] = act
	if (slot == "idle" or slot == "walk") and _looping and _action == prev \
			and act != prev and act != "" and actions.has(act):
		_play_loop(act)

func _get_flag(f: String) -> bool:
	match f:
		"armor":
			return is_armored
		"only_skill_locked":
			return only_skill_locked
		"all_attack_locked":
			return all_attack_locked
		"taunt":
			return is_taunt
		"armor_broken":
			return has_armor_broken
		"lock_ougis":
			return ougi_locked
	return false

func _set_flag(f: String, v: bool) -> void:
	match f:
		"armor":
			is_armored = v
		"only_skill_locked":
			only_skill_locked = v
		"all_attack_locked":
			all_attack_locked = v
		"taunt":
			is_taunt = v
		"armor_broken":
			has_armor_broken = v
		"lock_ougis":
			ougi_locked = v

func _command(cmd: String) -> void:
	match cmd:
		"setInvincible":
			is_invincible = true
		"reInvincible":
			is_invincible = false
		"setInvisible":
			_set_visible(false)
		"reInvisible":
			_set_visible(true)
		"setGainCKR":
			ckr = mini(ckr + 1500, 15000)
		"setDead":
			_is_suicide = true
			_die()
		"addHP":
			set_hp(max_hp)
		"findTarget":
			_command_find_target()
		"setTransport":
			_command_transport()
		"setTransport2":
			_command_transport2()
		"reTransport":
			if origin_y != 0.0:
				global_position.y = origin_y
				origin_y = 0.0
		"pauseJump":
			_arc_active = false
		"setCounter":
			_command_counter()
		"setRevive":
			_command_revive()
		"setTrade":
			_command_trade()
		"addExtern":
			_spawn_effect("TentenExtern")
		_:
			pass

func _command_find_target() -> void:
	if not _find_enemy_2(["Hero"]):
		if unit_name in ["RikudoNaruto", "SageNaruto"] or not _find_enemy_2(["Frog"]):
			main_target = null
	if main_target == null or main_target.is_dead:
		return
	var t := main_target
	var ty := t.origin_y if t.origin_y != 0.0 else t.global_position.y
	match unit_name:
		"Dogs", "Yominuma", "SandBall", "Sabaku", "Yataikuzu", "Lee", "RockLee":
			mark_point = Vector2(t.global_position.x, ty)
		"Tsukuyomi":
			mark_point = Vector2(t.global_position.x, ty + 2.0)
		"KageFeng":
			mark_point = Vector2(t.global_position.x, ty + 6.0)
		"SansyoBlue", "SansyoGreen", "SansyoRed":
			var fan_x := {"SansyoBlue": -48.0, "SansyoGreen": 0.0, "SansyoRed": 48.0}
			mark_point = Vector2(t.global_position.x + float(fan_x[unit_name]), ty)
		_:
			var mx := t.global_position.x + 32.0 if t.facing < 0 else t.global_position.x - 32.0
			mark_point = Vector2(mx, ty)

func _command_transport() -> void:
	if main_target != null and not main_target.is_dead:
		_set_facing(-1 if main_target.facing < 0 else 1)
	if unit_name == "Sakura":
		var pos_y := global_position.y
		if origin_y == 0.0:
			if pos_y == 0.0:
				pos_y = 0.1
			origin_y = pos_y
		global_position = Vector2(global_position.x, global_position.y - 64.0)
		return
	var dest := global_position
	if mark_point.x != 0.0:
		start_point = global_position
		dest = mark_point
		mark_point = Vector2.ZERO
	elif start_point.x != 0.0:
		dest = start_point
		start_point = Vector2.ZERO
	global_position = dest

func _command_transport2() -> void:
	var dest := global_position
	if state != St.NATTACK:
		for mo in monster_array.duplicate():
			if mo == null or not is_instance_valid(mo) or mo.is_dead:
				continue
			if mo.unit_name == "HiraishinMark":
				dest = mo.global_position
				mo._die()
	global_position = dest

func _command_revive() -> void:
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or not c.is_dead or c.team != team:
			continue
		if c.role != "Hero" or c._reborn_t <= 0.0:
			continue
		c._reborn_t = 0.0
		c._revive()

func _command_trade() -> void:
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or not c.is_dead:
			continue
		if c.role != "Hero" or c.hearts <= 0 or c.unit_name == "Kakuzu":
			continue
		var sp := c.global_position - global_position
		if absf(sp.x) > 48.0 or absf(sp.y) > 48.0:
			continue
		c.hearts -= 1
		if c.team != team:
			max_hp += 100
			n_attack.value = int(n_attack.value) + 5
		if is_player:
			coin += (50 + (int(c.level) - 1) * 10) if _is_hardcore_game() else 50

func _command_counter() -> void:
	var countered := false
	for mo in monster_array:
		if mo == null or mo.is_dead:
			continue
		var d := mo.global_position - global_position
		if absf(d.x) < 40.0 and absf(d.y) < 15.0:
			countered = true
	if countered:
		for node in get_tree().get_nodes_in_group("characters"):
			var c := node as BattleCharacter
			if c != null and c.team != team and not c.is_dead and c.role == "Hero":
				c.apply_damage(self, mini(c.hp, 2000), "c_hit")
	else:
		apply_damage(self, mini(hp, 2000), "c_hit")
	BattleOverrides.on_counter(self)

func _detonate() -> void:
	_die()

func load_unit(new_unit: String, kind: String = "Ninja") -> void:
	var resolved := UnitLoader.resolve(new_unit, kind)
	if resolved.data == null:
		push_warning("BattleCharacter: cannot load unit '%s'" % new_unit)
		return
	resume_action()
	unit_data = resolved.data
	frames = resolved.frames
	if frames != null and sprite != null:
		sprite.sprite_frames = frames
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.preload_group(new_unit)
	actions.clear()
	_parse_stats()
	_reapply_level()
	hp = max_hp
	if _hp_bar != null:
		_hp_bar.queue_free()
		_hp_bar = null
		_hp_fill = null
		_hp_bottom = null
	_build_hp_bar()
	health_changed.emit(hp, max_hp)
	_play_loop(idle_action)

func transform_form(play_idle := true) -> void:
	var next := BattleOverrides.transform_target(unit_name)
	if next == "":
		return
	var resolved := UnitLoader.resolve(next)
	if resolved.data == null:
		return
	var was_lee := unit_name in ["Lee", "RockLee"]
	resume_action()
	var old_hp := hp
	var old_max_hp := max_hp
	var old_nattack_value := int(n_attack.value)
	unit_data = resolved.data
	frames = resolved.frames
	if frames != null:
		sprite.sprite_frames = frames
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.preload_group(next)
	actions.clear()
	_parse_stats()
	_reapply_level()
	max_hp = maxi(1, old_max_hp)
	n_attack.value = old_nattack_value
	hp = clampi(old_hp, 1, max_hp)
	_update_hp_bar()
	_update_hp_bottom()
	health_changed.emit(hp, max_hp)
	_sync_sprite_offset()
	if was_lee and hachimon >= 3:
		_attach_buff_aura("bmBuff")
	if play_idle:
		if state != St.DEAD:
			state = St.IDLE
		_play_loop(idle_action)

func _spawn_effect(effect_type: String) -> void:
	var battle := get_node_or_null("/root/Battle")
	if battle != null and battle.has_method("spawn_effect"):
		battle.spawn_effect(effect_type, self)

func _play_sound(path: String, is_voice := false) -> void:
	if path == "" or not _sound_audible():
		return
	var audio := get_node_or_null("/root/AudioManager")
	if audio == null:
		return
	if is_voice:
		audio.play_voice(path)
	else:
		audio.play_sfx(path)

func _sound_audible() -> bool:
	if is_player:
		return true
	var battle := get_node_or_null("/root/Battle")
	if battle == null:
		return false
	var listener: Node2D = battle.get("player")
	if listener == null or not is_instance_valid(listener):
		return false
	var vp := get_viewport().get_visible_rect().size
	var scale_s := vp.y / 320.0
	var half := vp.x / maxf(0.001, scale_s) * 0.5
	return absf(global_position.x - listener.global_position.x) < half

func _spawn(unit_name_to_spawn: String, kind: String, spawn_role: String = "Mon") -> BattleCharacter:
	var resolved := UnitLoader.resolve(unit_name_to_spawn, kind)
	if resolved.data == null:
		print("[%s] cannot spawn '%s' (kind %s)" % [display_name, unit_name_to_spawn, kind])
		return null
	var scene_path := "res://scenes/battle_unit.tscn"
	var packed: PackedScene = load(scene_path)
	var unit: BattleCharacter
	if packed != null:
		unit = packed.instantiate()
	else:
		unit = BattleCharacter.new()
		var s := AnimatedSprite2D.new()
		s.name = "Sprite"
		s.offset = Vector2(0, -24)
		unit.add_child(s)
	unit.unit_data = resolved.data
	unit.frames = resolved.frames
	unit.team = team
	unit.role = spawn_role
	unit.arena_min_x = arena_min_x
	unit.arena_max_x = arena_max_x
	unit.arena_min_y = arena_min_y
	unit.arena_max_y = arena_max_y
	var parent := _battle_root()
	if parent == null:
		return null
	parent.add_child(unit)
	return unit

func _battle_root() -> Node:
	var battle := get_node_or_null("/root/Battle")
	return battle if battle != null else get_parent()

func spawn_mon(mon_name: String) -> void:
	if mon_name == "":
		return
	var spawn_spec := BattleOverrides.mon_spawn(mon_name)
	var delay := float(spawn_spec.get("delay", 0.0))
	if delay > 0.0:
		get_tree().create_timer(delay).timeout.connect(_spawn_mon_now.bind(mon_name))
		return
	_spawn_mon_now(mon_name)

func _spawn_mon_now(mon_name: String) -> void:
	if mon_name == "" or is_dead or not is_instance_valid(self):
		return
	var kind := "Mon"
	var spec := BattleOverrides.mon_spawn(mon_name)
	var attach := bool(spec.get("attach", false))
	var dx := float(spec.get("dx", 32.0))
	if not attach:
		dx *= (1.0 if facing > 0 else -1.0)
	var dy := float(spec.get("dy", 0.0))
	var tier := _mon_tier(mon_name)
	var spawn_role := "Trap" if tier == "static" else "Mon"
	var unit := _spawn(mon_name, kind, spawn_role)
	if unit == null:
		unit = _spawn(mon_name, "Kugutsu", spawn_role)
	if unit == null:
		unit = _spawn(mon_name, "Kuchiyose", spawn_role)
	if unit == null:
		return
	if attach:
		unit.reparent(self)
		unit.position = Vector2(dx, dy)
		unit.z_index = int(spec.get("z", 0))
		unit.is_invincible = true
	else:
		var base_y := global_position.y
		if bool(spec.get("at_origin", false)) and origin_y != 0.0:
			base_y = origin_y
		unit.global_position = Vector2(
			clampf(global_position.x + dx, arena_min_x, arena_max_x), base_y + dy)
		if spec.has("z"):
			unit.z_index = int(spec["z"])
	unit._set_facing(facing)
	unit.master_unit = self
	if mon_name == "HiraishinMark":
		_can[1] = true
		_cd[1] = 0.0
	var pull: Dictionary = spec.get("pull", {})
	if not pull.is_empty():
		unit._pull_radius = float(pull.get("radius", 160.0))
		unit._pull_speed = float(pull.get("speed", 300.0))
	if not attach:
		unit.is_invincible = true
	var glide: Dictionary = spec.get("glide", {})
	if not glide.is_empty():
		unit._move_vel = Vector2(
			(1.0 if facing > 0 else -1.0) * float(glide.get("speed", 0.0)), 0.0)
		unit._move_t = float(glide.get("time", 1.0))
		unit._glide_time = unit._move_t
		unit._glide_reverse = bool(glide.get("reverse", false))
		unit._glide_free = bool(glide.get("free", false))
	if bool(spec.get("hidden_from_opponent", false)):
		var battle := get_node_or_null("/root/Battle")
		var human: BattleCharacter = battle.get("player") if battle != null else null
		if human != null and is_instance_valid(human) and unit.team != human.team:
			unit._set_visible(false)
	if mon_name in ["Mine", "Kuroari", "SmallSlug"]:
		unit._spawn_effect("smk")
	unit.mon_force_hit = str(spec.get("force_hit", ""))
	var anchor := BattleOverrides.mon_anchor(mon_name)
	if anchor != -1.0:
		unit.sprite_anchor_y = anchor
		unit._sync_sprite_offset()
	if spec.has("anchor_x"):
		unit.sprite_anchor_x = float(spec["anchor_x"])
		unit._sync_sprite_offset()
	unit.ai_enabled = bool(spec["ai"]) if spec.has("ai") else tier != "static"
	if bool(spec.get("armor_broken", false)):
		unit.has_armor_broken = true
	if spec.has("line"):
		unit.n_attack.rx = float(spec["line"])
		unit.n_attack.ry = float(spec.get("line_y", 64.0))
		unit.n_attack.type = "nAttack"
	if bool(spec.get("directional", false)):
		unit.n_attack.type = "nAttack"
	if tier == "static":
		unit._bullet_life = float(spec.get("life", 20.0))
		unit._bullet_hit_once = true
		unit._cur_hit = "n_hit"
		if bool(spec.get("marker", false)):
			unit._is_marker = true
	monster_array.append(unit)
	unit.died.connect(_on_mon_dead)
	if bool(spec.get("lock_caster", false)) and not attach and not is_dead:
		_cast_lock()
	if bool(spec.get("catch_one", false)) and not attach and not is_dead:
		catch_one = true
	if bool(spec.get("teleport_on_spawn", false)) and bool(spec.get("attack", false)):
		unit._command_find_target()
		unit._command_transport()
	if bool(spec.get("attack", false)):
		unit.start_attack(0)

func spawn_mon_at(mon_name: String, pos: Vector2) -> BattleCharacter:
	var unit := _spawn(mon_name, "Mon", "Mon")
	if unit == null:
		unit = _spawn(mon_name, "Kugutsu", "Mon")
	if unit == null:
		unit = _spawn(mon_name, "Kuchiyose", "Mon")
	if unit == null:
		return null
	unit.global_position = Vector2(clampf(pos.x, arena_min_x, arena_max_x), clampf(pos.y, arena_min_y, arena_max_y))
	unit._set_facing(facing)
	unit.master_unit = self
	unit.ai_enabled = false
	unit.is_invincible = true
	monster_array.append(unit)
	unit.died.connect(_on_mon_dead)
	return unit

func _spawn_mon_per() -> void:
	var mon_name := str(_mon_per.get("name", ""))
	if mon_name == "":
		return
	var base_y := global_position.y
	if origin_y != 0.0:
		base_y = origin_y
	var dx := float(_mon_per.get("dx", 32.0)) * (1.0 if facing > 0 else -1.0)
	var unit := spawn_mon_at(mon_name, Vector2(global_position.x + dx, base_y))
	if unit == null:
		return
	unit.ai_enabled = true
	unit._set_facing(facing)
	var snd := str(_mon_per.get("sound", ""))
	if snd != "":
		_play_sound(snd)

func _mon_tier(mon_name: String) -> String:
	if BattleOverrides.is_static_mon(mon_name):
		return "static"
	return "ai"

func _on_mon_dead(monster: BattleCharacter) -> void:
	BattleOverrides.on_mon_dealloc(self, monster)
	monster_array.erase(monster)

func _cleanup_monsters() -> void:
	var kinds := monster_array.duplicate()
	monster_array.clear()
	for mo in kinds:
		if mo == null or not is_instance_valid(mo) or mo.is_dead:
			continue
		if BattleOverrides.summon_survives_owner(unit_name, mo.unit_name):
			var new_master: BattleCharacter = master_unit
			if new_master != null and is_instance_valid(new_master) \
					and not new_master.is_dead:
				if mo.died.is_connected(_on_mon_dead):
					mo.died.disconnect(_on_mon_dead)
				var new_cb := Callable(new_master, "_on_mon_dead")
				if not mo.died.is_connected(new_cb):
					mo.died.connect(new_cb)
				mo.master_unit = new_master
				new_master.monster_array.append(mo)
				continue
		mo.despawn()

func despawn() -> void:
	if is_dead:
		return
	is_dead = true
	state = St.DEAD
	is_sticking = false
	catch_one = false
	_release_sticking_victims()
	_cleanup_monsters()
	died.emit(self)
	queue_free()

func spawn_clone(clone_time: int) -> void:
	var result := BattleOverrides.create_clone(self, clone_time)
	if result == null:
		return
	monster_array.append(result)
	result.died.connect(_on_mon_dead)

func spawn_bullet(bullet_name: String) -> void:
	var unit := _spawn(bullet_name, "Projectile", "Bullet")
	if unit == null:
		return
	unit.team = team
	var dx := 32.0
	var dy := -body_h * 0.5
	var speed := 320.0
	var life := 2.0
	var hit_once := true
	var hit_type := "n_hit"
	match bullet_name:
		"PaperSrk":
			dy = -52.0
			speed = 96.0
			life = 2.0
			hit_once = false
			hit_type = "bl_hit"
		"PaperSpear":
			dx = 68.0
			dy = -42.0
			speed = 96.0
			life = 2.0
			hit_once = false
			hit_type = "bl_hit"
		"Bone", "BoneBullet":
			speed = 96.0
			life = 2.0
			hit_once = false
			hit_type = "c_hit" if bullet_name == "BoneBullet" else "bl_hit"
			if bullet_name == "Bone":
				dy = 0.0
		"FlyKnife", "TentenSRK":
			speed = 224.0
			life = 1.0
			hit_once = false
			hit_type = "bl_hit"
		"HugeSRK":
			_init_huge_srk(unit, global_position.y - body_h * 0.5, 224.0)
			get_tree().create_timer(0.2).timeout.connect(_spawn_huge_srk_pair)
			return
		"HiraishinKunai":
			dx = 42.0
			speed = 196.0
			life = 1.0
			hit_type = "bl_hit"
			hit_once = false
			unit._bullet_dealloc_on_hero = true
			unit._bullet_ground_y = global_position.y
		"Shintenshin":
			dx = 42.0
			dy = 0.0
			unit._bullet_ground_y = global_position.y
	unit.global_position = Vector2(
		clampf(global_position.x + (dx if facing > 0 else -dx), arena_min_x, arena_max_x),
		global_position.y + dy)
	unit._set_facing(facing)
	unit.master_unit = self
	unit._bullet_speed = speed
	unit._bullet_life = life
	unit._bullet_hit_once = hit_once
	unit._cur_hit = hit_type
	unit._is_basic = state == St.NATTACK
	unit._cur_atk = unit.n_attack.duplicate()
	unit._arm_bullet_nattack()
	monster_array.append(unit)
	unit.died.connect(_on_mon_dead)

func _init_huge_srk(huge_unit: BattleCharacter, y: float, dist: float) -> void:
	var dx := 76.0
	huge_unit.global_position = Vector2(
		clampf(global_position.x + (dx if facing > 0 else -dx), arena_min_x, arena_max_x), y)
	huge_unit._set_facing(facing)
	huge_unit.master_unit = self
	huge_unit.scale = Vector2(0.8, 0.8)
	huge_unit._is_basic = state == St.NATTACK
	huge_unit._bullet_speed = dist
	huge_unit._bullet_life = 1.0
	huge_unit._bullet_arm_t = 0.5
	huge_unit._bullet_hit_once = false
	huge_unit._cur_hit = "bl_hit"
	huge_unit._cur_atk = huge_unit.n_attack.duplicate()
	huge_unit._arm_bullet_nattack()
	monster_array.append(huge_unit)
	huge_unit.died.connect(_on_mon_dead)

func _spawn_huge_srk_pair() -> void:
	if not is_instance_valid(self) or is_dead:
		return
	var mid_y := global_position.y - body_h * 0.5
	for oy in [-23.0, 23.0]:
		var extra := _spawn("HugeSRK", "Projectile", "Bullet")
		if extra != null:
			_init_huge_srk(extra, mid_y + oy, 352.0)

func spawn_trap(trap_name: String) -> void:
	if BattleOverrides.on_set_trap(self, trap_name):
		return
	var unit := _spawn(trap_name, "Projectile", "Trap")
	if unit == null:
		unit = _spawn(trap_name, "Mon", "Trap")
	if unit == null:
		return
	unit.team = team
	unit.global_position = Vector2(
		clampf(global_position.x + (80.0 if facing > 0 else -80.0), arena_min_x, arena_max_x),
		global_position.y)
	unit.master_unit = self
	unit._bullet_life = 2.5
	unit._bullet_hit_once = true
	unit._cur_hit = "n_hit"
	monster_array.append(unit)
	unit.died.connect(_on_mon_dead)

func spawn_trap_at(trap_name: String, pos: Vector2, spawn_role: String = "Trap") -> BattleCharacter:
	var unit := _spawn(trap_name, "Projectile", spawn_role)
	if unit == null:
		unit = _spawn(trap_name, "Mon", spawn_role)
	if unit == null:
		return null
	unit.team = team
	unit.global_position = pos
	unit._set_facing(facing)
	unit.master_unit = self
	if spawn_role == "Trap":
		unit._bullet_life = 2.5
		unit._bullet_hit_once = true
		unit._cur_hit = "n_hit"
	monster_array.append(unit)
	unit.died.connect(_on_mon_dead)
	return unit

func _monster_attack(skill_num: int) -> void:
	if BattleOverrides.on_mon_attack(self, skill_num):
		return
	for mo in monster_array:
		if mo != null and not mo.is_dead and mo.role != "Trap":
			mo.start_attack(0)

func _has_mon(mon_name: String) -> bool:
	for mo in monster_array:
		if mo != null and not mo.is_dead and mo.unit_name == mon_name:
			return true
	return false

func _has_living_mon() -> bool:
	for mo in monster_array:
		if mo != null and is_instance_valid(mo) and not mo.is_dead \
				and mo.role != "Trap":
			return true
	return false

func _process_projectile(delta: float) -> void:
	_bullet_life -= delta
	if _bullet_life <= 0.0:
		_die()
		return
	if _is_marker:
		return
	global_position.x += _bullet_speed * (1.0 if facing > 0 else -1.0) * delta
	if global_position.x < arena_min_x - 64.0 or global_position.x > arena_max_x + 64.0:
		_die()
		return
	if _bullet_arm_t > 0.0:
		_bullet_arm_t -= delta
		return
	if role == "Bullet":
		_drive_bullet_nattack(delta)
		return
	if _bullet_tick_interval > 0.0:
		if _bullet_tick_t > 0.0:
			_bullet_tick_t -= delta
			return
		_bullet_tick_t = _bullet_tick_interval
		for node in get_tree().get_nodes_in_group("characters"):
			var f := node as BattleCharacter
			if f == null or f == self or f.is_dead or f.team == team:
				continue
			if f.role == "Bullet" or f.role == "Trap":
				continue
			var fbox := 24.0 + f.body_w * 0.5
			if absf(f.global_position.x - global_position.x) <= fbox \
					and absf(f.global_position.y - global_position.y) <= f.body_h:
				f.apply_damage(self)
		return
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.is_dead or c.team == team:
			continue
		if c.role == "Bullet" or c.role == "Trap":
			continue
		var box := 24.0 + c.body_w * 0.5
		if absf(c.global_position.x - global_position.x) <= box and absf(c.global_position.y - global_position.y) <= c.body_h:
			if _bullet_hit_list.has(c):
				continue
			_bullet_hit_list[c] = true
			c.receive_bullet(self)
			if _bullet_hit_once:
				_die()
				return
			if _bullet_dealloc_on_hero and c.role == "Hero" and not c.is_guardian():
				_die()
				return

func _arm_bullet_nattack() -> void:
	_play_loop("nAttack")
	_bullet_hit_tl = _build_timeline(actions.get("nAttack", {}))
	_bullet_hit_ti = 0
	_bullet_hit_frame_t = 0.0
	_bullet_hit_wait_t = 0.0

func _drive_bullet_nattack(delta: float) -> void:
	if _bullet_hit_tl.is_empty():
		return
	var fps := 10.0
	if sprite != null and sprite.sprite_frames != null \
			and sprite.sprite_frames.has_animation("nAttack"):
		var sf_speed := sprite.sprite_frames.get_animation_speed("nAttack")
		if sf_speed > 0.0:
			fps = sf_speed
	var frame_time := 1.0 / maxf(fps, 0.001)
	if _bullet_hit_wait_t > 0.0:
		_bullet_hit_wait_t -= delta
		if _bullet_hit_wait_t > 0.0:
			return
		delta = -_bullet_hit_wait_t
		_bullet_hit_wait_t = 0.0
		_bullet_hit_ti += 1
	_bullet_hit_frame_t += delta
	var guard := 0
	while true:
		guard += 1
		if guard > 8192:
			return
		if _bullet_hit_ti >= _bullet_hit_tl.size():
			_bullet_hit_ti = 0
		var item: Dictionary = _bullet_hit_tl[_bullet_hit_ti]
		if item.t == "frame":
			if _bullet_hit_frame_t < frame_time:
				return
			_bullet_hit_frame_t -= frame_time
			_bullet_hit_ti += 1
			continue
		if item.type == "setAttackBox":
			_bullet_broadcast(item.value if mon_force_hit == "" else mon_force_hit)
		else:
			var wait := _dispatch_event(item.type, item.value)
			if wait > 0.0:
				if wait > _bullet_hit_frame_t:
					_bullet_hit_wait_t = wait - _bullet_hit_frame_t
					_bullet_hit_frame_t = 0.0
					return
				_bullet_hit_frame_t -= wait
		_bullet_hit_ti += 1
		if is_dead:
			return

func _bullet_broadcast(hit_type: String) -> void:
	_cur_hit = hit_type
	for node in get_tree().get_nodes_in_group("characters"):
		var c := node as BattleCharacter
		if c == null or c == self or c.is_dead or c.team == team:
			continue
		if c.role == "Bullet" or c.role == "Trap":
			continue
		var box := 24.0 + c.body_w * 0.5
		if absf(c.global_position.x - global_position.x) <= box \
				and absf(c.global_position.y - global_position.y) <= c.body_h:
			c.receive_bullet(self)
			if is_dead:
				return
			if _bullet_hit_once:
				_die()
				return
			if _bullet_dealloc_on_hero and c.role == "Hero" and not c.is_guardian():
				_die()
				return

func _build_hp_bar() -> void:
	if role not in ["Hero", "Clone", "Tower", "Frog"]:
		return
	var is_frog := role == "Frog"
	var atlas := "UI/hpBar/frogBar" if is_frog else "UI/hpBar/hpBar"
	var bottom_frame := "frog_bar_buttom.png" if is_frog else "hp_bottom.png"
	_hp_bar = Node2D.new()
	_hp_bar.name = "HpBar"
	_hp_bar.position = Vector2(0, -body_h - 14.0)
	_hp_bar.z_index = 100

	_hp_bottom = Sprite2D.new()
	_hp_bottom.texture = UiAtlas.texture(atlas, bottom_frame)
	_hp_bar.add_child(_hp_bottom)
	_update_hp_bottom()

	var fill_frame: String
	if team != _hp_player_team():
		fill_frame = "frog_bar_r.png" if is_frog else "hp_bar_r.png"
	elif is_frog or _hp_bar_friendly_green():
		fill_frame = "frog_bar.png" if is_frog else "hp_bar.png"
	else:
		fill_frame = "hp_bar_b.png"
	_hp_fill = Sprite2D.new()
	_hp_fill.texture = UiAtlas.texture(atlas, fill_frame)
	_hp_fill.centered = false
	_hp_bar.add_child(_hp_fill)
	_update_hp_bottom()
	_update_hp_bar()

	add_child(_hp_bar)

func _hp_player_team() -> int:
	var b := get_node_or_null("/root/Battle")
	return int(b._player_team) if b != null else 1

func _hp_bar_friendly_green() -> bool:
	if is_player or role == "Tower":
		return true
	if role == "Mon" or role == "Clone" or role == "Kugutsu":
		var owning_hero := _kill_owner(self)
		return owning_hero != null and owning_hero.is_player
	return false

func _update_hp_bar() -> void:
	if _hp_fill == null:
		return
	var pct := float(hp) / maxf(1.0, float(max_hp))
	_hp_fill.scale.x = clampf(pct, 0.0, 1.0)

func _update_hp_bottom() -> void:
	if _hp_bottom == null:
		return
	var is_frog := role == "Frog"
	if not is_frog and role != "Tower":
		var lv := clampi(level, 1, MAX_LEVEL)
		var tex := UiAtlas.texture("UI/hpBar/hpBar", "hp_bottom%d.png" % lv)
		if tex != null:
			_hp_bottom.texture = tex
	if _hp_fill == null:
		return
	var plate_w := float(_hp_bottom.texture.get_width())
	var inset := 1.0 if (is_frog or role == "Tower") else 15.0
	_hp_fill.position = Vector2(-plate_w * 0.5 + inset, -2.5)

func _setup_shadow() -> void:
	if _shadow != null or role not in ["Hero", "Clone", "Mon", "Kugutsu"]:
		return
	var tex := UiAtlas.texture("Effects/Shadows", "shadows")
	if tex == null:
		return
	_shadow = Sprite2D.new()
	_shadow.name = "Shadow"
	_shadow.texture = tex
	_shadow.show_behind_parent = true
	add_child(_shadow)
	move_child(_shadow, 0)

func _update_shadow() -> void:
	if _shadow == null:
		return
	var airborne := state in [St.FLOAT, St.JUMP, St.AIRHURT]
	_shadow.visible = not airborne and not is_dead and is_shown

func _spawn_afterimage() -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var anim := sprite.animation
	if not sprite.sprite_frames.has_animation(anim):
		return
	var tex := sprite.sprite_frames.get_frame_texture(anim, sprite.frame)
	if tex == null:
		return
	var root := _battle_root()
	if root == null:
		return
	var ghost := Sprite2D.new()
	ghost.name = "ShadowGhost"
	ghost.texture = tex
	ghost.centered = false
	ghost.offset = Vector2(-tex.get_width() * 0.5, -tex.get_height())
	ghost.flip_h = facing < 0
	ghost.modulate = Color(0.25, 1.0, 0.35, 180.0 / 255.0) if team == 1 else Color(1.0, 0.3, 0.3, 180.0 / 255.0)
	ghost.z_as_relative = false
	ghost.z_index = -900
	root.add_child(ghost)
	ghost.global_position = global_position
	ghost.visible = false
	var tw := ghost.create_tween()
	tw.tween_interval(0.1)
	tw.tween_callback(func() -> void: ghost.visible = true)
	tw.tween_interval(0.1)
	tw.tween_callback(ghost.queue_free)
