extends Area2D
class_name HitboxComponent


# Сигнал сработает, когда этот хитбокс успешно кого-то ударит (удобно для Hitstop и звуков)
signal hit_landed(hurtbox: HurtboxComponent)

@export var damage: float = 15.0
@export var knockback_force: float = 150.0

# Помогает определить, в какую сторону отбрасывать цель
func get_knockback_direction(target_position: Vector2) -> Vector2:
	var dir_x: float = sign(target_position.x - global_position.x)
	if dir_x == 0:
		dir_x = 1.0
	return Vector2(dir_x, -0.25).normalized()
