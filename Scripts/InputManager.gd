extends Node2D


signal left_mouse_button_clicked
signal left_mouse_button_released	

const COLLISION_MASK_CARD = 1
const COLLISION_MASK_DECK = 4
const COLLISION_MASK_OPONENT_CARD = 16


var card_manager_reference

var deck_reference
var deck_ennemy
var battle_manager

func _ready() -> void:
	card_manager_reference = $"../CardManager"
	deck_reference = $"../Deck"
	battle_manager = $"../BattleManager"

	deck_ennemy = $"../OpponentDeck"

	
	

func _input(event):	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		
		if event.pressed: 
			emit_signal("left_mouse_button_clicked")
			raycast_at_cursor()
		else:
			emit_signal("left_mouse_button_released")
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			
			hide_all_popups()
			raycast_show_description()
			

func raycast_at_cursor():
	
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		var result_collision_mask = result[0].collider.collision_mask
		if result_collision_mask == COLLISION_MASK_CARD:
			hide_all_popups()
			var card_found = result[0].collider.get_parent()
			if card_found:
			
				card_manager_reference.start_drag(card_found)
		elif result_collision_mask == COLLISION_MASK_DECK:
			deck_reference.deck_clicked()
			
		
func raycast_show_description():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		
		var result_collision_mask = result[0].collider.collision_mask
		if result_collision_mask == COLLISION_MASK_CARD:
			
			var card_found = result[0].collider.get_parent()
			if card_found:
				# Appelle la fonction de la carte pour afficher ou masquer la description
				card_found.affichage_description()
		if result_collision_mask == COLLISION_MASK_OPONENT_CARD:
			var card_found = result[0].collider.get_parent()
			if card_found:
				# Appelle la fonction de la carte pour afficher ou masquer la description
				card_found.affichage_description()
		
func hide_all_popups():
	
	# Supposons que card_manager_reference contient tous les nodes cartes comme enfants
	for card in card_manager_reference.get_children(): 
		if card.has_method("hide_description"):
			card.hide_description()
	for card in battle_manager.opponent_cards_on_battefield:
		card.hide_description()
	for card in battle_manager.spell_lancer:
		card.hide_description()
		
