class_name AIDirector
extends RefCounted

const ORDER_ATTACK := "attack"
const ORDER_DEFEND := "defend"
const ORDER_RETREAT := "retreat"
const ORDER_CLEAR_FROGS := "clear_frogs"

const INTERVALS := [3.0, 5.0, 7.0]
const THREAT_RADIUS := 12.0 * 32.0
const TOWER_ALERT_RADIUS := 10.0 * 32.0

var team := 1
var battle: Node = null
var order := ORDER_ATTACK

var _timer := 0.0
var _defend_x := 0.0
var _rng := RandomNumberGenerator.new()

func _init(team_: int, battle_: Node) -> void:
	team = team_
	battle = battle_
	_rng.randomize()
	_timer = 0.0

func tick(delta: float) -> void:
	if battle == null or not is_instance_valid(battle):
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = float(INTERVALS[_rng.randi() % INTERVALS.size()])
	_reassess()

func directive_for(unit) -> Dictionary:
	if unit == null or not is_instance_valid(unit):
		return {}
	match order:
		ORDER_RETREAT:
			return {"mode": "retreat", "x": battle.base_guard_x(team)}
		ORDER_DEFEND:
			return {"mode": "defend", "x": _defend_x}
		ORDER_CLEAR_FROGS:
			return {"mode": "clear_frogs"}
		ORDER_ATTACK:
			return {"mode": "attack"}
	return {}

func state() -> Dictionary:
	return {"team": team, "order": order, "defend_x": _defend_x}

func _reassess() -> void:
	_defend_x = _compute_defend_x()

	var own_towers: int = battle.tower_count_for(team)
	var enemy_towers: int = battle.tower_count_for(3 - team)
	var base_threat: int = _enemy_count_near(_base_x(), THREAT_RADIUS)
	var frogs: int = _enemy_frog_pressure()
	var hp: float = _avg_hp()

	if own_towers <= 1 or base_threat >= 4:
		order = ORDER_DEFEND
	elif frogs >= 3 and base_threat < 2:
		order = ORDER_CLEAR_FROGS
	elif hp < 0.35 and own_towers <= enemy_towers:
		order = ORDER_RETREAT
	else:
		order = ORDER_ATTACK

func _base_x() -> float:
	if battle == null or not is_instance_valid(battle):
		return 0.0
	return float(battle.base_guard_x(team))

func _compute_defend_x() -> float:
	var best := -1
	var best_x := _base_x()
	var towers: Array = battle.towers(team)
	for node in towers:
		var t := node as Node2D
		if t == null or not is_instance_valid(t) or bool(t.get("is_dead")):
			continue
		var n := _enemy_count_near(t.global_position.x, TOWER_ALERT_RADIUS)
		if n > best:
			best = n
			best_x = t.global_position.x
	return best_x

func _enemy_count_near(x: float, radius: float) -> int:
	var n := 0
	for node in battle.get_tree().get_nodes_in_group("characters"):
		var c := node as Node2D
		if c == null or not is_instance_valid(c):
			continue
		if int(c.get("team")) == team or bool(c.get("is_dead")):
			continue
		if str(c.get("role")) not in ["Hero", "Clone", "Frog", "Mon"]:
			continue
		if absf(c.global_position.x - x) <= radius:
			n += 1
	return n

func _enemy_frog_pressure() -> int:
	var mid: float = battle.map_mid_x()
	var n := 0
	for node in battle.get_tree().get_nodes_in_group("characters"):
		var c := node as Node2D
		if c == null or not is_instance_valid(c):
			continue
		if int(c.get("team")) == team or bool(c.get("is_dead")):
			continue
		if str(c.get("role")) != "Frog":
			continue
		var x := c.global_position.x
		if (team == 1 and x < mid) or (team == 2 and x > mid):
			n += 1
	return n

func _avg_hp() -> float:
	var total := 0.0
	var n := 0
	var units: Array = battle.team_units(team)
	for node in units:
		var u := node as Node2D
		if u == null or not is_instance_valid(u) or bool(u.get("is_dead")):
			continue
		if str(u.get("role")) != "Hero":
			continue
		total += float(u.get("hp")) / maxf(1.0, float(u.get("max_hp")))
		n += 1
	if n == 0:
		return 1.0
	return total / float(n)
