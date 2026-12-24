extends SceneTree
## godot --headless --path . --script res://game/tools/noir_cast.gd
## Both identities are drawn on the same skeleton. Coordinates face +Z.

const BASE := "res://game/assets/vox/"
const NAMES := ["rina", "sumi", "momo", "lark", "pipette", "velvet"]
const HAIR := ["#e63754", "#202d64", "#ffb732", "#cac3ea", "#963d84", "#3c253d"]
const ACCENT := ["#ff233d", "#11c7c2", "#ffa315", "#4b9689", "#9e73ff", "#e2386b"]
const CREW := ["cutout", "snip", "longshot", "binder", "the_cut"]


func _initialize() -> void:
	for i in NAMES.size():
		person(i, false).save(BASE + "characters/" + NAMES[i] + ("_day" if i < 3 else "") + ".vox")
		if i < 3:
			person(i, true).save(BASE + "characters/" + NAMES[i] + ".vox")
	for i in CREW.size():
		negative(i).save(BASE + "characters/" + CREW[i] + ".vox")
	for i in 3:
		weapon(i).save(BASE + "weapons/" + ["hot_lead", "flashbulb", "petty_cash"][i] + ".vox")
	quit()


func outfit(w: VoxWriter, coat: int, trim: int, skin: int, uniform: bool) -> void:
	var ink := w.col("#19192d")
	var paper := w.col("#fff4dc")
	var navy := w.col("#273368")
	var gold := w.col("#ffbe50", 0.12)
	for x in [13, 20]:
		w.box(x-2, 2, 8, x+2, 18, 13, navy if uniform else ink)
		w.box(x-3, 0, 7, x+2, 3, 16, ink)
		w.box(x-3, 2, 15, x+2, 2, 16, w.shade(ink, 1.75))
		if uniform:
			w.box(x-2, 4, 8, x+2, 10, 13, paper)
			w.box(x-2, 9, 8, x+2, 9, 13, trim)
	w.box(10, 19, 7, 23, 33, 15, coat)
	w.box(13, 29, 15, 20, 33, 16, paper)
	for side in [-1, 1]:
		var x: int = 17 + (7 if side > 0 else -11)
		w.box(x, 18, 8, x+3, 33, 14, coat)
		w.box(x-1, 17, 7, x+4, 19, 15, navy if uniform else w.shade(coat, 0.65))
		w.box(x-1, 18, 7, x+4, 18, 15, trim)
		w.box(x, 13, 9, x+3, 16, 14, skin if uniform else ink)
		w.box(x+1, 14, 13, x+3, 16, 15, skin if uniform else ink)
		for k in 6:
			var px: int = 16 + side * (6-k)
			w.box(px, 32-k, 16, px+1, 34-k, 17, navy if uniform else w.shade(coat, 0.68))
			if k < 4:
				w.put(px, 32-k, 18, paper)
	w.box(16, 23, 16, 17, 30, 18, trim)
	if uniform:
		w.box(10, 15, 6, 23, 22, 16, navy)
		for k in range(11, 24, 3):
			w.box(k, 15, 5, k, 20, 17, w.shade(navy, 0.7))
		w.box(10, 16, 5, 23, 16, 17, paper)
		for x in [12, 18]:
			w.box(x, 26, 17, x+3, 29, 18, trim)
		# Book bag with a bright clasp and a star stitched on the back.
		w.rbox(11, 21, 2, 22, 31, 7, ink)
		w.box(12, 25, 1, 21, 30, 2, w.shade(navy, 1.4))
		w.box(16, 23, 0, 17, 28, 1, trim)
		w.box(14, 25, 0, 19, 26, 0, gold)
	else:
		w.box(10, 13, 6, 23, 21, 16, coat)
		w.box(10, 21, 6, 23, 22, 17, ink)
		w.box(15, 21, 18, 18, 22, 18, gold)
		for y in [16, 19, 24, 27]:
			for x in [13, 20]:
				w.put(x, y, 17 if y < 21 else 16, gold)
		w.box(10, 31, 5, 23, 34, 9, w.shade(coat, 0.8))
	w.box(15, 32, 9, 18, 35, 14, skin)


func hat(w: VoxWriter, crown: int, ribbon: int, derby: bool) -> void:
	var top := 62 if derby else 60
	w.cyl_y(17, 11, 11.2 if derby else 13.5, 51, 52, crown)
	if derby:
		w.ellipsoid(Vector3(17, 54, 11), Vector3(9.5, 9, 9.5), crown)
	else:
		w.rbox(8, 52, 3, 25, top, 19, crown)
		w.rbox(9, top, 4, 24, top+1, 18, w.shade(crown, 1.3))
		w.erase_box(12, top, 8, 21, top+1, 14)
	w.cyl_y(17, 11, 10.5, 53, 55, ribbon)
	w.box(9, 53, 18, 24, 55, 19, ribbon)
	w.box(23, 53, 18, 25, 55, 20, w.col("#ffe591", 0.2))


