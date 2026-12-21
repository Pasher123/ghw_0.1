class_name LevelPortal
extends Area2D

@onready var prompt_label: Label = $PromptLabel

# Путь к целевой сцене, куда ведёт этот переход (выбирается в Инспекторе)
@export_file("*.tscn") var target_scene_path: String
@export var target_spawn_name: String = "" # Имя Marker2D в целевой сцене
@export var prompt_text: String = "[E] Перейти"

var player_in_zone: bool = false

func _ready() -> void:
	prompt_label.text = prompt_text
	prompt_label.visible = false
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		player_in_zone = true
		prompt_label.visible = true

func _on_area_exited(area: Area2D) -> void:
	if area is HurtboxComponent:
		player_in_zone = false
		prompt_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if player_in_zone and event.is_action_pressed("interact"):
		if target_scene_path != "":
			# Запоминаем, у какой точки спавна поставить игрока после загрузки
			GameManager.target_spawn_name = target_spawn_name
			get_tree().change_scene_to_file.call_deferred(target_scene_path)
