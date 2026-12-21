class_name WoodPickup
extends Area2D

@export var amount: int = 1
var float_offset: float = 0.0
var ground_y: float = 0.0
var is_landed: bool = false
var velocity_y: float = -120.0 # Небольшой подскок вверх при выпадении

func _ready() -> void:
	float_offset = randf() * TAU
	area_entered.connect(_on_picked_up)

func _physics_process(delta: float) -> void:
	if not is_landed:
		# Падаем вниз с гравитацией
		velocity_y += 500.0 * delta
		position.y += velocity_y * delta
		
		# Проверяем, коснулись ли земли (луч вниз на 8 пикселей)
		var space_state := get_world_2d().direct_space_state
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(0, 8), 1) # 1 = слой World
		var result := space_state.intersect_ray(query)
		
		if result and velocity_y > 0:
			global_position.y = result.position.y - 6.0
			ground_y = position.y
			is_landed = true
	else:
		# Когда упали на землю — плавно покачиваемся
		float_offset += delta * 4.0
		position.y = ground_y + sin(float_offset) * 2.0

func _on_picked_up(area: Area2D) -> void:
	if area is HurtboxComponent:
		GameManager.add_wood(amount)
		queue_free()
