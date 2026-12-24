extends Control
## A local audition player leaves mission dialogue paused at its exact position.
const Art := preload("res://game/noir/print.gd")
const DEMOS := [["alley_gag", "signal_gag"], ["prints_gag", "reels_gag"], ["stacks_gag", "final_gag"]]

var sample := AudioStreamPlayer.new()
var next_demo := [0, 0, 0]
var sliders := {}
var quote: Label


func open(parent: Control, back: Callable) -> void:
	Art.clear(parent)
	parent.add_child(self)
	size = Vector2(1600, 900)
	sample.bus = "Voice"
	add_child(sample)
	Art.background(self, false)
	Art.label(self, "Sound check", Rect2(96, 41, 780, 112), 81, Art.INK, Art.SERIF)
	Art.label(self, "NOW PLAYING", Rect2(850, 52, 650, 38), 22, Art.PINK, Art.MONO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var title: String = NoirAudio.clips[NoirAudio.track].title
	Art.label(self, title, Rect2(780, 90, 720, 50), 31, Art.INK, Art.SERIF).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Art.film(self, 100, 178, 1400)
	var i := 0
	for key: String in NoirAudio.DEFAULTS:
		_fader(key, 247 + i*146)
		i += 1
	Art.label(self, "Slide all the way left to mute a channel.", Rect2(103, 673, 637, 46), 23, Art.INK)
	var cast := Art.box(self, Rect2(810, 250, 688, 458), Art.INK)
	Art.label(cast, "MIC TEST    /    PICK A DETECTIVE", Rect2(37, 14, 628, 59), 25, Art.GOLD, Art.MONO)
	for j in DEMOS.size():
		var clip: Dictionary = NoirAudio.clips[DEMOS[j][0]]
		var x := 41 + 208*j
		Art.face(cast, clip.role, true, Rect2(x, 81, 188, 188))
		Art.button(cast, Registry.character(clip.role).role, Rect2(x, 273, 188, 53), _audition.bind(j), Art.color(clip.role))
	quote = Art.label(cast, "", Rect2(38, 340, 614, 102), 25, Art.PAPER, Art.SERIF, true)
	quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Art.button(self, "Back", Rect2(103, 765, 264, 67), back, Art.INK, Art.PAPER).grab_focus()
	Art.button(self, "Restore defaults", Rect2(1098, 765, 400, 67), _defaults, Art.PINK)


func _fader(key: String, y: int) -> void:
	Art.label(self, key.to_upper(), Rect2(104, y, 449, 57), 42, Art.INK, Art.DISPLAY)
	var value := Art.label(self, "", Rect2(553, y, 159, 57), 30, Art.INK, Art.MONO)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var slider := HSlider.new()
	slider.position = Vector2(104, y+60)
	slider.size = Vector2(610, 55)
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 5
	slider.value = NoirAudio.levels[key]
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.add_theme_stylebox_override("slider", UiKit.style(Art.INK, Art.INK, 0, 0, 8))
	slider.add_theme_stylebox_override("grabber_area", UiKit.style(Art.PINK, Art.PINK, 0, 0, 8))
	slider.add_theme_stylebox_override("grabber_area_highlight", UiKit.style(Art.TEAL, Art.TEAL, 0, 0, 8))
	add_child(slider)
	sliders[key] = slider
	_update(slider.value, key, value)
	slider.value_changed.connect(_update.bind(key, value))
	if key == "Effects":
		slider.drag_ended.connect(_test_effect)


func _update(setting: float, key: String, label: Label) -> void:
	NoirAudio.levels[key] = int(setting)
	label.text = "MUTED" if setting == 0 else "%d%%" % int(setting)


func _test_effect(changed: bool) -> void:
	if changed:
		Sfx.ui("evidence")


func _defaults() -> void:
	for key: String in sliders:
		sliders[key].value = NoirAudio.DEFAULTS[key]


func _audition(index: int) -> void:
	var clip: Dictionary = NoirAudio.clips[DEMOS[index][next_demo[index]]]
	next_demo[index] = 1 - next_demo[index]
	sample.stream = load(clip.file)
	sample.pitch_scale = 1.0 / AudioServer.playback_speed_scale
	sample.play()
	quote.text = "“" + clip.text + "”"


func _exit_tree() -> void:
	NoirAudio.save_levels()
