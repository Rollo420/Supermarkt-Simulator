# res://items/base/BaseItem.gd
class_name BaseItem
extends RigidBody3D

# Stats, die JEDES Item hat
@export var item_name: String = "Item"
@export var price: float = 1.0
@export var weight: float = 0.5
@export var can_pickup: bool = true

signal item_picked_up(item)
signal item_dropped(item)

func _ready() -> void:
	collision_layer = 2   # Layer 2 = Items
	collision_mask = 1    # Kollidiert mit Welt

func pickup() -> void:
	if not can_pickup:
		return
	visible = false
	freeze = true
	emit_signal("item_picked_up", self)

func drop(drop_position: Vector3) -> void:
	global_position = drop_position
	visible = true
	freeze = false
	emit_signal("item_dropped", self)
