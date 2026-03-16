extends Node2D

const CARD_SCENE_PATH = "res://Scenes/OponnentCard.tscn"
const CARD_DRAWN_SPEED = 0.4

var deck_size
var card_database_reference 
var player_deck = []
var ultime_database_reference
@onready var battle_manager = get_node("/root/Main/PlayerField/BattleManager")
@onready var oponent_hero = battle_manager.get_node("PlayerHero")
@onready var opponent_deck = get_node("/root/Main/PlayerField/Deck")

@onready var player_hand = $"../OpponentHand"
@onready var opponent_hand = get_node("/root/Main/PlayerField/PlayerHand")

@onready var hero  = $"../OpponentHero"
var ratio_stat = []
var card_id_stat = []

var ultime_card = []

var all_cards_database_list = []
var random_all_card = []

var slot_random_id = []

var extra_card_database_reference
var all_extra_cards_database_list = []

var own


func _ready() -> void:
	card_database_reference = preload("res://Scripts/CardDataBase.gd")
	ultime_database_reference = preload("res://Scripts/UltimeDatabase.gd")
	print("suuu")
	for card_name in card_database_reference.CARDS:
		var data = card_database_reference.CARDS[card_name].duplicate()
		data["name"] = card_name
		all_cards_database_list.append(data)
		
	extra_card_database_reference = preload("res://Scripts/ExtraCardDatabase.gd")
	all_extra_cards_database_list = all_cards_database_list
		# Parcours toutes les cartes et duplique les données
	for card_name in extra_card_database_reference.CARDS:
		var data = extra_card_database_reference.CARDS[card_name].duplicate(true)
		data["name"] = card_name
		all_extra_cards_database_list.append(data)
	
	 	
# =====================================================
# DRAW CARD (VERSION DICTIONNAIRE)
# =====================================================

func draw_card(card_data,card_id,ratio):

	if deck_size - 1 == 0:
		visible = false
	else:
		
		var card_delete = player_deck[0]
		player_deck.erase(card_delete)
	
		$RichTextLabel.text = str(player_deck.size())
	
		if card_data.has("rarety") and card_data["rarety"] == "Ultime":
			create_card_instance(card_data, card_id, 3)
			battle_manager.opponent_ap_need = card_data["ap_requirert"]
		else:
			create_card_instance(card_data, card_id, 1)
			
	
func all_extra_card_shuffle_using_random_all_card_deterministic():
	print("\n========================================")
	print("🎴 SHUFFLE EXTRA CARDS POUR JOUEUR: ", multiplayer.get_unique_id())
	
	if all_extra_cards_database_list.size() == 0 or random_all_card.size() == 0:
		push_warning("⚠️ LISTE EXTRA VIDE!")
		return
	
	var n = all_extra_cards_database_list.size()
	
	print("📊 Taille EXTRA: ", n, " | Random: ", random_all_card.size())
	print("🎲 Randoms (3 premiers): ", random_all_card.slice(0, 3))
	
	# Faire une COPIE pour ne pas vider l'original
	var random_copy = random_all_card.duplicate()
	
	# Shuffle déterministe
	for i in range(n):
		var r = random_copy[0]
		random_copy.remove_at(0)
		var j = int(r) % n
		
		var temp = all_extra_cards_database_list[i]
		all_extra_cards_database_list[i] = all_extra_cards_database_list[j]
		all_extra_cards_database_list[j] = temp
	
	# Hash final (pour debug)
	var hash = ""
	for i in range(min(5, n)):
		hash += all_extra_cards_database_list[i]["name"][0]
	
	print("🔑 HASH FINAL EXTRA: ", hash)
	print("✅ Shuffle EXTRA terminé")
	print("========================================\n")
	return all_extra_cards_database_list
	
	
func shuffle_slot():
	var code = slot_random_id.pop_front()
	battle_manager.shuffle_slot_ennemi(code)
	

