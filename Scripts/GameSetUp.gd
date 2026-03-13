extends Node2D

var rng := RandomNumberGenerator.new()
var game_seed : int
func host_set_up():
	# Santé du joueur et de l'adversaire
	$BattleManager/PlayerHero/PlayerHealth.text = "30"
	get_parent().get_node('OpponentField/OpponentHero/OpponentHealth').text = "30"
	$CardManager.opponent_hand_reference = get_parent().get_node("OpponentField/OpponentHand")
	# Référence à l'hero adverse pour le deck
	$Deck.opponent_hero = get_parent().get_node('OpponentField/OpponentHero')
	$Deck.opponent_deck =  get_parent().get_node('OpponentField/OpponentDeck')
	$BattleManager.player_health = 30
	$BattleManager.opponent_health = 30
	$Deck.opponent_hand =  get_parent().get_node('OpponentField/OpponentHand')
	# Deck de l'adversaire
	get_parent().get_node("OpponentField/OpponentDeck").deck_size = 30
	get_parent().get_node("OpponentField/OpponentDeck/RichTextLabel").text = "30"
	
	var opponent_field = get_parent().get_node("OpponentField/CardSlots")

	$BattleManager.slot_ennemi.append(opponent_field.get_node("CardSlot1"))
	$BattleManager.slot_ennemi.append(opponent_field.get_node("CardSlot2"))
	$BattleManager.slot_ennemi.append(opponent_field.get_node("CardSlot3"))

	var player_field = get_parent().get_node("PlayerField/CardSlots")
	$BattleManager.slot_allie.append(player_field.get_node("CardSlot1"))
	$BattleManager.slot_allie.append(player_field.get_node("CardSlot2"))
	$BattleManager.slot_allie.append(player_field.get_node("CardSlot3"))
	
	$Deck.own = multiplayer.get_unique_id()
	
	game_seed = randi()
	rng.seed = game_seed

	rpc("set_game_seed", game_seed)


func client_set_up():
	# Santé du joueur et de l'adversaire
	$BattleManager/PlayerHero/PlayerHealth.text = "30"
	get_parent().get_node('OpponentField/OpponentHero/OpponentHealth').text = "30"
	$CardManager.opponent_hand_reference = get_parent().get_node("OpponentField/OpponentHand")
	# Référence à l'hero adverse pour le deck
	$Deck.opponent_hero = get_parent().get_node('OpponentField/OpponentHero')
	
	$BattleManager.player_health = 30
	$BattleManager.opponent_health = 30
	
	# Deck de l'adversaire
	get_parent().get_node("OpponentField/OpponentDeck").deck_size = 30
	get_parent().get_node("OpponentField/OpponentDeck/RichTextLabel").text = "30"
	$Deck.opponent_deck =  get_parent().get_node('OpponentField/OpponentDeck')
	$Deck.opponent_hand =  get_parent().get_node('OpponentField/OpponentHand')
	var opponent_field = get_parent().get_node("OpponentField/CardSlots")

	$BattleManager.slot_ennemi.append(opponent_field.get_node("CardSlot1"))
	$BattleManager.slot_ennemi.append(opponent_field.get_node("CardSlot2"))
	$BattleManager.slot_ennemi.append(opponent_field.get_node("CardSlot3"))

	var player_field = get_parent().get_node("PlayerField/CardSlots")

	$BattleManager.slot_allie.append(player_field.get_node("CardSlot1"))
	$BattleManager.slot_allie.append(player_field.get_node("CardSlot2"))
	$BattleManager.slot_allie.append(player_field.get_node("CardSlot3"))
	$Deck.own = multiplayer.get_unique_id()

@rpc("any_peer")
func set_game_seed(seed_value):
	game_seed = seed_value
	rng.seed = seed_value
	
