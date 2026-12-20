extends Node
class_name StaminaComponent

signal stamina_changed(current_stamina: float, max_stamina: float)
signal exhaustion_changed(is_exhausted: bool)

var max_stamina: float = 100.0
var stamina_regen: float = 35.0
var current_stamina: float
var regen_timer: float = 0.0
var is_exhausted: bool = false

func setup(stats: CharacterStats) -> void:
	if not stats:
		return
	max_stamina = stats.max_stamina
	stamina_regen = stats.stamina_regen
	current_stamina = max_stamina
	stamina_changed.emit.call_deferred(current_stamina, max_stamina)

func _physics_process(delta: float) -> void:
	if regen_timer > 0.0:
		regen_timer -= delta
	elif current_stamina < max_stamina:
		current_stamina = move_toward(current_stamina, max_stamina, stamina_regen * delta)
		stamina_changed.emit(current_stamina, max_stamina)
		
		if is_exhausted and current_stamina >= max_stamina * 0.3:
			is_exhausted = false
			exhaustion_changed.emit(false)

func spend(amount: float) -> bool:
	if is_exhausted or current_stamina <= 0.0:
		return false
	current_stamina = max(0.0, current_stamina - amount)
	regen_timer = 0.8
	stamina_changed.emit(current_stamina, max_stamina)
	
	if current_stamina <= 0.0:
		is_exhausted = true
		exhaustion_changed.emit(true)
	return true
