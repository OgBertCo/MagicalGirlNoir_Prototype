extends Node
## End-to-end campaign regression. Launch as a scene. Use -- --proof for screenshots.
## Actors are positioned at test fixtures and regular inputs drive the interactions.
## No test touches the player's campaign checkpoint.

const Book := preload("res://game/defs/casebook.gd")
const Flow := preload("res://game/noir/flow.gd")
const Route := preload("res://game/tools/live_route.gd")
const Mix := preload("res://game/noir/mix.gd")
var checks := 0
var failures := 0
var diagnostic := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not diagnostic:
		# A sibling of the main scene survives each real scene transition.
		var run: Node = get_script().new()
		run.diagnostic = true
		get_tree().root.call_deferred("add_child", run)
		return
	Flow.save_path = "user://mgn_case_test_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	NoirAudio.mix_path = Flow.save_path + ".mix"
	get_tree().create_timer(650.0 if Game.flag("live") else 190.0, true, true).timeout.connect(timeout)
	start.call_deferred()


func timeout() -> void:
	push_error("Case test timeout")
	get_tree().quit(1)


func check(ok: bool, what: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL  ", what)
	return ok


func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func tap(action: String) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(2)


func transition() -> void:
	await get_tree().scene_changed
	await ticks(8)


func proof(label: String) -> void:
	if Game.flag("proof") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		Game.screenshot("res://screenshots/mgn_" + label + ".png")


func press(caption: String) -> bool:
	var root := get_tree().current_scene
	for b: Button in root.find_children("*", "Button", true, false):
		if b.text == caption and b.is_visible_in_tree():
			b.pressed.emit()
			return true
	return check(false, "Missing button '%s' in %s" % [caption, root.name])


func start() -> void:
	seed(int(Game.args.get("seed", 1701)))
	check(Flow.checkpoint() == -1, "fresh profile")
	var fights := {}
	for i in Book.STAGES.size():
		var d := LevelData.load_file(Flow.path(i))
		var row: Dictionary = Book.STAGES[i]
		var day: bool = row.get("day", false)
		var issues := LevelValidator.check(d)
		check(issues.is_empty(), "%s validation %s" % [row.id, issues])
		check(d.meta.camera == ("tp" if day else "fp") and d.meta.runner == row.lead+("_day" if day else ""), row.id+" roster and camera")
		check(d.find_all("S").size()==1, row.id+" single start")
		for p in d.meta.props:
			check(Registry.props.has(p.prop) and FileAccess.file_exists(Registry.vox("props", p.prop)), row.id+" prop "+str(p.prop))
		var tmp := "%s_%s.txt" % [Flow.save_path, row.id]
		check(d.save(tmp) == OK, row.id+" save")
		var copy := LevelData.load_file(tmp)
		check(copy.to_text() == d.to_text() and copy.meta == d.meta, row.id+" level round trip")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LevelData.sidecar_path(tmp)))
		if day:
			check(row.clues.size()==3 and row.answers.filter(func(a: Array) -> bool: return a[1]=="").size()==1, row.id+" clue graph")
		else:
			fights[row.lead] = fights.get(row.lead, 0)+1
	check(fights == {"rina": 2, "sumi": 2, "momo": 2}, "two fights each")
	Game.goto_menu()
	await transition()
	check(NoirAudio.track == "theme" and NoirAudio.music.playing, "title song")
	press("Sound")
	var mix := get_tree().current_scene.canvas.get_child(0) as Mix
	for actor in ["Red", "Specs", "Big Bill"]:
		press(actor)
		var first := mix.quote.text
		press(actor)
		check(mix.sample.playing and first != mix.quote.text, "alternate mic takes for "+actor)
	mix.sliders.Music.value = 0
	check(NoirAudio.levels.Music == 0, "music slider")
	press("Restore defaults")
	check(NoirAudio.levels == NoirAudio.DEFAULTS, "reset sound levels")
	await proof("sound")
	press("Back")
	check(FileAccess.file_exists(NoirAudio.mix_path), "sound settings saved")
	if Game.flag("proof"):
		await ticks(35)
	await proof("title")
	press("OPEN THE CASE")
	await transition()
	for i in Book.STAGES.size():
		var row: Dictionary = Book.STAGES[i]
		var day: bool = row.get("day", false)
		print("Testing %02d / %s" % [i+1, row.title])
		if not check(get_tree().current_scene.index==i, "card sequence"):
			break
		check(NoirAudio.track == "score_"+row.id, "briefing music "+row.id)
		var song := NoirAudio.music
		if Game.flag("proof"):
			await ticks(130)
			await proof("brief_%d" % (i+1))
		if not press("Investigate" if day else "Take the case"):
			break
		Game.params.freeze_enemies = not Game.flag("live")
		await transition()
		var scene := get_tree().current_scene
		check(song == NoirAudio.music and NoirAudio.room.playing, "music carries through to "+row.id)
		if not day:
			check(NoirAudio.speaking == row.id+"_0" and scene.radio_panel.visible, "voiced radio "+row.id)
			await proof("radio_"+row.id)
		scene.page.pause_game()
		check(get_tree().paused, "pause")
		if not day:
			press("Sound")
			press("Back")
			check(NoirAudio.voice.stream_paused, "radio paused in sound menu")
		await proof("paused_%d" % (i+1))
		press("Resume")
		check(not get_tree().paused and not NoirAudio.voice.stream_paused, "resume")
		if day:
			await inquiry(scene, row)
		elif Game.flag("live"):
			var route := Route.new()
			check(await route.fight(scene), "live fight "+row.title)
		else:
			if i == 1:
				scene.player.die(null)
				check(scene.page.page=="lost", "death and retry")
				press("Retry")
				Game.params.freeze_enemies = true
				await transition()
				scene = get_tree().current_scene
			await combat(scene, i)
		if Game.flag("live") and scene.page.page not in ["solved", "win"]:
			check(false, "live route failed "+row.title)
			Flow.advance(i)
		elif not press("Apply mustache" if day else "Continue"):
			break
		await transition()
		check(Flow.checkpoint() == i+1, "saved next stage")
		if i == 2:
			press("Title")
			await transition()
			press("CONTINUE   /   04")
			await transition()
	check(get_tree().current_scene.index==9, "campaign ending")
	check(NoirAudio.speaking=="ending_rina" and NoirAudio.pending.size()==2, "three ending bylines in order")
	await proof("ending")
	if press("Back to title"):
		await transition()
	press("READ THE ENDING")
	await transition()
	check(get_tree().current_scene.index == 9, "reopen ending")
	press("Back to title")
	await transition()
	press("Case files")
	press("") # Case files use portrait buttons with their own child labels.
	await transition()
	check(not Game.params.campaign, "stage selection is a replay")
	Flow.advance(0)
	await transition()
	check(Flow.checkpoint() == 9, "replays preserve campaign progress")
	await test_editor()
	check(NoirAudio.speaking=="" and NoirAudio.track=="" and Sfx.sound_overrides.is_empty(), "editor restores original sound bank")
	check(Flow.checkpoint() == 9, "editor preserves campaign progress")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Flow.save_path))
	if FileAccess.file_exists(NoirAudio.mix_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(NoirAudio.mix_path))
	print("case test: %d checks, %d failed" % [checks, failures])
	Game.quit(1 if failures else 0)


