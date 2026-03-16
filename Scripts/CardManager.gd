extends Node2D



const COLLISION_MASK_CARD = 1
const COLLISION_MASK_CARD_SLOT = 2
const COLLISION_MASK_CARD_SLOT_OPPONENT = 8
const DEFAULT_CARD_MOVE_SPEED = 0.1

var battle

var card_being_dragged: Node2D = null
var drag_offset: Vector2 = Vector2.ZERO
var screen_size
var estEntrainSurvoler
var player_hand_reference 
var opponent_hand_reference
var battle_manager : Node = null



var mode

func _ready() -> void:
	screen_size= get_viewport_rect().size
	player_hand_reference = $"../PlayerHand"
	
	$"../InuptManager".connect("left_mouse_button_released", on_left_click_released)
	battle_manager = get_parent()
	battle = $"../BattleManager"



func _process(delta: float) -> void:
	
	if card_being_dragged:
		var mouse_pos = get_global_mouse_position()
		var target_pos = mouse_pos + drag_offset
		
		var sprite = card_being_dragged.get_node("CardImage") as Sprite2D
		var card_size = sprite.texture.get_size() * sprite.scale
		var half_size = card_size / 2

		card_being_dragged.global_position = Vector2(
			clamp(target_pos.x, half_size.x-card_size.x, screen_size.x - half_size.x),
			clamp(target_pos.y, half_size.y- card_size.y, screen_size.y - half_size.y)
			)
	
		var allie_field_ref = get_parent().get_parent().get_node("PlayerField")
		var card_slots = allie_field_ref.get_node("CardSlots")
		var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
		var enemy_card_slots = opponent_field_ref.get_node("CardSlots")

		if card_being_dragged.card_type == "Spell" :
			var first_cap = card_being_dragged.capacity_card[0]
			if card_being_dragged.target_team == 2:
				for slot in enemy_card_slots.get_children():
					slot.check_spell(first_cap)
			elif card_being_dragged.target_team == 1:
				for slot in card_slots.get_children():
					slot.check_spell(first_cap)
				
			elif card_being_dragged.target_team == 0:
				for slot in enemy_card_slots.get_children() + card_slots.get_children():
					slot.check_spell(first_cap)
			elif card_being_dragged.target_team ==-1:
				for slot in enemy_card_slots.get_children() + card_slots.get_children():
					slot.possible_spell = 1


	 



func start_drag(card):
	prepare_and_send_shuffle()
	
	# On récupère tous les monstres sur le terrain
	
	if card.card_type=="Unit" and battle.game_part=="spell":
		return
	if card.attacking:
		return
	if card.used:
		return
	
	card_being_dragged = card
	card.scale = Vector2(1,1)

	
func finish_drag():
	var player_id = multiplayer.get_unique_id

	#var allies = battle.allies_cards_on_battefield.duplicate()
	#var enemies = battle.opponent_cards_on_battefield.duplicate()
#
	## Mélanger
	#allies.shuffle()
	#enemies.shuffle()
#
	## Extraire les id
	#var allies_ids = []
	#for c in allies:
		#allies_ids.append(c.id_card_unit)
#
	#var enemies_ids = []
	#for c in enemies:
		#enemies_ids.append(c.id_card_unit)
#
	## Appliquer localement
	#battle.allies_cards_on_battefield = allies
	#battle.opponent_cards_on_battefield = enemies
#
	## Envoyer via RPC
	#rpc("apply_random", player_id, allies_ids, enemies_ids)