func all_card_shuffle_using_random_all_card_deterministic():
	print("\n========================================")
	print("🎴 SHUFFLE POUR JOUEUR: ", multiplayer.get_unique_id())
	
	if all_cards_database_list.size() == 0 or random_all_card.size() == 0:
		push_warning("⚠️ LISTE VIDE!")
		return
	
	var n = all_cards_database_list.size()
	
	print("📊 Taille: ", n, " | Random: ", random_all_card.size())
	print("🎲 Randoms (3 premiers): ", random_all_card.slice(0, 3))
	
	# Faire une COPIE pour ne pas vider l'original
	var random_copy = random_all_card.duplicate()
	
	# Shuffle
	for i in range(n):
		var r = random_copy[0]
		random_copy.remove_at(0)
		var j = int(r) % n
		
		var temp = all_cards_database_list[i]
		all_cards_database_list[i] = all_cards_database_list[j]
		all_cards_database_list[j] = temp
	
	# Hash final
	var hash = ""
	for i in range(min(5, n)):
		hash += all_cards_database_list[i]["name"][0]
	
	print("🔑 HASH FINAL: ", hash)
	print("✅ Shuffle terminé")
	print("========================================\n")
	return all_cards_database_list

func create_card_instance(card_data: Dictionary,id,Card_going) -> Node:
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	new_card.id_card_unit = id
	new_card.battle_manager = battle_manager
	new_card.opponent_hero = oponent_hero
	new_card.hero = hero
	
	
	# 🔥 On récupère le nom depuis le dictionnaire
	var card_name = card_data["name"]

	new_card.cardname = card_name
	new_card.carddata = card_data

	# Images
	var card_image_path = "res://Card/%s.png" % card_name
	var spell_image_path = "res://CardImage/%s.png" % card_name
	new_card.get_node("CardImage").texture = load(card_image_path)
	new_card.get_node("SpellImage").texture = load(spell_image_path)

	# Cost
	if card_data.has("cost"):
		new_card.cost = card_data["cost"]
		new_card.get_node("Cost").text = str(new_card.cost)
	else:
		new_card.cost = 0
		new_card.get_node("Cost").visible = false

	if card_data.has("capacities"):
		new_card.textcapa = generate_card_description(card_data["capacities"],new_card.carddata)
		new_card.capacity_card = card_data["capacities"]

	# Type
	new_card.card_type = card_data["type"]
	new_card.color = card_data["color"]
	new_card.rarety = card_data["rarety"]
	
	if new_card.card_type == "Unit":
		new_card.attack = card_data["attack"]
		new_card.health = card_data["health"]
		new_card.health_max = card_data["health"]
		new_card.attack_max = card_data["attack"]
		new_card.tribes = card_data.get("tribe", [])

		new_card.get_node("Attack").text = str(new_card.attack)
		new_card.get_node("Health").text = str(new_card.health)
	else:
		new_card.get_node("Attack").visible = false
		new_card.get_node("Health").visible = false
		new_card.get_node("Cost").visible = false
	
	

	new_card.deck = self
	new_card.opponent_deck = opponent_deck
	new_card.player_hand = player_hand
	new_card.opponent_hand = opponent_hand

	$"../CardManager".add_child(new_card)
	new_card.name = "Card"
	if Card_going==1:
		$"../OpponentHand".add_card_to_hand(new_card, CARD_DRAWN_SPEED)
	elif Card_going ==2:
		$"../OpponentHand".add_card_to_ex_pocket(new_card, CARD_DRAWN_SPEED)
	elif Card_going == 3:
		if card_data.has("Hero"):
			var hero_name = card_data["Hero"]
			hero.change_hero(hero_name)
		$"../OpponentHand".add_card_to_ultimate(new_card, CARD_DRAWN_SPEED)
		
	new_card.add_to_group("cards")
	return new_card

func use_card_id_stat():
	var result = card_id_stat[0]
	card_id_stat.remove_at(0)
	return result

func init(hero):
	oponent_hero = hero

		

# HELPERS
# -------------------------
func amount_to_text(v) -> String:
	if typeof(v) == TYPE_STRING:
		return v
	return str(v)

