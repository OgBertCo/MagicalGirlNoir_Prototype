extends SceneTree
## Original set dressing. Positive Z is the visible front of each shop fixture.
const ITEMS := ["showcase", "photo_booth", "sakura", "streetlamp", "vinyl_rack", "turntable", "school_desk", "playbill", "ticket_kiosk", "film_can", "cinema_seat", "projector", "rose_box", "speaker", "arrow_sign"]

func _initialize() -> void:
	for item in ITEMS:
		paint(item).save("res://game/assets/vox/props/" + item + ".vox")
	quit()


func paint(item: String) -> VoxWriter:
	var w := VoxWriter.new(56, 86, 44)
	var ink := w.col("#242432")
	var grey := w.col("#635d68")
	var steel := w.col("#b9baca", 0.0, 0.34, 0.45)
	var white := w.col("#fff4d8")
	var light := w.col("#fff3d0", 0.62)
	var gold := w.col("#ffb330", 0.04, 0.34)
	var red := w.col("#dc2d58")
	var pink := w.col("#ff8099")
	var marine := w.col("#238797")
	var sky := w.col("#81f5ff", 0.14)
	var wood := w.col("#a45042")
	match item:
		"showcase":
			w.rbox(4, 0, 8, 51, 15, 35, red)
			w.box(3, 2, 7, 52, 3, 36, gold)
			w.box(3, 15, 7, 52, 17, 36, gold)
			w.box(5, 18, 9, 50, 18, 34, pink)
			for x in [5, 50]:
				for z in [9, 34]:
					w.box(x, 18, z, x+1, 30, z+1, gold)
			for x in [13, 28, 43]:
				w.cyl_y(x, 22, 6, 19, 21, white)
				w.cyl_y(x, 22, 4, 22, 22, ink)
			w.box(4, 30, 8, 51, 30, 35, sky)
			w.erase_box(7, 30, 11, 48, 30, 32)
			for k in 6:
				w.box(10+k, 20+k, 35, 11+k, 21+k, 35, light)
		"photo_booth", "ticket_kiosk":
			var paint_color := marine if item == "photo_booth" else red
			w.rbox(6, 0, 6, 49, 58, 37, paint_color)
			w.box(10, 6, 37, 45, 43, 38, ink)
			w.box(5, 44, 5, 50, 55, 38, white)
			for x in range(8, 50, 5):
				w.box(x, 54, 39, x+1, 55, 39, light)
			for x in range(16, 43, 12):
				w.cyl_z(x, 49, 3, 39, 39, gold)
			if item == "photo_booth":
				for x in range(11, 34, 3):
					w.box(x, 9+x%3, 38, x+2, 43, 40, red if x%2 else pink)
				w.cyl_z(39, 32, 5, 38, 40, steel)
				w.cyl_z(39, 32, 3, 41, 41, sky)
				w.box(34, 14, 39, 43, 18, 39, white)
				w.box(35, 16, 40, 42, 16, 40, ink)
			else:
				w.box(9, 0, 36, 46, 21, 39, red)
				w.box(6, 21, 31, 49, 23, 42, gold)
				for x in [11, 27, 44]:
					w.box(x, 24, 39, x+1, 43, 40, gold)
				w.box(19, 24, 39, 25, 25, 41, light)
		"sakura":
			w.cyl_y(28, 22, 15, 0, 8, marine)
			w.cyl_y(28, 22, 16, 7, 9, white)
			w.cyl_y(28, 22, 14, 10, 10, w.col("#57bd77"))
			w.cyl_y(28, 22, 4, 10, 61, wood)
			for k in 18:
				for side in [-1, 1]:
					w.cyl_y(28+side*k, 22, 2.5, 34+k, 38+k, wood)
			for k in 22:
				var x := 28 + 15*sin(k*4.0)
				var z := 22 + 11*cos(k*5.1)
				var y := 51 + (k*7)%21
				w.ellipsoid(Vector3(x, y, z), Vector3(11, 11, 10), [pink, w.col("#ffadd0"), w.col("#ffd1dc")][k%3])
		"streetlamp":
			w.cyl_y(28, 22, 5, 0, 8, ink)
			w.cyl_y(28, 22, 2, 7, 58, ink)
			w.cyl_y(28, 22, 3, 53, 55, steel)
			w.rbox(22, 57, 16, 33, 70, 27, light)
			for x in [22, 33]:
				for z in [16, 27]:
					w.box(x, 56, z, x, 71, z, ink)
			for y in [56, 70]:
				w.box(21, y, 15, 34, y+1, 28, ink)
			w.cyl_y(28, 22, 4, 72, 74, ink)
			w.cyl_y(28, 22, 1, 74, 78, ink)
		"vinyl_rack":
			w.box(2, 0, 15, 53, 52, 22, ink)
			for y in [2, 19, 36]:
				for x in [11, 28, 45]:
					w.box(x-7, y, 22, x+6, y+14, 25, grey if (x+y)%2 else steel)
					w.cyl_z(x, y+7, 6.5, 25, 26, ink)
					w.cyl_z(x, y+7, 2.5, 27, 27, light if x==28 else red)
				w.box(1, y-2, 12, 54, y, 30, grey)
		"school_desk", "turntable":
			for x in [10, 45]:
				for z in [12, 31]:
					w.box(x, 0, z, x+2, 18, z+2, marine)
			w.box(7, 16, 9, 49, 19, 35, wood)
			w.box(6, 19, 8, 50, 20, 36, w.col("#f7ad64"))
			if item == "turntable":
				w.box(10, 21, 10, 46, 25, 33, ink)
				w.cyl_y(24, 22, 11, 26, 26, w.col("#1a4099"))
				w.cyl_y(24, 22, 4, 27, 27, sky)
				w.box(36, 28, 15, 43, 29, 16, steel)
				w.box(36, 28, 16, 37, 29, 26, steel)
				w.cyl_y(43, 15, 2, 26, 28, steel)
			else:
				w.box(17, 21, 13, 35, 21, 32, white)
				w.box(17, 22, 13, 18, 22, 32, red)
				for y in range(15, 32, 3):
					w.box(20, 22, y, 33, 22, y, marine)
				w.box(37, 21, 14, 38, 21, 27, gold)
		"playbill":
			w.box(10, 0, 18, 45, 3, 25, wood)
			w.box(11, 3, 19, 44, 52, 24, gold)
			w.box(13, 7, 25, 42, 49, 25, ink)
			w.cyl_z(28, 33, 11, 26, 26, pink)
			w.cyl_z(31, 35, 8, 27, 27, ink)
			for x in [18, 36]:
				w.box(x, 17, 28, x+2, 36, 28, red)
			for y in [11, 14, 46]:
				w.box(17, y, 26, 38, y, 26, light)
		"film_can", "projector":
			if item == "film_can":
				for y in range(0, 26, 5):
					w.cyl_y(28, 22, 15, y, y+3, grey)
					w.cyl_y(28, 22, 16, y+4, y+4, steel)
				for i in 6:
					w.cyl_y(28+9*sin(i*PI/3), 22+9*cos(i*PI/3), 3, 30, 30, ink)
			else:
				w.rbox(13, 0, 11, 42, 34, 33, ink)
				for x in [16, 40]:
					w.cyl_z(x, 39, 11, 17, 28, grey)
					for i in 6:
						w.cyl_z(x+7*sin(i*PI/3), 39+7*cos(i*PI/3), 3, 28, 29, ink)
				w.cyl_z(28, 21, 10, 34, 39, steel)
				w.cyl_z(28, 21, 8, 40, 41, red)
				w.cyl_z(28, 21, 5, 42, 42, light)
		"cinema_seat":
			w.box(18, 0, 17, 37, 8, 24, ink)
			w.rbox(15, 7, 10, 40, 13, 35, red)
			w.rbox(15, 8, 9, 40, 31, 15, red)
			for x in [14, 39]:
				w.box(x, 10, 12, x+2, 16, 32, ink)
				w.box(x, 16, 12, x+2, 17, 32, grey)
		"rose_box":
			w.rbox(4, 0, 10, 51, 9, 33, white)
			w.box(3, 7, 9, 52, 8, 34, marine)
			w.rbox(5, 10, 11, 50, 15, 32, w.col("#35986d"))
			for k in 18:
				var x := 8 + (7*k)%40
				var z := 14 + (13*k)%16
				w.cyl_y(x, z, 3, 13, 16+k%4, [red, gold, pink][k%3])
		"speaker":
			w.rbox(11, 0, 13, 44, 55, 31, ink)
			for y in [14, 40]:
				w.cyl_z(28, y, 12, 31, 32, steel)
				w.cyl_z(28, y, 11, 33, 33, grey)
				w.cyl_z(28, y, 6, 34, 35, ink)
				w.cyl_z(28, y, 2, 35, 36, white)
		"arrow_sign":
			w.box(14, 0, 19, 41, 65, 24, ink)
			for x in [15, 39]:
				w.box(x, 1, 25, x+1, 64, 25, light)
			for y in [12, 32, 52]:
				for k in range(-8, 9):
					w.box(27+k, y+abs(k)-4, 25, 28+k, y+abs(k)-2, 26, w.col("#ff1843", 0.8))
	return w
