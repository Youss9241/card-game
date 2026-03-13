extends Node2D

const PORT = 1234
const SERVER_ADDRESS = "192.168.1.149"
var peer := ENetMultiplayerPeer.new()
var opponent_hero_node: Node = null

@export var player_field_scene: PackedScene
@export var opponent_field_scene: PackedScene

# Liste de tous les héros disponibles
var HERO_LIST = ["Ryu","Nergigante"]
# Choix aléatoire à la création du joueur
var my_hero_name: String = HERO_LIST[randi() % HERO_LIST.size()]
var opponent_hero_name: String = ""

# États de synchronisation
var players_ready = {}
var hero_sent = false

func _on_host_button_pressed() -> void:
	disable_buttons()
	
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	
	print("Serveur créé, en attente de clients...")
	
	var player_scene = player_field_scene.instantiate()
	add_child(player_scene)
	player_scene.set_multiplayer_authority(multiplayer.get_unique_id())
	print("Scene joueur (host) instanciée avec autorité")
	print("[Host] Mon héros choisi aléatoirement : ", my_hero_name)
	
	# Configurer mon héros local IMMÉDIATEMENT
	await get_tree().process_frame
	var my_hero := get_node_or_null("PlayerField/BattleManager/PlayerHero")
	if my_hero:
		my_hero.change_hero(my_hero_name)
		print("[Host] ✓ Mon PlayerHero configuré avec : ", my_hero_name)
	else:
		push_warning("[Host] PlayerHero introuvable! Chemin: PlayerField/BattleManager/PlayerHero")

func _on_join_button_pressed() -> void:
	disable_buttons()
	
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	
	peer.create_client(SERVER_ADDRESS, PORT)
	multiplayer.multiplayer_peer = peer
	
	print("Client en cours de connexion au serveur...")
	print("[Client] Mon héros choisi aléatoirement : ", my_hero_name)

func _on_connected_to_server() -> void:
	print("✓ Connecté au serveur!")
	
	# Instancier les scènes
	var player_scene = player_field_scene.instantiate()
	add_child(player_scene)
	player_scene.set_multiplayer_authority(multiplayer.get_unique_id())
	
	var opponent_scene = opponent_field_scene.instantiate()
	add_child(opponent_scene)
	opponent_scene.set_multiplayer_authority(1)
	
	player_scene.client_set_up()
	
	# ATTENDRE que tout soit bien chargé
	await get_tree().create_timer(0.15).timeout
	
	# Configurer mon héros local IMMÉDIATEMENT
	var my_hero := get_node_or_null("PlayerField/BattleManager/PlayerHero")
	if my_hero:
		my_hero.change_hero(my_hero_name)
		print("[Client] ✓ Mon PlayerHero configuré avec : ", my_hero_name)
	else:
		push_warning("[Client] PlayerHero introuvable! Chemin: PlayerField/BattleManager/PlayerHero")
	
	# Envoyer mon héros au serveur (pour qu'il configure SON OpponentHero)
	var my_id := multiplayer.get_unique_id()
	print("[Client] Envoi de mon héros au serveur: ", my_hero_name)
	rpc_id(1, "rpc_send_hero", my_id, my_hero_name)

func _on_peer_connected(peer_id: int) -> void:
	print("✓ Un client s'est connecté : ", peer_id)
	
	# 1️⃣ D'ABORD envoyer MON héros au client (pour qu'il configure SON OpponentHero)
	var my_id := multiplayer.get_unique_id()
	print("[Host] Envoi de mon héros au client ", peer_id, " : ", my_hero_name)
	rpc_id(peer_id, "rpc_send_hero", my_id, my_hero_name)
	
	# 2️⃣ PUIS instancier la scène de l'adversaire
	var opponent_scene = opponent_field_scene.instantiate()
	add_child(opponent_scene)
	opponent_scene.set_multiplayer_authority(peer_id)
	
	# 3️⃣ Initialiser le PlayerField si présent
	var player_field = get_node_or_null("PlayerField")
	if player_field:
		player_field.host_set_up()

func _on_peer_disconnected(peer_id: int) -> void:
	print("Client déconnecté : ", peer_id)
	players_ready.erase(peer_id)

func disable_buttons() -> void:
	$JoinButton.disabled = true
	$JoinButton.visible = false
	$HostButton.disabled = true
	$HostButton.visible = false

@rpc("any_peer", "reliable")
func rpc_send_hero(player_id: int, hero_name: String) -> void:
	var sender_id := multiplayer.get_remote_sender_id()
	var my_id := multiplayer.get_unique_id()
	
	print("[RPC] Reçu héros - Joueur: ", player_id, " Héros: ", hero_name, " Envoyé par: ", sender_id)
	
	# ❌ NE JAMAIS changer son propre héros via RPC
	# Il est déjà configuré localement dans _on_host_button_pressed ou _on_connected_to_server
	if player_id == my_id:
		print("[RPC] ⚠️ Ignoré - C'est mon propre héros (déjà configuré localement)")
		return
	
	# ✅ Configurer UNIQUEMENT le héros de l'adversaire
	opponent_hero_name = hero_name
	print("[RPC] Configuration du héros adverse : ", hero_name)
	
	# Attendre que OpponentField existe
	var max_attempts = 20
	var attempts = 0
	while attempts < max_attempts:
		await get_tree().process_frame
		var opponent_hero := get_node_or_null("OpponentField/OpponentHero")
		if opponent_hero:
			opponent_hero.change_hero(hero_name)
			print("✓ OpponentHero mis à jour avec: ", hero_name)
			return
		attempts += 1
		print("⏳ Attente OpponentField... tentative ", attempts, "/", max_attempts)
	
	push_warning("❌ OpponentHero introuvable après ", max_attempts, " tentatives")