func is_x(v) -> bool:
	return typeof(v) == TYPE_STRING and "X" in str(v)


# -------------------------
# GENERATE CAP TEXT
# -------------------------

# -------------------------
# GENERATE CAP TEXT
# -------------------------
func generate_cap_text(cap: Dictionary,carddata) -> String:
	var text := ""
	
	# --- dictionnaire des sources X ---
	var x_sources = {
		"allied_actions": "action alliée jouée",
		"actions_used": "nombre total d’actions lancées",
		"units_dead": "unités mortes",
		"hero_hp": "la Vie de votre Héros",
		"cards_played": "le nombre de cartes jouées",
		"enemies_on_field": "le nombre d’unités ennemies sur le terrain",
		"nombre_tribe_cimei": "unité"
		
	}
	if cap.has("action"):
		if cap["action"] == "add":
			text = "Donne "
		elif cap["action"] == "remove":
			text = "Retire "
	# -------------------------
	# MOTS-CLÉS (TRIGGERS)
	# -------------------------
	match cap.get("type", ""):
		"resonate":
			return generate_trigger_text(cap, "Résonance:",carddata)
		"decimate":
			return generate_trigger_text(cap, "Décimation:",carddata)
		"on_field":
			return generate_trigger_text(cap, "Lorsqu'il est placé sur le terrain:",carddata)
		"damage_on_hero":
			return generate_trigger_text(cap, "Après avoir infligé des dégâts à l’ennemi Héros:",carddata)
		"attaque":
			return generate_trigger_text(cap, "Attaque:",carddata)
		"Mort":
				return generate_trigger_text(cap, "Mort:",carddata)
		"Quand un ennemie meurt":
			return generate_trigger_text(cap, "Quand un ennemie meurt:",carddata)
		"Ascension":
			return generate_trigger_text(cap, "Ascension:",carddata)
		"Vengeance":
				return generate_trigger_text(cap, "Vengeance:",carddata)
		"Détruit par effet de dégâts":
				return generate_trigger_text(cap, "Détruit par effet de dégâts:",carddata)
		"Level-up":
			var xp_need = cap.get("xp_need", 0)
			var effects = cap.get("effects", {})

			text = "Level-up: %d XP" % xp_need

			if effects.size() > 0:
				text += "\n"

				for level in effects.keys():
					var lvl_text = "Lv.%s : " % str(level)
					var lvl_effects = effects[level]

					var parts := []

					for e in lvl_effects:
						var effect_text = generate_cap_text(e,carddata)
						parts.append(effect_text)

					lvl_text += ", ".join(parts)
					text += lvl_text + "\n"

			return text.strip_edges()
		"when_stat_becomes":
			var stat = cap.get("stat", "attack")
			var value = cap.get("value", 0)

			var stat_text = ""
			match stat:
				"attack":
					stat_text = "l'attaque"
				"health":
					stat_text = "les PV"
				"cost":
					stat_text = "le coût"
				_:
					stat_text = stat

			text = "Lorsque %s devient %s :" % [stat_text, value]

			if cap.has("effects"):
				var parts := []
				for e in cap["effects"]:
					parts.append(generate_cap_text(e, carddata))

				if parts.size() > 0:
					text += " " + ", ".join(parts)

			return text
		"Dechainement":
			var value = cap.get("value", 0)
			text = "Déchaînement %d :" % value

			if cap.has("effects"):
				var parts := []
				for e in cap["effects"]:
					parts.append(generate_cap_text(e, carddata))

				if parts.size() > 0:
					text += " " + ", ".join(parts)

			return text
	# -------------------------
	# TYPE D'EFFET
	# -------------------------
	match cap.get("type", ""):
		"sceau":
			text = "donne sceau"
		"damage":
			var amount = cap.get("amount", 0) 
			var bonus = get_bonus_only(carddata, "attack")
			if is_x(amount):
				amount = "X + " + str(bonus) if bonus > 0 else "X"
			else:
				amount = int(amount) + bonus
			var is_split = cap.get("split", false)

			if is_split:
				text = "Inflige %s dégâts répartis" % amount_to_text(amount)
			else:
				text = "Inflige %s dégâts" % amount_to_text(amount)
		"boost_damage":
			var amount = cap.get("amount", 0)
			
			if is_x(amount):
				text = "+X d'attaque"
			else:
				text = "%s d'attaque" % ( "+" + str(amount) if amount > 0 else str(amount) )
			
		
			
		"boost_health":
			var amount = cap.get("amount", 0)
			if is_x(amount):
				text = "+X de PV"
			else:
				text = "%s de PV" % ( "+" + str(amount) if amount > 0 else str(amount) )

		"boost_stats":
			var atk = cap.get("amount1", 0)
			var hp = cap.get("amount2", 0)
			var parts := []

			if typeof(atk) == TYPE_STRING or atk != 0:
				if is_x(atk):
					var sign = "-" if "-" in str(atk) else "+"
					parts.append(sign + "X ATK")
				else:
					var action = "+" if atk > 0 else "-"
					parts.append("%s %s ATK" % [action, amount_to_text(abs(atk))])

			if typeof(hp) == TYPE_STRING or hp != 0:
				if is_x(hp):
					var sign = "-" if "-" in str(hp) else "+"
					parts.append(sign + "X PV")
				else:
					var action = "+" if hp > 0 else "-"
					parts.append("%s %s PV" % [action, amount_to_text(abs(hp))])

			text = ", ".join(parts)

		# TAGS SIMPLES
		"shield", "agility", "slow", "rush", "combo", "flight","Voile","insensible au dégat","Perforation","Anti Riposte","Propagation","Eveillé":
			text += "<%s>" % cap.get("type", "")
		"Charge Art":
			text += "<Charge Art %s>" % cap.get("amount", 0)
			
		"destroy":
			text = "Détruit"
		
		"send_to_grave":
			var amount = cap.get("target", 1)  # on utilise target comme quantité
			var card_text = "carte%s" % ("s" if amount > 1 else "")

			var zone_text := "dans votre cimetière"  # par défaut allié

			if cap.has("target_zone"):
				match cap["target_zone"]:
					3:
						zone_text = "dans votre cimetière"
					4:
						zone_text = "dans le cimetière ennemi"

			text = "Envoie %d %s %s" % [amount, card_text, zone_text]
		
		"invocation":
			text = "Place"		
		"transform_into":
			text = "Transforme"	
		"send_to_ex_pocket":
			text = "Ajoute une carte à la poche EX"
		"sacrifice_hp":
			var amount = cap.get("amount", 0)
			text = "Sacrifie %s PV" % amount_to_text(amount)
		"boost_game":
			var amount = cap.get("amount", 0)
			var boost_type = cap.get("boost_type", "")
			var v_index = cap.get("value", 0)
			
			var stat_name = battle_manager.value_type[v_index]
			
			var type_text = ""
			match boost_type:
				"Spell": type_text = "cartes actions"
				"Unit": type_text = "unités"
				_: type_text = boost_type
			text = "Donne +%d %s d'effet à toutes vos %s." % [amount, stat_name, type_text]
		_:
			text = "Effet inconnu"

	# -------------------------
	# CIBLE + ÉQUIPE
	# -------------------------
	if (cap.has("target") or cap.has("target_team") or cap.has("target_hero")) and not cap.get("ignore_target_text", false):
		var team_value: int = cap.get("target_team", 0)
		var target_value: int = cap.get("target", 0)
		var target_same: bool = cap.get("target_same", false)
		var same_ignore_txt : bool = cap.get("same_target_cast", false)
		var target_hero = cap.get("target_hero",-2)
		if target_same:
			# cible une autre unité de la même team
			if target_value == 1:
				text += " à une autre unité contrôlée par le même joueur"
			elif target_value == 2:
				text += " à deux autres unités contrôlées par le même joueur"
			elif target_value == 3:
				text += " à toutes les autres unités contrôlées par le même joueur"
		elif target_hero>0:
			if target_hero==1:
				text += " à votre héros"
			elif target_hero==2:
				text += " au héro adverse"
		elif same_ignore_txt:
			pass
		else:
			match target_value:
				#-2:
					#text += " à cette unité"
				-1:
					text += " à l'unité en face"
				0:
					match team_value:
						1: text += " à une unité alliée"
						2: text += " à une unité ennemie"
						0: text += " à une unité"
				1:
					match team_value:
						1: text += " à une unité alliée au hasard"
						2: text += " à une unité ennemie au hasard"
						0: text += " à une unité au hasard"
				2:
					match team_value:
						1: text += " à deux unités alliées au hasard"
						2: text += " à deux unités ennemies au hasard"
						0: text += " à deux unités au hasard"
				3:
					match team_value:
						1: text += " à toutes les unités alliées"
						2: text += " à toutes les unités ennemies"
						0: text += " à toutes les unités"
	
	
	if cap.has("condition"):
		var cond = cap["condition"]
		var stat = cond.get("stat", "attack")
		var op = cond.get("operator", "<=")
		var value = cond.get("value", 0)

		var stat_text = ""
		match stat:
			"attack": stat_text = "d'attaque"
			"health": stat_text = "de PV"
			"cost": stat_text = "de coût"

		match op:
			"<=":
				text += " ayant %d %s ou moins" % [value, stat_text]
			">=":
				text += " ayant %d %s ou plus" % [value, stat_text]
			"==":
				text += " ayant exactement %d %s" % [value, stat_text]
	# -------------------------
	# COULEUR
	# -------------------------
		if cond.has("color"):
			text += " %s" % cond["color"]
		if cond.has("name"):
			var names = cond["name"]
			if typeof(names) == TYPE_ARRAY:
				text += ": " + ", ".join(names)
			else:
				text += ": " + str(names)
			
	if cap.has("condition_game"):
		var cond_game = cap["condition_game"]

		# Cas : nombre de cartes dans une zone
		if cond_game.has("count"):
			var count_info = cond_game["count"]
			var zone_name = count_info.get("zone","")
			var value := 0
			var zone_text := ""
			
			if zone_name == "allied_actions":
				# Actions alliées jouées
				value = battle_manager.action_used[1]
				text += " (Si %d actions alliées ont été jouées)" % value
			else:
				# Autres zones (deck, main, tombe_allie...)
				var zone_ref = battle_manager.get(zone_name) if battle_manager.has_method("get") else battle_manager.get(zone_name)
				if typeof(zone_ref) == TYPE_ARRAY:
					value = zone_ref.size()
				else:
					value = 0
				zone_text = " dans %s" % zone_name
				text += " (Si %d carte%s%s)" % [value, "s" if value != 1 else "", zone_text]

	# -------------------------
	# X — SOURCE
	# -------------------------
	var has_x := false
	for k in ["amount", "amount1", "amount2"]:
		if cap.has(k) and is_x(cap[k]):
			has_x = true
			break

	if has_x and cap.has("source"):
		var source_key = cap.get("source", "")
		var value = 0
		var tribe_text = ""
		var zone_text = ""
		var tribes = cap.get("tribes", [])

	# --- Gestion des cas ---
	if has_x and cap.has("source"):
		var source_key = cap.get("source", "")
		var value = 0
		var tribe_text = ""
		var zone_text = ""
		var tribes = cap.get("tribes", [])  # tribus à filtrer

		# Cas tribu dans le cimetière
		if source_key == "nombre_tribe_cimetiere":
			value = get_cards_by_tribe(battle_manager.tombe_allie, tribes)
			zone_text = " dans votre cimetière"

			# texte pour la/les tribus
			if tribes.size() > 0:
				tribe_text = " " + ", ".join(tribes)

			text += ", pour chaque unité%s%s (%d actuellement)" % [tribe_text, zone_text, value]

		# Cas actions alliées
		elif source_key == "allied_actions":
			value = battle_manager.action_used[1]
			text += ", pour action alliée jouée (%d actuellement)" % value
		
		elif source_key == "attack":
			text += ", pour l'attaque de la carte"

		# Cas tribu dans la main
		elif source_key == "nombre_tribe_main":
			value = get_cards_by_tribe(battle_manager.main, tribes)
			zone_text = " dans votre main"

			if tribes.size() > 0:
				tribe_text = " " + ", ".join(tribes)

			text += ", pour chaque unité%s%s (%d actuellement)" % [tribe_text, zone_text, value]
		elif source_key=="hero_hp":
				text += " (X = PV Héros)"
		elif source_key=="sacrified_hp":
				text += " (X = PV sacrifiés : %d)" % battle_manager.sacrified_hp[1]
		elif source_key=="boost_allie_Spell":
				text += " (X = boost Action effect: %d)" % battle_manager.boost_ennemie_Spell[0]
		elif source_key=="level_up":
				text += " (X = Level-up effectués: %d)" % battle_manager.level_up[1]
	# MOT_LIEN

	# -------------------------
	# MOT_LIEN
	if cap.has("mot_lien"):
		text += " " + cap["mot_lien"]

	if cap.get("lifesteal_hero", false) and cap.get("type", "") == "damage":
		text += " Votre héros gagne de la vie égale aux dégâts infligés."
	if cap.has("duration"):
		var d = cap["duration"]
		if d > 0:
			text += " (pendant %d attaque%s)" % [d, "s" if d > 1 else ""]
	if cap.has("duration_seconde"):
		var d = cap["duration_seconde"]
		if d > 0:
			text += " (pendant %d seconde%s)" % [d, "s" if d > 1 else ""]
	return text


	
