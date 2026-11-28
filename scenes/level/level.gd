extends Node2D


const GRID := 16
const FIELD := Rect2(32, 32, 576, 296)

@onready var spawn: Marker2D = $Spawn
@onready var ball: Ball = $Ball
@onready var objects: Node2D = $Objects

var _ghost: Node2D
var _placing_id := ""


func _ready() -> void:
	ball.spawn_pos = spawn.global_position
	ball.global_position = spawn.global_position
	for p in GameState.placed:
		_spawn_object(p.id, Vector2(p.x, p.y))


func begin_round() -> void:
	ball.respawn()
	_continue_placing()


func _draw() -> void:
	var k := Color.BLACK
	draw_rect(Rect2(8, 8, 624, 8), k)
	draw_rect(Rect2(8, 344, 624, 8), k)
	draw_rect(Rect2(8, 16, 8, 328), k)
	draw_rect(Rect2(624, 16, 8, 328), k)
	var w := Color.WHITE
	draw_rect(Rect2(16, 16, 608, 1), w)
	draw_rect(Rect2(16, 343, 608, 1), w)
	draw_rect(Rect2(16, 16, 1, 328), w)
	draw_rect(Rect2(623, 16, 1, 328), w)


func _continue_placing() -> void:
	for u in GameState.catalog:
		if int(GameState.inventory.get(u.id, 0)) > 0:
			_start_placing(u.id)
			return


func _start_placing(id: String) -> void:
	_stop_placing()
	var u := GameState.get_upgrade(id)
	if u == null or u.scene == null:
		return
	_placing_id = id
	GameState.placing = true
	_ghost = u.scene.instantiate()
	if _ghost is CollisionObject2D:
		_ghost.collision_layer = 0
		_ghost.collision_mask = 0
	_ghost.modulate.a = 0.5
	add_child(_ghost)


func _stop_placing() -> void:
	if _ghost:
		_ghost.queue_free()
		_ghost = null
	_placing_id = ""
	GameState.placing = false


func _process(_delta: float) -> void:
	if _ghost:
		_ghost.position = _snap(get_local_mouse_position())


func _snap(p: Vector2) -> Vector2:
	return (p / GRID).round() * GRID


func _unhandled_input(event: InputEvent) -> void:
	if _ghost == null or GameState.in_menu or not event is InputEventMouseButton or not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		_try_place()
		get_viewport().set_input_as_handled()
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		_stop_placing()
		get_viewport().set_input_as_handled()


func _try_place() -> void:
	var pos := _ghost.position
	if not FIELD.has_point(pos) or _is_occupied(pos):
		return
	GameState.inventory[_placing_id] = int(GameState.inventory.get(_placing_id, 0)) - 1
	GameState.placed.append({"id": _placing_id, "x": pos.x, "y": pos.y})
	_spawn_object(_placing_id, pos)
	Events.inventory_changed.emit()
	if int(GameState.inventory[_placing_id]) <= 0:
		_stop_placing()
		_continue_placing()


func _is_occupied(pos: Vector2) -> bool:
	if pos.distance_to(spawn.position) < GRID * 1.5 or pos.distance_to($Hole.position) < GRID * 1.5:
		return true
	for p in GameState.placed:
		if Vector2(p.x, p.y).distance_to(pos) < 1.0:
			return true
	return false


func _spawn_object(id: String, pos: Vector2) -> void:
	var u := GameState.get_upgrade(id)
	if u == null or u.scene == null:
		return
	var node: Node2D = u.scene.instantiate()
	node.position = pos
	objects.add_child(node)
	
	
func abort_round() -> void:
	ball.respawn()
