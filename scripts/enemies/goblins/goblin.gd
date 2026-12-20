class_name Goblin
extends CharacterBody2D

@onready var visuals: Node2D = $Visuals
@onready var attack_hitbox: HitboxComponent = $Visuals/AttackHitbox
@onready var attack_shape: CollisionShape2D = $Visuals/AttackHitbox/CollisionShape2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var detection_zone: Area2D = $DetectionZone
@onready var ledge_check: RayCast2D = $Visuals/LedgeCheck

@export var stats: CharacterStats
@export var attack_range: float = 28.0 # Дистанция, с которой гоблин начинает замах
@export var xp_reward: float = 15.0

var target: Node2D = null
var facing_direction: float = 1.0
var is_hurt: bool = false

func _ready() -> void:
	visuals.z_index = randi_range(-2, 2)
	attack_shape.disabled = true
	health_component.setup(stats)
	
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)
	detection_zone.area_entered.connect(_on_player_detected)
	detection_zone.area_exited.connect(_on_player_lost)

func _physics_process(delta: float) -> void:
	_apply_separation(delta)
	move_and_slide()

func _apply_separation(delta: float) -> void:
	if not is_on_floor():
		return
	var separation_radius: float = 16.0 # Минимальная дистанция между центрами гоблинов
	var push_strength: float = 180.0
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == self or not is_instance_valid(enemy):
			continue
		var diff_x: float = global_position.x - enemy.global_position.x
		var dist_y: float = abs(global_position.y - enemy.global_position.y)
		
		if abs(diff_x) < separation_radius and dist_y < 20.0:
			var push_dir: float = sign(diff_x) if diff_x != 0 else (-1.0 if get_instance_id() % 2 == 0 else 1.0)
			velocity.x += push_dir * push_strength * delta

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func update_facing(dir: float) -> void:
	if dir != 0:
		facing_direction = sign(dir)
		# Спрайт по умолчанию смотрит влево: если идём вправо (dir > 0), ставим -1.0
		visuals.scale.x = -1.0 if dir > 0 else 1.0


func play_animation(anim_name: String, restart: bool = false) -> void:
	# Жёсткий замок: мёртвый гоблин не может проигрывать никакую анимацию, кроме death
	if health_component.is_dead and anim_name != "death":
		return
	for child in visuals.get_children():
		if child is AnimatedSprite2D and child.sprite_frames.has_animation(anim_name):
			if restart: child.stop()
			child.play(anim_name)

func _on_player_detected(area: Area2D) -> void:
	# DetectionZone настроена только на слой PlayerHurtbox, поэтому owner — это Игрок
	target = area.owner

func _on_player_lost(area: Area2D) -> void:
	if area.owner == target:
		target = null

func _on_damaged(_amount: float, knockback: Vector2) -> void:
	if health_component.is_dead:
		return
	is_hurt = true
	velocity = knockback
	visuals.modulate = Color(2.5, 2.5, 2.5)
	await get_tree().create_timer(0.12).timeout
	if not health_component.is_dead:
		visuals.modulate = Color.WHITE
		is_hurt = false

func _on_died() -> void:
	# 1. Мгновенно убираем все состояния из памяти, чтобы ни один скрипт больше не сработал
	$StateMachine.queue_free()
	
	# 2. Отключаем все зоны и коллизии
	$HurtboxComponent.set_deferred("monitoring", false)
	$HurtboxComponent.set_deferred("monitorable", false)
	attack_shape.set_deferred("disabled", true)
	$CollisionShape2D.set_deferred("disabled", true)
	
	set_physics_process(false)
	velocity = Vector2.ZERO
	visuals.modulate = Color.WHITE
	
	# 3. Запускаем смерть (замок в play_animation не даст её перебить)
	play_animation("death", true)
	
	if target and "current_xp" in target:
		target.current_xp += xp_reward
		
	# 4. Находим первый AnimatedSprite2D внутри Visuals (независимо от его имени)
	var sprite: AnimatedSprite2D = null
	for child in visuals.get_children():
		if child is AnimatedSprite2D:
			sprite = child
			break
			
	if sprite and sprite.sprite_frames.has_animation("death"):
		await sprite.animation_finished
	else:
		await get_tree().create_timer(0.6).timeout
		
	await get_tree().create_timer(0.3).timeout
	queue_free()
