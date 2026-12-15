extends Area2D

@export var target_scene: String
@export var target_spawn: String


func _on_body_entered(body):
	if body is CharacterBody2D and body.name == "Player":
		GameState.spawn_point = target_spawn
		get_tree().call_deferred("change_scene_to_file", 'res://scenes/levels/' + target_scene + ".tscn")
