# res://world/World.gd
extends Node3D

@export var player_scene: PackedScene = preload("res://player/player.tscn")

var spawned_players: Dictionary = {}

func _ready() -> void:
	_spawn_players()

func _spawn_players() -> void:
	# Löscht alte Platzhalter-Spieler aus dem Editor
	for child in get_children():
		if child is CharacterBody3D:
			child.queue_free()

	spawned_players.clear()
	var count = InputManager.get_player_count()

	for i in range(count):
		var player = player_scene.instantiate()
		var p_id = i + 1
		
		player.setup(p_id)
		add_child(player)
		
		# Spieler 1 startet bei (0,1,0), Spieler 2 daneben bei (3,1,0)
		player.global_position = Vector3(i * 3.0, 1.0, 0.0)
		spawned_players[p_id] = player
		print("Welt: Spieler ", p_id, " wurde im Supermarkt platziert.")

func assign_camera_to_player(p_id: int, camera: Camera3D) -> void:
	if not spawned_players.has(p_id):
		await get_tree().process_frame
	
	if spawned_players.has(p_id):
		spawned_players[p_id].set_external_camera(camera)
