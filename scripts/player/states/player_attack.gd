extends State

var attack_id: int = 0
var rhythm_progress: float = 0.0
var duration: float = 0.4
var combo_failed: bool = false

func enter() -> void:
	#_perform_swing(false)
	var p := actor as Player
	p.rhythm_bar.visible = false # Временно скрываем шкалу комбо
	
	# Запускаем анимацию удара из AnimationPlayer
	var anim_player := p.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim_player and anim_player.has_animation("attack"):
		anim_player.play("attack")
		await anim_player.animation_finished
	else:
		# Запасной вариант, если AnimationPlayer ещё не настроен
		p.play_animation("attack", true)
		await get_tree().create_timer(0.4).timeout
		
	transitioned.emit("Idle" if p.is_on_floor() else "Air")

func exit() -> void:
	#var p := actor as Player
	#attack_id += 1 # Отменяем все активные таймеры при выходе из атаки
	#p.sword_shape.disabled = true
	#p.sword_hitbox.damage = p.weapon.damage
	#p.visuals.modulate = Color.WHITE
	#p.rhythm_bar.visible = false
	var p := actor as Player
	p.sword_shape.set_deferred("disabled", true)

func physics_update(delta: float) -> void:
	var p := actor as Player
	p.apply_gravity(delta)
	if p.is_on_floor():
		p.velocity.x = move_toward(p.velocity.x, 0, p.stats.walk_speed * 2.0 * delta)
		
	#if p.rhythm_bar.visible:
	#	rhythm_progress += delta / duration
	#	var max_x: float = p.rhythm_bar.size.x - p.rhythm_cursor.size.x
	#	p.rhythm_cursor.position.x = clamp(rhythm_progress * max_x, 0.0, max_x)

#func handle_input(event: InputEvent) -> void:
#	var p := actor as Player
#	if event.is_action_pressed("attack"):
#		if not combo_failed and _is_cursor_in_green_zone(p):
#			if p.stamina_component.spend(p.weapon.stamina_cost * 0.5):
#				_perform_swing(true)
#		else:
#			combo_failed = true
#			p.rhythm_bar.modulate = Color(0.4, 0.4, 0.4, 0.7)

#func _is_cursor_in_green_zone(p: Player) -> bool:
#	var center: float = p.rhythm_cursor.position.x + (p.rhythm_cursor.size.x * 0.5)
#	var start: float = p.rhythm_sweet_spot.position.x
#	var end: float = start + p.rhythm_sweet_spot.size.x
#	return center >= start and center <= end

#func _perform_swing(is_combo: bool) -> void:
#	var p := actor as Player
#	attack_id += 1
#	var current_id: int = attack_id
#	
#	combo_failed = false
#	rhythm_progress = 0.0
#	duration = p.get_animation_duration("attack")
#	
#	p.play_animation("attack", true)
#	p.sword_hitbox.damage = p.weapon.damage * (1.3 if is_combo else 1.0)
#	if is_combo:
#		p.velocity.x = p.facing_direction * 70.0 # Лёгкий подшаг при ритм-ударе
#	
#	# Сброс полоски ритма
#	p.rhythm_cursor.position.x = 0.0
#	p.rhythm_bar.modulate = Color.WHITE
#	p.rhythm_bar.visible = true
#	
#	# Включаем и выключаем хитбокс по третям анимации
#	await get_tree().create_timer(duration * 0.33).timeout
#	if attack_id != current_id: return
#	p.sword_shape.disabled = false
#	
#	await get_tree().create_timer(duration * 0.33).timeout
#	if attack_id != current_id: return
#	p.sword_shape.disabled = true
#	
#	# Ждём доигрывания оставшихся кадров
#	await get_tree().create_timer(duration * 0.34).timeout
#	if attack_id != current_id: return
#	transitioned.emit("Idle" if p.is_on_floor() else "Air")
