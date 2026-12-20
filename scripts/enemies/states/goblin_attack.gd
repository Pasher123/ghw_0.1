extends State

var attack_id: int = 0

func enter() -> void:
	_perform_attack()

func exit() -> void:
	var g := actor as Goblin
	attack_id += 1
	g.attack_shape.disabled = true
	g.visuals.modulate = Color.WHITE

func physics_update(delta: float) -> void:
	var g := actor as Goblin
	g.apply_gravity(delta)
	g.velocity.x = move_toward(g.velocity.x, 0, g.stats.run_speed * delta)

func _perform_attack() -> void:
	var g := actor as Goblin
	attack_id += 1
	var current_id: int = attack_id
	
	# 1. Телеграфирование: боевая стойка + красная вспышка 0.4 сек
	g.play_animation("agro_idle")
	g.visuals.modulate = Color(1.8, 0.4, 0.4)

	await get_tree().create_timer(0.4).timeout
	if attack_id != current_id or g.is_hurt:
		transitioned.emit("Chase")
		return
		
	# 2. Сам удар
	g.visuals.modulate = Color.WHITE
	g.play_animation("attack", true)
	await get_tree().create_timer(0.12).timeout
	if attack_id != current_id: return
	g.attack_shape.disabled = false
	
	await get_tree().create_timer(0.15).timeout
	if attack_id != current_id: return
	g.attack_shape.disabled = true
	
	# Небольшая пауза после удара перед следующим действием
	await get_tree().create_timer(0.35).timeout
	if attack_id != current_id: return
	transitioned.emit("Chase")
