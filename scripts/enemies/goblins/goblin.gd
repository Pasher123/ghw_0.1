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
	attack_shape.disabled = true
	health_component.setup(stats)
	
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)
	detection_zone.area_entered.connect(_on_player_detected)
	detection_zone.area_exited.connect(_on_player_lost)

func _physics_process(_delta: float) -> void:
	move_and_slide()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func update_facing(dir: float) -> void:
	if dir != 0:
		facing_direction = sign(dir)
		# Спрайт по умолчанию смотрит влево: если идём вправо (dir > 0), ставим -1.0
		visuals.scale.x = -1.0 if dir > 0 else 1.0


func play_animation(anim_name: String, restart: bool = false) -> void:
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
	is_hurt = true
	velocity = knockback
	# Белая вспышка при попадании мечом
	visuals.modulate = Color(2.5, 2.5, 2.5)
	await get_tree().create_timer(0.12).timeout
	visuals.modulate = Color.WHITE
	is_hurt = false

func _on_died() -> void:
	# Используем set_deferred для обоих шейпов, чтобы убрать красную ошибку
	attack_shape.set_deferred("disabled", true)
	$HurtboxComponent/CollisionShape2D.set_deferred("disabled", true)
	
	# Выключаем коллизию тела гоблина, чтобы игрок мог пройти сквозь труп
	$CollisionShape2D.set_deferred("disabled", true)
	
	play_animation("death")
	set_physics_process(false)
	$StateMachine.process_mode = Node.PROCESS_MODE_DISABLED
	
	if target and "current_xp" in target:
		target.current_xp += xp_reward
		
	# Ждём, пока анимация death реально доиграет до конца
	var body_sprite := visuals.get_node_or_null("Body") as AnimatedSprite2D
	if body_sprite and body_sprite.sprite_frames.has_animation("death"):
		await body_sprite.animation_finished
		
	await get_tree().create_timer(0.4).timeout
	queue_free()
