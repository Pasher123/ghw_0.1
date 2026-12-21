class_name BuildingSpot
extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var prompt_label: Label = $PromptLabel

@export var data: BuildingData
var player_in_zone: bool = false

func _ready() -> void:
	prompt_label.visible = false
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	
	# Если здание уже построено ранее (при возвращении в лагерь) — сразу меняем спрайт
	if data and GameManager.built_buildings.get(data.building_id, false):
		_apply_built_visuals()

func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		player_in_zone = true
		_update_prompt()
		prompt_label.visible = true

func _on_area_exited(area: Area2D) -> void:
	if area is HurtboxComponent:
		player_in_zone = false
		prompt_label.visible = false

func _update_prompt() -> void:
	if not data: return
	if GameManager.built_buildings.get(data.building_id, false):
		prompt_label.text = "%s (Построено)" % data.building_name
	else:
		prompt_label.text = "[E] Построить: %s (%d дер.)" % [data.building_name, data.wood_cost]

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_zone or not data:
		return
	if GameManager.built_buildings.get(data.building_id, false):
		return
		
	if event.is_action_pressed("interact"):
		if GameManager.spend_wood(data.wood_cost):
			GameManager.built_buildings[data.building_id] = true
			GameManager.add_social_xp(data.social_xp_reward)
			_apply_built_visuals()
			_update_prompt()
			
			# Сразу усиливаем меч игрока, если он стоит рядом
			var player := get_tree().get_first_node_in_group("player") as Player
			if player:
				player.apply_upgrades()
		else:
			# Мигаем красным, если не хватает дерева
			prompt_label.modulate = Color(1.0, 0.3, 0.3)
			await get_tree().create_timer(0.3).timeout
			if is_instance_valid(prompt_label):
				prompt_label.modulate = Color.WHITE

func _apply_built_visuals() -> void:
	if data.built_texture:
		sprite.texture = data.built_texture
