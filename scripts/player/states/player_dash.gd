extends State

var dash_timer: float = 0.0

func enter() -> void:
	var p := actor as Player
	dash_timer = p.stats.dash_duration
	p.play_animation("run")
	p.visuals.scale.y = 0.85
	p.visuals.modulate.a = 0.6
	p.start_dash_cooldown()

func exit() -> void:
	var p := actor as Player
	p.visuals.scale.y = 1.0
	p.visuals.modulate.a = 1.0

func physics_update(delta: float) -> void:
	var p := actor as Player
	p.velocity.x = p.facing_direction * p.stats.dash_speed
	p.velocity.y = 0.0
	
	dash_timer -= delta
	if dash_timer <= 0:
		transitioned.emit("Idle" if p.is_on_floor() else "Air")