#
	#

		


	if card_being_dragged==null:
		return
	card_being_dragged.scale = Vector2(1.05,1.05)

	var card_slot_found = raycast_check_for_card_slot()
	var card_slot_opponent_found = raycast_check_for_card_slot_Opponent()
	var card_slot_spell = null
	var targetTeam
	
	# On récupère tous les monstres sur le terrain
	
	# On récupère tous les monstres sur le terrain

	

	
	
	if card_slot_found:
		card_slot_spell = card_slot_found
		targetTeam = 1
	elif card_slot_opponent_found:
		card_slot_spell = card_slot_opponent_found
		targetTeam = 2
			
	

	if card_being_dragged.card_type == 'Unit':		
		if card_slot_found and not card_slot_found.card_in_slot and $"../ProgressBar".value>=card_being_dragged.cost:
			
			$"../ProgressBar".mp -= card_being_dragged.cost
			
			
			
			play_card_here_and_for_clients_opponent(player_id,str(card_being_dragged.name),str(card_slot_found.name))
			rpc("play_card_here_and_for_clients_opponent",player_id,str(card_being_dragged.name),str(card_slot_found.name))
		
		elif card_slot_found and card_slot_found.card_in_slot  and $"../ProgressBar".value>=card_being_dragged.cost and card_being_dragged.has_ascension():
			$"../ProgressBar".mp -= card_being_dragged.cost
			
			
			play_card_here_and_for_clients_opponent(player_id,str(card_being_dragged.name),str(card_slot_found.name))
			rpc("play_card_here_and_for_clients_opponent",player_id,str(card_being_dragged.name),str(card_slot_found.name))
		 
		else:
			player_hand_reference.return_card_to_origin(card_being_dragged)
			
	elif card_being_dragged.card_type == 'Spell' and card_being_dragged.rarety=="Ultime":
		if card_slot_spell and card_slot_spell.possible_spell ==1  and battle.ap_have>=battle.ap_need:
			print("ultime")
			play_ultime_here_and_for_clients_opponent(player_id,str(card_being_dragged.name),str(card_slot_spell.name),targetTeam)
			rpc("play_ultime_here_and_for_clients_opponent",player_id,str(card_being_dragged.name),str(card_slot_spell.name),targetTeam)
			
		else:
			player_hand_reference.return_card_to_origin(card_being_dragged)
	elif card_being_dragged.card_type == 'Spell':
		if card_slot_spell and card_slot_spell.possible_spell ==1  and $"../ProgressBar".value>=card_being_dragged.cost:
			$"../ProgressBar".mp -= card_being_dragged.cost
			play_spell_here_and_for_clients_opponent(player_id,str(card_being_dragged.name),str(card_slot_spell.name),targetTeam)
			rpc("play_spell_here_and_for_clients_opponent",player_id,str(card_being_dragged.name),str(card_slot_spell.name),targetTeam)
			
			
		else:
			player_hand_reference.return_card_to_origin(card_being_dragged)
	
	else:
			player_hand_reference.return_card_to_origin(card_being_dragged)
	
	card_being_dragged = null
	var allie_field_ref = get_parent().get_parent().get_node("PlayerField")
	var card_slots = allie_field_ref.get_node("CardSlots")
	var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
	var enemy_card_slots = opponent_field_ref.get_node("CardSlots")
	# Après avoir remis la liste aléatoire
	# Pour les alliés


	for slot in card_slots.get_children():
		
		if slot.card_in_slot and slot.card_slot_card_is_in != null:
		
			var card = slot.card_slot_card_is_in

			card.allies = battle.allies_cards_on_battefield
			card.ennemies = battle.opponent_cards_on_battefield

			card.all_cards_on_field = battle.all_cards_on_field_combined
		
			
	# Pour les ennemis
	for slot in enemy_card_slots.get_children():
		
		if slot.card_in_slot and slot.card_slot_card_is_in != null:
		
			var card = slot.card_slot_card_is_in
			card.ennemies = battle.allies_cards_on_battefield
			card.allies = battle.opponent_cards_on_battefield
			card.all_cards_on_field = battle.all_cards_on_field_combined
			
	for slot in enemy_card_slots.get_children() + card_slots.get_children():
		slot.possible_spell = 0
	
		
		


