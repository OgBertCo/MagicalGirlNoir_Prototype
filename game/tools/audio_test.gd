extends Node
## Real-time check of the imported recordings and audio mixer, including the dummy
## audio driver on a headless build. Do not use --fixed-fps for this scene.
const Book := preload("res://game/defs/casebook.gd")
const Flow := preload("res://game/noir/flow.gd")
var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()


func verify_catalog() -> void:
	var tally := {"voice": 0, "music": 0, "sfx": 0, "ambience": 0}
	var catalog: Dictionary = NoirAudio.CATALOG.data
	var ids := {}
	for key: String in catalog.clips:
		var clip: Dictionary = catalog.clips[key]
		tally[clip.type] += 1
		check(not ids.has(clip.generation_id), "Duplicate take " + key)
		ids[clip.generation_id] = true
		var audio := load(clip.file) as AudioStreamOggVorbis
		check(audio != null and audio.get_length() > 0.04, "Cannot play " + key)
		if clip.type == "voice":
			check(NoirAudio.line_ids[clip.text] == key and clip.voice_id == catalog.cast[clip.role].voice_id, "Wrong speaker or line " + key)
		elif clip.type == "music":
			check(audio.get_length() > 45.0, "Truncated score " + key)
	for i in Book.STAGES.size():
		var row: Dictionary = Book.STAGES[i]
		check(catalog.clips.has("score_"+row.id), "Missing score " + row.id)
		check(catalog.clips[catalog.ambience[row.id]].type == "ambience", "Missing ambience " + row.id)
		check(NoirAudio.line_ids.get(row.brief) == row.id+"_brief", "Missing briefing " + row.id)
		if row.get("day", false):
			for line: String in Book.ASIDES[row.id].values():
				check(NoirAudio.line_ids.has(line), "Missing press club conversation " + line)
		else:
			var level := LevelData.load_file(Flow.path(i))
			for r: Dictionary in level.meta.radio:
				for line: Array in r.lines:
					check(NoirAudio.line_ids.has(line[1]), "Missing radio " + line[1])
			check(NoirAudio.line_ids.get(row.result) == row.id+"_result", "Missing result " + row.id)
			check(catalog.clips[row.id+"_gag"].role == row.lead, "Missing lead gag " + row.id)
	check(tally == {"voice": 75, "music": 11, "sfx": 44, "ambience": 6}, "Unexpected counts " + str(tally))
	print("Imported recordings ", tally)


func run() -> void:
	verify_catalog()
	# Isolate the diagnostic mix from any saved volume or mute choices.
	NoirAudio.levels = NoirAudio.DEFAULTS.duplicate()
	Game.settings.music_db = -8.0
	Game.settings.master_db = 0.0
	Game.apply_audio()
	var monitor := AudioEffectRecord.new()
	var master := AudioServer.get_bus_index("Master")
	var slot := AudioServer.get_bus_effect_count(master)
	AudioServer.add_bus_effect(master, monitor)
	monitor.set_recording_active(true)
	NoirAudio.enter("alley", true)
	for id: String in NoirAudio.bank:
		check(Sfx.stream(id) is AudioStreamOggVorbis, "Fallback used for " + id)
	check(NoirAudio.music.stream.loop and NoirAudio.room.stream.loop, "Loop flags")
	var peaks := {"Voice": -100.0, "World": -100.0, "Music": -100.0, "UI": -100.0}
	var muted := 0.0
	var elapsed := 0.0
	var start := Time.get_ticks_msec()
	var cue := 0
	var shots := 0
	var rate := 0.0
	while elapsed < 11.0:
		await get_tree().process_frame
		elapsed = (Time.get_ticks_msec() - start) * 0.001
		for bus: String in peaks:
			var level := AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index(bus), 0)
			peaks[bus] = maxf(level, peaks[bus])
		if cue == 0 and elapsed > 0.45:
			Sfx.ui("peel")
			cue += 1
		if cue == 1 and elapsed > 1.05:
			NoirAudio.play_line("alley_0")
			NoirAudio.play_line("stacks_gag")
			cue += 1
		if cue == 2 and elapsed > 1.65:
			AudioServer.playback_speed_scale = 0.62
			rate = NoirAudio.voice.get_playback_position()
			Sfx.play("slowmo_in", -5.0)
			cue += 1
		if cue == 3 and elapsed > 2.85:
			var elapsed_voice := NoirAudio.voice.get_playback_position() - rate
			check(elapsed_voice > 1.02 and elapsed_voice < 1.4, "Voice pitch compensation, elapsed "+str(elapsed_voice))
			check(is_equal_approx(NoirAudio.music.pitch_scale * AudioServer.playback_speed_scale, 1.0), "Score pitch compensation")
			check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) < -12, "Dialogue music ducking")
			AudioServer.playback_speed_scale = 1.0
			Sfx.play("slowmo_out", -6.0)
			cue += 1
		if elapsed > 3.10 + shots*0.152 and shots < 5:
			Sfx.play("noir/hot_lead")
			shots += 1
		if cue == 4 and elapsed > 6.1:
			Sfx.play("noir/flashbulb")
			cue += 1
		if cue == 5 and elapsed > 7.65:
			check(NoirAudio.speaking == "stacks_gag", "Speech queue advanced")
			Sfx.play("noir/petty_cash")
			cue += 1
		if cue == 6 and elapsed > 10.6:
			NoirAudio.levels.Music = 0
			cue += 1
		if cue == 7 and elapsed > 10.85:
			muted = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
			cue += 1
	monitor.set_recording_active(false)
	var recording := monitor.get_recording()
	AudioServer.remove_bus_effect(master, slot)
	print("Peak dB by bus ", peaks)
	for bus: String in peaks:
		check(peaks[bus] > -55, "Silent bus " + bus)
	check(muted <= -80, "Music slider mutes")
	check(NoirAudio.speaking == "", "Last line completed")
	check(recording != null and recording.get_length() >= 9.0, "Recorded mixed playback")
	if Game.flag("record-mix") and recording:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))
		check(recording.save_to_wav("res://screenshots/mgn_mix.wav") == OK, "Save listening test")
	print("audio test: %d checks, %d failed" % [checks, failures])
	Game.quit(1 if failures else 0)
