extends State

func physics_update(delta: float) -> void:
	var p := actor as Player
	p.apply_gravity(delta)
	
	var dir: float = Input.get_axis("move_left", "move_right")
	if dir == 0:
		transitioned.emit("Idle")
		return
		
	var is_running: bool = Input.is_action_pressed("run")
	var speed: float = p.stats.run_speed if is_running else p.stats.walk_speed
	p.velocity.x = dir * speed
	p.update_facing(dir)
	p.play_animation("run" if is_running else "walk")
	
	if not p.is_on_floor():
		transitioned.emit("Air")
		return
	if p.jump_buffer_timer > 0 and p.coyote_timer > 0:
		p.velocity.y = p.stats.jump_velocity
		p.jump_buffer_timer = 0.0
		p.coyote_timer = 0.0
		transitioned.emit("Air")
		return
	if Input.is_action_just_pressed("dash") and p.try_start_dash():
		transitioned.emit("Dash")
		return
	if Input.is_action_just_pressed("attack") and p.stamina_component.spend(p.weapon.stamina_cost):
		transitioned.emit("Attack")
