class_name Player
extends CharacterBody2D

@onready var visuals: Node2D = $Visuals
@onready var sword_hitbox: HitboxComponent = $Visuals/SwordHitbox
@onready var sword_shape: CollisionShape2D = $Visuals/SwordHitbox/CollisionShape2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var stamina_component: StaminaComponent = $StaminaComponent
@onready var interaction_zone: Area2D = $InteractionZone


# UI (если UI_bar внутри CanvasLayer, добавь CanvasLayer/ в путь)
@onready var hp_bar: TextureProgressBar = $UI_bar/HPBar
@onready var stamina_bar: TextureProgressBar = $UI_bar/StaminaBar
@onready var xp_bar: TextureProgressBar = $UI_bar/XPBar

# Шкала ритм-атаки
@onready var rhythm_bar: Control = $RhythmBar
@onready var rhythm_sweet_spot: ColorRect = $RhythmBar/SweetSpot
@onready var rhythm_cursor: ColorRect = $RhythmBar/Cursor

# --- Единые источники данных ---
@export var stats: CharacterStats
@export var weapon: WeaponData

# --- Только динамическое состояние ---
var current_xp: float = 0.0
var facing_direction: float = 1.0
var has_air_dash: bool = false
var air_dash_used: bool = false
var can_dash: bool = true

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

func _ready() -> void:
	update_facing(1.0) # Разворачиваем персонажа вправо при старте
	sword_shape.disabled = true
	
	# Инициализируем компоненты напрямую из ресурса stats
	health_component.setup(stats)
	stamina_component.setup(stats)
	
	GameManager.resources_changed.connect(_on_global_resources_changed)
	_on_global_resources_changed()

	
	if weapon:
		equip_weapon(weapon)
	apply_upgrades()
		
	health_component.health_changed.connect(func(cur, maximum): _update_bar(hp_bar, cur, maximum))
	stamina_component.stamina_changed.connect(func(cur, maximum): _update_bar(stamina_bar, cur, maximum))
	stamina_component.exhaustion_changed.connect(_on_exhaustion_changed)
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)
	sword_hitbox.hit_landed.connect(_on_sword_hit_landed)
	
		# Восстанавливаем купленные навыки из глобального менеджера
	has_air_dash = GameManager.learned_skills.get("air_dash", false)
	if GameManager.learned_skills.get("wide_slash", false):
		sword_shape.scale.x = 1.35
		
	# Если пришли через портал — переносим игрока в нужную точку спавна
	if GameManager.target_spawn_name != "":
		var spawn_node := get_tree().current_scene.find_child(GameManager.target_spawn_name, true, false) as Node2D
		if spawn_node:
			global_position = spawn_node.global_position
		GameManager.target_spawn_name = ""
	
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func apply_upgrades() -> void:
	# 1. Базовые значения от оружия
	var total_damage: float = weapon.damage if weapon else 15.0
	
	# 2. Бонус от построенного Точильного камня (+5 урона)
	if GameManager.built_buildings.get("grindstone", false):
		total_damage += 5.0
		
	sword_hitbox.damage = total_damage
	
	# 3. Навыки от учителей
	has_air_dash = GameManager.learned_skills.get("air_dash", false)
	if GameManager.learned_skills.get("wide_slash", false):
		sword_shape.scale.x = 1.35

func _physics_process(delta: float) -> void:
	coyote_timer = 0.12 if is_on_floor() else coyote_timer - delta
	if is_on_floor():
		air_dash_used = false
		
	jump_buffer_timer = 0.10 if Input.is_action_just_pressed("jump") else jump_buffer_timer - delta
	move_and_slide()

func equip_weapon(new_weapon: WeaponData) -> void:
	weapon = new_weapon
	sword_hitbox.damage = weapon.damage
	sword_hitbox.knockback_force = weapon.knockback_force
	rhythm_sweet_spot.size.x = weapon.rhythm_zone_width
	if weapon.sprite_frames and visuals.has_node("Weapon"):
		visuals.get_node("Weapon").sprite_frames = weapon.sprite_frames

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * (1.3 if velocity.y > 0 else 1.0) * delta

