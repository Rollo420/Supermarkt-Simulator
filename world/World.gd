# res://world/World.gd
extends Node3D

@export var player_scene: PackedScene = preload("res://player/player.tscn")

# ERWEITERUNG: Referenz auf das Shop-UI, das im CanvasLayer deiner Welt liegt
@onready var shop_ui: Control = $CanvasLayer/Shop

var spawned_players: Dictionary = {}

func _ready() -> void:
	# Deine bestehende Logik bleibt erhalten
	_spawn_players()
	
	# ERWEITERUNG: Shop beim Start verstecken & Maus für das 3D-Gameplay fangen
	if shop_ui:
		shop_ui.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


# GEÄNDERT: Nutzt jetzt deine saubere Input-Map-Aktion "toggle_shop"
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_shop"):
		_toggle_shop()

# ERWEITERUNG: Schaltet die Sichtbarkeit des Shops um und befreit/fängt die Maus
func _toggle_shop() -> void:
	if not shop_ui:
		return
		
	shop_ui.visible = !shop_ui.visible
	
	if shop_ui.visible:
		# Maus sichtbar machen, damit man die Buttons klicken kann
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		# Maus wieder für die 3D-Kamera fangen
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


# UNVERÄNDERT: Deine Spawnhilfe für die Spieler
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


# UNVERÄNDERT: Deine Kamera-Zuweisung aus der Main.gd
func assign_camera_to_player(p_id: int, camera: Camera3D) -> void:
	if not spawned_players.has(p_id):
		await get_tree().process_frame
	
	if spawned_players.has(p_id):
		spawned_players[p_id].set_external_camera(camera)
