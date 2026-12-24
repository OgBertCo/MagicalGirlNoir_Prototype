extends Node3D
## World dressing shared by the three neighborhoods and their film negatives.
const Art := preload("res://game/noir/print.gd")
var materials := {}
var night := false
var stage := ""
var tint := Color.WHITE


func dress(level: GridLevel, lead: String) -> void:
	stage = level.data.meta.id
	night = level.data.mode() != "hub"
	tint = Art.color(lead)
	level.add_child(self)
	var d := level.data
	if not night:
		level.env.environment.adjustment_saturation = 1.12
		level.env.environment.tonemap_exposure = 0.76
	if night:
		var film := CanvasLayer.new()
		film.layer = 4
		add_child(film)
		var screen := ColorRect.new()
		screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		film.add_child(screen)
		screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://game/noir/film.gdshader")
		sm.set_shader_parameter("rain", stage == "noir_alley")
		screen.material = sm
	# Modular street frontage and the skyline beyond the walkable grid.
	var outside := stage != "noir_club" and (not night or stage == "noir_alley")
	for x in range(1, d.width-1):
		facade(Vector3(x*3+1.5, 0, 3), 0, x, outside)
		facade(Vector3(x*3+1.5, 0, (d.height-1)*3), 180, x, outside)
	for z in range(1, d.height-1):
		facade(Vector3(3, 0, z*3+1.5), 90, z, outside)
		facade(Vector3((d.width-1)*3, 0, z*3+1.5), -90, z, outside)
	for entry: Array in d.meta.get("signs", []):
		signboard(entry)
	if stage == "noir_alley":
		for z in [6.5, 11.5]:
			for i in 10:
				var light := SpotLight3D.new()
				light.position = Vector3(5+i*3.1, 7, z*3)
				light.rotation_degrees = Vector3(-62, 20, -20)
				light.spot_range = 15.0
				light.spot_angle = 24.0
				light.light_energy = 8.0 if i % 3 == 1 else 0.8
				add_child(light)
	if not night and outside:
		petals(d)


func block(base: Node3D, xyz: Vector3, dims: Vector3, color: Color, emission := 0.0) -> MeshInstance3D:
	var k := color.to_html() + str(emission)
	if not materials.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		if emission > 0.0:
			m.emission_enabled = true
			m.emission = color
			m.emission_energy_multiplier = emission
		materials[k] = m
	var b := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dims
	b.mesh = box
	b.material_override = materials[k]
	b.position = xyz
	base.add_child(b)
	return b


func facade(p: Vector3, yaw: int, i: int, outside: bool) -> void:
	var base := Node3D.new()
	base.position = p
	base.rotation_degrees.y = yaw
	add_child(base)
	var dark := Color("#23232a") if night else Color("#405278")
	var accent := Color("#a6a6aa") if night else tint
	var glass := Color("#f1eee6") if night else Color("#88e5ee")
	var classic := stage in ["noir_final", "noir_reels", "noir_starling"]
	var school := stage == "noir_club"
	if outside:
		var stories := (3+i*7%4) if night else (2 if i%3 else 1)
		var wall := dark if night else Color("#ffe4bb").lerp(tint, (i%3)*0.16)
		block(base, Vector3(0, 4.45+stories*1.5, -1.7), Vector3(3.01, stories*3, 3.4), wall)
		for f in stories:
			var y := 5.85+f*3
			block(base, Vector3(0, y, 0.03), Vector3(2.16, 2, 0.1), dark.lightened(0.15))
			for x in [-0.47, 0.47]:
				var lit := not night or (i+f*5)%3 == 1
				block(base, Vector3(x, y, 0.1), Vector3(0.79, 1.67, 0.1), glass if lit else dark, 0.65 if lit else 0.0)
			block(base, Vector3(0, y-1.1, 0.16), Vector3(2.32, 0.16, 0.37), Art.PAPER if not night else dark)
	if classic:
		for x in [-1.35, -1.16, 1.16, 1.35]:
			block(base, Vector3(x, 2.2, 0.13), Vector3(0.13, 4.4, 0.28), dark if absf(x)>1.2 else accent, 0.15)
		block(base, Vector3(0, 3.55, 0.1), Vector3(2.95, 0.18, 0.15), Art.GOLD, 0.65)
		if i%2 == 0:
			block(base, Vector3(0, 2.1, 0.09), Vector3(1.1, 1.1, 0.19), dark).rotation.z = PI/4
			block(base, Vector3(0, 2.1, 0.2), Vector3(0.63, 0.63, 0.1), Art.GOLD, 0.45).rotation.z = PI/4
	elif not night or outside:
		block(base, Vector3(0, 1.71, 0.06), Vector3(2.68, 2.52, 0.14), dark)
		block(base, Vector3(0, 1.78, 0.16), Vector3(2.34, 2.13, 0.1), glass if not night or i%3 else dark, 0.09)
		block(base, Vector3(0, 1.78, 0.22), Vector3(0.09, 2.28, 0.08), dark)
		block(base, Vector3(0, 2.36, 0.22), Vector3(2.45, 0.09, 0.09), dark)
		if not night and not school:
			for j in 6:
				var stripe := Art.PAPER if j%2 == 0 else tint
				block(base, Vector3(-1.25+j*0.5, 3.28, 0.56), Vector3(0.5, 0.15, 1.3), stripe).rotation.x = 0.36
				block(base, Vector3(-1.25+j*0.5, 2.93, 1.13), Vector3(0.5, 0.29, 0.12), stripe)
		elif night:
			for j in 6:
				block(base, Vector3(0, 1.0+j*0.29, 0.24), Vector3(2.5, 0.14, 0.14), dark)
	elif i%2:
		block(base, Vector3(0, 2.25, 0.12), Vector3(2.76, 2.54, 0.25), dark)
		for j in 7:
			block(base, Vector3(0, 1.25+j*0.3, 0.27), Vector3(2.48, 0.14, 0.08), glass, 0.42)
	block(base, Vector3(0, 4.2, 0), Vector3(3.0, 0.15, 0.55), dark)


func signboard(entry: Array) -> void:
	var base := Node3D.new()
	base.position = Vector3(entry[1]*3+1.5, entry[3], entry[2]*3+1.5)
	base.rotation_degrees.y = entry[4]
	add_child(base)
	var w: float = entry[5]
	block(base, Vector3.ZERO, Vector3(w, 1.26, 0.21), Art.INK)
	for y in [-0.59, 0.59]:
		block(base, Vector3(0, y, 0.13), Vector3(w, 0.06, 0.06), tint, 1.1)
	var l := Label3D.new()
	l.text = entry[0]
	l.font = Art.font(Art.DISPLAY)
	l.font_size = 100
	l.pixel_size = minf(0.01, (w-0.24)/l.font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
	l.position.z = 0.14
	l.modulate = Art.PAPER
	base.add_child(l)


func petals(d: LevelData) -> void:
	var dust := CPUParticles3D.new()
	dust.position = Vector3(d.width*1.5, 7, d.height*1.5)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(15, 2, 15)
	dust.amount = 300
	dust.lifetime = 8.0
	dust.preprocess = 6.0
	dust.gravity = Vector3(0.18, -0.3, 0.05)
	dust.angular_velocity_min = 30.0
	dust.angular_velocity_max = 200.0
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.075, 0.015, 0.052)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#ff97b7")
	mesh.material = m
	dust.mesh = mesh
	add_child(dust)
