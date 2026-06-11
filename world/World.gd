# res://world/World.gd
extends Node3D

@export var player_scene: PackedScene = preload("res://player/Player.tscn")

func _ready() -> void:
	InputManager.mode_changed.connect(_on_mode_changed)
	_spawn_players()

func _spawn_players() -> void:
	# Alte Spieler entfernen
	for child in get_children():
		if child is CharacterBody3D:
			child.queue_free()

	var count = InputManager.get_player_count()
	print("Spawne ", count, " Spieler")

	for i in range(count):
		var player = player_scene.instantiate()
		add_child(player)
		player.setup(i + 1)
		player.global_position = Vector3(i * 2.0, 1.0, 0.0)

func _on_mode_changed(_new_mode) -> void:
	_spawn_players()
