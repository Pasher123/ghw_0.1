extends Node2D

@onready var player: CharacterBody2D = $Player

func _ready():
	if GameState.spawn_point != "":
		var marker := get_node_or_null(GameState.spawn_point) as Marker2D
		if marker:
			player.global_position = marker.global_position
		GameState.spawn_point = ""
