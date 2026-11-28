class_name UIStyle
extends RefCounted


const FONT_PATH := "res://assets/fonts/pixel.ttf"
const FONT_SIZE := 8 

static func make_theme() -> Theme:
	var t := Theme.new()
	if ResourceLoader.exists(FONT_PATH):
		var f := load(FONT_PATH) as FontFile
		if f:
			f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			f.hinting = TextServer.HINTING_NONE
			f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			t.default_font = f
		t.default_font_size = FONT_SIZE
	else:
		t.default_font_size = 10
	return t


static func box(bg: Color, border: Color, bw: int = 0, radius: int = 0, margin: int = 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	s.anti_aliasing = false
	return s
