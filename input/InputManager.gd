# res://input/InputManager.gd
extends Node

enum ControllerMode {
	SINGLE_PLAYER,      # Beide JoyCons = 1 Spieler
	SPLIT_SCREEN,       # Je 1 JoyCon = 1 Spieler
	ONLINE              # Eigener Controller pro Gerät
}

var mode: ControllerMode = ControllerMode.SINGLE_PLAYER
var connected_joypads: Array = []

func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joypad_changed)
	_scan_joypads()

func _scan_joypads() -> void:
	connected_joypads = Input.get_connected_joypads()
	print("Verbundene Controller: ", connected_joypads.size())

func _on_joypad_changed(device_id: int, connected: bool) -> void:
	_scan_joypads()
	print("Controller ", device_id, " verbunden: ", connected)

func set_mode(new_mode: ControllerMode) -> void:
	mode = new_mode
	print("Controller Modus: ", new_mode)

func get_movement_vector(player_id: int) -> Vector2:
	match mode:
		ControllerMode.SINGLE_PLAYER:
			# Beide JoyCons steuern Spieler 1
			return Input.get_vector(
				"p1_move_left", "p1_move_right",
				"p1_move_forward", "p1_move_back"
			)
		ControllerMode.SPLIT_SCREEN, ControllerMode.ONLINE:
			# Jeder Spieler hat eigenen Controller
			if player_id == 1:
				return Input.get_vector(
					"p1_move_left", "p1_move_right",
					"p1_move_forward", "p1_move_back"
				)
			else:
				return Input.get_vector(
					"p2_move_left", "p2_move_right",
					"p2_move_forward", "p2_move_back"
				)
	return Vector2.ZERO
