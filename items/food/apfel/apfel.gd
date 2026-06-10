# res://items/food/apfel/Apfel.gd
class_name Apfel
extends BaseItem

@export var freshness: float = 100.0

func _ready() -> void:
	super._ready()       # BaseItem._ready() aufrufen!
	item_name = "Apfel"
	price = 0.99
	weight = 0.2
