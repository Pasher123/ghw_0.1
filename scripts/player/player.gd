extends CharacterBody2D


@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

enum State {IDLE, WALK, JUMP, FALL }
var state: State = State.IDLE

var speed: float = 120.0
var jump_velocity = -300.0
var direction: float = 0.0

func _physics_process(delta: float) -> void:
	
	_apply_gravity(delta)
	_handle_input()
	_update_state()
	move_and_slide()


func _apply_gravity(delta: float):
	if not is_on_floor():
		velocity += get_gravity() * delta
		
func _handle_input():
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	direction = Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * speed
		anim_sprite.flip_h = direction > 0
	
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

func _set_state(new_state: State):
	if new_state == state:
		return
	state = new_state
	match state:
		State.IDLE: anim_sprite.play("idle")
		State.WALK: anim_sprite.play("walk")
		State.JUMP: anim_sprite.play("jump")
		State.FALL: anim_sprite.play("fall")

func _update_state():
	
	if not is_on_floor():
		if velocity.y < 0:
			_set_state(State.JUMP)
		else:
			_set_state(State.FALL)
	else:
		if direction !=0:
			_set_state(State.WALK)
		else:
			_set_state(State.IDLE)
			
