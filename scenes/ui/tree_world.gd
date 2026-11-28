class_name TreeWorld
extends Control

const GRID := 56

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func center_of(id: String) -> Vector2:
	if id == "":
		return Vector2.ZERO
	var u := GameState.get_upgrade(id)
	return (u.tree_pos * GRID).round() if u else Vector2.ZERO


func _draw() -> void:
	var half := UpgradeNode.SIZE / 2
	draw_rect(Rect2(-half, -half, UpgradeNode.SIZE, UpgradeNode.SIZE), Palette.RED)
	Shapes.diamond(self, Vector2.ZERO, 6, Palette.RED, Palette.OUTLINE)


 
