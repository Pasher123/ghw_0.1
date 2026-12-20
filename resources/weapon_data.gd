extends Resource
class_name WeaponData

@export var weapon_name: String = "Меч"
@export var damage: float = 15.0
@export var stamina_cost: float = 22.0
@export var knockback_force: float = 150.0
@export var rhythm_zone_width: float = 10.0 # Ширина зелёной зоны на полоске ритма
@export var sprite_frames: SpriteFrames # Сюда можно сразу класть анимации нового меча!
