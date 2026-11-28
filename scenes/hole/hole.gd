extends Area2D


const MIN_ROUTE := 0.1 
const MULTIPLIER = 10
const PULL_RADIUS = 90  
var _ball: Ball
func _physics_process(_delta: float) -> void:
	scale = Vector2(GameState.stat("size"), GameState.stat("size"))
	if _ball == null: 
		_ball = get_tree().get_first_node_in_group("ball") as Ball
	_pull_ball()
	for body in get_overlapping_bodies():
		if body is Ball and not body.goal_locked and body.linear_velocity.length() < GameState.stat("capture_speed"):
			_score(body)
	


func _score(ball: Ball) -> void:
	var shots := maxi(ball.shots_in_round, 1)
	var ref_len := maxf(ball.spawn_pos.distance_to(global_position), 1.0)
	var route := maxf(ball.shot_distance / ref_len, MIN_ROUTE)
	var reward := RewardCalculator.compute(GameState.stat("reward")*10, ball.multiplier,
		ball.shot_distance, ball.spawn_pos.distance_to(global_position),
		ball.shots_in_round, GameState.config.min_route)
	GameState.last_goal = {"reward": reward, "distance": ball.shot_distance, "shots": shots}
	GameState.add_score(reward)
	Events.goal_scored.emit(reward)
	ball.respawn()



func _draw() -> void:
	Shapes.disc(self, Vector2(0, 1), 8.0, Color.BLACK, Color.BLACK)
	
	
func _pull_ball() -> void:
	var strength := GameState.stat("gravity")
	if strength <= 0.0 or _ball == null or _ball.goal_locked:
		return  
	var to_hole := global_position - _ball.global_position
	var dist := to_hole.length()
	if dist >= PULL_RADIUS or dist < 1.0:
		return
	var falloff := 1.0 - dist / PULL_RADIUS 
	_ball.apply_central_force(to_hole / dist * strength * falloff)
