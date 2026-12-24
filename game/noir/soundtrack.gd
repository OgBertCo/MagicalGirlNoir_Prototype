extends Node
## One soundtrack across the case cards and their playable scenes. All recordings
## ship with the project. No account, network connection or runtime synthesis needed.
signal line_changed(id: String)

const CATALOG := preload("res://game/defs/recordings.json")
const Flow := preload("res://game/noir/flow.gd")
const MENU := "res://game/scenes/main_menu.tscn"
const DEFAULTS := {"Music": 80, "Voices": 90, "Effects": 80}
var mix_path := "user://noir_mix.cfg"

var levels := DEFAULTS.duplicate()
var clips: Dictionary = CATALOG.data.clips
var line_ids := {}
var bank := {}
var voice := AudioStreamPlayer.new()
var speaking := ""
var pending: Array[String] = []
var track := ""
var atmosphere := ""
var music: AudioStreamPlayer
var room: AudioStreamPlayer
var _active := false
var _duck := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for id: String in clips:
		var clip: Dictionary = clips[id]
		if clip.type == "sfx":
			bank[id] = "noir/" + id
		elif clip.type == "voice":
			line_ids[clip.text] = id
	bank["talk"] = bank.beep
	bank["kick"] = bank.punch
	bank["hit_flesh"] = bank.impact
	bank["pump"] = bank.reload_in
	voice.bus = "Voice"
	add_child(voice)
	voice.finished.connect(_next_line)
	Game.scene_changing.connect(_leaving)
	var file := ConfigFile.new()
	if file.load(mix_path) == OK:
		for key: String in levels:
			levels[key] = clampi(file.get_value("levels", key, DEFAULTS[key]), 0, 100)
	set_process(false)


func save_levels() -> void:
	var file := ConfigFile.new()
	for key: String in levels:
		file.set_value("levels", key, levels[key])
	if file.save(mix_path) != OK:
		push_warning("Unable to save the sound mix.")


func _leaving(path: String) -> void:
	if not _active:
		return
	quiet()
	Sfx.stop_world()
	if path in [MENU, Flow.CARD, Flow.DAY, Flow.NIGHT]:
		return
	# The sample game and editor use the original Forge sound bank and bus gains.
	_active = false
	set_process(false)
	Sfx.sound_overrides = {}
	track = ""
	atmosphere = ""
	_fade_out(music)
	_fade_out(room)
	music = null
	room = null
	for bus: String in ["UI", "World", "Voice", "Music"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), 6.0 if bus == "Voice" else 0.0)
	Game.apply_audio()


func enter(id: String, in_world := false) -> void:
	quiet()
	if not _active:
		_active = true
		_duck = 0.0
		Sfx.sound_overrides = bank
		set_process(true)
		_mix()
	var score := "theme" if id == "theme" else "score_" + id
	if track != score:
		_fade_out(music)
		track = score
		music = _loop(track, "Music", 0.0)
	var air: String = CATALOG.data.ambience.get(id, "") if in_world else ""
	if air != atmosphere:
		_fade_out(room)
		atmosphere = air
		room = _loop(air, "World", -16.0) if air != "" else null


func _loop(id: String, bus: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	var recording: AudioStreamOggVorbis = load(clips[id].file)
	recording.loop = true
	p.stream = recording
	p.bus = bus
	p.volume_linear = 0.0
	add_child(p)
	p.play()
	p.create_tween().set_ignore_time_scale(true).tween_property(p, "volume_linear", db_to_linear(db), 0.54)
	return p


func _fade_out(p: AudioStreamPlayer) -> void:
	if p == null:
		return
	var fade := p.create_tween().set_ignore_time_scale(true)
	fade.tween_property(p, "volume_linear", 0.0, 0.38)
	fade.tween_callback(p.queue_free)


func _process(delta: float) -> void:
	# Freeze Frame slows the entire server. Keep the score and spoken jokes in
	# real time and leave the motion of the effects in sync with the action.
	var speed := 1.0 / AudioServer.playback_speed_scale
	voice.pitch_scale = speed
	if music:
		music.pitch_scale = speed
	var target := 0.0
	if speaking != "" and not voice.stream_paused and levels.Voices > 0:
		target = 1.0
	elif get_tree().paused:
		target = 0.58
	var real_seconds := delta / maxf(Engine.time_scale, 0.01)
	_duck = move_toward(_duck, target, real_seconds * (9.0 if target > _duck else 2.5))
	_mix()


func _mix() -> void:
	var effects := linear_to_db(maxf(0.00001, levels.Effects / 80.0))
	var voices := linear_to_db(maxf(0.00001, levels.Voices / 90.0))
	var score := linear_to_db(maxf(0.00001, levels.Music / 80.0))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), score + Game.settings.music_db - _duck * 6.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("World"), effects - _duck * 4.5)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("UI"), effects)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Voice"), voices)


func quiet() -> void:
	pending.clear()
	voice.stop()
	voice.stream_paused = false
	if speaking != "":
		speaking = ""
		line_changed.emit("")


## Lines with the same visible text share a take. Edited dialogue without a
## matching recording stays readable and never plays an unrelated old line.
func say(text: String, append := false) -> void:
	if not append:
		quiet()
	if line_ids.has(text):
		play_line(line_ids[text])


func play_line(id: String) -> void:
	pending.append(id)
	if speaking == "":
		_next_line()


func _next_line() -> void:
	if pending.is_empty():
		speaking = ""
	else:
		speaking = pending.pop_front()
		voice.stream = load(clips[speaking].file)
		voice.play()
	line_changed.emit(speaking)
