extends State

func enter() -> void:
	var g := actor as Goblin
	g.play_animation("run")

func physics_update(delta: float) -> void:
	var g := actor as Goblin
	g.apply_gravity(delta)
	if g.is_hurt: return
	
	if not g.target:
		transitioned.emit("Patrol")
		return
		
	var dist_x: float = g.target.global_position.x - g.global_position.x
	var dist_y: float = abs(g.target.global_position.y - g.global_position.y)
	
	# Если подошёл на дистанцию удара — атакуем
	if abs(dist_x) <= g.attack_range and dist_y < 30.0:
		transitioned.emit("Attack")
		return
		
	var dir: float = sign(dist_x)
	g.update_facing(dir)
	
	# Останавливаемся на краю обрыва, если игрок перепрыгнул
	if g.is_on_floor() and not g.ledge_check.is_colliding():
		g.velocity.x = 0.0
		g.play_animation("agro_idle")
	else:
		g.velocity.x = dir * g.stats.run_speed
		g.play_animation("run")
