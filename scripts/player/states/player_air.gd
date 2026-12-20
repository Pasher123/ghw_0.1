extends State

func physics_update(delta: float) -> void:
	var p := actor as Player
	p.apply_gravity(delta)
	
	var dir: float = Input.get_axis("move_left", "move_right")
	if dir != 0:
		p.velocity.x = dir * p.stats.walk_speed
		p.update_facing(dir)
	else:
		p.velocity.x = move_toward(p.velocity.x, 0, p.stats.walk_speed)
		
	# Поддержка Coyote Time (прыжок сразу после схода с края)
	if p.jump_buffer_timer > 0 and p.coyote_timer > 0:
		p.velocity.y = p.stats.jump_velocity
		p.jump_buffer_timer = 0.0
		p.coyote_timer = 0.0
		
	# Переменная высота прыжка
	if Input.is_action_just_released("jump") and p.velocity.y < 0:
		p.velocity.y *= 0.5
		
	p.play_animation("jump" if p.velocity.y < 0 else "fall")
	
	if Input.is_action_just_pressed("dash") and p.try_start_dash():
		transitioned.emit("Dash")
		return
	if Input.is_action_just_pressed("attack") and p.stamina_component.spend(p.weapon.stamina_cost):
		transitioned.emit("Attack")
		return
	if p.is_on_floor():
		transitioned.emit("Idle" if dir == 0 else "Move")
