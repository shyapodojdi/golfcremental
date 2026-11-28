class_name Shapes
extends RefCounted


static func disc(ci: CanvasItem, c: Vector2, r: float, fill: Color, outline: Color) -> void:
	ci.draw_circle(c, r + 1.0, outline)
	ci.draw_circle(c, r, fill)


static func diamond(ci: CanvasItem, c: Vector2, r: int, fill: Color, outline: Color) -> void:
	ci.draw_colored_polygon(_diamond_pts(c, r + 1.5), outline)
	ci.draw_colored_polygon(_diamond_pts(c, r + 0.5), fill)


static func _diamond_pts(c: Vector2, rr: float) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(0, -rr), c + Vector2(rr, 0), c + Vector2(0, rr), c + Vector2(-rr, 0)])


static func rect_border(ci: CanvasItem, r: Rect2, color: Color, w: float = 1.0) -> void:
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, w)), color)
	ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y - w), Vector2(r.size.x, w)), color)
	ci.draw_rect(Rect2(r.position + Vector2(0, w), Vector2(w, r.size.y - 2 * w)), color)
	ci.draw_rect(Rect2(r.position + Vector2(r.size.x - w, w), Vector2(w, r.size.y - 2 * w)), color)


static func plus(ci: CanvasItem, c: Vector2, arm: int, color: Color) -> void:
	ci.draw_rect(Rect2(c - Vector2(arm, 0), Vector2(arm * 2 + 1, 1)), color)
	ci.draw_rect(Rect2(c - Vector2(0, arm), Vector2(1, arm * 2 + 1)), color)
