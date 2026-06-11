extends Node

enum ControllerMode {
	SINGLE_PLAYER,      # 1 Spieler (1 Paar)
	SPLIT_SCREEN,       # 2 Spieler Lokal (2 Paare)
	ONLINE              # Online-Modus
}

var mode: ControllerMode = ControllerMode.SINGLE_PLAYER
var connected_joypads: Array = []

# Speichert die strikte Zuweisung: Welches Gerät gehört welchem Spieler
var player_devices: Dictionary = {
	1: -1,
	2: -1
}

signal mode_changed(new_mode: ControllerMode)

func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joypad_changed)
	_scan_joypads()

func _scan_joypads() -> void:
	connected_joypads = Input.get_connected_joypads()
	
	print("=== Controller Update ===")
	print("Verbundene Controller gesamt: ", connected_joypads.size())
	
	for device in connected_joypads:
		var name = Input.get_joy_name(device)
		print("  Gerät ", device, ": ", name)
	
	# Da BetterJoy aus ist, weisen wir die nativen Windows-Paare einfach der Reihe nach zu
	if connected_joypads.size() >= 2:
		player_devices[1] = connected_joypads[0] # Erstes Joy-Con Paar -> Spieler 1
		player_devices[2] = connected_joypads[1] # Zweites Joy-Con Paar -> Spieler 2
		_set_mode(ControllerMode.SPLIT_SCREEN)
	elif connected_joypads.size() == 1:
		player_devices[1] = connected_joypads[0]
		player_devices[2] = -1
		_set_mode(ControllerMode.SINGLE_PLAYER)
	else:
		# Tastatur-Fallback für Tests
		player_devices[1] = 0
		player_devices[2] = -1
		_set_mode(ControllerMode.SINGLE_PLAYER)
		
	# Konfiguriere die InputMap neu, damit kein Controller in den anderen reinpfuscht
	_configure_input_map_devices()

func _on_joypad_changed(device_id: int, connected: bool) -> void:
	print("Controller ", device_id, " verbunden: ", connected)
	_scan_joypads()

func _set_mode(new_mode: ControllerMode) -> void:
	if mode == new_mode:
		return
	mode = new_mode
	print("→ Modus gewechselt zu: ", ControllerMode.keys()[new_mode])
	emit_signal("mode_changed", new_mode)

# Trennt die Controller-Signale in der InputMap strikt voneinander
func _configure_input_map_devices() -> void:
	_assign_device_to_player_actions(1, player_devices[1])
	_assign_device_to_player_actions(2, player_devices[2])

func _assign_device_to_player_actions(p_id: int, dev_id: int) -> void:
	var prefix = "p" + str(p_id) + "_"
	var actions = [
		prefix + "move_left", prefix + "move_right",
		prefix + "move_forward", prefix + "move_back",
		prefix + "look_left", prefix + "look_right",
		prefix + "look_up", prefix + "look_down",
		prefix + "jump", prefix + "interact"
	]
	
	for action in actions:
		if InputMap.has_action(action):
			var events = InputMap.action_get_events(action)
			for event in events:
				if event is InputEventJoypadButton or event is InputEventJoypadMotion:
					# Wichtig: Höre NUR auf dieses eine zugewiesene Gerät!
					event.device = dev_id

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

func get_player_device(p_id: int) -> int:
	return player_devices.get(p_id, -1)

func get_movement_vector(player_id: int) -> Vector2:
	var p = "p" + str(player_id) + "_"
	return Input.get_vector(
		p + "move_left", p + "move_right",
		p + "move_forward", p + "move_back"
	)

func get_look_vector(player_id: int) -> Vector2:
	var p = "p" + str(player_id) + "_"
	return Input.get_vector(
		p + "look_left", p + "look_right",
		p + "look_up",   p + "look_down"
	)
