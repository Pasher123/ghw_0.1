class_name BuildingData
extends Resource

@export var building_id: String = "bonefire" # Уникальный ключ для GameManager
@export var building_name: String = "Костер"
@export var wood_cost: int = 5
@export var social_xp_reward: int = 20 # За развитие лагеря растёт авторитет героя!
#@export var bonus_damage: float = 5.0   # Постоянный бонус к урону после постройки
@export var built_texture: Texture2D    # Спрайт готовой постройки
