# res://main/Main.gd
extends Control

@export var world_scene: PackedScene = preload("res://world/World.tscn")

func _ready() -> void:
	# REPARATUR: Zwingt das Main-Control-Node, die volle Fenstergröße einzunehmen.
	# Ohne das bleibt die Größe bei (0,0) und alles wird grau dargestellt!
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Signal-Verbindung zu deinem InputManager herstellen
	if InputManager.has_signal("mode_changed"):
		InputManager.mode_changed.connect(_on_input_mode_changed)
	
	# Splitscreen das erste Mal aufbauen
	_setup_splitscreen()

func _on_input_mode_changed() -> void:
	print("Main: Input-Modus hat sich geändert! Aktualisiere Layout...")
	_setup_splitscreen()

func _setup_splitscreen() -> void:
	# Altes Layout komplett löschen, um Reste zu entfernen
	for child in get_children():
		child.queue_free()
		
	var player_count = InputManager.get_player_count()
	print("Main: Erstelle Splitscreen-Layout für ", player_count, " Spieler.")
	
	# Ein HBoxContainer teilt den Bildschirm sauber vertikal auf (links / rechts)
	var hbox = HBoxContainer.new()
	hbox.name = "SplitscreenBox"
	add_child(hbox)
	
	# Das HBox-Layout streckt sich über das gesamte Fenster
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 0) # Keine Ränder zwischen den Fenstern
	
	# === VIEWPORT SPIELER 1 (Linke Hälfte oder Vollbild) ===
	var container1 = SubViewportContainer.new()
	container1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container1.stretch = true
	hbox.add_child(container1)
	
	var viewport1 = SubViewport.new()
	viewport1.handle_input_locally = true
	container1.add_child(viewport1)
	
	# Die Spielwelt wird in Viewport 1 geladen
	var world = world_scene.instantiate()
	viewport1.add_child(world)
	
	# === VIEWPORT SPIELER 2 (Rechte Hälfte) ===
	if player_count > 1:
		var container2 = SubViewportContainer.new()
		container2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		container2.size_flags_vertical = Control.SIZE_EXPAND_FILL
		container2.stretch = true
		hbox.add_child(container2)
		
		var viewport2 = SubViewport.new()
		viewport2.handle_input_locally = true
		viewport2.world_3d = viewport1.world_3d # WICHTIG: Nutzt exakt dieselbe 3D-Welt wie Spieler 1
		container2.add_child(viewport2)
		
		# Dem zweiten Viewport eine eigene Kamera spendieren
		var camera2 = Camera3D.new()
		camera2.current = true
		viewport2.add_child(camera2)
		
		# Kamera an dein World-Skript übergeben, damit sie Spieler 2 folgt
		if world.has_method("assign_camera_to_player"):
			world.assign_camera_to_player(2, camera2)
		else:
			print("Hinweis: assign_camera_to_player() in World.gd nicht gefunden.")