func test_editor() -> void:
	Game.goto(Registry.path("editor_scene"), {"level": Flow.path(0)})
	await transition()
	for i in Book.STAGES.size():
		var editor := get_tree().current_scene as LevelEditor
		if not check(editor != null, "back in editor"):
			return
		var path := Flow.path(i)
		editor.load_data(LevelData.load_file(path), path)
		editor.data.meta["test_edit"] = i
		var event := InputEventKey.new()
		event.physical_keycode = KEY_F5
		event.pressed = true
		editor.playtest(true)
		await transition()
		var scene := get_tree().current_scene
		check(scene.index == i and scene.level.data.meta.get("test_edit") == i, "playtest edited stage %d" % i)
		scene.page._unhandled_input(event)
		await transition()
		check(get_tree().current_scene.data.meta.get("test_edit") == i, "retain unsaved edits %d" % i)


func inquiry(s: Node, row: Dictionary) -> void:
	check(s.player is ExplorePlayer and s.player.char_id==row.lead+"_day", "third person")
	check(s.points.size()==3, "three clues in scene")
	var keys: Array = row.clues.keys()
	keys.reverse()
	for key in keys:
		var spot: InteractSpot = s.points[key]
		check(s.level.reachable(s.player.global_position, spot.global_position), "reachable "+str(key))
		if Game.flag("live"):
			var route := Route.new()
			await route.walk(s, spot)
		else:
			s.player.global_position = spot.global_position+Vector3(0, 0.05, 1.48)
			s.player.yaw = 0
		await ticks(6)
		if not check(s.player.focus==spot, "interaction focus "+str(key)):
			return
		await tap("interact")
		if Book.INTERVIEWS.has(key):
			await proof("interview_"+row.id)
			press(Book.INTERVIEWS[key][0])
			check(NoirAudio.speaking == row.id+"_ask_more" and NoirAudio.pending == [row.id+"_background"], "background interview")
			press("Continue")
			check(NoirAudio.speaking == "" and NoirAudio.pending.is_empty(), "interrupted speech cleared")
			press(row.clues[key][1])
			check(NoirAudio.speaking == row.id+"_ask" and NoirAudio.pending == [row.id+"_"+key], "on the record")
		else:
			check(NoirAudio.speaking == row.id+"_"+key, "voiced clue")
		check(s.page.page=="line", "clue dialogue")
		await proof("clue_"+str(key))
		press("Continue")
		check(s.notes.has(key), "logged "+str(key))
	check(s.page.page=="notebook" and s.notes.size()==3, "evidence ready")
	check(NoirAudio.speaking == row.id+"_question", "deduction read aloud")
	var solution := ""
	for pair: Array in row.answers:
		if pair[1] == "":
			solution = pair[0]
		else:
			press(pair[0])
			check(NoirAudio.speaking.begins_with(row.id+"_hint_"), "spoken hint")
			check(s.page.page=="notebook" and s.notes.size()==3, "retry keeps evidence")
	await proof("deduce_"+row.id)
	press(solution)
	check(NoirAudio.speaking == row.id+"_solved", "theory voiced")
	check(s.page.page=="solved", "deduction")
	await proof("solved_"+row.id)


