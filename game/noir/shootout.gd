extends MissionScene
## Use the engine's movement, weapons, enemies, waves, objectives and hit feedback.
## The film treatment, case HUD, stage transitions and case resolution live here.
const Flow := preload("res://game/noir/flow.gd")
const Book := preload("res://game/defs/casebook.gd")
const Art := preload("res://game/noir/print.gd")
const SetDress := preload("res://game/noir/set.gd")
const Page := preload("res://game/noir/overlay.gd")

var index := 1
var row: Dictionary
var page := Page.new()
var display: Control
var health: Label
var strip: ColorRect
var gauge: ColorRect
var ammo: Label
var caption: Label
var target: Label
var goal: Label
var abilities: Array[Label] = []
var phase := 0
var boss: Enemy
var stone: Node3D
var radio_panel: ColorRect
var speaker: Label
var words: Label
var told_joke := false


func _ready() -> void:
	index = Flow.current(1)
	row = Book.STAGES[index]
	NoirAudio.enter(row.id, true)
	if not Game.params.has("level_data"):
		Game.params.level = Flow.path(index)
	Game.params.runner = row.lead
	super._ready()
	player.iframe_t = 2.8
	player.damaged.connect(_on_hit)
	var dressing := SetDress.new()
	dressing.dress(level, row.lead)
	page.index = index
	add_child(page)
	# Replace the sample readouts while retaining crosshair, impact arcs and radio.
	for c in [hud._hp.get_parent().get_parent(), hud._ammo.get_parent(), hud._slots, hud._objectives.get_parent(), hud._toasts]:
		if c != hud.root:
			c.hide()
	for l in [hud._ammo, hud._reserve, hud._loadout]:
		l.hide()
	display = Art.frame(hud.extra)
	make_hud()
	# Preserve the director's wave triggers and custom editor dialogue. Use the
	# recording's actual lifetime for the case subtitles, even in Freeze Frame.
	Sfx.subtitle_requested.disconnect(hud.subtitle)
	Sfx.subtitle_requested.connect(_radio)
	NoirAudio.line_changed.connect(_subtitle)
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.boss:
			boss = e
	for t in get_tree().get_nodes_in_group("destroy_target"):
		t._mesh.hide()
		var projector := VoxModel.make(Registry.vox("props", "projector"), 0.05)
		t.add_child(projector)
		t.destroyed.connect(func(machine: DestroyTarget) -> void:
			projector.hide()
			machine.set_deferred("collision_layer", 0))
	if index in [2, 5, 8] and not level.spawn_points("X").is_empty():
		stone = Node3D.new()
		level.add_child(stone)
		stone.position = level.spawn_points("X")[0].pos + Vector3.UP*1.4
		for i in 3:
			var box := dressing.block(stone, Vector3.ZERO, Vector3(0.53, 0.53, 0.53), Art.PAPER, 0.52)
			box.rotation_degrees = Vector3(45, 60*i, 45)
		stone.visible = false


func _on_hit(_amount: float, _from: Vector3) -> void:
	# Give the player a chance to move out of a burst or overlapping volleys.
	player.iframe_t = maxf(player.iframe_t, 0.32)


