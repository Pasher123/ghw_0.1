extends CharacterBody2D

@onready var visuals: Node2D = $Visuals

enum State { IDLE, WALK, RUN, JUMP, FALL, DASH }
var state: State = State.IDLE

# --- Настройки движения ---
@export var walk_speed: float = 120.0
@export var run_speed: float = 200.0
@export var jump_velocity: float = -320.0
@export var dash_speed: float = 380.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.6

# --- Таймеры для отзывчивого платформинга ---
var coyote_timer: float = 0.0
const COYOTE_TIME: float = 0.12

var jump_buffer_timer: float = 0.0
const JUMP_BUFFER_TIME: float = 0.10

# --- Переменные состояния ---
var is_dashing: bool = false
var can_dash: bool = true
var has_air_dash: bool = false # Учитель переключит на true после обучения
var air_dash_used: bool = false # Чтобы в воздухе можно было сделать только 1 рывок до приземления

var is_running: bool = false
var dash_direction: float = 1.0
var direction: float = 0.0

func _physics_process(delta: float) -> void:
	_update_timers(delta)
	
	if is_dashing:
		velocity.x = dash_direction * dash_speed
		velocity.y = 0.0
	else:
		_apply_gravity(delta)
		_handle_input()
		
	_update_state()
	move_and_slide()

func _update_timers(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		air_dash_used = false # Коснулись земли — снова можно делать рывок в воздухе
	else:
		coyote_timer -= delta
		
	if jump_buffer_timer > 0:
		jump_buffer_timer -= delta

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		var gravity_mult := 1.3 if velocity.y > 0 else 1.0
		velocity += get_gravity() * gravity_mult * delta

func _handle_input() -> void:
	direction = Input.get_axis("move_left", "move_right")
	# Проверяем, зажата ли кнопка бега при движении
	is_running = Input.is_action_pressed("run") and direction != 0
	
	var current_speed := run_speed if is_running else walk_speed
	
	if direction != 0:
		dash_direction = sign(direction)
		visuals.scale.x = -1.0 if direction > 0 else 1.0
		velocity.x = direction * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, walk_speed)

	# Буферизация прыжка
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME

	# Выполнение прыжка
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	# Переменная высота прыжка
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.5

	# Запуск рывка (на Alt)
	if Input.is_action_just_pressed("dash") and can_dash:
		if is_on_floor():
			_start_dash()
		elif has_air_dash and not air_dash_used:
			air_dash_used = true
			_start_dash()


func _start_dash() -> void:
	is_dashing = true
	can_dash = false
	_set_state(State.DASH)
	
	visuals.scale.y = 0.85
	visuals.modulate.a = 0.6
	await get_tree().create_timer(dash_duration).timeout
	is_dashing = false
	
	visuals.scale.y = 1.0
	visuals.modulate.a = 1.0
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true

func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	
	match state:
		State.IDLE: _play_all_layers("idle")
		State.WALK: _play_all_layers("walk")
		State.RUN: _play_all_layers("run")
		State.JUMP: _play_all_layers("jump")
		State.FALL: _play_all_layers("fall")
		State.DASH: _play_all_layers("run")

func _update_state() -> void:
	if is_dashing:
		return
	if not is_on_floor():
		if velocity.y < 0:
			_set_state(State.JUMP)
		else:
			_set_state(State.FALL)
	else:
		if direction != 0:
			if is_running:
				_set_state(State.RUN)
			else:
				_set_state(State.WALK)
		else:
			_set_state(State.IDLE)

func _play_all_layers(anim_name: String) -> void:
	for child in visuals.get_children():
		if child is AnimatedSprite2D and child.sprite_frames.has_animation(anim_name):
			child.play(anim_name)
