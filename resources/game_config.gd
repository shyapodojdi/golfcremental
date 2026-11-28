class_name GameConfig
extends Resource

@export var base_power := 250.0
@export var base_reward := 1.0
@export var base_capture_speed := 50.0
@export var base_gravity := 0.0
@export var rest_speed := 8.0       
@export var min_route := 0.1       
@export var pull_radius := 90.0     
@export var autosave_seconds := 15.0
@export var base_size := 1


func base_stats() -> Dictionary:
	return {"power": base_power, "reward": base_reward,
			"capture_speed": base_capture_speed, "gravity": base_gravity, "size": base_size}


func sanitize() -> void:
	rest_speed = maxf(rest_speed, 0.1)
	min_route = clampf(min_route, 0.0, 1.0)
	pull_radius = maxf(pull_radius, 1.0)
	autosave_seconds = maxf(autosave_seconds, 1.0)
	base_power = maxf(base_power, 1.0)
