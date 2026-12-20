extends CharacterBody2D

@onready var visuals: Node2D = $Visuals
@onready var sword_hitbox: Area2D = $Visuals/SwordHitbox
@onready var sword_shape: CollisionShape2D = $Visuals/SwordHitbox/CollisionShape2D

# Ссылки на полоски интерфейса 
@onready var hp_bar: TextureProgressBar = $UI_bar/HPBar
@onready var stamina_bar: TextureProgressBar = $UI_bar/StaminaBar
@onready var xp_bar: TextureProgressBar = $UI_bar/XPBar

# Ссылки на ритм-бар 
@onready var rhythm_bar: Control = $RhythmBar
@onready var rhythm_sweet_spot: ColorRect = $RhythmBar/SweetSpot
@onready var rhythm_cursor: ColorRect = $RhythmBar/Cursor



enum State { IDLE, WALK, RUN, JUMP, FALL, DASH, ATTACK }
var state: State = State.IDLE

# --- Настройки движения ---
@export var walk_speed: float = 120.0
@export var run_speed: float = 200.0
@export var jump_velocity: float = -320.0
@export var dash_speed: float = 380.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.6

# --- Настройки стамины и характеристик ---
@export var max_hp: float = 100.0
@export var max_stamina: float = 100.0
@export var stamina_regen: float = 35.0
@export var attack_stamina_cost: float = 22.0
@export var dash_stamina_cost: float = 18.0
@export var base_damage: float = 15.0

var current_hp: float
var current_stamina: float
var current_xp: float = 0.0
var stamina_regen_timer: float = 0.0
var is_exhausted: bool = false

# --- Настройки атаки и шкалы ритм-тайминга ---
var is_attacking: bool = false
var is_combo_hit: bool = false
var combo_failed: bool = false
var attack_id: int = 0
var rhythm_progress: float = 0.0 # Прогресс бегунка от 0.0 до 1.0
var current_attack_duration: float = 0.4


# --- Таймеры платформинга ---
var coyote_timer: float = 0.0
const COYOTE_TIME: float = 0.12
var jump_buffer_timer: float = 0.0
const JUMP_BUFFER_TIME: float = 0.10

# --- Переменные состояния ---
var is_dashing: bool = false
var can_dash: bool = true
var has_air_dash: bool = false # Учитель переключит на true после обучения
var air_dash_used: bool = false # 1 рывок в воздухе до приземления
var is_running: bool = false
var dash_direction: float = 1.0
var direction: float = 0.0

func _ready() -> void:
	current_hp = max_hp
	current_stamina = max_stamina
	sword_shape.disabled = true
	
	sword_hitbox.body_entered.connect(_on_sword_hit)
	
	# Подписываемся на завершение анимации у первого слоя (Body)
	for child in visuals.get_children():
		if child is AnimatedSprite2D:
			child.animation_finished.connect(_on_animation_finished)
			break
			
	_update_ui()

func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_handle_stamina(delta)
	
	if is_dashing:
		velocity.x = dash_direction * dash_speed
		velocity.y = 0.0
	elif is_attacking:
		_apply_gravity(delta)
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0, walk_speed * 2.0 * delta)
		_update_rhythm_bar(delta)

	else:
		_apply_gravity(delta)
		_handle_input()
		
	_update_state()
	move_and_slide()
	_update_ui()

func _update_timers(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		air_dash_used = false
	else:
		coyote_timer -= delta
		
	if jump_buffer_timer > 0:
		jump_buffer_timer -= delta

func _handle_stamina(delta: float) -> void:
	if stamina_regen_timer > 0:
		stamina_regen_timer -= delta
	elif current_stamina < max_stamina:
		current_stamina = move_toward(current_stamina, max_stamina, stamina_regen * delta)
		if is_exhausted and current_stamina >= max_stamina * 0.3:
			is_exhausted = false
			if stamina_bar:
				stamina_bar.modulate = Color.WHITE

func _spend_stamina(amount: float) -> bool:
	if is_exhausted or current_stamina <= 0:
		return false
	current_stamina -= amount
	stamina_regen_timer = 0.8
	
	if current_stamina <= 0:
		current_stamina = 0
		is_exhausted = true
		if stamina_bar:
			stamina_bar.modulate = Color(1.0, 0.3, 0.3)
	return true

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		var gravity_mult := 1.3 if velocity.y > 0 else 1.0
		velocity += get_gravity() * gravity_mult * delta

func _update_rhythm_bar(delta: float) -> void:
	if not rhythm_bar.visible:
		return
	# Двигаем бегунок от 0.0 до 1.0 за время текущей атаки
	rhythm_progress += delta / current_attack_duration
	var max_x: float = rhythm_bar.size.x - rhythm_cursor.size.x
	rhythm_cursor.position.x = clamp(rhythm_progress * max_x, 0.0, max_x)


func _handle_input() -> void:
	direction = Input.get_axis("move_left", "move_right")
	is_running = Input.is_action_pressed("run") and direction != 0
	var current_speed := run_speed if is_running else walk_speed
	
	if direction != 0:
		dash_direction = sign(direction)
		visuals.scale.x = -1.0 if direction > 0 else 1.0
		velocity.x = direction * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, walk_speed)

	# Прыжок
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.5

	# Рывок (Alt)
	if Input.is_action_just_pressed("dash") and can_dash:
		if is_on_floor() and _spend_stamina(dash_stamina_cost):
			_start_dash()
		elif has_air_dash and not air_dash_used and _spend_stamina(dash_stamina_cost):
			air_dash_used = true
			_start_dash()

	# Атака (ЛКМ)
	if Input.is_action_just_pressed("attack"):
		_try_attack()

