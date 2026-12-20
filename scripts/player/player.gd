extends CharacterBody2D

@onready var visuals: Node2D = $Visuals

enum State { IDLE, WALK, JUMP, FALL }
var state: State = State.IDLE

var speed: float = 120.0
var jump_velocity: float = -300.0
var direction: float = 0.0

func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_input()
	_update_state()
	move_and_slide()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func _handle_input() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	direction = Input.get_axis("move_left", "move_right")
	if direction != 0:
		velocity.x = direction * speed
		# Разворачиваем весь контейнер Visuals целиком (все слои сразу)
		# В твоем коде спрайт по умолчанию смотрел влево, поэтому сохраняем эту логику:
		visuals.scale.x = -1.0 if direction > 0 else 1.0
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	
	match state:
		State.IDLE: _play_all_layers("idle")
		State.WALK: _play_all_layers("walk")
		State.JUMP: _play_all_layers("jump")
		State.FALL: _play_all_layers("fall")

func _update_state() -> void:
	if not is_on_floor():
		if velocity.y < 0:
			_set_state(State.JUMP)
		else:
			_set_state(State.FALL)
	else:
		if direction != 0:
			_set_state(State.WALK)
		else:
			_set_state(State.IDLE)

# Синхронно запускает анимацию на всех AnimatedSprite2D внутри Visuals
func _play_all_layers(anim_name: String) -> void:
	for child in visuals.get_children():
		if child is AnimatedSprite2D and child.sprite_frames.has_animation(anim_name):
			child.play(anim_name)
