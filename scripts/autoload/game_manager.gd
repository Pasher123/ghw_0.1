extends Node

# Сигналы для мгновенного обновления счётчиков на экране
signal resources_changed
# Имя точки (Marker2D), на которой должен появиться игрок при загрузке сцены
var target_spawn_name: String = ""


# --- Ресурсы и прогресс игрока ---
var wood: int = 0
var combat_xp: int = 0
var social_xp: int = 0

# --- Прогресс лагеря и навыков ---
var built_buildings: Dictionary = {} # Например: {"forge": true}
var learned_skills: Dictionary = {}  # Например: {"air_dash": true}

func add_wood(amount: int) -> void:
	wood += amount
	resources_changed.emit()

func spend_wood(amount: int) -> bool:
	if wood < amount:
		return false
	wood -= amount
	resources_changed.emit()
	return true

func add_combat_xp(amount: int) -> void:
	combat_xp += amount
	resources_changed.emit()

func add_social_xp(amount: int) -> void:
	social_xp += amount
	resources_changed.emit()
