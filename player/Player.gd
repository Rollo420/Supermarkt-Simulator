extends CharacterBody3D

@onready var camera = $Camera3D
@onready var pickup_area = $PickupArea   

var held_item: BaseItem = null

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const CAMERA_SENS = 0.003

func _ready() -> void:
	# Nur die eigene Kamera aktivieren
	if is_multiplayer_authority():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.current = true
	else:
		camera.current = false

func _input(event: InputEvent) -> void:
	# Nur eigener Spieler reagiert auf Input
	if not is_multiplayer_authority():
		return
		
	if event.is_action_pressed("quit"):
		get_tree().quit()
	
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * CAMERA_SENS)
		camera.rotate_x(-event.relative.y * CAMERA_SENS)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
		
	# E zum Aufheben / Ablegen
	if event.is_action_pressed("interact"):
		if held_item:
			_drop_item()
		else:
			_pickup_nearest_item()


func _pickup_nearest_item() -> void:
	var bodies = pickup_area.get_overlapping_bodies()
	print("Gefundene Bodies: ", bodies.size()) 
	for body in bodies:
		print("Body: ", body.name, " | Ist BaseItem: ", body is BaseItem)
		if body is BaseItem and body.can_pickup:
			held_item = body
			body.pickup()
			print("Aufgehoben: ", held_item.item_name)
			break

func _drop_item() -> void:
	if held_item:
		print("Abgelegt: ", held_item.item_name)
		var drop_pos = global_position + (-transform.basis.z * 1.5)
		held_item.drop(drop_pos)
		held_item = null

func _physics_process(delta: float) -> void:
	# Nur eigener Spieler wird bewegt
	if not is_multiplayer_authority():
		return
		
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
