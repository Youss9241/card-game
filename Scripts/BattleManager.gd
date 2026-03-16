extends Node2D

var combat = 0
var initialgame = 1
var wait_onesecond = 0

var battle_timer
var allies_cards_on_battefield = []
var opponent_cards_on_battefield = []
var all_cards_on_field_combined = []

var slot_allie =    []
var slot_ennemi = []

var player_health 
var opponent_health

var game_part
var second_spell = 0
var second_game = 360
var spell_lancer = []
var Ultime_lancer = []
var pos_spell =  [-12 ,405.0 ,989.0, 1576.0]
var imagespell = load("res://CardImage/Giant shuriken.png")

#count game
#var action_all = 0
#var action_used_allie = 0
#var action_used_opponent = 0
var action_used = [0,0]

var tombe_allie  = []
var tombe_ennemi = []
var globalId = 0

var names := []
var slot_indexe_allie = [1,2,3]
var slot_indexe_ennemi = [1,2,3]

var ap_have = 0
var ap_need = 0

var opponent_ap_have = 0
var opponent_ap_need = 0

#attack , hp
var value_type = ["attack","hp"]
var boost_allie_all_type = [0,0]
var boost_ennemie_all_type = [0,0]

var boost_allie_Spell = [0,0]
var boost_ennemie_Spell = [0,0]

var  sacrified_hp= [0,0]

var ascended = [0,0]
var level_up = [0,0]



# Called when the node enters the scene tree for the first time.	
func _ready() -> void:
	battle_timer = $"../BattleTimer"
	battle_timer.one_shot = true
	battle_timer.wait_time = 1.0
	game_part = "fight"
	$SpellMap.texture = imagespell

	
	
	

func _process(delta: float) -> void:

	if combat==1:
		
		
		if initialgame==1:
			$"../Deck".draw_initial_hand()
			initialgame -=1
		
		# claude ou mette ca pour chaque fois remettre ma main pleine ca crash
		#if $"../PlayerHand".MAX_HAND_SIZE >   $"../PlayerHand".player_hand.size() and wait_onesecond==1:
			#$"../Deck".deck_clicked()
		#var liste_hazard1 =	 random_list(allies_cards_on_battefield.size())
		#var liste_hazard2 = random_list(opponent_cards_on_battefield.size())
		#var player_id = multiplayer.get_unique_id
		#apply_random(player_id,liste_hazard1,liste_hazard2)
		#rpc("apply_random", player_id, liste_hazard1, liste_hazard2)
		
		$PlayerHero/TombeAllie.text = str(tombe_allie.size())
		
		
		if second_spell>0:
			$SpellMap.visible = true
			$"../SecondGame".visible = false
			$"../SecondSpell".text = str(int(second_spell))
			$"../SecondSpell".visible = true
			second_spell -= delta
			
			if second_spell<=0:
				# Récupère le dernier élément
				
				var last_card = spell_lancer[-1]
				last_card.clear_all_targets_preview(last_card.preview)
	# Active la carte si besoi
				last_card.activate_card()

	# Supprime le Node de la scène
				last_card.queue_free()

	# Supprime la référence du tableau
				spell_lancer.pop_back()

				if spell_lancer.size()==0:
					game_part = "fight"
					$"../SecondSpell".visible = false
				else:
					second_spell = 5
					spell_lancer[-1].show_last_preview()
		else:
			$SpellMap.visible = false
			for card in all_cards_on_field_combined:
				card.clear_preview()
			$"../SecondGame".text = str(int(second_game))
			$"../SecondGame".visible = true
			second_game -= delta
		#wait_onesecond = 1
	
func shuffle_slot_allie(code:int):
	

	var p = code % 6

	match p:
		0:
			pass
		1:
			slot_allie = [slot_allie[0], slot_allie[2], slot_allie[1]]
		2:
			slot_allie = [slot_allie[1], slot_allie[0], slot_allie[2]]
		3:
			slot_allie = [slot_allie[1], slot_allie[2], slot_allie[0]]
		4:
			slot_allie = [slot_allie[2], slot_allie[0], slot_allie[1]]
		5:
			slot_allie = [slot_allie[2], slot_allie[1], slot_allie[0]]


