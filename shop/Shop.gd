# res://shop/Shop.gd
extends Control

# Hier ziehst du im Inspektor deine Item-Szenen rein (z.B. Apfel.tscn)
@export var shop_items: Array[PackedScene] = []

# Ein Marker3D in deiner Welt, an dem das gekaufte Item auftauchen soll
@export var spawn_point: Marker3D

# Hier wird der VBoxContainer erwartet, der im Editor "ItemList" heißt
@onready var item_list_container: VBoxContainer = $Panel/VBoxContainer/ScrollContainer/ItemList
@onready var money_label: Label = $Panel/VBoxContainer/MoneyLabel

# Temporäres Guthaben zum Testen
var player_money: float = 20.0 

func _ready() -> void:
	_update_money_ui()
	_build_shop_ui()

func _update_money_ui() -> void:
	money_label.text = "Guthaben: " + String.num(player_money, 2) + " €"

func _build_shop_ui() -> void:
	# Altes UI leeren, falls sich das Guthaben ändert
	for child in item_list_container.get_children():
		child.queue_free()
		
	for item_scene in shop_items:
		if not item_scene:
			continue
			
		# Wir erstellen ein temporäres Objekt im Speicher, um Name und Preis zu lesen
		var tmp_item = item_scene.instantiate() as BaseItem
		if tmp_item:
			var item_name = tmp_item.item_name
			var item_price = tmp_item.price
			
			# UI-Zeile (HBox) für dieses Item erstellen
			var row = HBoxContainer.new()
			
			# Info-Text
			var label = Label.new()
			label.text = item_name + " (" + String.num(item_price, 2) + " €)"
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(label)
			
			# Kaufen-Button
			var buy_button = Button.new()
			buy_button.text = "Kaufen"
			
			# Button deaktivieren, wenn das Geld nicht reicht
			if player_money < item_price:
				buy_button.disabled = true
				
			# Lambda-Verbindung: Drücken führt direkt die Kauf-Funktion aus
			buy_button.pressed.connect(func(): _process_purchase(item_scene, item_price))
			row.add_child(buy_button)
			
			item_list_container.add_child(row)
			
			# Speicher wieder freigeben
			tmp_item.queue_free()

func _process_purchase(item_scene: PackedScene, cost: float) -> void:
	if player_money >= cost:
		player_money -= cost
		_update_money_ui()
		_spawn_item(item_scene)
		_build_shop_ui() # UI neu aufbauen, um unbezahlbare Buttons zu sperren
		print("Erfolgreich gekauft!")
	else:
		print("Zu wenig Geld!")

func _spawn_item(item_scene: PackedScene) -> void:
	var spawned_item = item_scene.instantiate() as BaseItem
	
	# Packt das Item direkt in die aktive Spielwelt
	var current_world = get_tree().current_scene
	current_world.add_child(spawned_item)
	
	# Positionieren
	if spawn_point:
		spawned_item.global_position = spawn_point.global_position
	else:
		# Fallback-Position, falls kein Marker definiert wurde
		spawned_item.global_position = Vector3(0, 5, 0)
		print("Meldung: Kein spawn_point gesetzt. Spawne bei (0, 5, 0)")