func make_hud() -> void:
	var tint := Art.color(row.lead)
	var p := Art.box(display, Rect2(34, 765, 425, 106), Art.INK)
	Art.face(p, row.lead, true, Rect2(4, 4, 98, 98))
	Art.label(p, player.profile.role.to_upper(), Rect2(119, 3, 162, 47), 32, tint, Art.DISPLAY)
	health = Art.label(p, "", Rect2(247, 6, 162, 42), 22, Art.PAPER, Art.MONO)
	health.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Art.box(p, Rect2(120, 54, 287, 15), Color("#514355"))
	strip = Art.box(p, Rect2(120, 54, 287, 15), Art.PINK)
	Art.box(p, Rect2(120, 79, 287, 8), Color("#514355"))
	gauge = Art.box(p, Rect2(120, 79, 287, 8), Art.TEAL)
	var a := Art.box(display, Rect2(1298, 765, 267, 106), Art.INK)
	ammo = Art.label(a, "", Rect2(10, 0, 241, 63), 42, Art.PAPER, Art.DISPLAY)
	ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	caption = Art.label(a, "", Rect2(10, 58, 241, 40), 22, tint, Art.MONO)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in 2:
		var slot := Art.box(display, Rect2(515+i*291, 807, 278, 62), Art.INK)
		var key := Art.box(slot, Rect2(6, 6, 49, 50), tint if i == 0 else Art.TEAL)
		Art.label(key, str(i+1), Rect2(0, 0, 49, 50), 29, Art.INK, Art.DISPLAY).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		abilities.append(Art.label(slot, "", Rect2(66, 0, 207, 61), 21, Art.PAPER))
	var field := Art.box(display, Rect2(32, 30, 484, 99), Art.INK)
	Art.box(field, Rect2(0, 0, 7, 99), tint)
	Art.label(field, "%02d   /   %s" % [index+1, row.title.to_upper()], Rect2(24, 5, 453, 39), 21, tint, Art.MONO)
	goal = Art.label(field, "", Rect2(23, 41, 452, 51), 24, Art.PAPER)
	target = Art.label(display, "", Rect2(0, 0, 195, 35), 23, Art.GOLD, Art.MONO)
	target.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target.add_theme_color_override("font_outline_color", Color.BLACK)
	target.add_theme_constant_override("outline_size", 8)
	radio_panel = Art.box(display, Rect2(246, 652, 1108, 85), Color(0.045, 0.037, 0.065, 0.93))
	speaker = Art.label(radio_panel, "", Rect2(24, 0, 167, 85), 26, Art.GOLD, Art.MONO)
	words = Art.label(radio_panel, "", Rect2(199, 0, 886, 85), 26, Art.PAPER, 0, true)
	radio_panel.hide()


func _radio(text: String, seconds: float) -> void:
	var line := text.substr(text.find("] ") + 2) if text.begins_with("[") and text.contains("] ") else text
	var key: String = NoirAudio.line_ids.get(line, "")
	if key == "" or NoirAudio.clips[key].kind != "radio":
		hud.subtitle(text, seconds)
		return
	# New directions take priority over an optional joke or a boss taunt.
	if NoirAudio.speaking.ends_with("_gag") or NoirAudio.speaking.begins_with("retake_"):
		NoirAudio.quiet()
	NoirAudio.play_line(key)


func _subtitle(id: String) -> void:
	radio_panel.hide()
	if id == "" or NoirAudio.clips[id].kind != "radio":
		return
	var clip: Dictionary = NoirAudio.clips[id]
	speaker.text = "THE CUT" if clip.role == "cut" else str(Registry.character(clip.role).role).to_upper()
	speaker.add_theme_color_override("font_color", Art.GOLD if clip.role == "cut" else Art.color(clip.role))
	words.text = clip.text
	radio_panel.show()


func _process(delta: float) -> void:
	if director.finished:
		return
	if not told_joke and director.elapsed >= 6.6 and NoirAudio.speaking == "" and director.stage == 0:
		told_joke = true
		NoirAudio.play_line(row.id + "_gag")
	health.text = "%d HP" % ceili(player.hp)
	if player.armor >= 1.0:
		health.text = "%d +%d" % [ceili(player.hp), ceili(player.armor)]
	strip.size.x = 287 * clampf(player.hp/player.max_hp, 0, 1)
	gauge.size.x = 287 * player.gauge/player.gauge_max
	var w := player.weapons
	if not w.is_melee() and w.mag("r") == 0 and not w.reloading() and w.reserve_for("r") > 0:
		w.start_reload()
	ammo.text = "FISTS" if w.is_melee() else "%02d  /  %d" % [w.mag("r"), w.reserve_for("r")]
	caption.text = "RELOADING" if w.reloading() else w.loadout_name().to_upper()
	for i in 2:
		var a := player.kit.info(i)
		var label: String = a.name if i == 0 else "Slow time"
		if a.active:
			label += "  ON"
		elif not a.ready:
			label += "  %ds" % ceili(a.cooldown)
		elif a.stacks > 0:
			label += "  x%d" % a.stacks
		abilities[i].text = label
		abilities[i].modulate = Color.WHITE if a.ready or a.active else Color(0.68, 0.65, 0.66)
	if is_instance_valid(boss) and boss.is_alive() and phase < 2 and boss.hp <= boss.max_hp * (0.67-0.34*phase):
		phase += 1
		director.spawn_wave("retake")
		NoirAudio.play_line("retake_%d" % phase)
	if stone:
		stone.rotate_y(delta)
	if player.reflex_on:
		gauge.color = Art.PAPER
	else:
		gauge.color = Art.TEAL
	directions()


