# res://player/Player.gd
extends CharacterBody3D

@onready var camera = $Camera3D
@onready var pickup_area = $PickupArea

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const CAMERA_SENS = 0.003

# Input Profil für diesen Spieler
var input_profile: PlayerInputProfile = null
var player_id: int = 1
var held_item: BaseItem = null

func setup(profile: PlayerInputProfile) -> void:
	input_profile = profile
	player_id = profile.player_id

func _ready() -> void:
	if is_multiplayer_authority():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.current = true
	else:
		camera.current = false

func _get_move_vector() -> Vector2:
	# Falls kein Profil gesetzt → Standard Actions
	if input_profile == null:
		return Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	return Input.get_vector(
		input_profile.action_move_left,
		input_profile.action_move_right,
		input_profile.action_move_forward,
		input_profile.action_move_back
	)

func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return

	if event.is_action_pressed("quit"):
		get_tree().quit()

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * CAMERA_SENS)
		camera.rotate_x(-event.relative.y * CAMERA_SENS)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

	# Joy-Con Kamera drehen (rechter Stick)
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_RIGHT_X:
			rotate_y(-event.axis_value * CAMERA_SENS * 2)
		if event.axis == JOY_AXIS_RIGHT_Y:
			camera.rotate_x(-event.axis_value * CAMERA_SENS * 2)
			camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

	var interact_action = "interact"
	if input_profile:
		interact_action = input_profile.action_interact

	if event.is_action_pressed(interact_action):
		if held_item:
			_drop_item()
		else:
			_pickup_nearest_item()

func _pickup_nearest_item() -> void:
	var bodies = pickup_area.get_overlapping_bodies()
	print("Gefundene Bodies: ", bodies.size())
	for body in bodies:
		if body is BaseItem and body.can_pickup:
			held_item = body
			body.pickup()
			print("Aufgehoben: ", held_item.item_name)
			break

func _drop_item() -> void:
	if held_item:
		var drop_pos = global_position + (-transform.basis.z * 1.5)
		held_item.drop(drop_pos)
		held_item = null

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	var jump_action = "ui_accept"
	if input_profile:
		jump_action = input_profile.action_jump

	if Input.is_action_just_pressed(jump_action) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = _get_move_vector()
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
