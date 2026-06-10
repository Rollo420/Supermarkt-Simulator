# res://items/food/apfel/Apfel.gd
class_name Birne
extends BaseItem

@export var freshness: float = 100.0

func _ready() -> void:
	super._ready()       # BaseItem._ready() aufrufen!
	item_name = "Birne"
	price = 10
	weight = 0.2
