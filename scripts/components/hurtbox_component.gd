extends Area2D
class_name HurtboxComponent


# Перетащи сюда узел HealthComponent этого же персонажа в Инспекторе
@export var health_component: HealthComponent

# Неуязвимость после получения удара (чтобы толпа не убила за 0.01 сек)
@export var invincibility_duration: float = 0.0
var is_invincible: bool = false

func _ready() -> void:
	# Подписываемся на вход других Area2D (хитбоксов) в эту зону
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if is_invincible or not health_component or health_component.is_dead:
		return

		
	# Проверяем, что в нас вошёл именно HitboxComponent
	if area is HitboxComponent:
		var hitbox := area as HitboxComponent
		var knockback_dir := hitbox.get_knockback_direction(global_position)
		
		# Передаём урон в компонент здоровья и сообщаем хитбоксу, что удар прошёл
		health_component.take_damage(hitbox.damage, knockback_dir * hitbox.knockback_force)
		hitbox.hit_landed.emit(self)
		
		if invincibility_duration > 0.0:
			_start_invincibility()

func _start_invincibility() -> void:
	is_invincible = true
	await get_tree().create_timer(invincibility_duration).timeout
	is_invincible = false
