extends Node

const MUSIC_BUS := "Music"
const SFX_BUS := "SFX"
const VOICE_BUS := "Voice"

const MANIFEST := "res://assets/data/audio_manifest.json"
const SFX_POOL_SIZE := 16
const VOICE_POOL_SIZE := 4

signal bgm_finished

var _bgm: AudioStreamPlayer
var _desired_bgm := ""
var _sfx_pool: Array[AudioStreamPlayer] = []
var _voice_pool: Array[AudioStreamPlayer] = []
var _stream_cache := {}
var _manifest := {}
var _fade_tween: Tween

func _ready() -> void:
	_ensure_buses()
	_bgm = AudioStreamPlayer.new()
	_bgm.name = "BGM"
	_bgm.bus = MUSIC_BUS
	_bgm.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_bgm)
	_bgm.finished.connect(func() -> void: bgm_finished.emit())

	for i in SFX_POOL_SIZE:
		var sfx := AudioStreamPlayer.new()
		sfx.name = "Sfx%02d" % i
		sfx.bus = SFX_BUS
		sfx.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(sfx)
		_sfx_pool.append(sfx)

	for i in VOICE_POOL_SIZE:
		var voice := AudioStreamPlayer.new()
		voice.name = "Voice%02d" % i
		voice.bus = VOICE_BUS
		voice.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voice)
		_voice_pool.append(voice)

	load_manifest()
	apply_settings()
	var save := get_node_or_null("/root/SaveGame")
	if save != null and save.has_signal("settings_changed"):
		save.settings_changed.connect(apply_settings)

func _ensure_buses() -> void:
	for bus_name in [MUSIC_BUS, SFX_BUS, VOICE_BUS]:
		if AudioServer.get_bus_index(bus_name) != -1:
			continue
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")

func play_bgm(path: String, fade := 0.4, looping := true) -> void:
	if path == "":
		return
	var res := _resolve(path)
	if res == "":
		return
	_desired_bgm = res
	if not _bgm_enabled():
		return
	if _bgm.playing and _bgm.stream != null and _bgm.stream.resource_path == res:
		return
	var stream := _get_stream(res)
	if stream == null:
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = looping
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = looping
	_bgm.stream = stream
	if fade > 0.0:
		_bgm.volume_db = -60.0
		_bgm.play()
		_fade_to(0.0, fade)
	else:
		_bgm.volume_db = 0.0
		_bgm.play()

func stop_bgm(fade := 0.2) -> void:
	_desired_bgm = ""
	if not _bgm.playing:
		return
	if fade <= 0.0:
		_bgm.stop()
		return
	_fade_to(-60.0, fade, true)

func _fade_to(db: float, duration: float, stop_after := false) -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_bgm, "volume_db", db, duration)
	if stop_after:
		_fade_tween.tween_callback(_bgm.stop)

func _resolve(path: String) -> String:
	if path == "":
		return ""
	if path.begins_with("res://"):
		return path if ResourceLoader.exists(path) else ""
	var p := path.replace("\\", "/")
	var lower := p
	if lower.begins_with("Audio/"):
		lower = "audio/" + lower.substr(6)
	var candidates := [
		"res://assets/" + lower,
		"res://assets/" + p,
		"res://assets/audio/" + p,
		"res://" + p,
	]
	for candidate in candidates:
		if ResourceLoader.exists(candidate):
			return candidate
	return ""

func _get_stream(res: String) -> AudioStream:
	if res == "":
		return null
	if _stream_cache.has(res):
		return _stream_cache[res]
	var stream := load(res) as AudioStream
	_stream_cache[res] = stream
	return stream

func load_manifest() -> void:
	_manifest.clear()
	if not FileAccess.file_exists(MANIFEST):
		return
	var file := FileAccess.open(MANIFEST, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	for group in parsed:
		_manifest[group] = parsed[group]

func groups() -> Array:
	var names := _manifest.keys()
	names.sort()
	return names

func has_group(group: String) -> bool:
	return _manifest.has(group)

func preload_group(group: String, limit := 0) -> int:
	if not _manifest.has(group):
		return 0
	var count := 0
	for raw in _manifest[group]:
		if limit > 0 and count >= limit:
			break
		if _get_stream(_resolve(str(raw))) != null:
			count += 1
	return count

func preload_groups(group_names: Array) -> int:
	var count := 0
	for group in group_names:
		count += preload_group(str(group))
	return count

func is_cached(path: String) -> bool:
	var res := _resolve(path)
	return res != "" and _stream_cache.get(res) != null

func _bgm_enabled() -> bool:
	var save := get_node_or_null("/root/SaveGame")
	if save == null:
		return true
	return bool(save.get_setting("bgm", true))

func is_bgm_enabled() -> bool:
	return _bgm_enabled()

func set_bgm_enabled(on: bool) -> void:
	var save := get_node_or_null("/root/SaveGame")
	if save != null:
		save.set_setting("bgm", on)
	if on:
		if _desired_bgm != "":
			play_bgm(_desired_bgm)
	elif _bgm.playing:
		_bgm.stop()

func is_voice_enabled() -> bool:
	var save := get_node_or_null("/root/SaveGame")
	if save == null:
		return true
	return bool(save.get_setting("voice", true))

func set_voice_enabled(on: bool) -> void:
	var save := get_node_or_null("/root/SaveGame")
	if save != null:
		save.set_setting("voice", on)
	if not on:
		stop_sfx()
		stop_voice()

func play_sfx(path: String, volume_db := 0.0, pitch := 1.0) -> void:
	var stream := _get_stream(_resolve(path))
	if stream == null:
		return
	_play_on(_sfx_pool, stream, volume_db, pitch)

func play_voice(path: String, volume_db := 0.0, pitch := 1.0) -> void:
	if not is_voice_enabled():
		return
	var stream := _get_stream(_resolve(path))
	if stream == null:
		return
	_play_on(_voice_pool, stream, volume_db, pitch)

func stop_sfx() -> void:
	for player in _sfx_pool:
		if player.playing:
			player.stop()

func stop_voice() -> void:
	for player in _voice_pool:
		if player.playing:
			player.stop()

func _play_on(pool: Array[AudioStreamPlayer], stream: AudioStream,
		volume_db: float, pitch: float) -> void:
	var player := _next_player(pool)
	if player == null:
		return
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()

func _next_player(pool: Array[AudioStreamPlayer]) -> AudioStreamPlayer:
	for player in pool:
		if not player.playing:
			return player
	var best: AudioStreamPlayer = null
	var best_pos := INF
	for player in pool:
		var pos := player.get_playback_position()
		if pos < best_pos:
			best_pos = pos
			best = player
	return best

func apply_settings() -> void:
	var save := get_node_or_null("/root/SaveGame")
	var bgm_vol := 0.8
	var sfx_vol := 0.8
	var muted := false
	if save != null:
		bgm_vol = float(save.get_setting("bgm_volume", 0.8))
		sfx_vol = float(save.get_setting("sfx_volume", 0.8))
		muted = bool(save.get_setting("muted", false))
	_set_bus_volume(MUSIC_BUS, 0.0 if muted else bgm_vol)
	_set_bus_volume(SFX_BUS, 0.0 if muted else sfx_vol)
	_set_bus_volume(VOICE_BUS, 0.0 if muted else sfx_vol)

func preview_volume(bus_name: String, linear: float) -> void:
	_set_bus_volume(bus_name, linear)

func _set_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(linear, 0.0, 1.0)))
	AudioServer.set_bus_mute(idx, linear <= 0.001)
