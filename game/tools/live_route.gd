extends RefCounted
## Optional second pass for case_test -- --live. Steer and aim through the whole
## case. No warps, frozen enemies, direct damage, manual triggers or stat buffs.

var last := Vector3.INF
var stuck := 0
var mode := ""
var grid := AStarGrid2D.new()
const STEP := 0.6


## The AI's coarse graph deliberately ignores furniture. This controller uses a
## finer grid so it can skirt actual prop colliders on the way to a clue or exit.
func map_floor(s: Node) -> void:
	var level: GridLevel = s.level
	grid.region = Rect2i(0, 0, level.data.width*5, level.data.height*5)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in level.data.width:
		for z in level.data.height:
			if not level.walkable(x, z, 0):
				grid.fill_solid_region(Rect2i(x*5-1, z*5-1, 7, 7))
			elif LevelData.is_door(level.data.ch(x, z, 0)):
				# A door is narrower than its cell. Cross the threshold down the middle.
				grid.fill_solid_region(Rect2i(x*5, z*5, 2, 5))
				grid.fill_solid_region(Rect2i(x*5+3, z*5, 2, 5))
	for node in level.entities.get_children():
		if not node is Prop or not node._body:
			continue
		var box: CollisionShape3D = node._body.get_child(0)
		var size := (box.shape as BoxShape3D).size
		var bounds := (box.global_transform * AABB(-size*0.5, size)).grow(0.45)
		for x in range(floori(bounds.position.x/STEP), ceili(bounds.end.x/STEP)):
			for z in range(floori(bounds.position.z/STEP), ceili(bounds.end.z/STEP)):
				if bounds.has_point(Vector3(x*STEP+0.3, bounds.get_center().y, z*STEP+0.3)):
					grid.set_point_solid(Vector2i(x, z))


func cell(pos: Vector3) -> Vector2i:
	return Vector2i(pos.x/STEP, pos.z/STEP)


func nearest(at: Vector2i) -> Vector2i:
	for radius in 6:
		for x in range(at.x-radius, at.x+radius+1):
			for y in range(at.y-radius, at.y+radius+1):
				var test := Vector2i(x, y)
				if grid.is_in_boundsv(test) and not grid.is_point_solid(test):
					return test
	return at


func hold(key: String, on: bool, amount := 1.0) -> void:
	if on:
		Input.action_press(key, amount)
	else:
		Input.action_release(key)


func stop() -> void:
	for key in ["move_forward", "move_back", "move_left", "move_right", "sprint", "jump", "interact", "aim", "fire", "ability_1", "ability_2", "reload"]:
		Input.action_release(key)


func steer(s: Node, point: Vector3, aim: Vector3, halt: bool) -> void:
	var p: CharacterBody3D = s.player
	var pos := p.global_position
	var path := grid.get_id_path(nearest(cell(pos)), nearest(cell(point)), true)
	var next := point
	for pt in path:
		var waypoint := Vector3(pt.x*STEP+0.3, pos.y, pt.y*STEP+0.3)
		if waypoint.distance_to(pos) > 0.68:
			next = waypoint
			break
	if pos.distance_to(point) < 2.2:
		next = point
	var dir := (next-pos).slide(Vector3.UP).normalized()
	if aim != Vector3.INF:
		var toward: Vector3 = aim - p.head.global_position
		p.yaw = atan2(-toward.x, -toward.z)
		p.pitch = atan2(toward.y, Vector2(toward.x, toward.z).length())
	else:
		p.yaw = atan2(-dir.x, -dir.z)
		p.pitch = -0.17 if p is ExplorePlayer else 0.0
	var move := Basis(Vector3.UP, -p.yaw) * dir
	stuck = stuck+1 if not halt and last.distance_to(pos) < 0.035 else 0
	last = pos
	if stuck > 6:
		move.x += 1.0 if (stuck/25)%2 == 0 else -1.0
	hold("jump", stuck%15 == 7)
	hold("move_left", not halt and move.x < 0, minf(-move.x, 1))
	hold("move_right", not halt and move.x > 0, minf(move.x, 1))
	hold("move_forward", not halt and move.z < 0, minf(-move.z, 1))
	hold("move_back", not halt and move.z > 0, minf(move.z, 1))
	hold("sprint", p is ExplorePlayer)


