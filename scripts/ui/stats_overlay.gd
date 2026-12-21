extends CanvasLayer

@onready var stats_label: Label = $PanelContainer/VBoxContainer/StatsLabel
var player: Player = null

func _ready() -> void:
	visible = false 
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Player

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			visible = not visible

func _process(_delta: float) -> void:
	if not visible:
		return
		
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Player
		return
		
	var hp_text := "HP: %d / %d" % [player.health_component.current_hp, player.health_component.max_hp]
	var stam_text := "Стамина: %d / %d (реген: %d/с)" % [
		player.stamina_component.current_stamina, 
		player.stamina_component.max_stamina,
		player.stamina_component.stamina_regen
	]
	
	var dmg_text := "Урон меча: %.1f (отброс: %d)" % [
		player.sword_hitbox.damage,
		player.sword_hitbox.knockback_force
	]
	var weapon_name := player.weapon.weapon_name if player.weapon else "Нет"
	
	var move_text := "Скорость: %d / %d | Прыжок: %d" % [
		player.stats.walk_speed if player.stats else 0,
		player.stats.run_speed if player.stats else 0,
		abs(player.stats.jump_velocity) if player.stats else 0
	]
	
	var air_dash_status := "Да" if player.has_air_dash else "Нет"
	var skills_text := "Оружие: %s | Воздушный рывок: %s" % [weapon_name, air_dash_status]
	
	var res_text := "Боевой опыт: %d | Соц. опыт: %d\nДревесина: %d" % [
		GameManager.combat_xp,
		GameManager.social_xp,
		GameManager.wood
	]
	
	stats_label.text = "%s\n%s\n%s\n%s\n%s\n---\n%s" % [
		hp_text, stam_text, dmg_text, move_text, skills_text, res_text
	]
