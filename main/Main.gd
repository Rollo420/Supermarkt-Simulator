# res://main/Main.gd
extends Control

@export var world_scene: PackedScene = preload("res://world/World.tscn")

func _ready() -> void:
	# Zwingt das Main-Node, die volle Fenstergröße einzunehmen
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Signal-Verbindung zum InputManager herstellen
	if InputManager.has_signal("mode_changed"):
		InputManager.mode_changed.connect(_on_input_mode_changed)
	
	# Bildschirm-Layout beim Start berechnen
	_setup_splitscreen()

func _on_input_mode_changed() -> void:
	# Falls im laufenden Betrieb ein Controller getrennt/verbunden wird
	_setup_splitscreen()

func _setup_splitscreen() -> void:
	# Altes Layout komplett löschen, um flexibel auf Änderungen zu reagieren
	for child in get_children():
		child.queue_free()
		
	# Ermittelt die Anzahl der LOKALEN Spieler an diesem PC
	var player_count = InputManager.get_player_count()
	print("Main: Erstelle Layout für ", player_count, " lokale(n) Spieler.")
	
	# Die Box, die unsere Viewports nebeneinander anordnet
	var hbox = HBoxContainer.new()
	hbox.name = "SplitscreenBox"
	add_child(hbox)
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 0) # Nahtloser Übergang
	
	# === VIEWPORT SPIELER 1 (Immer aktiv - wird bei 1 Spieler automatisch Vollbild) ===
	var container1 = SubViewportContainer.new()
	container1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container1.stretch = true
	hbox.add_child(container1)
	
	var viewport1 = SubViewport.new()
	viewport1.handle_input_locally = true
	container1.add_child(viewport1)
	
	# Die Spielwelt wird instanziiert und in den ersten Viewport gepackt
	var world = world_scene.instantiate()
	viewport1.add_child(world)
	
	# === VIEWPORT SPIELER 2 (Wird NUR erstellt, wenn 2 Spieler lokal am selben PC sitzen) ===
	if player_count > 1:
		var container2 = SubViewportContainer.new()
		container2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		container2.size_flags_vertical = Control.SIZE_EXPAND_FILL
		container2.stretch = true
		hbox.add_child(container2)
		
		var viewport2 = SubViewport.new()
		viewport2.handle_input_locally = true
		# Teilt sich exakt dieselbe 3D-Welt wie Spieler 1
		viewport2.world_3d = viewport1.world_3d 
		container2.add_child(viewport2)
		
		# Spieler 2 bekommt seine eigene Kamera in dieser Welt
		var camera2 = Camera3D.new()
		camera2.current = true
		viewport2.add_child(camera2)
		
		# Kamera im World-Skript zuweisen
		if world.has_method("assign_camera_to_player"):
			world.assign_camera_to_player(2, camera2)
