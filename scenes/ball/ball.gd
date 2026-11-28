class_name Ball
extends RigidBody2D

const MAX_DRAG := 60.0


var multiplier := 1.0
var shots_in_round := 0  
var shot_distance := 0.0 
var goal_locked := false  
var _tracking := false
var _shot_age := 0
var _last_pos := Vector2.ZERO
var spawn_pos := Vector2.ZERO
var can_shoot := false
var _dragging := false
var _respawn_pending := false
var shot_crystal_base := 0.0      
var _zones_hit: Array[Node] = []   


func _ready() -> void:
	add_to_group("ball")
	spawn_pos = global_position


func _physics_process(_delta: float) -> void:
	if _tracking:
		shot_distance += global_position.distance_to(_last_pos)
		_last_pos = global_position
		_shot_age += 1
	can_shoot = linear_velocity.length() < GameState.config.rest_speed
	if _tracking and can_shoot and _shot_age > 3: 
		_tracking = false
	if can_shoot and linear_velocity != Vector2.ZERO:
		linear_velocity = Vector2.ZERO
	if _dragging:
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.placing or GameState.in_menu:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and can_shoot and get_global_mouse_position().distance_to(global_position) < 16.0:
			_dragging = true
		elif not event.pressed and _dragging:
			_dragging = false
			_shoot()
			queue_redraw()


func _drag_vector() -> Vector2:
	return (global_position - get_global_mouse_position()).limit_length(MAX_DRAG)


func _shoot() -> void:
	var v := _drag_vector()
	if v.length() < 4.0:
		return
	goal_locked = false
	multiplier = 1.0
	shot_crystal_base = 0.0
	_zones_hit.clear()
	shots_in_round += 1
	shot_distance = 0.0
	_shot_age = 0
	_last_pos = global_position
	_tracking = true
	apply_central_impulse(v.normalized() * GameState.stat("power") * (v.length() / MAX_DRAG))
	Events.ball_shot.emit()


func respawn() -> void:
	_dragging = false
	queue_redraw()
	goal_locked = true
	_respawn_pending = true


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if _respawn_pending:
		_respawn_pending = false
		state.transform = Transform2D(0.0, spawn_pos)
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
		multiplier = 1.0
		shot_crystal_base = 0.0
		_zones_hit.clear()
		shots_in_round = 0
		shot_distance = 0.0
		_tracking = false
		


func _draw() -> void:
	Shapes.disc(self, Vector2.ZERO, 4.0, Palette.BALL, Palette.OUTLINE)
	if _dragging:
		var v := _drag_vector()
		var dir := v.normalized()
		for i in range(1, int(v.length() / 6.0) + 1):
			var p := (dir * i * 6.0).round()
			draw_rect(Rect2(p - Vector2.ONE, Vector2(2, 2)), Color.WHITE)

func add_bumper_crystals(base: float) -> void:
	shot_crystal_base += base
	GameState.add_crystals(base * multiplier)


func apply_multiplier(zone: Node, factor: float) -> void:
	if zone in _zones_hit:
		return
	_zones_hit.append(zone)
	var old := multiplier
	multiplier *= factor
	GameState.add_crystals(shot_crystal_base * (multiplier - old))
	
	
	
	