# Обработка ритм-комбо при нажатии ЛКМ во время текущего удара
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and is_attacking:
		if not combo_failed and _is_cursor_in_green_zone():
			# Попал в зелёную зону! Запускаем комбо-удар
			_start_attack(true)
		else:
			# Промахнулся (нажал в жёлтой зоне) — полоска тускнеет, комбо заблокировано
			combo_failed = true
			rhythm_bar.modulate = Color(0.4, 0.4, 0.4, 0.7)

func _is_cursor_in_green_zone() -> bool:
	var cursor_center: float = rhythm_cursor.position.x + (rhythm_cursor.size.x * 0.5)
	var green_start: float = rhythm_sweet_spot.position.x
	var green_end: float = rhythm_sweet_spot.position.x + rhythm_sweet_spot.size.x
	return cursor_center >= green_start and cursor_center <= green_end

func _try_attack() -> void:
	if not is_attacking and _spend_stamina(attack_stamina_cost):
		_start_attack(false)

func _start_attack(is_rhythm_hit: bool) -> void:
	if is_rhythm_hit:
		if not _spend_stamina(attack_stamina_cost * 0.5):
			return
			
	attack_id += 1
	var current_id: int = attack_id
	
	is_attacking = true
	is_combo_hit = is_rhythm_hit
	combo_failed = false
	state = State.ATTACK
	
	# Считаем длительность анимации
	current_attack_duration = 0.4
	for child in visuals.get_children():
		if child is AnimatedSprite2D and child.sprite_frames.has_animation("attack"):
			var frames_count: int = child.sprite_frames.get_frame_count("attack")
			var fps: float = child.sprite_frames.get_animation_speed("attack")
			if fps > 0:
				current_attack_duration = frames_count / fps
			child.stop()
			child.play("attack")
	
	# Запускаем и сбрасываем полоску ритма в начало
	rhythm_progress = 0.0
	rhythm_cursor.position.x = 0.0
	rhythm_bar.modulate = Color.WHITE
	rhythm_bar.visible = true
	
	if is_rhythm_hit:
		visuals.modulate = Color(1.3, 1.15, 0.7)
		velocity.x = dash_direction * 90.0
	else:
		visuals.modulate = Color.WHITE
		
	# Тайминги хитбокса меча
	await get_tree().create_timer(current_attack_duration * 0.33).timeout
	if attack_id != current_id: return
	sword_shape.disabled = false
	
	await get_tree().create_timer(current_attack_duration * 0.33).timeout
	if attack_id != current_id: return
	sword_shape.disabled = true

# Срабатывает ровно в тот момент, когда последний кадр анимации attack закончился
func _on_animation_finished() -> void:
	if state == State.ATTACK:
		is_attacking = false
		sword_shape.disabled = true
		visuals.modulate = Color.WHITE
		rhythm_bar.visible = false

func _on_sword_hit(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		var final_damage := base_damage * (1.3 if is_combo_hit else 1.0)
		var knockback_dir := Vector2(dash_direction, -0.2).normalized()
		body.take_damage(final_damage, knockback_dir)
		_do_hitstop(0.05 if is_combo_hit else 0.03)

func _do_hitstop(duration: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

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
		State.ATTACK: _play_all_layers("attack")

func _update_state() -> void:
	if is_dashing or is_attacking:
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

func _update_ui() -> void:
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = current_hp
	if stamina_bar:
		stamina_bar.max_value = max_stamina
		stamina_bar.value = current_stamina
	if xp_bar:
		xp_bar.value = current_xp
