extends State

var patrol_dir: float = -1.0
var turn_cooldown: float = 0.0
var state_timer: float = 0.0
var is_waiting: bool = false

func enter() -> void:
	_pick_new_action()

func _pick_new_action() -> void:
	var g := actor as Goblin
	is_waiting = randf() < 0.45 # 45% шанс постоять на месте, 55% пойти
	
	if is_waiting:
		state_timer = randf_range(1.0, 2.5)
		g.play_animation("calm_idle")
	else:
		state_timer = randf_range(1.5, 3.5)
		patrol_dir = -1.0 if randf() < 0.5 else 1.0
		g.play_animation("run")

func physics_update(delta: float) -> void:
	var g := actor as Goblin
	g.apply_gravity(delta)
	if g.is_hurt: return
	
	if g.target:
		transitioned.emit("Chase")
		return
		
	if turn_cooldown > 0.0:
		turn_cooldown -= delta
		
	state_timer -= delta
	if state_timer <= 0.0:
		_pick_new_action()
		return
		
	if is_waiting:
		g.velocity.x = move_toward(g.velocity.x, 0, g.stats.walk_speed)
	else:
		# Разворот у стены или края платформы
		if turn_cooldown <= 0.0 and (g.is_on_wall() or (g.is_on_floor() and not g.ledge_check.is_colliding())):
			patrol_dir *= -1.0
			turn_cooldown = 0.35
			
		g.update_facing(patrol_dir)
		g.velocity.x = patrol_dir * g.stats.walk_speed
