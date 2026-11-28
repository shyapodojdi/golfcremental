extends Area2D

@export var factor := 2.0
const COLOR := Palette.GREEN


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Ball:
		body.multiplier *= factor
		Events.object_hit.emit(global_position)
		body.apply_multiplier(self, factor)


func _draw() -> void:
	var r := Rect2(-8, -8, 16, 16)
	draw_rect(r, Color(COLOR, 0.2))
	Shapes.rect_border(self, r, COLOR, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(-6, 4), "x%d" % int(factor), HORIZONTAL_ALIGNMENT_CENTER, 12, 8, COLOR)
