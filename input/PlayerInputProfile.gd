# res://input/PlayerInputProfile.gd
class_name PlayerInputProfile
extends Resource

# Welcher Spieler
@export var player_id: int = 1

# Welche Joy-Con Geräte gehören zu diesem Spieler
# Solo:      Spieler 1 = Gerät 0 (links) + Gerät 1 (rechts)
# Duo:       Spieler 1 = Gerät 0+1, Spieler 2 = Gerät 2+3
@export var joypad_left: int = 0   # Linker Joy-Con
@export var joypad_right: int = 1  # Rechter Joy-Con

# Input Actions für diesen Spieler
@export var action_move_left: String = "p1_move_left"
@export var action_move_right: String = "p1_move_right"
@export var action_move_forward: String = "p1_move_forward"
@export var action_move_back: String = "p1_move_back"
@export var action_jump: String = "p1_jump"
@export var action_interact: String = "p1_interact"
