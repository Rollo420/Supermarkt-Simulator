# res://player/Player.gd
extends CharacterBody3D

@onready var camera = $Camera3D
@onready var pickup_area = $PickupArea

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const LOOK_SENS_MOUSE = 0.003
const LOOK_SENS_STICK = 0.04

var player_id: int = 1
var held_item = null
var external_camera: Camera3D = null

func setup(id: int) -> void:
	player_id = id

func _ready() -> void:
	# Kamera-Zuweisung für die Viewports absichern
	if player_id == 1:
		camera.current = true
		if not InputManager.is_splitscreen():
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		camera.current = false

func set_external_camera(cam: Camera3D) -> void:
	external_camera = cam

func _input(event: InputEvent) -> void:
	var joy_pads = Input.get_connected_joypads()
	var my_device = -1
	
	if player_id == 1 and joy_pads.size() > 0:
		my_device = joy_pads[0]
	elif player_id == 2 and joy_pads.size() > 1:
		my_device = joy_pads[1]

	# Controller-Inputs filtern: Gehört das Event zu meinem Controller?
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event.device != my_device:
			return

	# Spieler 1 Tastatur-Interaktion
	if player_id == 1:
		if event is InputEventMouseMotion and not InputManager.is_splitscreen():
			rotate_y(-event.relative.x * LOOK_SENS_MOUSE)
			camera.rotate_x(-event.relative.y * LOOK_SENS_MOUSE)
			camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
		if event is InputEventKey and event.is_pressed() and not event.is_echo():
			if event.keycode == KEY_E:
				_toggle_interaction()
			if event.keycode == KEY_ESCAPE:
				get_tree().quit()

	# Controller Knopf-Interaktion (A / B / X Tasten)
	if event is InputEventJoypadButton and event.is_pressed():
		if event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X]:
			_toggle_interaction()

func _toggle_interaction() -> void:
	if held_item:
		_drop_item()
	else:
		_pickup_nearest_item()

func _pickup_nearest_item() -> void:
	var bodies = pickup_area.get_overlapping_bodies()
	for body in bodies:
		if body.has_method("pickup") and body.get("can_pickup"):
			held_item = body
			body.pickup()
			break

func _drop_item() -> void:
	if held_item:
		var drop_pos = global_position + (-transform.basis.z * 1.5)
		held_item.drop(drop_pos)
		held_item = null

func _physics_process(delta: float) -> void:
	# Schwerkraft hinzufügen
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Ermittle angeschlossene Controller IDs
	var joy_pads = Input.get_connected_joypads()
	var device = -1
	if player_id == 1 and joy_pads.size() > 0:
		device = joy_pads[0]
	elif player_id == 2 and joy_pads.size() > 1:
		device = joy_pads[1]

	# --- BEWEGUNG (STICK ODER TASTATUR) ---
	var input_dir = Vector2.ZERO
	
	# Tastatur-Fallback für Spieler 1
	if player_id == 1:
		if Input.is_key_pressed(KEY_A): input_dir.x -= 1.0
		if Input.is_key_pressed(KEY_D): input_dir.x += 1.0
		if Input.is_key_pressed(KEY_W): input_dir.y -= 1.0
		if Input.is_key_pressed(KEY_S): input_dir.y += 1.0

	# Direkte Controller-Abfrage per Device-ID (Keine Input-Map Fehler mehr möglich!)
	if device != -1:
		var joy_x = Input.get_joy_axis(device, JOY_AXIS_LEFT_X)
		var joy_y = Input.get_joy_axis(device, JOY_AXIS_LEFT_Y)
		if abs(joy_x) > 0.2 or abs(joy_y) > 0.2: # Deadzone
			input_dir = Vector2(joy_x, joy_y)

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	# --- SPRINGEN ---
	var jump_pressed = false
	if player_id == 1 and Input.is_key_pressed(KEY_SPACE):
		jump_pressed = true
	if device != -1 and Input.is_joy_button_pressed(device, JOY_BUTTON_A):
		jump_pressed = true

	if jump_pressed and is_on_floor():
		velocity.y = JUMP_VELOCITY

	move_and_slide()

	# --- UMSCHAUEN PER RECHTEM STICK ---
	if device != -1:
		var look_x = Input.get_joy_axis(device, JOY_AXIS_RIGHT_X)
		var look_y = Input.get_joy_axis(device, JOY_AXIS_RIGHT_Y)
		
		if abs(look_x) > 0.1:
			rotate_y(-look_x * LOOK_SENS_STICK)
		if abs(look_y) > 0.1:
			camera.rotate_x(-look_y * LOOK_SENS_STICK)
			camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

	# Wenn eine externe Splitscreen-Kamera zugewiesen ist, folgt sie diesem Spieler
	if external_camera:
		external_camera.global_transform = camera.global_transform