func walk(s: Node, spot: InteractSpot) -> void:
	map_floor(s)
	for i in 380:
		if s.player.focus == spot:
			break
		steer(s, spot.global_position, Vector3.INF, false)
		for tick in 6:
			await s.get_tree().physics_frame
	stop()
	if s.player.focus != spot:
		print("Walk blocked at ", s.player.global_position, " heading for ", spot.global_position)


func defeated(n: Node) -> bool:
	return not n.is_alive() if n is Enemy else n.dead


func objective(s: Node) -> Vector3:
	var p: ForgePlayer = s.player
	var goal := p.global_position
	for o: ObjectiveBase in s.director.objectives:
		if not o.active:
			continue
		mode = o.def.type
		match mode:
			"unlock":
				if p.keys.get("red", false):
					return s.level.spawn_points("1")[0].pos + Vector3(0, 0, 1.35)
				return s.level.spawn_points("!")[0].pos
			"defend":
				return s.level.spawn_points("%")[0].pos+Vector3(0, 0, 1.5)
			"reach":
				return s.level.spawn_points("X")[0].pos
			_:
				var dist := INF
				var group := "destroy_target" if mode == "destroy" else "enemy"
				for n in s.get_tree().get_nodes_in_group(group):
					if defeated(n) or (mode == "boss" and not n.boss):
						continue
					var d := p.global_position.distance_to(n.global_position)
					if d < dist:
						goal = n.global_position
						dist = d
		break
	return goal


func fight(s: Node) -> bool:
	map_floor(s)
	var p: ForgePlayer = s.player
	var tree := s.get_tree()
	var door := tree.get_first_node_in_group("door") as Door
	for i in 1500:
		if s.page.page != "":
			break
		var point := objective(s)
		var aim := Vector3.INF
		var dist := INF
		for group in ["enemy", "destroy_target"]:
			for n in tree.get_nodes_in_group(group):
				if defeated(n):
					continue
				var to: Vector3 = n.aim_point() if n is Enemy else n.global_position + Vector3.UP*1.15
				var d := p.head.global_position.distance_to(to)
				if d < dist and Combat.line_clear(p.get_world_3d().direct_space_state, p.head.global_position, to, [p, n]):
					aim = to
					dist = d
		var shoot := aim != Vector3.INF
		var close := p.global_position.distance_to(point) < 0.8
		var halt := close or (shoot and mode not in ["reach", "defend"] and dist < 12)
		var open := false
		if door and door.unlocked and door.global_position.distance_to(p.global_position) < 4.0:
			halt = false
			open = not door.is_open and i%8 == 0
			if open:
				aim = door.global_position + Vector3.UP
		if mode == "defend" and close and i%6 == 0:
			aim = point + Vector3(0, 1, -1.5)
		steer(s, point, aim, halt)
		hold("fire", shoot)
		hold("aim", shoot and dist > 6)
		hold("interact", open or (mode == "defend" and close and i%6 == 0))
		hold("ability_2", shoot and p.kit.info(1).ready and i%2 == 0)
		hold("ability_1", p.char_id == "sumi" and dist < 10 and i%10 == 0)
		hold("reload", not shoot and p.weapons.mag("r") < p.weapons.wr().mag*0.55)
		for tick in 6:
			await tree.physics_frame
	stop()
	print("  Live %s  %.1fs  %d HP  %d kills  %s at %s" % [mode, s.director.elapsed, p.hp, p.kills, s.page.page, p.global_position])
	return s.page.page == "win"