func person(i: int, noir: bool) -> VoxWriter:
	var w := VoxWriter.new(34, 64, 22)
	var hair := w.col(HAIR[i])
	var trim := w.col(ACCENT[i])
	var skin := w.col("#ce8659" if i in [2, 5] else "#ffccab")
	var ink := w.col("#191827")
	var paper := w.col("#fff5db")
	var uniform := not noir and i in [0, 1, 2, 4]
	var coat := w.col(["#66535a", "#dbd1b9", "#a87a59", "#215062", "#fcf5ee", "#90304e"][i])
	outfit(w, paper if uniform else coat, trim, skin, uniform)
	w.rbox(9, 35, 5, 24, 53, 19, skin)
	w.box(15, 37, 19, 18, 37, 19, w.shade(skin, 0.52))
	for x in [11, 19]:
		w.box(x, 42, 19, x+3, 45, 19, paper)
		w.box(x+1, 41, 19, x+2, 45, 19, ink)
		w.box(x+1, 41, 19, x+2, 42, 19, w.shade(trim, 0.77))
		w.box(x-1, 45, 19, x+4, 45, 19, ink)
		w.put(x+1, 44, 19, w.col("#ffffff", 0.35))
		w.box(x, 40, 19, x+2, 40, 19, w.shade(skin, 0.89))
		if i in [1, 3]:
			for k in 32:
				var a := k * TAU / 32
				w.put(roundi(x+1.5+3.5*cos(a)), roundi(43+3.5*sin(a)), 20, ink)
			w.box(16, 43, 20, 17, 43, 20, ink)
	var shade := w.shade(hair, 0.72)
	var shine := w.shade(hair, 1.45)
	w.rbox(7, 39 if i != 1 else 35, 3, 26, 52, 11, shade)
	w.rbox(7, 48, 4, 26, 55, 19, hair)
	w.rbox(9, 53, 6, 24, 57, 17, hair)
	for x in range(8, 26):
		var edge := 36 if i == 1 else 39 + (x * 3) % 5
		w.box(x, edge, 2, x, 53, 6, shade if x % 4 == 0 else hair)
		w.put(x, 49+(x%2), 1, shine)
		w.box(x, 47+(x%2 if i == 1 else x%4), 19, x, 51, 20, hair if x%5 else shade)
	for x in [7, 24]:
		w.rbox(x, 35 if i == 1 else 39, 5, x+2, 51, 18, hair)
		w.box(x, 47, 16, x+2, 48, 18, shine)
	if i == 0:
		w.ellipsoid(Vector3(26, 51, 7), Vector3(7, 9, 6), hair)
		w.ellipsoid(Vector3(29, 45, 7), Vector3(4, 8, 5), shade)
		w.box(24, 47, 4, 26, 55, 17, trim)
		for z in [2, 18]:
			w.box(22, 51, z, 28, 52, z+1, w.col("#ffde41", 0.35))
			w.box(24, 49, z, 25, 54, z+1, w.col("#ffde41", 0.35))
	elif i == 2:
		for x in [6, 28]:
			w.ellipsoid(Vector3(x, 53, 10), Vector3(5.5, 6, 5.5), hair)
			w.box(x-3, 49, 5, x+3, 50, 14, trim)
			w.box(x-1, 39, 5, x+1, 48, 6, trim)
	elif i == 4:
		w.box(5, 42, 9, 8, 48, 15, ink)
		w.box(25, 42, 9, 28, 48, 15, ink)
		w.box(6, 56, 11, 27, 58, 13, trim)
		for x in [6, 27]:
			w.box(x, 45, 11, x, 56, 13, trim)
	elif i == 5:
		w.cyl_y(17, 11, 10, 51, 58, coat)
		w.box(9, 52, 17, 24, 54, 21, ink)
	if noir:
		w.erase_box(7, 51, 2, 26, 58, 20)
		hat(w, coat if i == 1 else ink, trim, i == 2)
		var glue := w.col("#0c0812")
		w.box(12, 39, 20, 21, 39, 21, glue)
		match i:
			0:
				w.box(13, 40, 20, 20, 40, 21, glue)
				for x in [9, 20]:
					w.box(x, 38, 20, x+4, 39, 21, glue)
				for x in [9, 24]:
					w.box(x, 39, 20, x, 41, 21, glue)
			1:
				w.box(15, 40, 20, 18, 40, 21, glue)
			2:
				w.box(11, 37, 20, 22, 40, 21, glue)
				for x in [11, 13, 20, 22]:
					w.put(x, 36, 21, glue)
	w.cleanup()
	return w