func combat(s: Node, i: int) -> void:
	var p: ForgePlayer = s.player
	var w := p.weapons
	check(p.camera_mode=="fp" and p.char_id==Book.STAGES[i].lead, "first-person lead")
	check(p.allowed_views=="fp" and w.right==p.profile.signature, "locked camera and kit")
	var start := p.global_position
	p.yaw = PI
	await tap("ability_1")
	check(p.kit.info(0).active or p.kit.info(0).cooldown>0.0 or p.kit.info(0).stacks==1, "unique ability")
	p.velocity = Vector3.ZERO
	p.global_position = start
	p.yaw = 0
	await tap("ability_2")
	check(p.reflex_on and Game.world_time_scale()<1.0, "slow motion")
	await tap("fire")
	check(w.mag("r")<int(w.wr().mag), "fire "+w.right)
	await tap("reload")
	await ticks(360)
	check(w.mag("r")==int(w.wr().mag), "reload "+w.right)
	if i == 4:
		p.global_position = s.level.spawn_points("!")[0].pos + Vector3.UP*0.05
		await ticks(12)
		check(p.keys.get("red", false), "studio pass")
		p.global_position = s.level.spawn_points("1")[0].pos+Vector3(0, 0.05, 1.55)
		await ticks(38)
		check(get_tree().get_first_node_in_group("door").unlocked, "open studio")
	if i == 5:
		var term := get_tree().get_first_node_in_group("terminal") as Terminal
		p.global_position = term.global_position+Vector3(0, 0.05, 1.55)
		await ticks(8)
		await tap("interact")
		check(term.state=="running", "activate transmitter")
		p.global_position = start
		await ticks(12)
		check(term.state=="paused", "presence required")
		p.global_position = term.global_position+Vector3(0, 0.05, 1.55)
		for step in 270:
			await ticks(10)
			for enemy in get_tree().get_nodes_in_group("enemy"):
				enemy.frozen = true
			if term.state=="done":
				break
		check(term.state=="done", "finish broadcast")
	var foes := get_tree().get_nodes_in_group("enemy")
	if p.char_id == "momo":
		var enemy := foes[0] as Enemy
		p.global_position = enemy.global_position+Vector3(0, 0, 2.5)
		p.yaw = 0.0
		p.pitch = atan2(enemy.aim_point().y - p.head.global_position.y, 2.5)
		await ticks(5)
		var old_hp := enemy.hp
		Input.action_press("fire")
		await ticks(1)
		var locked := false
		for j in 15:
			await ticks(1)
			for shot in get_tree().get_nodes_in_group("projectile"):
				if shot.homing_target == enemy:
					locked = true
		Input.action_release("fire")
		check(locked, "coin locks on "+enemy.kind)
		check(enemy.hp<old_hp, "coin hits "+enemy.kind)
	for enemy in foes:
		if enemy.boss:
			enemy.take_damage({"amount": 890.0, "source": p})
			await ticks(10)
			check(s.phase>0, "boss retake")
		if enemy.is_alive():
			enemy.take_damage({"amount": 5000.0, "source": p})
			check(not enemy.is_alive(), "defeat "+str(enemy.kind))
	await ticks(12)
	for machine in get_tree().get_nodes_in_group("destroy_target"):
		machine.take_damage({"amount": 350.0, "source": p})
	for step in 45:
		await ticks(8)
		if s.director.objectives.back().active:
			break
	var exit: Vector3 = s.level.spawn_points("X")[0].pos
	check(s.level.reachable(start, exit), "route to exit")
	check(s.director.objectives.back().active, "exit active")
	p.global_position = exit+Vector3.UP*0.06
	await ticks(9)
	check(s.page.page=="win", "case result")
	await proof("win_"+str(i+1))