func prepare_and_send_shuffle():
	var player_id = multiplayer.get_unique_id
	
	# Duplique et mélange localement
	var allies = battle.allies_cards_on_battefield.duplicate()
	var enemies = battle.opponent_cards_on_battefield.duplicate()

	allies.shuffle()
	enemies.shuffle()

	# Récupère juste les IDs pour envoyer via RPC
	var allies_ids = []
	for c in allies:
		allies_ids.append(c.id_card_unit)

	var enemies_ids = []
	for c in enemies:
		enemies_ids.append(c.id_card_unit)

	# Applique localement immédiatement
	battle.allies_cards_on_battefield = allies
	battle.opponent_cards_on_battefield = enemies
	
	
	var allies_cim = battle.tombe_allie.duplicate()
	var enemies_cim = battle.tombe_ennemi.duplicate()
	allies_cim.shuffle()
	enemies_cim.shuffle()
	battle.tombe_allie = allies_cim
	battle.tombe_ennemi = enemies_cim
	
	#battle.slot_indexe_allie.shuffle()
	#battle.slot_indexe_ennemi.shuffle()
	#
	# Appelle le RPC et attends sa fin
	#await battle.rpc_id(1, "apply_random", player_id, allies_ids, enemies_ids)
	await battle.rpc("apply_random", player_id, allies_ids, enemies_ids,battle.slot_indexe_allie , battle.slot_indexe_ennemi)
	await battle.rpc("apply_shuffle_cimetiere", player_id, allies_cim, enemies_cim)
	


	# ⚠️ Remplace 1 par l’ID du peer adverse si tu veux l’envoyer directement

	# Maintenant les listes sont identiques pour les deux joueurs



@rpc("any_peer")
func play_card_here_and_for_clients_opponent(player_id,card_name,card_slot_name):
	var card
	var card_slot
	var activate_ascend = false
	
	
	if multiplayer.get_unique_id == player_id:
		card = get_node(card_name)
		card_slot = $"../CardSlots".get_node(card_slot_name)
		if card_slot.card_in_slot:
			var old_card = card_slot.card_slot_card_is_in
			if old_card:
				battle.ascended[0] +=1
				activate_ascend = true
				old_card.dead()

		card.position = card_slot.position
		player_hand_reference.remove_card_from_hand(card)
		#card.get_node("Area2D/CollisionShape2D").disabled = true
		var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
		card.opponent_slot = opponent_field_ref.get_node("CardSlots/"+card_slot_name)
		battle.allies_cards_on_battefield.append(card)
		card.allies = battle.allies_cards_on_battefield
		card.ennemies = battle.opponent_cards_on_battefield
		card.all_cards_on_field = battle.all_cards_on_field_combined
		for carte in battle.allies_cards_on_battefield:
			if carte != card:  # on exclut la carte qui vient d’être posée
				carte.give_xp(card.cost)
		battle.ap_have += card.cost
				
		
		
		
		
	
	else:
		
		var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
		var allie_field_ref = get_parent().get_parent().get_node("PlayerField")
		card = opponent_field_ref.get_node("CardManager/"+card_name)
		
		card_slot = opponent_field_ref.get_node("CardSlots/"+card_slot_name)
		if card_slot.card_in_slot:
			var old_card = card_slot.card_slot_card_is_in
			if old_card:
				battle.ascended[1] +=1
				activate_ascend = true
				old_card.dead()

		opponent_field_ref.get_node("OpponentHand").remove_card_from_hand(card)

		var tween = get_tree().create_tween()
		tween.tween_property(card, "position", card_slot.position, DEFAULT_CARD_MOVE_SPEED)

		card.get_node("AnimationPlayer").play("card_flip")
		card.opponent_slot = allie_field_ref.get_node("CardSlots/"+card_slot_name)
		battle.opponent_cards_on_battefield.append(card)
		card.allies =  battle.opponent_cards_on_battefield
		card.ennemies =battle.allies_cards_on_battefield
		card.all_cards_on_field = battle.all_cards_on_field_combined
		for carte in battle.opponent_cards_on_battefield:
				if carte != card:  # on exclut la carte qui vient d’être posée
					carte.give_xp(card.cost)
		battle.opponent_ap_have += card.cost	
		
	
	card.card_slot_card_is_in = card_slot
	card_slot.card_slot_card_is_in = card
	card.card_in_slot = true
	card_slot.card_in_slot = true
	card.attacking = true
	card.activate_card("on_field")
	card.activate_card()
	if activate_ascend:
		card.activate_ascension()

