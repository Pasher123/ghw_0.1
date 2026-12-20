extends Resource
class_name CharacterStats

@export_group("Health & Stamina")
@export var max_hp: float = 100.0
@export var max_stamina: float = 100.0
@export var stamina_regen: float = 35.0

@export_group("Movement")
@export var walk_speed: float = 120.0
@export var run_speed: float = 200.0
@export var jump_velocity: float = -320.0
@export var dash_speed: float = 380.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.6
@export var dash_stamina_cost: float = 18.0