func generate_trigger_text(cap: Dictionary, label: String,carddata) -> String:
	var text = label
	if cap.has("effects"):
		var sub_texts := []
		for effect in cap["effects"]:
			sub_texts.append(generate_cap_text(effect,carddata))
		if sub_texts.size() > 0:
			text += " " + ", ".join(sub_texts)
	return text


func generate_card_description(capabilities,carddata) -> String:
	var text := ""

	# si c'est une liste (unités)
	if typeof(capabilities) == TYPE_ARRAY:
		for cap in capabilities:
			text += generate_cap_text(cap,carddata) + "\n"

	# si c'est un dictionnaire (sort)
	elif typeof(capabilities) == TYPE_DICTIONARY:
		text +=  generate_cap_text(capabilities,carddata) + "\n"

	return text

func count_cards_by_tribe_in_graveyard(tribes: Array) -> int:
	var result = []
	for card_key in battle_manager.tombe_ennemi.keys():
		var card = battle_manager.tombe_ennemi[card_key]
		if card.has("tribe"):
			for t in tribes:
				if t in card["tribe"]:
					result.append(card)
					break  # on compte chaque carte une seule fois
	return result.size()

func get_cards_by_tribe(zone, tribes: Array, return_list: bool = false):
	var result = []

	if typeof(zone) == TYPE_DICTIONARY:
		for card_key in zone.keys():
			var card = zone[card_key]
			if card.has("tribe"):
				for t in tribes:
					if t in card["tribe"]:
						result.append(card)
						break
	elif typeof(zone) == TYPE_ARRAY:
		for card in zone:
			if card.has("tribe"):
				for t in tribes:
					if t in card["tribe"]:
						result.append(card)
						break

	if return_list:
		return result
	else:
		
		return result.size()

func get_bonus_only(carddata, modifier_type: String = "") -> int:
	var bonus = 0
	
	# On vérifie si la carte est un sort ou une unité via ses données
	var is_spell = (carddata.get("type", "") == "Spell")

	match modifier_type:
		"attack":
			bonus += battle_manager.boost_ennemie_all_type[0]
			if is_spell:
				bonus += battle_manager.boost_ennemie_Spell[0]
			
		
	return bonus
