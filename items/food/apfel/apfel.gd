# res://items/food/apfel/Apfel.gd
class_name Apfel
extends BaseItem

@export var freshness: float = 100.0

func _init() -> void:
	# Hier überschreiben wir die Standardwerte der Basisklasse direkt beim Erstellen!
	item_name = "Apfel"
	price = 0.99
	weight = 0.2

func _ready() -> void:
	super._ready() # Ruft die Kollisionseinstellungen aus BaseItem auf
