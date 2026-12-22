class_name SkillTrainer
extends Area2D

@onready var prompt_label: Label = $PromptLabel

@export var dialogue_resource: DialogueResource # Сюда перетащи veteran.dialogue
@export var start_title: String = "start"
@export var trainer_name: String = "Ветеран"

var player_in_zone: bool = false
var is_talking: bool = false

func _ready() -> void:
	prompt_label.text = "[E] Поговорить: %s" % trainer_name
	prompt_label.visible = false
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	DialogueManager.dialogue_ended.connect(func(_res): is_talking = false)

func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		player_in_zone = true
		prompt_label.visible = true

func _on_area_exited(area: Area2D) -> void:
	if area is HurtboxComponent:
		player_in_zone = false
		prompt_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if player_in_zone and not is_talking and event.is_action_pressed("interact"):
		if dialogue_resource:
			is_talking = true
			prompt_label.visible = false
			DialogueManager.show_dialogue_balloon(dialogue_resource, start_title)
