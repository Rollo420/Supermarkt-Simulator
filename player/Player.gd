extends CharacterBody3D

@onready var camera = $Camera3D
@onready var pickup_area = $PickupArea

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const LOOK_SENS_MOUSE = 0.003
const LOOK_SENS_STICK = 0.05

var player_id: int = 1
var held_item: BaseItem = null
var action_move_left: String = ""
var action_move_right: String = ""
var action_move_forward: String = ""
var action_move_back: String = ""
var action_look_left: String = ""
var action_look_right: String = ""
var action_look_up: String = ""
var action_look_down: String = ""
var action_jump: String = ""
var action_interact: String = ""

func setup(id: int) -> void:
	player_id = id
	var p = "p" + str(player_id) + "_"
	action_move_left    = p + "move_left"
	action_move_right   = p + "move_right"
	action_move_forward = p + "move_forward"
	action_move_back    = p + "move_back"
	action_look_left    = p + "look_left"
	action_look_right   = p + "look_right"
	action_look_up      = p + "look_up"
	action_look_down    = p + "look_down"
	action_jump         = p + "jump"
	action_interact     = p + "interact"
	print("Spieler ", player_id, " eingerichtet")

func _ready() -> void:
	# Entfernt: setup(player_id) wurde hier gelöscht, da World.gd das jetzt VOR add_child erledigt!
	if is_multiplayer_authority():
		camera.current = true
		if not InputManager.is_splitscreen():
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		camera.current = false

func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return

	# Sicherheitsnetz: Ignoriere Inputs von Controllern, die nicht diesem Spieler gehören
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event.device != InputManager.get_player_device(player_id):
			return

	if event.is_action_pressed("quit"):
		get_tree().quit()

	# Maus Umsehen (nur Solo)
	if event is InputEventMouseMotion and not InputManager.is_splitscreen():
		rotate_y(-event.relative.x * LOOK_SENS_MOUSE)
		camera.rotate_x(-event.relative.y * LOOK_SENS_MOUSE)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

	if event.is_action_pressed(action_interact):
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
			print("Spieler ", player_id, " hat aufgehoben: ", held_item.item_name)
			break

func _drop_item() -> void:
	if held_item:
		var drop_pos = global_position + (-transform.basis.z * 1.5)
		held_item.drop(drop_pos)
		print("Spieler ", player_id, " hat abgelegt: ", held_item.item_name)
		held_item = null

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return

	# Joy-Con Umsehen (rechter Stick)
	var look_x = Input.get_action_strength(action_look_right) - Input.get_action_strength(action_look_left)
	var look_y = Input.get_action_strength(action_look_down) - Input.get_action_strength(action_look_up)
	
	if abs(look_x) > 0.1:
		rotate_y(-look_x * LOOK_SENS_STICK)
	if abs(look_y) > 0.1:
		camera.rotate_x(-look_y * LOOK_SENS_STICK)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed(action_jump) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = Input.get_vector(
		action_move_left, action_move_right,
		action_move_forward, action_move_back
	)
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
