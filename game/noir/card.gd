extends Control
const Flow := preload("res://game/noir/flow.gd")
const Book := preload("res://game/defs/casebook.gd")
const Art := preload("res://game/noir/print.gd")
var index := 0
var canvas: Control
var bylines := {}


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	canvas = Art.frame(self)
	index = Flow.current(0)
	if index == Book.STAGES.size():
		ending()
		return
	var data: Dictionary = Book.STAGES[index]
	NoirAudio.enter(data.id)
	var day: bool = data.get("day", false)
	var profile := Registry.character(data.lead)
	var ink := Art.INK if day else Art.PAPER
	var tint := Art.PINK if day else Art.color(data.lead)
	Art.background(canvas, not day)
	var photo := Art.box(canvas, Rect2(87, 176, 539, 539), Color.TRANSPARENT)
	photo.rotation_degrees = -3.0 if day else 0.0
	var panel := Art.dialog(photo, Rect2(0, 0, 539, 539))
	Art.face(panel, data.lead, not day, Rect2(6, 6, 527, 527))
	Art.film(canvas, 0, 42, 1600)
	Art.film(canvas, 0, 818, 1600)
	Art.label(canvas, "FILE %02d / 09     %s" % [index+1, "INVESTIGATION" if day else "SHOOTOUT"], Rect2(709, 143, 740, 46), 29, tint, Art.MONO)
	Art.label(canvas, data.title, Rect2(704, 190, 820, 113), 66, ink, Art.DISPLAY, true)
	Art.label(canvas, data.place, Rect2(709, 308, 800, 55), 36, ink, Art.SERIF)
	Art.box(canvas, Rect2(708, 388, 736, 4), tint)
	Art.label(canvas, data.brief, Rect2(708, 414, 747, 182), 30, ink, 0, true)
	var prompt := "WASD   Move     E   Inspect     J   Notebook"
	if not day:
		var trick: String = Registry.ability(profile.abilities[0]).name
		prompt = "1   %s      2   Slow time      R   Reload" % trick
		Art.label(canvas, Book.TRICKS[data.lead], Rect2(710, 638, 780, 43), 24, ink)
	Art.label(canvas, prompt, Rect2(710, 607 if day else 595, 810, 45), 24, ink if day else tint, Art.MONO)
	var caption: String = profile.name if day else "%s   /   %s" % [profile.role, Registry.weapon(profile.signature).name]
	Art.label(canvas, caption, Rect2(94, 718, 560, 66), 31, ink, Art.SERIF).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Art.button(canvas, "Investigate" if day else "Take the case", Rect2(707, 700, 428, 70), Flow.open.bind(index, Game.params.get("campaign", false), true), tint).grab_focus()
	Art.button(canvas, "Title", Rect2(1153, 700, 293, 70), Game.goto_menu, ink, Art.PAPER if day else Art.INK)
	if not day:
		# Reveal the same girl's disguise with a moving strip of exposed film.
		var strip := Art.box(panel, Rect2(6, 6, 527, 527), Art.INK)
		strip.clip_contents = true
		Art.face(strip, data.lead, false, Rect2(0, 0, 527, 527))
		var edge := Art.box(panel, Rect2(6, 530, 527, 5), tint)
		var t := create_tween()
		t.tween_interval(0.35)
		t.tween_callback(Sfx.ui.bind("peel"))
		t.tween_property(strip, "size:y", 0.0, 0.48)
		t.parallel().tween_property(edge, "position:y", 6.0, 0.48)
		t.tween_callback(strip.hide)
		t.tween_callback(edge.hide)
		t.tween_callback(NoirAudio.say.bind(data.brief))
	else:
		NoirAudio.say(data.brief)


func ending() -> void:
	NoirAudio.enter("ending")
	NoirAudio.line_changed.connect(_highlight)
	Art.background(canvas, false)
	Art.label(canvas, "The Bellflower Bugle", Rect2(106, 29, 1370, 117), 82, Art.INK, Art.SERIF).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Art.box(canvas, Rect2(96, 153, 1408, 6), Art.INK)
	Art.label(canvas, "CITY GETS ITS MINUTES BACK", Rect2(90, 166, 1420, 106), 85, Art.INK, Art.DISPLAY).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in 3:
		var entry: Array = Book.ENDING[i]
		var x := 105+i*472
		Art.face(canvas, entry[0], false, Rect2(x+113, 297, 214, 214))
		var byline := Art.label(canvas, entry[0].capitalize(), Rect2(x, 515, 439, 46), 28, Art.INK, Art.SERIF)
		byline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bylines["ending_" + entry[0]] = byline
		NoirAudio.say(entry[1], true)
		Art.label(canvas, entry[1], Rect2(x, 566, 422, 169), 23, Art.INK, 0, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	Art.box(canvas, Rect2(97, 763, 1404, 4), Art.INK)
	Art.label(canvas, "CASE CLOSED     /     ALL THREE WITNESS STONES RETURNED", Rect2(104, 784, 982, 70), 25, Art.INK, Art.MONO)
	Art.button(canvas, "Back to title", Rect2(1179, 791, 318, 63), Game.goto_menu, Art.PINK).grab_focus()


func _highlight(id: String) -> void:
	for cue: String in bylines:
		bylines[cue].add_theme_color_override("font_color", Color("#ad1536") if cue == id else Art.INK)


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		Game.goto_menu()