func directions() -> void:
	target.hide()
	var mark: Node3D
	var text := ""
	for o: ObjectiveBase in director.objectives:
		if not o.active:
			continue
		goal.text = o.progress_text()
		match str(o.def.type):
			"reach":
				mark = get_tree().get_first_node_in_group("exit")
				text = "EXIT"
				if stone:
					stone.show()
					text = ["RUBY", "SAPPHIRE", "AMBER"][index/3]
			"defend":
				mark = get_tree().get_first_node_in_group("terminal")
				text = "ON AIR"
			"unlock":
				if player.keys.get("red", false):
					mark = get_tree().get_first_node_in_group("door")
					text = "STUDIO"
				else:
					for pk in get_tree().get_nodes_in_group("pickup"):
						if pk.kind == "key":
							mark = pk
					text = "PASS"
			"destroy":
				text = "SHOOT"
				for machine in get_tree().get_nodes_in_group("destroy_target"):
					if not machine.dead and (not mark or distance(machine)<distance(mark)):
						mark = machine
			"exterminate", "boss":
				var alive := 0
				for foe in get_tree().get_nodes_in_group("enemy"):
					if foe.is_alive() and (o.def.type != "boss" or foe.boss):
						alive += 1
						if not mark or distance(foe)<distance(mark):
							mark = foe
				if alive > 2:
					mark = null
				text = "THE CUT" if o.def.type == "boss" else "FOE"
				if o.def.type == "exterminate":
					goal.text = "%s   /   %d left" % [o.text, alive]
		break
	if not is_instance_valid(mark):
		return
	var cam := player.cam
	var pos := mark.global_position+Vector3.UP*(3.7 if text == "SHOOT" else 2.45)
	var xy := cam.unproject_position(pos) - display.position
	if cam.is_position_behind(pos):
		xy = Vector2(-1 if cam.to_local(pos).x < 0 else 1601, 432)
	var arrow := "< " if xy.x < 70 else ("> " if xy.x > 1530 else "")
	target.position = xy.clamp(Vector2(116, 170), Vector2(1484, 698))-Vector2(98, 31)
	target.text = "%s%s  %dm" % [arrow, text, ceili(distance(mark))]
	target.show()


func distance(n: Node3D) -> float:
	return player.global_position.distance_to(n.global_position)


func _unhandled_input(_e: InputEvent) -> void:
	# The case overlay handles pause. The game has no quest inventory.
	pass


func _on_complete() -> void:
	Flow.save_progress(index+1)
	result(true)


func _on_failed(_reason: String) -> void:
	result(false)


func result(success: bool) -> void:
	hud.hide()
	page.show_page("win" if success else "lost")
	if success:
		NoirAudio.say(row.result)
	var p := Art.dialog(page.sheet, Rect2(190, 220, 1220, 460))
	Art.face(p, row.lead, true, Rect2(16, 16, 428, 428))
	Art.label(p, "On the record" if success else "Take two", Rect2(490, 24, 681, 92), 60, Art.INK, Art.SERIF)
	var report: String = row.result if success else "The negative got away. Straighten your tie, reapply your mustache and try the stage again with full health."
	Art.label(p, report, Rect2(492, 124, 670, 191), 26, Art.INK, 0, true)
	var advance := Flow.open.bind(index+1, Game.params.get("campaign", false)) if success else page.retry
	var action := "Continue" if success else "Retry"
	if from_editor:
		advance = page.retry
		action = "Retry"
	Art.button(p, action, Rect2(491, 345, 385, 72), advance, Art.color(row.lead)).grab_focus()
	Art.button(p, "Editor" if from_editor else "Title", Rect2(893, 345, 263, 72), Flow.leave, Art.INK, Art.PAPER)
