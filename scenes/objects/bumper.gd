extends Area2D

@export var push_force := 220.0
@export var crystals := 1.0  

const COLOR := Palette.MAGENTA


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Ball:
		var dir := (body.global_position - global_position).normalized()
		body.apply_central_impulse(dir * push_force)
		body.add_bumper_crystals(crystals)
		Events.object_hit.emit(global_position)
		_flash()


func _flash() -> void:
	scale = Vector2.ONE * 1.3
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.15)
