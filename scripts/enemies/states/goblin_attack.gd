extends State

var attack_id: int = 0

func enter() -> void:
	var g := actor as Goblin
	g.velocity.x = 0.0 # Мгновенно тормозим, чтобы не пробегать за спину игроку
	_face_target(g)
	_perform_attack()

func exit() -> void:
	var g := actor as Goblin
	attack_id += 1
	g.attack_shape.set_deferred("disabled", true)
	g.visuals.modulate = Color.WHITE

func physics_update(delta: float) -> void:
	var g := actor as Goblin
	g.apply_gravity(delta)
	g.velocity.x = move_toward(g.velocity.x, 0.0, g.stats.run_speed * 4.0 * delta)

func _face_target(g: Goblin) -> void:
	if g.target and is_instance_valid(g.target):
		var dir: float = sign(g.target.global_position.x - g.global_position.x)
		if dir != 0:
			g.update_facing(dir)

func _perform_attack() -> void:
	var g := actor as Goblin
	attack_id += 1
	var current_id: int = attack_id
	
	# 1. Телеграфирование: смотрим на игрока, боевая стойка + красная вспышка
	_face_target(g)
	g.play_animation("agro_idle")
	g.visuals.modulate = Color(1.8, 0.4, 0.4)
	await get_tree().create_timer(0.4).timeout
	if attack_id != current_id or g.is_hurt:
		transitioned.emit("Chase")
		return
		
	# 2. Ещё раз проверяем, с какой стороны игрок перед самым ударом
	_face_target(g)
	g.visuals.modulate = Color.WHITE
	g.play_animation("attack", true)
	await get_tree().create_timer(0.12).timeout
	if attack_id != current_id: return
	g.attack_shape.disabled = false
	
	await get_tree().create_timer(0.15).timeout
	if attack_id != current_id: return
	g.attack_shape.disabled = true
	
	# Пауза перед возвратом в погоню (где он снова проверит дистанцию и повернётся)
	await get_tree().create_timer(0.35).timeout
	if attack_id != current_id: return
	transitioned.emit("Chase")
