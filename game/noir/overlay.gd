extends CanvasLayer
## A paused page owns the mouse and keyboard until it is dismissed.
const Art := preload("res://game/noir/print.gd")
const Flow := preload("res://game/noir/flow.gd")
const Mix := preload("res://game/noir/mix.gd")
var sheet: Control
var page := ""
var index := 0
var on_close: Callable


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	sheet = Art.frame(self)


func show_page(key: String) -> void:
	if key == "pause":
		NoirAudio.voice.stream_paused = true
	else:
		NoirAudio.quiet()
	page = key
	Art.clear(sheet)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Art.box(sheet, Rect2(-2000, -1200, 5600, 3300), Color(0.025, 0.016, 0.047, 0.72))


func resume() -> void:
	if page == "pause":
		NoirAudio.voice.stream_paused = false
	else:
		NoirAudio.quiet()
	page = ""
	Art.clear(sheet)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
	if on_close.is_valid():
		on_close.call()


func pause_game() -> void:
	show_page("pause")
	var card := Art.dialog(sheet, Rect2(257, 170, 1086, 560))
	var p := Art.box(card, Rect2(466, 0, 620, 560), Art.PAPER)
	press_pass(card)
	Art.label(p, "Off the record", Rect2(52, 25, 530, 94), 62, Art.INK, Art.SERIF)
	Art.label(p, "FILE %02d   /   %s" % [index+1, Flow.Book.STAGES[index].title], Rect2(56, 117, 526, 43), 23, Art.INK, Art.MONO)
	Art.button(p, "Resume", Rect2(54, 193, 512, 72), resume, Art.PINK).grab_focus()
	Art.button(p, "Restart stage", Rect2(54, 282, 302, 72), retry, Art.INK, Art.PAPER)
	Art.button(p, "Sound", Rect2(369, 282, 197, 72), sound, Art.INK, Art.PAPER)
	var editing: bool = Game.params.get("from_editor", false)
	Art.button(p, "Back to editor" if editing else "Back to title", Rect2(54, 371, 512, 72), Flow.leave, Art.INK, Art.PAPER)
	var message := "Progress saves between stages." if Game.params.get("campaign", false) else "This replay leaves your checkpoint intact."
	Art.label(p, "F5 returns to the editor." if editing else message, Rect2(57, 461, 510, 59), 22)


func sound() -> void:
	page = "mix"
	Mix.new().open(sheet, pause_game)


func press_pass(card: Control) -> void:
	var row: Dictionary = Flow.Book.STAGES[index]
	var day: bool = row.get("day", false)
	var profile := Registry.character(row.lead + ("_day" if day else ""))
	var tint := Art.color(row.lead)
	var frame := Art.box(card, Rect2(7, 7, 454, 546), Art.INK)
	Art.label(frame, profile.name.to_upper()+"   /   "+profile.role.to_upper(), Rect2(12, 9, 430, 46), 22, tint, Art.MONO).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Art.box(frame, Rect2(22, 59, 410, 3), tint)
	Art.label(frame, "“"+row.quip+"”", Rect2(28, 414, 398, 110), 24, Art.PAPER, Art.SERIF, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var body := BodyUtil.make_body("characters", profile.body, profile.rig)
	if not body:
		return
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.size = Vector2i(482, 678)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	frame.add_child(vp)
	PreviewRenderer._setup_stage(vp)
	vp.add_child(body)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.25, 4)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.12
	vp.add_child(cam)
	cam.look_at(Vector3(0, 0.95, 0))
	Art.image(frame, vp.get_texture(), Rect2(106, 73, 241, 339))
	body.rotation_degrees.y = 21
	var turn := body.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	turn.tween_property(body, "rotation_degrees:y", -21.0, 3.5)
	turn.tween_property(body, "rotation_degrees:y", 21.0, 3.5)


func retry() -> void:
	Game.goto(get_tree().current_scene.scene_file_path, Game.params)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F5 and Game.params.get("from_editor", false):
		get_viewport().set_input_as_handled()
		Flow.leave()
		return
	if page == "notebook" and e.is_action_pressed("quest_log"):
		get_viewport().set_input_as_handled()
		resume()
		return
	if not e.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	if page in ["", "mix"]:
		pause_game()
	elif page not in ["win", "lost", "solved"]:
		resume()
