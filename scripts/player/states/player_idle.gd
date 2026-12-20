extends State

func enter() -> void:
	var p := actor as Player
	p.play_animation("idle")

func physics_update(delta: float) -> void:
	var p := actor as Player
	p.apply_gravity(delta)
	p.velocity.x = move_toward(p.velocity.x, 0, p.stats.walk_speed)
	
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
		return
	if Input.get_axis("move_left", "move_right") != 0:
		transitioned.emit("Move")
