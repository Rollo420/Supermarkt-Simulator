# res://input/InputManager.gd
extends Node

signal mode_changed(new_mode)

enum Mode { SOLO, SPLIT_SCREEN }
var current_mode: Mode = Mode.SOLO

var connected_devices: Array = []

func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_update_input_mode()

func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	_update_input_mode()

func _update_input_mode() -> void:
	connected_devices = Input.get_connected_joypads()
	
	for device in connected_devices:
		var joy_name = Input.get_joy_name(device)
		print("Controller registriert: ", joy_name, " auf ID: ", device)
		
	var old_mode = current_mode
	
	if connected_devices.size() >= 2:
		current_mode = Mode.SPLIT_SCREEN
	else:
		current_mode = Mode.SOLO
		
	if current_mode != old_mode:
		emit_signal("mode_changed", current_mode)

func get_player_count() -> int:
	return 2 if current_mode == Mode.SPLIT_SCREEN else 1

func is_splitscreen() -> bool:
	return current_mode == Mode.SPLIT_SCREEN

func get_player_device(p_id: int) -> int:
	if current_mode == Mode.SPLIT_SCREEN:
		if p_id == 1 and connected_devices.size() > 0: 
			return connected_devices[0]
		if p_id == 2 and connected_devices.size() > 1: 
			return connected_devices[1]
	return 0
