extends Node3D

@export var player_scene: PackedScene = preload("res://player/Player.tscn")

func _ready() -> void:
	InputManager.mode_changed.connect(_on_mode_changed)
	_spawn_players()

func _spawn_players() -> void:
	# Alte Spieler säubern
	for child in get_children():
		if child is CharacterBody3D:
			child.queue_free()

	var count = InputManager.get_player_count()
	print("Spawne ", count, " Spieler")

	for i in range(count):
		var player = player_scene.instantiate()
		
		# REIHENFOLGE GEÄNDERT: Erst Setup aufrufen, damit die ID feststeht!
		player.setup(i + 1)
		
		# Erst danach in den Tree einfügen, damit _ready() stabil mit der richtigen ID startet
		add_child(player)
		
		player.global_position = Vector3(i * 2.0, 1.0, 0.0)

func _on_mode_changed(_new_mode) -> void:
	_spawn_players()