func negative(i: int) -> VoxWriter:
	var w := VoxWriter.new(34, 64, 22)
	var ink := w.col("#17141c")
	var white := w.col("#fffcea", 0.25)
	var red := w.col("#ff2029", 0.95)
	var coat := w.col(["#413d46", "#1a1921", "#9b9791", "#4a4651", "#eeebdc"][i])
	outfit(w, coat, red, ink, false)
	# A strip of perforated black film wound into a head.
	w.rbox(8, 35, 4, 25, 52, 19, ink)
	for y in [36, 49]:
		for x in range(9, 25, 4):
			w.box(x, y, 19, x+1, y+1, 19, white)
	for x in [11, 19]:
		w.box(x, 43, 19, x+3, 44, 20, red)
	if i == 0:
		hat(w, ink, white, false)
	elif i == 1:
		for x in [8, 22]:
			w.box(x, 50, 10, x+3, 60, 14, ink)
			w.box(x, 55, 14, x+3, 56, 14, red)
		for x in range(12, 23, 2):
			w.box(x, 39, 20, x, 41, 20, white)
	elif i == 3:
		w.rbox(3, 26, 6, 10, 36, 16, ink)
		w.rbox(23, 26, 6, 30, 36, 16, ink)
		w.box(7, 42, 19, 26, 45, 20, red)
	else:
		w.cyl_z(17, 43, 7, 17, 21, white)
		w.cyl_z(17, 43, 6, 20, 21, ink)
		w.cyl_z(17, 43, 4, 21, 21, red)
		w.cyl_z(16, 44, 1.8, 21, 21, white)
		if i == 4:
			for x in [9, 25]:
				w.cyl_z(x, 55, 8.5, 6, 15, ink)
				for a in 6:
					w.cyl_z(x+4.8*cos(a*PI/3), 55+4.8*sin(a*PI/3), 1.7, 15, 15, white)
				w.cyl_z(x, 55, 2, 15, 15, red)
	w.cleanup()
	return w


func weapon(i: int) -> VoxWriter:
	var w := VoxWriter.new(26, 30, 56)
	var ink := w.col("#20202a", 0, 0.34, 0.5)
	var chrome := w.col("#c5c1b5", 0, 0.28, 0.7)
	var brass := w.col("#eba447", 0.06, 0.3, 0.65)
	var glow := w.col(ACCENT[i], 0.65)
	var x: int = [9, 12, 10][i]
	w.rbox(x-3, 0, 6, x+2, 12, 13, w.col("#5a3533"))
	w.box(x-3, 1, 5, x+2, 2, 14, brass)
	w.box(x-1, 7, 12, x, 8, 19, brass)
	w.box(x-1, 7, 18, x, 14, 19, ink)
	match i:
		0:
			w.cyl_z(x, 14, 5, 2, 38, ink)
			for z in [3, 9, 28, 36]:
				w.cyl_z(x, 14, 5.5, z, z+1, brass)
			w.cyl_z(x, 14, 3, 1, 1, glow)
			w.box(8, 19, 5, 9, 20, 24, brass)
			w.box(8, 20, 8, 9, 20, 15, glow)
			for k in 16:
				var r := mini(6, (16-k) / 2)
				w.box(9-r, 14, 38+k, 9+r, 15, 38+k, brass)
				w.put(9, 15, 38+k, ink)
		1:
			w.rbox(2, 10, 5, 21, 20, 17, ink)
			for y in [10, 20]:
				w.box(2, y, 5, 21, y, 17, chrome)
			w.box(5, 13, 4, 13, 18, 5, chrome)
			w.box(6, 14, 4, 12, 17, 4, ink)
			w.box(7, 15, 4, 11, 16, 4, glow)
			w.cyl_y(6, 11, 3, 21, 22, brass)
			w.cyl_z(x, 15, 6, 17, 36, ink)
			for z in [19, 23, 27, 35]:
				w.cyl_z(x, 15, 6.5, z, z, chrome)
			w.cyl_z(19, 23, 5, 10, 14, chrome)
			w.cyl_z(19, 23, 3, 9, 10, glow)
		2:
			w.cyl_z(x, 14, 5, 2, 41, ink)
			for z in [3, 11, 27, 38]:
				w.cyl_z(x, 14, 5.5, z, z+1, brass)
			w.cyl_z(x, 14, 4, 1, 2, brass)
			w.box(7, 14, 0, 12, 14, 0, ink)
			w.box(9, 12, 0, 10, 16, 0, ink)
			for y in range(11, 23, 2):
				w.cyl_y(10, 18, 7, y, y, brass)
				w.cyl_y(10, 18, 6.5, y+1, y+1, ink)
			w.cyl_y(10, 18, 5, 23, 23, glow)
			w.box(9, 19, 35, 10, 21, 36, glow)
	return w
