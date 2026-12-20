extends State

var patrol_dir: float = -1.0 # Начинаем движение влево (туда, куда смотрит спрайт)
var turn_cooldown: float = 0.0

func enter() -> void:
	var g := actor as Goblin
	g.play_animation("run") # Раз walk нет, используем run на медленной скорости

func physics_update(delta: float) -> void:
	var g := actor as Goblin
	g.apply_gravity(delta)
	if g.is_hurt: return
	
	if turn_cooldown > 0.0:
		turn_cooldown -= delta
		
	if g.target:
		transitioned.emit("Chase")
		return
		
	# Разворот только если прошёл кулдаун
	if turn_cooldown <= 0.0 and (g.is_on_wall() or (g.is_on_floor() and not g.ledge_check.is_colliding())):
		patrol_dir *= -1.0
		turn_cooldown = 0.35
		
	g.update_facing(patrol_dir)
	g.velocity.x = patrol_dir * g.stats.walk_speed
