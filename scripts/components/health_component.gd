class_name HealthComponent
extends Node

# Сигналы, на которые будут подписываться UI (полоска HP) и сам персонаж (анимация смерти)
signal health_changed(current_hp: float, max_hp: float)
signal damaged(amount: float, knockback_direction: Vector2)
signal died

@export var max_hp: float = 100.0
var current_hp: float
var is_dead: bool = false

func _ready() -> void:
	current_hp = max_hp
	health_changed.emit.call_deferred(current_hp, max_hp)


func setup(stats: CharacterStats) -> void:
	if not stats:
		return
	max_hp = stats.max_hp
	current_hp = max_hp
	health_changed.emit.call_deferred(current_hp, max_hp)

func take_damage(amount: float, knockback_dir: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
		
	
	current_hp = clamp(current_hp - amount, 0.0, max_hp)
	health_changed.emit(current_hp, max_hp)
	damaged.emit(amount, knockback_dir)
	
	if current_hp <= 0.0:
		is_dead = true
		died.emit()


func heal(amount: float) -> void:
	if is_dead:
		return
		
	current_hp = clamp(current_hp + amount, 0.0, max_hp)
	health_changed.emit(current_hp, max_hp)
