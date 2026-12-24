extends Control
const Flow := preload("res://game/noir/flow.gd")
const Book := preload("res://game/defs/casebook.gd")
const Art := preload("res://game/noir/print.gd")
const Mix := preload("res://game/noir/mix.gd")
var canvas: Control
var page := "cover"


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	canvas = Art.frame(self)
	# Direct stage launch for the editor, testing and screenshots. Stage numbers start at 1.
	if Game.flag("stage") and not Game.has_meta("noir_launch"):
		Game.set_meta("noir_launch", true)
		var index := clampi(int(Game.args.stage)-1, 0, Book.STAGES.size())
		Flow.open(index, false, not Game.flag("briefing"))
		return
	NoirAudio.enter("theme")
	cover()
	if Game.args.get("tab") == "case":
		stages()


func cover() -> void:
	page = "cover"
	Art.clear(canvas)
	Art.background(canvas, true)
	# Two rows of contact prints, held together by the sprocket holes of a roll of film.
	var roll := Art.box(canvas, Rect2(564, 125, 1070, 746), Art.INK)
	roll.rotation_degrees = -6.5
	Art.box(roll, Rect2(-5, -5, 1080, 756), Art.PAPER)
	Art.box(roll, Rect2(0, 0, 1070, 746), Art.INK)
	for i in 3:
		for j in 2:
			var r := Rect2(10 + i*352, 40 + j*336, 344, 330)
			Art.face(roll, Book.GIRLS[i], j == 1, r)
	Art.film(roll, 0, 1, 1070)
	Art.film(roll, 0, 707, 1070)
	var mark := Art.box(canvas, Rect2(38, 84, 535, 322), Color.TRANSPARENT)
	mark.rotation_degrees = -5.0
	Art.label(mark, "Magical Girl", Rect2(0, 17, 520, 86), 78, Art.PAPER, Art.SERIF)
	var shadow := Art.label(mark, "NOIR", Rect2(4, 62, 537, 282), 245, Art.PINK, Art.DISPLAY)
	shadow.scale.x = 1.04
	var title := Art.label(mark, "NOIR", Rect2(-4, 54, 537, 282), 245, Art.PAPER, Art.DISPLAY)
	title.scale.x = 1.04
	Art.image(mark, Art.BADGE, Rect2(441, 283, 88, 88)).rotation_degrees = 9
	Art.box(canvas, Rect2(54, 420, 440, 4), Art.PINK)
	Art.label(canvas, "CASE  01    /    THE MISSING MINUTES", Rect2(54, 428, 510, 46), 23, Art.GOLD, Art.MONO)
	var last := Flow.checkpoint()
	var next := maxi(last, 0)
	var caption := "OPEN THE CASE" if last < 0 else ("READ THE ENDING" if last == Book.STAGES.size() else "CONTINUE   /   %02d" % (last+1))
	Art.button(canvas, caption, Rect2(54, 523, 426, 74), Flow.open.bind(next, true), Art.PINK, Art.INK, 28).grab_focus()
	Art.button(canvas, "Case files", Rect2(54, 612, 278, 64), stages)
	Art.button(canvas, "Sound", Rect2(344, 612, 136, 64), sound)
	Art.button(canvas, "How to play", Rect2(54, 689, 278, 62), guide)
	Art.button(canvas, "Quit", Rect2(344, 689, 136, 62), Game.quit)
	Art.label(canvas, "BELLFLOWER HIGH   /   PRESS CLUB", Rect2(55, 809, 450, 38), 20, Art.PAPER, Art.MONO)
	Art.box(canvas, Rect2(54, 858, 440, 3), Art.PAPER)
	roll.modulate.a = 0.0
	roll.position.y += 32
	var t := create_tween().set_parallel()
	t.tween_property(roll, "position:y", 125.0, 0.46).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	t.tween_property(roll, "modulate:a", 1.0, 0.32)


func sound() -> void:
	page = "mix"
	Mix.new().open(canvas, cover)


func stages() -> void:
	page = "case"
	Art.clear(canvas)
	Art.background(canvas, false)
	Art.label(canvas, "Case files", Rect2(78, 24, 600, 100), 72, Art.INK, Art.SERIF)
	Art.label(canvas, "REPLAY ANY STAGE    /    YOUR CHECKPOINT STAYS PUT", Rect2(740, 52, 810, 52), 25, Art.INK, Art.MONO)
	for i in Book.STAGES.size():
		var data: Dictionary = Book.STAGES[i]
		var day: bool = data.get("day", false)
		var x := 80 + (i/3)*488
		var y := 153 + (i%3)*187
		Art.box(canvas, Rect2(x+6, y+7, 460, 163), Art.PINK)
		var row := Art.button(canvas, "", Rect2(x, y, 460, 163), Flow.open.bind(i, false), Art.INK)
		Art.face(row, data.lead, not day, Rect2(7, 7, 149, 149))
		Art.box(row, Rect2(156, 7, 297, 149), Art.INK)
		Art.label(row, "%02d   %s" % [i+1, "INQUIRY" if day else "SHOOTOUT"], Rect2(173, 13, 270, 32), 21, Art.color(data.lead), Art.MONO)
		Art.label(row, data.title, Rect2(172, 44, 272, 76), 29, Art.PAPER, Art.DISPLAY, true)
		Art.label(row, Registry.character(data.lead).name, Rect2(173, 117, 272, 33), 19, Art.PAPER)
		if i == 0:
			row.grab_focus()
	Art.button(canvas, "Back", Rect2(81, 754, 256, 67), cover, Art.INK, Art.PAPER)
	Art.button(canvas, "Start from the beginning", Rect2(1080, 754, 434, 67), Flow.open.bind(0, true), Art.PINK)


func guide() -> void:
	page = "guide"
	Art.clear(canvas)
	Art.background(canvas, false)
	Art.label(canvas, "Field notes", Rect2(100, 42, 710, 108), 84, Art.INK, Art.SERIF)
	Art.film(canvas, 100, 176, 1390)
	Art.label(canvas, "AFTER SCHOOL", Rect2(102, 240, 600, 60), 48, Art.INK, Art.DISPLAY)
	Art.label(canvas, "WASD to move. Mouse to look. Hold Shift to run. Walk up to marked people and objects, then press E.\n\nPress J to review the notebook. Read all three clues to make a deduction. A wrong answer gives a hint. You can always try again.", Rect2(104, 318, 594, 370), 29, Art.INK, 0, true)
	Art.label(canvas, "AFTER DARK", Rect2(803, 240, 600, 60), 48, Art.PINK, Art.DISPLAY)
	Art.label(canvas, "Hold left click to fire. Right click aims. R reloads early. F punches. Scroll for fists. Shift sprints, Ctrl slides and Space jumps or kicks.\n\n1 uses your trick. 2 slows time. You can also aim while sprinting or sliding. Each takedown restores health and slow motion.", Rect2(805, 318, 625, 370), 29, Art.INK, 0, true)
	Art.button(canvas, "Back", Rect2(100, 764, 264, 65), cover, Art.INK, Art.PAPER).grab_focus()
	Art.label(canvas, "ESC   Pause or go back     /     Progress saves between stages", Rect2(470, 770, 1036, 56), 23, Art.INK, Art.MONO)


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel") and page != "cover":
		cover()
