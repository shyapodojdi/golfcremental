class_name TreeLink
extends Control


var data: UpgradeData
var from := Vector2.ZERO 
var color := Color.WHITE


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_as_relative = false
	z_index = -1 


func refresh() -> void:
	visible = GameState.is_unlocked(data)
	queue_redraw()


func _draw() -> void:
	var my := roundf(from.y * 0.5)
	_seg(from, Vector2(from.x, my))
	_seg(Vector2(from.x, my), Vector2(0, my))
	_seg(Vector2(0, my), Vector2.ZERO)


func _seg(a: Vector2, b: Vector2) -> void:
	var p := Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2.ONE
	draw_rect(Rect2(p, (b - a).abs() + Vector2(2, 2)), color)
