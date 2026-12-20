class_name StateMachine
extends Node

# Перетащи сюда начальное состояние (например, Idle) в Инспекторе
@export var initial_state: State

var current_state: State
var states: Dictionary = {}

func _ready() -> void:
	# Ждём полной инициализации родителя (Игрока)
	await owner.ready
	
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.actor = owner
			child.transitioned.connect(_on_child_transition)
			
	if initial_state:
		initial_state.enter()
		current_state = initial_state

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)

func _on_child_transition(new_state_name: String) -> void:
	var new_state: State = states.get(new_state_name.to_lower())
	if not new_state or new_state == current_state:
		return
		
	if current_state:
		current_state.exit()
		
	new_state.enter()
	current_state = new_state
