# res://network/NetworkManager.gd
extends Node

const PORT = 7777
const MAX_PLAYERS = 4

signal player_connected(peer_id)
signal player_disconnected(peer_id)
signal game_started

var players = {}  # peer_id → Spieler Info

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)

func host_game() -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_PLAYERS)
	multiplayer.multiplayer_peer = peer
	print("Server gestartet auf Port ", PORT)

func join_game(ip: String) -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(ip, PORT)
	multiplayer.multiplayer_peer = peer
	print("Verbinde zu ", ip)

func _on_peer_connected(id: int) -> void:
	print("Spieler verbunden: ", id)
	emit_signal("player_connected", id)

func _on_peer_disconnected(id: int) -> void:
	print("Spieler getrennt: ", id)
	emit_signal("player_disconnected", id)

func _on_connected_to_server() -> void:
	print("Erfolgreich mit Server verbunden!")