func play_card_enemy(card, card_slot):
	var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
	var allie_field_ref = get_parent().get_parent().get_node("PlayerField")

	# Si elle vient de la main ennemie
	if opponent_field_ref.get_node("OpponentHand").has_method("remove_card_from_hand"):
		opponent_field_ref.get_node("OpponentHand").remove_card_from_hand(card)

	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", card_slot.position, DEFAULT_CARD_MOVE_SPEED)

	card.get_node("AnimationPlayer").play("card_flip")
	card.opponent_slot = allie_field_ref.get_node("CardSlots/" + card_slot.name)

	battle.opponent_cards_on_battefield.append(card)
	card.allies = battle.opponent_cards_on_battefield
	card.ennemies = battle.allies_cards_on_battefield
	card.all_cards_on_field = battle.all_cards_on_field_combined

	finalize_card_placement(card, card_slot)
	

func play_card_allie(card, card_slot):
	card.position = card_slot.position

	# Si elle vient de la main, on peut retirer de la main
	if card.get_parent().has_method("remove_card_from_hand"):
		card.get_parent().remove_card_from_hand(card)

	var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
	card.opponent_slot = opponent_field_ref.get_node("CardSlots/" + card_slot.name)

	battle.allies_cards_on_battefield.append(card)
	card.allies = battle.allies_cards_on_battefield
	card.ennemies = battle.opponent_cards_on_battefield
	card.all_cards_on_field = battle.all_cards_on_field_combined

	finalize_card_placement(card, card_slot)


func finalize_card_placement(card, card_slot):
	card.card_slot_card_is_in = card_slot
	card_slot.card_slot_card_is_in = card

	card.card_in_slot = true
	card_slot.card_in_slot = true

	card.attacking = true
	card.activate_card("on_field")
	

@rpc("any_peer")
func play_spell_here_and_for_clients_opponent(player_id, card_name, slot_name, targetTeam):
	var card
	var target_slot	
	
	#  LANCEUR
	if multiplayer.get_unique_id == player_id:
		card = get_node(card_name)
		if targetTeam == 1:
			target_slot = get_parent().get_parent().get_node("PlayerField/CardSlots/" + slot_name)
		else:
			target_slot = get_parent().get_parent().get_node("OpponentField/CardSlots/" + slot_name)
		battle.action_used[0] += 1
		player_hand_reference.remove_card_from_hand(card)
		card.allies = battle.allies_cards_on_battefield
		card.ennemies = battle.opponent_cards_on_battefield
		card.all_cards_on_field = card.allies + card.ennemies 
		# Active Résonance de toutes les cartes déjà sur le terrain
		for carte in battle.allies_cards_on_battefield:
			carte.activate_card("resonate")
		for carte in battle.opponent_cards_on_battefield:
			carte.activate_card("resonate")
		battle.ap_have += card.cost
				
		

	#  ADVERSAIRE
	else:
		var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
		var allie_field_ref = get_parent().get_parent().get_node("PlayerField")

		card = opponent_field_ref.get_node("CardManager/" + card_name)
		opponent_field_ref.get_node("OpponentHand").remove_card_from_hand(card)

		if targetTeam == 1:
			target_slot = opponent_field_ref.get_node("CardSlots/" + slot_name)
		else:
			target_slot = allie_field_ref.get_node("CardSlots/" + slot_name)
		battle.action_used[1] +=1
		card.get_node("AnimationPlayer").play("card_flip")
		card.allies =  battle.opponent_cards_on_battefield
		card.ennemies =battle.allies_cards_on_battefield
		card.all_cards_on_field = card.allies + card.ennemies 
		
		for carte in battle.allies_cards_on_battefield:
			carte.activate_card("resonate")
		for carte in battle.opponent_cards_on_battefield:
			carte.activate_card("resonate")
		battle.opponent_ap_have += card.cost
	card.target = target_slot.card_slot_card_is_in
	
	battle.game_part = "spell"
	battle.second_spell =5
	battle.spell_lancer.append(card)
	card.preview = card.card_preview()
	

	card.show_preview(card.preview)
	

	# Position de la carte
	card.position = Vector2(300 + battle.pos_spell[battle.spell_lancer.size()-1], 100)
	
	card.get_node("CardImage").visible = false
	card.get_node("SpellImage").visible = true
	card.get_node("Cost").visible = false
	# On n'utilise plus le scale
	# card.scale = Vector2(0.05, 0.05)
	card.used = true


	

