# res://input/InputManager.gd
extends Node

enum ControllerMode {
	SINGLE_PLAYER,      # 1 Joy-Con Paar = 1 Spieler
	SPLIT_SCREEN,       # 2 Joy-Con Paare = 2 Spieler + Splitscreen
	ONLINE              # Eigener Controller pro Gerät
}

var mode: ControllerMode = ControllerMode.SINGLE_PLAYER
var connected_joypads: Array = []
var joycon_pairs: int = 0

signal mode_changed(new_mode: ControllerMode)

func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joypad_changed)
	_scan_joypads()

func _scan_joypads() -> void:
	connected_joypads = Input.get_connected_joypads()
	
	# Mit BetterJoy = jedes Gerät ist bereits ein vollständiges Paar
	joycon_pairs = connected_joypads.size()
	
	print("=== Controller Update ===")
	print("Verbundene Controller: ", connected_joypads.size())
	print("Joy-Con Paare: ", joycon_pairs)
	for device in connected_joypads:
		print("  Gerät ", device, ": ", Input.get_joy_name(device))
	
	# Automatisch Modus setzen — aber nur wenn nicht ONLINE
	if mode != ControllerMode.ONLINE:
		if joycon_pairs >= 2:
			_set_mode(ControllerMode.SPLIT_SCREEN)
		else:
			_set_mode(ControllerMode.SINGLE_PLAYER)

func _on_joypad_changed(device_id: int, connected: bool) -> void:
	print("Controller ", device_id, " verbunden: ", connected)
	_scan_joypads()

func _set_mode(new_mode: ControllerMode) -> void:
	if mode == new_mode:
		return  # Nichts geändert
	mode = new_mode
	print("→ Modus gewechselt zu: ", ControllerMode.keys()[new_mode])
	emit_signal("mode_changed", new_mode)

# Von außen setzen (z.B. für Online Modus aus dem Menü)
func set_online_mode() -> void:
	_set_mode(ControllerMode.ONLINE)

func is_splitscreen() -> bool:
	return mode == ControllerMode.SPLIT_SCREEN

func get_player_count() -> int:
	match mode:
		ControllerMode.SPLIT_SCREEN:
			return 2
		_:
			return 1

func get_movement_vector(player_id: int) -> Vector2:
	match mode:
		ControllerMode.SINGLE_PLAYER:
			return Input.get_vector(
				"p1_move_left", "p1_move_right",
				"p1_move_forward", "p1_move_back"
			)
		ControllerMode.SPLIT_SCREEN, ControllerMode.ONLINE:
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

func get_look_vector(player_id: int) -> Vector2:
	var p = "p" + str(player_id) + "_"
	return Input.get_vector(
		p + "look_left", p + "look_right",
		p + "look_up",   p + "look_down"
	)
