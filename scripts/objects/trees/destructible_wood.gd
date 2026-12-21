extends Node2D

@onready var health_component: HealthComponent = $HealthComponent
@onready var sprite: Sprite2D = $Sprite2D

@export var loot_scene: PackedScene # Сюда перетащишь wood_pickup.tscn
@export var drop_count: int = 3

func _ready() -> void:
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_destroyed)

func _on_damaged(_amount: float, _knockback: Vector2) -> void:
	# Белая вспышка и лёгкая тряска при ударе топором/мечом
	sprite.modulate = Color(2.0, 2.0, 2.0)
	var orig_x := sprite.position.x
	sprite.position.x = orig_x + 3.0
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(sprite):
		sprite.modulate = Color.WHITE
		sprite.position.x = orig_x

func _on_destroyed() -> void:
	if loot_scene:
		for i in range(drop_count):
			var drop := loot_scene.instantiate() as Node2D
			# Разбрасываем брёвна чуть в стороны, чтобы не слипались в одну точку
			var offset_x := randf_range(-18.0, 18.0)
			drop.global_position = global_position + Vector2(offset_x, -6.0)
			get_parent().add_child.call_deferred(drop)
			
	queue_free()
