extends Node3D
const Flow := preload("res://game/noir/flow.gd")
const Book := preload("res://game/defs/casebook.gd")
const Art := preload("res://game/noir/print.gd")
const SetDress := preload("res://game/noir/set.gd")
const Page := preload("res://game/noir/overlay.gd")

var index := 0
var data: Dictionary
var player: ExplorePlayer
var level: GridLevel
var page := Page.new()
var notes := {}
var points := {}
var hud: Control
var count: Label
var prompt: Label
var lead: Label
var pins := {}
var original_fov: float
var stride := 0.0


func _ready() -> void:
	index = Flow.current(0)
	data = Book.STAGES[index]
	NoirAudio.enter(data.id, true)
	var source: LevelData = Game.params.get("level_data")
	level = GridLevel.create(source if source else LevelData.load_file(Flow.path(index)))
	add_child(level)
	SetDress.new().dress(level, data.lead)
	var start := Game.start_at(level.spawn_points("S")[0])
	player = ExplorePlayer.new()
	player.setup(data.lead + "_day")
	player.position = start.pos + Vector3.UP*0.08
	player.rotation.y = -int(start.rot)*PI*0.5
	add_child(player)
	player.tp_cam.boom = 3.5
	player.tp_cam.shoulder = 0.65
	player.pitch = -0.21
	original_fov = Game.settings.fov
	Game.settings.fov = 62.0
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Art.frame(layer)
	for n in level.entities.get_children():
		if n is InteractSpot:
			connect_point(n)
		elif n is ForgeNPC:
			var spot := InteractSpot.new()
			spot.spot_id = n.npc_id
			spot.prompt = "Talk to " + n.speaker_name()
			n.add_child(spot)
			connect_point(spot)
	make_hud()
	page.index = index
	add_child(page)
	page.on_close = update_hud
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_hud()


func connect_point(spot: InteractSpot) -> void:
	var key := spot.spot_id
	spot.used.connect(func(_who: Node) -> void: inspect(key))
	if not data.clues.has(key):
		return
	spot.prompt = ("Interview " if Book.INTERVIEWS.has(key) else "Examine ") + data.clues[key][0]
	points[key] = spot
	var pin := Art.box(hud, Rect2(0, 0, 48, 48), Art.INK)
	pin.pivot_offset = Vector2(24, 24)
	pin.rotation_degrees = 45
	var fill := Art.box(pin, Rect2(3, 3, 42, 42), Art.GOLD)
	var mark := Art.label(fill, "?", Rect2(0, -1, 42, 42), 32, Art.INK, Art.DISPLAY)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.pivot_offset = Vector2(21, 21)
	mark.rotation_degrees = -45
	pins[key] = pin


func make_hud() -> void:
	var top := Art.dialog(hud, Rect2(38, 34, 440, 112))
	Art.face(top, data.lead, false, Rect2(4, 4, 104, 104))
	Art.label(top, "%02d   /   %s" % [index+1, data.place.to_upper()], Rect2(126, 10, 306, 32), 19, Art.INK, Art.MONO)
	lead = Art.label(top, "Find three leads", Rect2(125, 45, 309, 55), 33, Art.INK, Art.DISPLAY)
	var tag := Art.box(hud, Rect2(1230, 36, 330, 58), Art.INK)
	count = Art.label(tag, "", Rect2(15, 0, 300, 58), 22, Art.GOLD, Art.MONO)
	prompt = Art.label(hud, "", Rect2(310, 746, 980, 66), 29, Art.PAPER)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_color_override("font_outline_color", Art.INK)
	prompt.add_theme_constant_override("outline_size", 10)
	Art.box(hud, Rect2(36, 828, 755, 45), Art.INK)
	Art.label(hud, "WASD  Move     SHIFT  Run     E  Inspect     J  Notebook", Rect2(54, 828, 741, 45), 21, Art.PAPER, Art.MONO)


func _process(delta: float) -> void:
	if player.is_on_floor():
		var pace := Vector2(player.velocity.x, player.velocity.z).length()
		stride += pace * delta
		if stride > (1.55 if pace > 4.0 else 1.17):
			stride = 0.0
			Sfx.play("loafer", -6.0, 0.09)
	var cam := player.tp_cam.camera
	prompt.text = "[ E ]   " + player.focus_prompt if player.focus else ""
	if not player.focus and notes.size() == data.clues.size():
		prompt.text = "[ J ]   Make your deduction"
	for key in points:
		var pos: Vector3 = points[key].global_position + Vector3.UP * (2.95 if Book.INTERVIEWS.has(key) else 2.55)
		var pin: ColorRect = pins[key]
		pin.visible = not notes.has(key)
		var screen := cam.unproject_position(pos) - hud.position
		if cam.is_position_behind(pos):
			screen = Vector2(55 if cam.to_local(pos).x < 0 else 1545, 450)
		pin.position = screen.clamp(Vector2(55, 186), Vector2(1545, 685))-Vector2(24, 24)


func _exit_tree() -> void:
	Game.settings.fov = original_fov


func update_hud() -> void:
	hud.show()
	lead.text = "Make a deduction" if notes.size() == 3 else "Find three leads"
	count.text = "[ J ]  NOTEBOOK   %d / 3" % notes.size()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("quest_log") and page.page == "":
		notebook()


func inspect(key: String) -> void:
	hud.hide()
	if Book.INTERVIEWS.has(key):
		interview(key)
	else:
		var who := key.trim_suffix("_day")
		if data.clues.has(key):
			var clue: Array = data.clues[key]
			show_line(clue[1], clue[2], clue[0], log_clue.bind(key))
		elif Book.ASIDES[data.id].has(who):
			show_line(who.capitalize(), Book.ASIDES[data.id][who], "Press club", page.resume)