@rpc("any_peer")
func play_ultime_here_and_for_clients_opponent(player_id, card_name, slot_name, targetTeam):
	var card
	var target_slot	
	var sens
	#  LANCEUR
	if multiplayer.get_unique_id == player_id:
		battle.ap_have -= battle.ap_need
		sens = 1
		card = get_node(card_name)
		if targetTeam == 1:
			target_slot = get_parent().get_parent().get_node("PlayerField/CardSlots/" + slot_name)
		else:
			target_slot = get_parent().get_parent().get_node("OpponentField/CardSlots/" + slot_name)
		card.allies = battle.allies_cards_on_battefield
		card.ennemies = battle.opponent_cards_on_battefield
		card.all_cards_on_field = card.allies + card.ennemies 
		# Active Résonance de toutes les cartes déjà sur le terrain
	#  ADVERSAIRE
	else:
		battle. opponent_ap_have -= battle.opponent_ap_need
		sens = -1
		var opponent_field_ref = get_parent().get_parent().get_node("OpponentField")
		var allie_field_ref = get_parent().get_parent().get_node("PlayerField")

		card = opponent_field_ref.get_node("CardManager/" + card_name)
		opponent_field_ref.get_node("OpponentHand").remove_card_from_hand(card)

		if targetTeam == 1:
			target_slot = opponent_field_ref.get_node("CardSlots/" + slot_name)
		else:
			target_slot = allie_field_ref.get_node("CardSlots/" + slot_name)
		
		card.get_node("AnimationPlayer").play("card_flip")
		card.allies =  battle.opponent_cards_on_battefield
		card.ennemies =battle.allies_cards_on_battefield
		card.all_cards_on_field = card.allies + card.ennemies 
	card.target = target_slot.card_slot_card_is_in
	
	
	battle.game_part = "Ultime"
	battle.play_ultime_video(card,sens)
	player_hand_reference.return_card_to_origin(card)
	opponent_hand_reference.return_card_to_origin(card)
	



func connect_card_signals(card):
	card.connect("survoler",QuandSurvoler		)
	card.connect("survoler_non",NonSurvoler		)
	
	
func on_left_click_released():
	
	if card_being_dragged:
			finish_drag()
	
func QuandSurvoler(card):

	if !estEntrainSurvoler:
		estEntrainSurvoler = true
		highlight(card, true)
	if card.used:
		card.show_preview(card.preview)

func NonSurvoler(card):
	# Ne fait la désactivation que si la carte était survolée
	if estEntrainSurvoler:
		highlight(card, false)
	if card.used:
		card.show_last_preview()

	estEntrainSurvoler = false # Reset le flag

	# Vérifie s’il y a une autre carte sous le curseur
	var newcarsurvoler = raycast_check_for_card()
	if newcarsurvoler:
		highlight(newcarsurvoler, true)
		estEntrainSurvoler = true  # On remet le flag pour cette nouvelle carte
	
func highlight(card,survoler):
	if survoler:
		card.scale = Vector2(1.05,1.05)
		card.z_index = 2
	else:
		card.scale = Vector2(1,1)
		card.z_index = 1	
		
	

func raycast_check_for_card():
	
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	

	parameters.collision_mask = COLLISION_MASK_CARD

	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()

	return null

func raycast_check_for_card_slot():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD_SLOT

	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()

	return null

func raycast_check_for_card_slot_Opponent():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD_SLOT_OPPONENT

	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()

	return null
