class_name UpgradeNode
extends Control


signal hovered(node: UpgradeNode)
signal unhovered(node: UpgradeNode)

const SIZE := 36
var data: UpgradeData


func setup(u: UpgradeData) -> void:
	data = u
	custom_minimum_size = Vector2(SIZE, SIZE)
	size = Vector2(SIZE, SIZE)
	pivot_offset = size * 0.5
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(func(): hovered.emit(self))
	mouse_exited.connect(func(): unhovered.emit(self))


func refresh() -> void:
	visible = GameState.is_unlocked(data)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameState.buy(data):
			scale = Vector2.ONE * 1.25
			create_tween().tween_property(self, "scale", Vector2.ONE, 0.12)
		accept_event()


func _draw() -> void:
	var col := data.icon_color
	var maxed := GameState.is_maxed(data)
	var afford := GameState.can_buy(data)
	var lvl := GameState.level_of(data.id)
	var r := Rect2(Vector2.ZERO, Vector2(SIZE, SIZE))
	var c := Vector2(SIZE / 2.0, SIZE / 2.0)


	draw_rect(r, Color(0.1, 0.06, 0.22))
	var border := col if lvl > 0 else (Color(0.65, 0.65, 0.7) if afford else Color(0.3, 0.3, 0.38))
	Shapes.rect_border(self, r, border, 2.0)
	var a := 1.0 if afford else 0.45
	var ic := Color(col, a)
	if data.icon:
		draw_texture(data.icon, (c - data.icon.get_size() * 0.5).floor(), Color(1, 1, 1, a))
	else:
		if data.kind == UpgradeData.Kind.STAT:
			Shapes.diamond(self, c + Vector2(-1, 1), 5, ic, Color(Palette.OUTLINE, a))
			Shapes.plus(self, Vector2(SIZE - 10, 9), 2, Color(1, 1, 1, a))
		else:
			Shapes.disc(self, c, 6.0, ic, Color(Palette.OUTLINE, a))
			