func interview(key: String) -> void:
	page.show_page("question")
	var p := Art.dialog(page.sheet, Rect2(277, 425, 1046, 376))
	var clue: Array = data.clues[key]
	Art.label(p, clue[0], Rect2(48, 16, 810, 86), 52, Art.INK, Art.SERIF)
	Art.label(p, "INTERVIEW   /   Choose a question", Rect2(52, 98, 900, 40), 24, Art.INK, Art.MONO)
	Art.button(p, clue[1], Rect2(50, 162, 943, 71), answer.bind(key, true), Art.PINK).grab_focus()
	Art.button(p, Book.INTERVIEWS[key][0], Rect2(50, 249, 943, 71), answer.bind(key, false), Art.INK, Art.PAPER)


func answer(key: String, main: bool) -> void:
	var row: Array = data.clues[key]
	if main:
		show_line(row[0], row[2], "On the record", log_clue.bind(key), row[1])
	else:
		show_line(row[0], Book.INTERVIEWS[key][1], "Background", interview.bind(key), Book.INTERVIEWS[key][0])


func show_line(speaker: String, text: String, heading: String, next: Callable, question := "") -> void:
	page.show_page("line")
	if question != "":
		var ask := Art.box(page.sheet, Rect2(154, 414, 935, 66), Art.INK)
		Art.label(ask, data.lead.capitalize() + "    /    " + question, Rect2(24, 0, 897, 65), 26, Art.GOLD)
		NoirAudio.say(question)
	NoirAudio.say(text, true)
	var p := Art.dialog(page.sheet, Rect2(154, 493, 1292, 327))
	var x := 48
	if speaker.to_lower() in Book.GIRLS:
		Art.face(p, speaker.to_lower(), false, Rect2(15, 16, 293, 293))
		x = 340
	Art.label(p, speaker, Rect2(x, 14, 667, 68), 45, Art.INK, Art.SERIF)
	Art.label(p, heading.to_upper(), Rect2(830, 25, 410, 50), 22, Art.INK, Art.MONO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Art.label(p, text, Rect2(x, 85, 1240-x, 137), 27, Art.INK, 0, true)
	Art.button(p, "Continue", Rect2(967, 238, 270, 63), next, Art.INK, Art.PAPER).grab_focus()


func log_clue(key: String) -> void:
	if notes.has(key):
		page.resume()
		return
	notes[key] = data.clues[key][3]
	Sfx.ui("evidence")
	if notes.size() == data.clues.size():
		notebook()
	else:
		page.resume()


func notebook(hint := "") -> void:
	hud.hide()
	page.show_page("notebook")
	if hint != "":
		Sfx.play("hint", -10.0, 0.0, "UI")
		NoirAudio.say(hint)
	else:
		Sfx.play("notebook", -5.0, 0.0, "UI")
		if notes.size() == data.clues.size():
			NoirAudio.say(data.question)
	var p := Art.dialog(page.sheet, Rect2(104, 92, 1392, 716))
	Art.label(p, "Field notebook", Rect2(54, 32, 650, 91), 60, Art.INK, Art.SERIF)
	Art.label(p, "%02d   /   %s" % [index+1, data.title.to_upper()], Rect2(751, 48, 580, 54), 23, Art.INK, Art.MONO)
	Art.box(p, Rect2(56, 135, 1275, 4), Art.INK)
	var i := 0
	for key in data.clues:
		var y := 163 + 143*i
		var clue: Array = data.clues[key]
		Art.label(p, "0%d   %s" % [i+1, clue[0]], Rect2(56, y, 540, 42), 29, Art.INK, Art.DISPLAY)
		Art.label(p, notes.get(key, "Look for the gold question mark."), Rect2(56, y+45, 551, 78), 23, Art.INK, 0, true)
		i += 1
	Art.box(p, Rect2(642, 161, 2, 404), Color("#b9a78c"))
	Art.label(p, data.question, Rect2(693, 154, 630, 101), 33, Art.INK, Art.SERIF, true)
	if notes.size() == 3:
		for j in 3:
			Art.button(p, data.answers[j][0], Rect2(695, 266+j*79, 632, 66), deduce.bind(j), Art.INK, Art.PAPER, 22)
		Art.label(p, hint, Rect2(698, 505, 624, 98), 23, Color("#a30e35"), 0, true)
	else:
		Art.label(p, "Gather all three leads to compare theories.", Rect2(696, 259, 604, 103), 26, Art.INK, 0, true)
	Art.button(p, "Keep exploring", Rect2(55, 606, 375, 67), page.resume, Art.PINK).grab_focus()


func deduce(choice: int) -> void:
	if notes.size() != data.clues.size():
		return
	var hint: String = data.answers[choice][1]
	if not hint.is_empty():
		notebook(hint)
		return
	Sfx.play("objective")
	page.show_page("solved")
	NoirAudio.say(data.solved)
	var p := Art.dialog(page.sheet, Rect2(213, 250, 1174, 432))
	Art.face(p, data.lead, false, Rect2(14, 14, 404, 404))
	Art.label(p, "That's it!", Rect2(462, 28, 658, 80), 57, Art.INK, Art.SERIF)
	Art.label(p, data.solved, Rect2(462, 115, 653, 178), 27, Art.INK, 0, true)
	var action := "Back to editor" if Game.params.get("from_editor", false) else "Apply mustache"
	Art.button(p, action, Rect2(461, 322, 654, 74), Flow.advance.bind(index), Art.PINK).grab_focus()