func update_facing(dir: float) -> void:
	if dir != 0:
		facing_direction = sign(dir)
		visuals.scale.x = -1.0 if dir > 0 else 1.0

func play_animation(anim_name: String, restart: bool = false) -> void:
	if health_component.is_dead and anim_name != "death":
		return
	for child in visuals.get_children():
		if child is AnimatedSprite2D and child.sprite_frames.has_animation(anim_name):
			if restart: child.stop()
			child.play(anim_name)

func get_animation_duration(anim_name: String) -> float:
	for child in visuals.get_children():
		if child is AnimatedSprite2D and child.sprite_frames.has_animation(anim_name):
			var fps: float = child.sprite_frames.get_animation_speed(anim_name)
			if fps > 0: return child.sprite_frames.get_frame_count(anim_name) / fps
	return 0.4

func try_start_dash() -> bool:
	if not can_dash: return false
	if is_on_floor() and stamina_component.spend(stats.dash_stamina_cost):
		return true
	if has_air_dash and not air_dash_used and stamina_component.spend(stats.dash_stamina_cost):
		air_dash_used = true
		return true
	return false

func start_dash_cooldown() -> void:
	can_dash = false
	await get_tree().create_timer(stats.dash_cooldown).timeout
	can_dash = true

func _update_bar(bar: TextureProgressBar, cur: float, maximum: float) -> void:
	if bar:
		bar.max_value = maximum
		bar.value = cur

func _on_exhaustion_changed(exhausted: bool) -> void:
	if stamina_bar:
		stamina_bar.modulate = Color(1.0, 0.3, 0.3) if exhausted else Color.WHITE

func _on_sword_hit_landed(_hurtbox: HurtboxComponent) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(0.04, true, false, true).timeout
	Engine.time_scale = 1.0

func _on_damaged(_amount: float, knockback: Vector2) -> void:
	velocity = knockback
	visuals.modulate = Color(1.5, 0.5, 0.5)
	await get_tree().create_timer(0.15).timeout
	visuals.modulate = Color.WHITE

func _on_died() -> void:
	$StateMachine.queue_free()
	# Выключаем машину состояний, чтобы кнопки больше не меняли анимацию
	#$StateMachine.process_mode = Node.PROCESS_MODE_DISABLED
	set_physics_process(false)
	velocity = Vector2.ZERO
	
	play_animation("death", true)
	
	# Ждём конца анимации смерти и закрываем игру (для текущего этапа прототипа)
	var body_sprite := visuals.get_node_or_null("Body") as AnimatedSprite2D
	if body_sprite and body_sprite.sprite_frames.has_animation("death"):
		await body_sprite.animation_finished
		
	await get_tree().create_timer(0.5).timeout
	get_tree().quit()

func _on_global_resources_changed() -> void:
	if xp_bar:
		xp_bar.value = GameManager.combat_xp

func _on_dialogue_started(_resource: DialogueResource) -> void:
	$StateMachine.process_mode = Node.PROCESS_MODE_DISABLED
	velocity.x = 0.0
	play_animation("idle")

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	$StateMachine.process_mode = Node.PROCESS_MODE_INHERIT
	apply_upgrades() # Сразу применяем навыки, которые игрок выучил в разговоре

func _unhandled_input(event: InputEvent) -> void:
	# Если нажали E и мы не в бою/диалоге (StateMachine активна)
	if event.is_action_pressed("interact") and $StateMachine.process_mode != Node.PROCESS_MODE_DISABLED:
		for area in interaction_zone.get_overlapping_areas():
			if area is DialogueActionable2D:
				area.action()
				get_viewport().set_input_as_handled()
				break