func shuffle_slot_ennemi(code:int):

	var p = code % 6

	match p:
		0:
			pass
		1:
			slot_ennemi = [slot_ennemi[0], slot_ennemi[2], slot_ennemi[1]]
		2:
			slot_ennemi = [slot_ennemi[1], slot_ennemi[0], slot_ennemi[2]]
		3:
			slot_ennemi = [slot_ennemi[1], slot_ennemi[2], slot_ennemi[0]]
		4:
			slot_ennemi = [slot_ennemi[2], slot_ennemi[0], slot_ennemi[1]]
		5:
			slot_ennemi = [slot_ennemi[2], slot_ennemi[1], slot_ennemi[0]]

func play_ultime_video(card,sens):

	var video = $"../CanvasLayer/VideoStreamPlayer"
	video.pivot_offset = video.size / 2
	video.scale.x = sens
	var path = "res://Videos/%s.ogv" % card.cardname
	
	
	video.stream = load(path)
	video.visible = true
	video.play()
	
	await video.finished
	
	video.visible = false
	
	# 🔥 Après la vidéo
	card.activate_card()
	game_part = "fight"

func opponent_turn():
	$"../OpponentDeck".draw_card()


	
func random_list(size):
	# Crée une liste d'indices [0,1,2,...,size-1] et la mélange
	var order = []
	for i in range(size):
		order.append(i)
		order.shuffle()
	return order
	
# Fonction pour retrouver une carte via son id
func get_card_by_id(id):
	for c in all_cards_on_field_combined:
		print("Vérification id carte sur le terrain :", c.id_card_unit)
		if c.id_card_unit == id:
			print("Carte trouvée ! id =", id, "nom =", c.cardname)
			return c
	print("Aucune carte trouvée pour id :", id)
	return null

@rpc("any_peer")	
func apply_shuffle_cimetiere(player_id,allies_tombe,ennemie_tombe):
	if multiplayer.get_unique_id == player_id:
		pass
	else:
		print("cimetiere bien melanger")
		tombe_allie = ennemie_tombe
		tombe_ennemi = allies_tombe
	
@rpc("any_peer")
func apply_random(player_id, allies_ids: Array, enemies_ids: Array,slot_indexe_alliex: Array, slot_indexe_ennemix: Array):
	# Reconstruction des listes à partir des IDs
	var new_allies = []
	var new_enemies = []

	if multiplayer.get_unique_id == player_id:
		print("joueur1")
		# Joueur qui lance
		for id in allies_ids:
			for c in allies_cards_on_battefield:
				if c.id_card_unit == id:
					new_allies.append(c)
					break
		for id in enemies_ids:
			for c in opponent_cards_on_battefield:
				if c.id_card_unit == id:
					new_enemies.append(c)	
					break
	else:
		# Adversaire → miroir
		
		print("joueur2")
		for id in enemies_ids:
			for c in allies_cards_on_battefield:
				print("le nombre d'ennemi est",enemies_ids.size())
				if c.id_card_unit == id:
					print("appliquer ")
					new_allies.append(c)
					break
		for id in allies_ids:
			for c in opponent_cards_on_battefield:
				if c.id_card_unit == id:
					new_enemies.append(c)
					break

	allies_cards_on_battefield = new_allies
	opponent_cards_on_battefield = new_enemies
	all_cards_on_field_combined = new_allies + new_enemies
	for card in allies_cards_on_battefield:
		card.allies = allies_cards_on_battefield
		card.ennemies = opponent_cards_on_battefield
		card.all_cards_on_field   = all_cards_on_field_combined
	for card in opponent_cards_on_battefield:
		card.allies = opponent_cards_on_battefield
		card.ennemies = allies_cards_on_battefield
		card.all_cards_on_field   = all_cards_on_field_combined
	# Crée une liste combinée pour sorts
	#var new_slot_allie = []
	#var new_slot_ennemi = []
	#if multiplayer.get_unique_id == player_id:
	## Joueur qui lance
