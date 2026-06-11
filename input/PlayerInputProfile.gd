class_name PlayerInputProfile
extends Resource

@export var player_id: int = 1

# Die IDs werden nun automatisch zur Laufzeit vom InputManager gemanagt
@export var joypad_left: int = 0
@export var joypad_right: int = 1

@export var action_move_left: String = "p1_move_left"
@export var action_move_right: String = "p1_move_right"
@export var action_move_forward: String = "p1_move_forward"
@export var action_move_back: String = "p1_move_back"
@export var action_jump: String = "p1_jump"
@export var action_interact: String = "p1_interact"
