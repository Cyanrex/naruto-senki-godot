class_name OugiGauge
extends Control

const UI := "UI"

const BOX := 44.0
const CX := 23.0
const CY := 22.0
const RADIUS := 21.0
const FILL := Color8(82, 255, 249)
const TIER_FADE := 0.2
const RING_PERIOD := 1.0
const RING_MIN_ALPHA := 0.35
const TICK_DX := [15.0, 18.0]

var bands: Array = []

var is_ougi2 := false

var _rot := 0.0
var _tier := 0.0
var _flash := 0.0
var _pulse := 0.0
var _primed := false
var _is_ready := false
var _locked := false
var _tick: Sprite2D
var _ring: Sprite2D

func setup(ougi2: bool) -> void:
	is_ougi2 = ougi2
	if ougi2:
		bands = [[0, 25000, 0.0, 85.0], [25000, 50000, 90.0, 180.0]]
	else:
		bands = [
			[0, 15000, 0.0, 50.0],
			[15000, 30000, 50.0, 120.0],
			[30000, 45000, 120.0, 180.0],
		]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = -1
	_tick = Sprite2D.new()
	_tick.texture = UiAtlas.texture(UI, "icon_bg5.png" if is_ougi2 else "icon_bg4.png")
	_tick.centered = true
	_tick.z_index = 0
	add_child(_tick)
	_ring = Sprite2D.new()
	_ring.texture = UiAtlas.texture(UI, "icon_bg6.png")
	_ring.centered = true
	_ring.z_index = 3
	_ring.visible = false
	add_child(_ring)
	resized.connect(_layout)
	_layout()

func set_state(chakra: int, is_ready: bool, locked: bool) -> void:
	var rot := _rotation_for(chakra)
	var tier := _tier_for(chakra)
	if not _primed:
		_primed = true
		_tier = tier
		_flash = 0.0
	elif tier > _tier + 0.01:
		_flash = 1.0
	if not is_equal_approx(rot, _rot) or not is_equal_approx(tier, _tier):
		_rot = rot
		_tier = tier
		queue_redraw()
	_is_ready = is_ready
	_locked = locked
	if _ring != null:
		var want := _is_ready and not _locked
		if want and not _ring.visible:
			_pulse = 0.0
		_ring.visible = want

func _rotation_for(chakra: int) -> float:
	for b in bands:
		if chakra < int(b[1]):
			var t: float = clampf(
				float(chakra - int(b[0])) / float(int(b[1]) - int(b[0])), 0.0, 1.0
			)
			return lerpf(float(b[2]), float(b[3]), t)
	return float(bands[bands.size() - 1][3])

func _tier_for(chakra: int) -> float:
	if is_ougi2:
		if chakra < 25000:
			return 0.0
		return 85.0 if chakra < 50000 else 180.0
	if chakra < 15000:
		return 0.0
	if chakra < 30000:
		return 50.0
	return 120.0 if chakra < 45000 else 180.0

func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta / TIER_FADE)
		queue_redraw()
	if _ring != null and _ring.visible:
		_pulse += delta
		var t := 0.5 - 0.5 * cos(TAU * _pulse / RING_PERIOD)
		_ring.modulate.a = RING_MIN_ALPHA + (1.0 - RING_MIN_ALPHA) * t

func _draw() -> void:
	var halo := _wedge(_rot, 0.75)
	if not halo.is_empty():
		draw_colored_polygon(halo, Color(FILL.r, FILL.g, FILL.b, 0.35))
	var sweep := _wedge(_rot)
	if not sweep.is_empty():
		draw_colored_polygon(sweep, FILL)
	if _flash > 0.01:
		var done := _wedge(_tier)
		if not done.is_empty():
			draw_colored_polygon(done, Color(1.0, 1.0, 1.0, _flash))

func _wedge(deg: float, grow := 0.0) -> PackedVector2Array:
	var k := size.x / BOX
	if k <= 0.0 or deg <= 0.05:
		return PackedVector2Array()
	var c := Vector2(CX, CY) * k
	var r := (RADIUS + grow) * k
	var steps := clampi(int(ceil(deg / 2.0)), 4, 90)
	var pts := PackedVector2Array()
	pts.append(c)
	for i in steps + 1:
		var a := deg_to_rad(90.0 - deg * (float(i) / float(steps)))
		pts.append(c + Vector2(cos(a), -sin(a)) * r)
	return pts

func _layout() -> void:
	var k := size.x / BOX
	if _tick != null:
		var dx: float = float(TICK_DX[1 if is_ougi2 else 0])
		_tick.position = Vector2(22.0 + dx, 22.0) * k
		_tick.scale = Vector2(k, k)
	if _ring != null:
		_ring.position = Vector2(22.0, 22.0) * k
		_ring.scale = Vector2(k, k)
	queue_redraw()

