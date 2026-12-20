class_name State
extends Node

# Сигнал, через который состояние просит машину переключить его на другое (по имени узла)
signal transitioned(state_name: String)

# Ссылка на владельца (Игрока или Гоблина), заполняется автоматически машиной состояний
var actor: CharacterBody2D

func enter() -> void:
	pass

func exit() -> void:
	pass

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func handle_input(_event: InputEvent) -> void:
	pass
