extends RefCounted
## The newspaper's print styles. Coordinates are in a 1600 x 900 safe frame.
const Book := preload("res://game/defs/casebook.gd")
const CAST := preload("res://game/assets/noir/cast.png")
const BADGE := preload("res://game/assets/noir/badge.svg")
const INK := Color("#151320")
const PAPER := Color("#fff1cf")
const PINK := Color("#fc415e")
const GOLD := Color("#ffc54a")
const TEAL := Color("#49ded1")
const PALETTE := [PINK, TEAL, GOLD]
const DISPLAY := 1
const SERIF := 2
const MONO := 3
static var fonts := {}


static func font(style := 0) -> Font:
	if not fonts.has(style):
		var f := SystemFont.new()
		match style:
			DISPLAY: f.font_names = ["Impact", "Anton", "Arial Black", "DejaVu Sans"]
			SERIF: f.font_names = ["Georgia", "Liberation Serif", "Times New Roman"]
			MONO: f.font_names = ["Consolas", "Liberation Mono", "Courier New"]
			_: f.font_names = ["Segoe UI", "Arial", "DejaVu Sans"]
		f.font_weight = 700 if style != DISPLAY else 500
		f.font_italic = style == SERIF
		fonts[style] = f
	return fonts[style]


static func frame(parent: Node) -> Control:
	if parent is Control:
		parent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size = Vector2(1600, 900)
	parent.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	return c


static func clear(parent: Node) -> void:
	for n in parent.get_children():
		parent.remove_child(n)
		n.queue_free()


static func box(parent: Node, r: Rect2, color: Color) -> ColorRect:
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position
	c.size = r.size
	c.color = color
	parent.add_child(c)
	return c


static func label(parent: Node, s: String, r: Rect2, px: int, color := INK, style := 0, wrap := false) -> Label:
	var l := UiKit.label("", px, color)
	l.add_theme_font_override("font", font(style))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = r.position
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	l.size = r.size
	l.text = s
	return l


static func button(parent: Node, s: String, r: Rect2, action: Callable, bg := PAPER, fg := INK, px := 25) -> Button:
	var b := Button.new()
	b.text = s
	b.position = r.position
	b.size = r.size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", px)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_pressed_color", INK)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_stylebox_override("normal", UiKit.style(bg, Color.TRANSPARENT, 0, 0, 6))
	b.add_theme_stylebox_override("hover", UiKit.style(TEAL if bg == GOLD else GOLD, INK, 0, 2, 6))
	b.add_theme_stylebox_override("pressed", UiKit.style(TEAL, INK, 0, 2, 6))
	b.add_theme_stylebox_override("focus", UiKit.style(Color.TRANSPARENT, PINK if bg != PINK else PAPER, 0, 4, 0))
	b.pressed.connect(func() -> void:
		Sfx.ui()
		action.call())
	parent.add_child(b)
	return b


static func image(parent: Node, texture: Texture2D, rect: Rect2) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = texture
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pic.position = rect.position
	pic.size = rect.size
	parent.add_child(pic)
	return pic


static func face(parent: Node, id: String, noir: bool, r: Rect2) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = CAST
	var sz := CAST.get_width() / 3
	atlas.region = Rect2(maxi(Book.GIRLS.find(id), 0)*sz+3, (sz if noir else 0)+3, sz-6, sz-6)
	return image(parent, atlas, r)


static func color(id: String) -> Color:
	return PALETTE[Book.GIRLS.find(id)]


static func background(c: Control, night: bool) -> void:
	box(c, Rect2(-3000, -2000, 7600, 4900), INK if night else PAPER)
	var dots := box(c, Rect2(-800, -300, 3200, 1500), Color.WHITE)
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://game/noir/dots.gdshader")
	sm.set_shader_parameter("tone", Color(1, 0.92, 0.8, 0.08) if night else Color(0.25, 0.1, 0, 0.1))
	dots.material = sm


static func film(parent: Node, x: int, y: int, width: int) -> void:
	var stripe := box(parent, Rect2(x, y, width, 38), INK)
	for k in range(9, width-20, 40):
		box(stripe, Rect2(k, 10, 21, 18), PAPER)


static func dialog(parent: Node, r: Rect2, color := PAPER) -> ColorRect:
	box(parent, Rect2(r.position + Vector2(10, 10), r.size), PINK)
	box(parent, r.grow(4), INK)
	return box(parent, r, color)