#
		## Alliés
		#for number in slot_indexe_alliex:
			#var target_name = "CardSlot%d" % number
			#for slot in slot_allie:
				#if slot.name == target_name:
					#new_slot_allie.append(slot)
					#break  # on sort une fois trouvé
#
		## Ennemis
		#for number in slot_indexe_ennemix:
			#var target_name = "CardSlot%d" % number
			#for slot in slot_ennemi:
				#if slot.name == target_name:
					#new_slot_ennemi.append(slot)
					#break
	#else:
		## Miroir
#
		## Alliés
		#for number in slot_indexe_ennemix:
			#var target_name = "CardSlot%d" % number
			#for slot in slot_allie:
				#if slot.name == target_name:
					#new_slot_allie.append(slot)
					#break
#
	## Ennemis
		#for number in slot_indexe_alliex:
			#var target_name = "CardSlot%d" % number
			#for slot in slot_ennemi:
				#if slot.name == target_name:
					#new_slot_ennemi.append(slot)
					#break
#
	#slot_allie = new_slot_allie
	#slot_ennemi = new_slot_ennemi
#
	#print("slot allie sont:", slot_allie)
	#print("slot ennemi sont:", slot_ennemi)


func rebuild_all_cards():
	all_cards_on_field_combined = 	allies_cards_on_battefield + opponent_cards_on_battefield
	

# -----------------------------------
# Envoyer la jauge locale de chaque carte à l'autre joueur
# -----------------------------------
func envoyer_jauges_mirroir():
	
	for i in range(allies_cards_on_battefield.size()):
		var card_local = allies_cards_on_battefield[i]
		if card_local == null:
			continue
		var slot_index = i  # 🔹 Déclaration ici
		
		rpc("recevoir_jauge_mirroir", slot_index, card_local.jauge_attack)


# -----------------------------------
# Recevoir la jauge miroir de l'autre joueur et calculer la moyenne
# -----------------------------------
@rpc("any_peer")
func recevoir_jauge_mirroir(slot_index: int, jauge_autre: float):
	
	var card_local = null
	var card_opponent = null

	# Carte locale dans le même slot
	if slot_index < allies_cards_on_battefield.size():
		card_local = allies_cards_on_battefield[slot_index]

	# Carte ennemie dans le même slot
	if slot_index < opponent_cards_on_battefield.size():
		card_opponent = opponent_cards_on_battefield[slot_index]

	# Calcul de la moyenne et application
	if card_local != null and card_opponent != null:
		var moyenne = (card_local.jauge_attack + jauge_autre) / 2.0
		card_local.jauge_attack = moyenne
		card_opponent.jauge_attack = moyenne
	elif card_local != null:
		card_local.jauge_attack = jauge_autre
	elif card_opponent != null:
		card_opponent.jauge_attack = jauge_autre

func prepare_and_send_shuffle():
	var player_id = multiplayer.get_unique_id

	# Duplique et mélange localement
	var allies = allies_cards_on_battefield.duplicate()
	var enemies = opponent_cards_on_battefield.duplicate()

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
	allies_cards_on_battefield = allies
	opponent_cards_on_battefield = enemies
	
	var allies_cim = tombe_allie.duplicate()
	var enemies_cim = tombe_ennemi.duplicate()
	allies_cim.shuffle()
	enemies_cim.shuffle()
	tombe_allie = allies_cim
	tombe_ennemi = enemies_cim

	# Appelle le RPC et attends sa fin
	await rpc("apply_random", player_id, allies_ids, enemies_ids)
	await rpc("apply_shuffle_cimetiere", player_id, allies_cim, enemies_cim)

	# Maintenant les listes sont identiques pour les deux joueurs
