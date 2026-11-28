class_name GemIcon
extends Control

@export var color: Color = Palette.RED


func _init() -> void:
	custom_minimum_size = Vector2(12, 12)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	Shapes.diamond(self, Vector2(6, 6), 4, color, Palette.OUTLINE)
