extends Node2D


var preview_instances := []  # pour stocker les previews
var cardname
var preview
var carddata

signal survoler
signal survoler_non
var battle_manager
var opponent_hero
var hero
var dead_triggered = false
var already_die = false
var deck
var opponent_deck

var player_hand
var opponent_hand

#slot

var starting_position
var card_slot_card_is_in
var card_in_slot = false
var opponent_slot
var target_team
var target
var allies 
var ennemies
var all_cards_on_field

var DamageScene = preload("res://Scenes/damage.tscn")

#stat
var health 
var health_max
var card_type
var attack
var attack_max
var cost
var color 
var tribes
var rarety

#fighting
var attacking 
var used
var moovetext
var jauge_attack = 0.0
var speed_multiplier = 1

#capacite
var textcapa

var capacity_card = null

#magouille
var previous_targets: Array = []
var id_card_unit
var ratio_die
	
var continue_spell = true
 # référence à ton Particles2D
@export var card_manager : Node
var seconde_carte= 0

var stored_values := []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	
	card_manager = get_parent()
	get_parent().connect_card_signals(self)


	



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	if capacity_card != null and attacking:
		for cap in capacity_card:
			if cap.get("type","") == "when_stat_becomes" and not cap.get("used", false):
				match cap.get("stat",""):
					"attack":
						if attack >= cap.get("value",0):
							cap["used"] = true
							activate_card("when_stat_becomes")
					"health":
						if health >= cap.get("value",0):
							cap["used"] = true
							activate_card("when_stat_becomes")
			if cap.get("type","") == "Dechainement" and not cap.get("used", false):
				
				if hero.hp <=  cap.get("value",0):
					print("hero hp",hero.hp)
					cap["used"] = true
					activate_card("Dechainement")
	if attacking and battle_manager.game_part == "fight":
		
		
	
		
		speed_multiplier = 1
		if has_capacity("slow"):
			speed_multiplier = 0.5

		if has_capacity("agility"):
			speed_multiplier  = 2
		
		jauge_attack += delta * 10 * speed_multiplier
		seconde_carte+= delta*13
		
		if seconde_carte>=20:
			update_temporary_boosts(true)
			seconde_carte=0
		
			
		
		$Laser.visible = true
		$Laser/Line2D.points = [Vector2.ZERO, Vector2(jauge_attack, 0)]
		#$Laser/LaserParticles.emitting = true
	
		if jauge_attack >= 100:
			activate_card("attaque")
			var effect_params = {}
			if has_capacity("Propagation"):
				effect_params["Propagation"] = true
			print("competence attaque active")
			print(ennemies)
			if opponent_slot.card_slot_card_is_in:
				var enemy = opponent_slot.card_slot_card_is_in

				# --- CAS FLIGHT (pas de confrontation) ---
				if has_capacity("flight") \
				and not enemy.has_capacity("flight") \
				and not enemy.has_capacity("anti-air"):
					if has_capacity("combo"):
						opponent_hero.appliquer_degat(attack)
						
						activate_card("damage_on_hero")

					opponent_hero.appliquer_degat(attack)
					
					activate_card("damage_on_hero")
					jauge_attack = 0
					update_temporary_boosts()
					return  # 🔴 IMPORTANT : on sort ici

				# --- COMBAT NORMAL ---
				if has_capacity("combo"):
					appliquer_degat(enemy, attack, 1,self,effect_params)
					

				appliquer_degat(enemy, attack, 1,self,effect_params)
				if  not has_capacity("Anti Riposte"):
					appliquer_degat(self, enemy.attack, 1)
				
				
				

			else:
				if has_capacity("combo"):
					print("combo!!!")
				opponent_hero.appliquer_degat(attack)	
				
				activate_card("damage_on_hero")
				
			update_temporary_boosts()
			jauge_attack = 0

			
		
		
func _on_area_2d_mouse_entered() -> void:
	print("La souris est sur : ", cardname)
	emit_signal("survoler",self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("survoler_non",self)
	
func attack_charge():
	pass


	
	

func appliquer_degat(target_card, amount, autorisation, attacker = null,effect_params = {}):
	if target_card == null:
		return
	#OPTION
	var lifestealhero = effect_params.get("lifesteal", false)
	var active_effet_degat = effect_params.get("active_effet_degat", false)
	
	
	
	
	if target_card.has_capacity("shield"):
		target_card.consume_capacity("shield")
		return
	if target_card.has_capacity("insensible au dégat"):
		return

	# Spawn du popup
	var damage_popup = DamageScene.instantiate()
	get_tree().current_scene.add_child(damage_popup)
	damage_popup.position = target_card.global_position + Vector2(-10, -40)
	damage_popup.get_node("TextLabel").text = str(amount)
	# --- Choix de l'animation selon le type de carte ---
	if target_card in allies:
		damage_popup.get_node("AnimationPlayer").play("pop_left")
	else:
		damage_popup.get_node("AnimationPlayer").play("pop_right")

	# Décrémente la vie
	if effect_params.get("lifesteal_hero", false):
		hero.change_health(amount)
	target_card.health -= amount
	if effect_params.get("Propagation", false):
		# Liste des slots autour selon la carte ciblée
		var propagation_slots := []
		match target_card.card_slot_card_is_in.name:
			"CardSlot1": propagation_slots = ["CardSlot2"]
			"CardSlot2": propagation_slots = ["CardSlot1", "CardSlot3"]
			"CardSlot3": propagation_slots = ["CardSlot2"]

		# Parcours toutes les cartes ennemies sur le terrain
		for enemy_card in battle_manager.opponent_cards_on_battefield:
		# On ne retape pas la carte cible
			if enemy_card.card_slot_card_is_in.name in propagation_slots and enemy_card != target_card:
				var new_effect_params = effect_params.duplicate(true)
				new_effect_params.erase("Propagation")  # éviter boucle infinie
				var half_amount = int(floor(amount / 2))
				appliquer_degat(enemy_card, half_amount, autorisation, attacker, new_effect_params)


	
	if attacker != null:  # on s'assure qu'il y a bien un attaquant
		if attacker.has_capacity("Heavy Perforation") and target_card.health <= 0:
			opponent_hero.change_health(-amount)
		elif attacker.has_capacity("Perforation") and target_card.health <= 0:
			var surplus = -target_card.health
			if surplus > 0:
				opponent_hero.change_health(-surplus)

	# 🔴 Si la carte va mourir, on déclenche les effets avant le queue_free
	if target_card.health <= 0 and not target_card.dead_triggered:
		target_card.dead_triggered = true  # évite le double
		if attacker != null and attacker.has_capacity("decimate"):
			attacker.activate_card("decimate")
			
		if effect_params.get("active_effet_degat", false):
		
			attacker.activate_card("Détruit par effet de dégâts")

	# Mise à jour visuelle et gestion du slot / queue_free
	target_card.update_health()


func send_to_graveyard(card_data):
	
	var copy = card_data.duplicate(true)
	copy["location"] = "graveyard"
	print("ma stat est de:",copy)
	var index = int(deck.ratio_stat[0] * battle_manager.tombe_allie.size())
	deck.ratio_stat.remove_at(0)
	battle_manager.tombe_allie.insert(index, copy)
	


func send_to_deck(card_data):
	var copy = card_data.duplicate(true)
	copy["location"] = "deck"
	var index = int(deck.ratio_stat[0] * deck.player_deck.size())
	deck.ratio_stat.remove_at(0)
	deck.player_deck.insert(index, copy)
	#deck.player_deck.append(copy)
	deck.get_node("RichTextLabel").text = str(deck.player_deck.size())


func dead(ghost: bool = false):

	if already_die:
		return
	
	already_die = true

	# -------------------------
	# MODE NORMAL → active les effets Mort
	# -------------------------
	if not ghost:
		activate_card("Mort", true)
		#await get_tree().create_timer(1).timeout
		
		print("carte alliée morte")
		print(cardname)

	# -------------------------
	# 2️⃣ Mise à jour du slot
	# -------------------------
	if card_slot_card_is_in != null:
		var slot = card_slot_card_is_in
		slot.card_in_slot = false
		slot.card_slot_card_is_in = null
		card_slot_card_is_in = null

	# -------------------------
	# 3️⃣ Retirer la carte des listes du terrain
	# -------------------------
	battle_manager.allies_cards_on_battefield.erase(self)
	battle_manager.all_cards_on_field_combined.erase(self)

	# -------------------------
	# 4️⃣ Capacités spéciales (uniquement si pas ghost)
	# -------------------------
	if not ghost:
		if has_capacity("Vengeance"):
			activate_card("Vengeance")
			

			var reduced_cost = carddata["cost"] * 0.5
			carddata["cost"] = int(ceil(reduced_cost))
			consume_capacity_from_carddata("Vengeance")
			send_to_deck(carddata)
		else:
			send_to_graveyard(carddata)
				# 🔹 0️⃣ Déclenche les triggers "quand un ennemi meurt" pour toutes les cartes ennemies
		for c in battle_manager.opponent_cards_on_battefield:
				c.activate_card("Quand un ennemie meurt")

	# -------------------------
	# 5️⃣ Suppression finale
	# -------------------------
	queue_free()

func update_health():
	# Met à jour la couleur et le texte
	
	# Vérifie si la carte est morte
	if health <= 0:
		print('"_head"')
		dead()
		
		# Si la carte est dans un slot, libérer le slot
		
	get_node("Health").text = str(health)
	if health_max>health:
		get_node("Health").modulate = Color.RED
	elif health==health_max:
		get_node("Health").modulate = Color.WHITE
	else:
		get_node("Health").modulate = Color.GREEN

func update_attack():
	get_node("Attack").text = str(attack)
	if attack_max>attack:
		get_node("Attack").modulate = Color.RED
	elif attack==attack_max:
		get_node("Attack").modulate = Color.WHITE
	else:
		get_node("Attack").modulate = Color.GREEN	
	
		
func change_attack(amount):
	attack += amount
	update_attack()
	
func change_health(amount):
	health += amount
	update_health()


	

func clear_all_targets_preview(preview_data: Array):
	for data in preview_data:
		if data.target:
			data.target.clear_preview()


func add_preview_effect(text_value: String):
	var preview_scene = preload("res://Scenes/preview_effect.tscn")
	var instance = preview_scene.instantiate()
	instance.set_text(text_value)

	add_child(instance)

	# position verticale, empile plusieurs previews
	instance.position = Vector2(-500, -80+ -25 * preview_instances.size())

	preview_instances.append(instance)


func clear_preview():
	for p in preview_instances:
		if p:
			p.queue_free()
	preview_instances.clear()

func build_targets(cap: Dictionary, ignore_previous_targets := false,   override_zone = null) -> Array:
	deck.shuffle_slot()
	var targets: Array = []
	var t: int = cap.get("target", 0) 
	
	if cap.get("type", "") == "Vengeance" :
		return [carddata]
	# =====================================================
	# 1️⃣ TARGET SAME
	# =====================================================
	if override_zone != null:
		targets = override_zone.duplicate()
	else:
		if cap.get("target_same", false) \
		and not previous_targets.is_empty() \
		and not ignore_previous_targets:

			var ref = previous_targets[0]

			if ref in allies:
				targets = allies.duplicate()	
			elif ref in ennemies:
				targets = ennemies.duplicate()

			for p in previous_targets:
				targets.erase(p)

		# =====================================================
		# 2️⃣ TARGET TEAM
		# =====================================================
		else:
			if cap.has("target_team"):
				match cap["target_team"]:
							1:
								if allies != null:
									targets = allies.duplicate()
								else:
									targets = []
							2:
								if ennemies != null:
									targets = ennemies.duplicate()
								else:
									targets = []
							0:
								if all_cards_on_field != null:
									targets = all_cards_on_field.duplicate()
								else:
									targets = []
		if cap.has("target_zone"):
			match cap["target_zone"]:
					1: targets = deck.player_deck
					2: targets =  battle_manager.tombe_allie
					3: targets =  opponent_deck.player_deck
					4: targets =  battle_manager.tombe_ennemi
		if cap.has("SourceCard"):
			match cap["SourceCard"]:
				1: targets =  deck.all_card_shuffle_using_random_all_card_deterministic()
				2: targets = deck.all_extra_card_shuffle_using_random_all_card_deterministic()

		print("targets sont x:",targets)
		# =====================================================
		# 3️⃣ TARGET SPECIFIC (-2, -1, 0, X)
		# =====================================================

		print("le vrai all card est", all_cards_on_field)
		match t:
			-2:
				targets = [self]

			-1:
				if opponent_slot and opponent_slot.card_slot_card_is_in:
					targets = [opponent_slot.card_slot_card_is_in]
				else:
					targets = []

			0:
				if target != null:
					targets = [target]
				else:
					targets = []
		if cap.has("target_hero"):
			print("target hero ")
			match cap["target_hero"]:
				
				1: targets = [hero]
				2: targets = [opponent_hero]

		if cap.get("same_target_cast", false):
			print("Verif same",previous_targets)
			targets = previous_targets.duplicate()

	# =====================================================
	# 4️⃣ CONDITION UNIVERSELLE (APRÈS TARGET)
	# =====================================================

	if cap.has("condition") and not targets.is_empty():

		var cond: Dictionary = cap["condition"]
		var filtered: Array = []

		for c in targets:
		
			# --- Si c'est un Node, vérifie s'il est dans la scène ---
			if c == null or (c is Node and not c.is_inside_tree()):
				continue

			# --- Si c'est un Dictionary (CARDS), pas besoin de is_inside_tree ---
			#    On peut accéder directement aux champs comme c["type"], c["attack"], etc.

			var condition_met = true  # on part du principe que la cible passe

			# --- Vérification stat seulement si elle existe ---
			if cond.has("stat") and cond.has("operator") and cond.has("value"):
				var stat_value = 0
				match cond["stat"]:
					"attack":
						stat_value = c.attack if c is Node else c.get("attack", 0)
					"health":
						stat_value = c.health if c is Node else c.get("health", 0)
					"cost":
						stat_value = c.cost if c is Node else c.get("cost", 0)
					_:
						stat_value = 0
				var cond_value = cond["value"]

				if typeof(cond_value) == TYPE_STRING and "X" in cond_value:
					var fake_cap = cond.duplicate(true)
					cond_value = resolve_amount(cond_value, fake_cap)

				match cond["operator"]:
					"<=": condition_met = stat_value <= cond_value
					"<":  condition_met = stat_value < cond_value
					">=": condition_met = stat_value >= cond_value
					">":  condition_met = stat_value > cond_value
					"==": condition_met = stat_value == cond_value

			# --- Vérification de la capacité obligatoire ---
			if cond.has("has_capacity"):
				if c is Node:
					if not c.has_capacity(cond["has_capacity"]):
						print("%s NE PASSE PAS le filtre has_capacity: %s" % [c.cardname, cond["has_capacity"]])
						condition_met = false
				else:
					# Si c'est un dictionnaire, on suppose qu'il y a un tableau "capacities"
					var capacities = c.get("capacities", [])
					if not capacities.has(cond["has_capacity"]):
						print("%s NE PASSE PAS le filtre has_capacity: %s" % [c.get("name","<unknown>"), cond["has_capacity"]])
						condition_met = false

			# --- Vérification de la capacité interdite ---
			if cond.has("not_has_capacity"):
				if c is Node:
					if c.has_capacity(cond["not_has_capacity"]):
						print("%s NE PASSE PAS le filtre not_has_capacity: %s" % [c.cardname, cond["not_has_capacity"]])
						condition_met = false
				else:
					var capacities = c.get("capacities", [])
					if capacities.has(cond["not_has_capacity"]):
						print("%s NE PASSE PAS le filtre not_has_capacity: %s" % [c.get("name","<unknown>"), cond["not_has_capacity"]])
						condition_met = false

			# --- Vérification du type unit ---
			if cond.has("type") and cond["type"] == "unit":
				var c_type = c.type if c is Node else c.get("type", "")
				if c_type != "Unit":
					condition_met = false
			if cond.has("tribe") and cond["tribe"] != "":
				var c_tribes = c.tribes if c is Node else c.get("tribe", [])
				if not c_tribes.has(cond["tribe"]):
					condition_met = false
			if cond.has("color") and cond["color"] != "":
				var c_color = c.color if c is Node else c.get("color","")
				if c_color != cond["color"]:
					condition_met = false
			if cond.has("name"):
				var c_name = ""
				if c is Node:
					c_name = c.cardname
				elif typeof(c) == TYPE_DICTIONARY:
					c_name = c.get("name", "")

				var name_cond = cond["name"]
				var name_matches = false

				if typeof(name_cond) == TYPE_STRING:
					name_matches = c_name == name_cond
				elif typeof(name_cond) == TYPE_ARRAY:
					name_matches = c_name in name_cond  # ✅ ici, la carte passe si elle est dans la liste

				if not name_matches:
					condition_met = false
			

			# --- Ajout si la condition est respectée ---
			if condition_met:
				filtered.append(c)

		targets = filtered

	# Si condition_trie existe
	# --- Trie les cibles si condition_trie existe ---
	# --- Après que toutes les cibles soient dans targets ---
	if cap.has("condition_trie") and cap["condition_trie"].has("stat"):
		var trie = cap["condition_trie"]
		var stat_name = trie["stat"]
		var desc = trie.get("desc", false)

		targets.sort_custom(func(a, b):
			var a_val = a.get(stat_name, 0) if typeof(a) == TYPE_DICTIONARY else a.get(stat_name)
			var b_val = b.get(stat_name, 0) if typeof(b) == TYPE_DICTIONARY else b.get(stat_name)

			return a_val > b_val if desc else a_val < b_val
		)

	
	if t > 0 and targets.size() > 0:
		targets = targets.slice(0, min(t, targets.size()))

	print("les targets test",targets)
	return targets



func card_preview(filter_type: String = "") -> Array:
	var results := []
	var caps: Array = []

	if typeof(capacity_card) == TYPE_ARRAY:
		caps = capacity_card.duplicate()
	elif typeof(capacity_card) == TYPE_DICTIONARY:
		caps = [capacity_card]
	else:
		return results

	if filter_type != "":
		var filtered := []
		for cap in caps:
			if cap.get("type", "") == filter_type:
				filtered += cap.get("effects", [])
		caps = filtered

	previous_targets = []

	for cap in caps:

		if typeof(cap) != TYPE_DICTIONARY or not cap.has("type"):
			continue
		if cap["type"] == "rush":
			continue

		var targets = build_targets(cap)
		if targets.is_empty():
			continue

		var amount  = resolve_amount(cap.get("amount", 0), cap)
		var amount1 = resolve_amount(cap.get("amount1", 0), cap)
		var amount2 = resolve_amount(cap.get("amount2", 0), cap)

		stored_values.append({
			"amount": amount,
			"amount1": amount1,
			"amount2": amount2
		})	

		match cap["type"]:
			"damage":
				amount +=  deck.get_bonus_only(carddata,"attack")
				for c in targets:
					results.append({
						"target": c,
						"type": "damage",
						"value": amount
					})
			"boost_damage":
				for c in targets:
					results.append({
						"target": c,
						"type": "boost_damage",
						"value": amount
					})
			"boost_health":
				for c in targets:
					results.append({
						"target": c,
						"type": "boost_health",
						"value": amount
					})
			"boost_stats":
				for c in targets:
					results.append({
						"target": c,
						"type": "boost_stats",
						"attack": amount1,
						"health": amount2
					})
			"boost_damage_temporaire":
				for c in targets:
					results.append({
						"target": c,
						"type": "boost_damage",
						"value": amount
					})

		previous_targets = targets.duplicate()

	return results
func activate_card(filter_type: String = "", ignore_previous_targets: bool = false):
	var caps: Array = []

	print("=== ACTIVATE_CARD ===")
	print("Filter:", filter_type)

	# --- normalisation des capacités ---
	if typeof(capacity_card) == TYPE_ARRAY:
		caps = capacity_card.duplicate()
	elif typeof(capacity_card) == TYPE_DICTIONARY:
		caps = [capacity_card]
	else:
		return

	# --- filtre par type (ex: attaque, Mort, etc.) ---
	if filter_type != "":
		var filtered := []
		for cap in caps:
			if cap.get("type", "") == filter_type:
				# ✅ SPÉCIAL VENGEANCE
				if filter_type == "Vengeance":
					print("🔥 Vengeance détectée, extraction des effects")
					var effects = cap.get("effects", [])
					# Marquer chaque effet avec le flag vengeance_mode
					for effect in effects:
						effect["vengeance_mode"] = true
					filtered += effects
				elif cap.get("type", "") == filter_type:
					# ----- SPÉCIAL Level-up -----
					if filter_type == "Level-up" and cap.has("level_actuel") and cap.has("effects"):
						var lvl = cap["level_actuel"]
						if cap["effects"].has(lvl):
							filtered += cap["effects"][lvl]
					else:
						filtered += cap.get("effects", [])
		caps = filtered

	if caps.is_empty():
		return

	# reset pour cette activation (sauf si ignore_previous_targets = true)
	if not ignore_previous_targets:
		previous_targets.clear()

	# --- exécution ---
	for cap in caps:

		if continue_spell==false:
			print("marchepas1")
			return
		if cap.get("mot_lien", "") == "puis":
			continue_spell = false
		if typeof(cap) != TYPE_DICTIONARY or not cap.has("type"):
			continue
		if cap.has("condition_game"):
			if not check_condition_game(cap["condition_game"]):
				print("Condition game non respectée pour la capacité ", cap["type"], ", on ne l'active pas")
				continue  # passe à la prochaine capacité
		var amount
		var amount1
		var amount2

		if stored_values.size() > 0:
			var data = stored_values.pop_front()
			amount  = data.get("amount")
			amount1 = data.get("amount1")
			amount2 = data.get("amount2")
		else:
			amount  = resolve_amount(cap.get("amount", 0), cap)
			amount1 = resolve_amount(cap.get("amount1", 0), cap)
			amount2 = resolve_amount(cap.get("amount2", 0), cap)
		
		var duration = cap.get("duration", 0)
		# -------------------------
		# Gestion du rush
		# -------------------------
		if cap["type"] == "rush":
			jauge_attack += 50
			continue
		if cap["type"]=="Charge Art":
				battle_manager.ap_have += amount

		# -------------------------
		# CONSTRUCTION DES CIBLES
		# -------------------------
		var targets: Array = []

		#if cap["type"] == "Mort" and ignore_previous_targets:
			#if cap.has("target_team"):
				#match cap["target_team"]:
					#1: targets = allies.duplicate()
					#2: targets = ennemies.duplicate()
					#0: targets = all_cards_on_field.duplicate()
					
		if cap["type"] == "Vengeance" or cap.get("vengeance_mode", false):
			targets = [carddata]
			print("✅ VENGEANCE: target = carddata")
		else:
			targets = build_targets(cap)
			if cap.has("target_hero"):
				print("DEBUG ACTIVATE: Targets reçus pour le héros: ", targets)

		#if targets.is_empty():
			#if cap.has("target_hero"):
				#print("ERREUR: Le héros a été perdu entre build et activate !")
			#continue
		
		# -------------------------
		# VALEURS
		# -------------------------
	

		# -------------------------
		# PARAMÈTRES D’EFFETS
		# -------------------------
		var effect_params = {}
		if cap.get("lifesteal_hero", false):
			effect_params["lifesteal_hero"] = true
		if cap.get("active_effet_degat",false):
			effect_params["active_effet_degat"] = true
		print("les effets sont",effect_params)

		var effect_succeeded = false
		
		for c in targets:
			

			effect_succeeded = true  # une cible valide existe

			if cap.has("action"):
				match cap["action"]:
					"add":
						print("add marche")
						print("adding",targets)
						# On prépare la capacité à ajouter
						var new_cap = {}
						if cap.get("only_type_duration", false):
							new_cap["type"] = cap["type"]
						if cap.has("duration"): new_cap["duration"] = cap["duration"]
						if cap.has("duration_seconde"): new_cap["duration_seconde"] = cap["duration_seconde"]
						else:
							new_cap = cap.duplicate(true)
							new_cap.erase("action")
							new_cap.erase("same_target_cast")

						# CAS 1 : C'est une Unité sur le terrain (Node)
						if typeof(c) == TYPE_OBJECT and c is Node:
							if c.capacity_card == null: c.capacity_card = []
							c.capacity_card.append(new_cap)
						
						# CAS 2 : C'est une carte dans une zone (Dictionary)
						elif typeof(c) == TYPE_DICTIONARY:
							if not c.has("capacities") or c["capacities"] == null:
								c["capacities"] = []
							c["capacities"].append(new_cap)
						#if not ignore_previous_targets:
							#previous_targets = targets.duplicate()
						#continue # On passe à la cible suivante
				
					"remove":
						if c.has_capacity(cap["type"]):
							c.consume_capacity(cap["type"])
		# APPLICATION DES EFFETS
		# -------------------------
		match cap["type"]:
			"sceau":
				for c in targets:
					c.capacity_card = null
			"damage":
				amount += deck.get_bonus_only(carddata,"attack")
				if cap.get("split", false):
					
					var count := targets.size()
					if count > 0:
						var damages := []
						for i in range(count): damages.append(0)
						for i in range(amount): damages[i % count] += 1
						for i in range(count):
							if damages[i] > 0:
								var target_c = targets[i]
								if not is_instance_valid(target_c):
									continue
								# Si c'est un Héros, il n'a pas de 'cardname'
								if target_c.has_method("appliquer_degat") and not ("cardname" in target_c):
									target_c.appliquer_degat(damages[i])
								else:
									appliquer_degat(target_c, damages[i], 1, self, effect_params)
				else:
					for c in targets:
						if not is_instance_valid(c):
							continue
						# Si c'est un Héros
						if c.has_method("appliquer_degat") and not ("cardname" in c):
							c.appliquer_degat(amount)
						# Si c'est une Carte
						else:
							appliquer_degat(c, amount, 1, self, effect_params)

			"boost_damage":
			
				
				for c in targets:
					if typeof(c) == TYPE_OBJECT and c is Node:
						# c'est un Node, on peut appeler ses méthodes
						if c.has_method("change_attack"):
							c.change_attack(amount)
							if duration > 0:
								if c.capacity_card == null:
									c.capacity_card = []
								c.capacity_card.append(cap.duplicate())
					else:
						# c'est un dictionnaire, on modifie directement les valeurs
						if typeof(c) == TYPE_DICTIONARY:
							c["attack"] += amount

						
				
			"boost_health":
				
				for c in targets:
					if c.has_method("change_health"):
						print("--- [DEBUG] Soin envoyé à : ", c.name)
						c.change_health(amount)
					elif typeof(c) == TYPE_DICTIONARY:
						c["health"] += amount

			"boost_stats":
				for c in targets:
					if typeof(c) == TYPE_OBJECT and c is Node and c.is_inside_tree():
						if c.has_method("change_attack") and c.has_method("change_health"):
							c.change_attack(amount1)
							c.change_health(amount2)
					elif typeof(c) == TYPE_DICTIONARY:
						c["attack"] += amount1
						c["health"] += amount2
					print("les stats modifx",c)

			"change_by_hero_life":
				for c in targets:
					c.change_attack(-hero.hp)
					c.change_health(-hero.hp)


			"destroy_after_attack":
				for c in targets:
					if c.capacity_card == null:
						c.capacity_card = []
					c.capacity_card.append(cap.duplicate())

			"destroy":
				for c in targets:
					if c == null:
						continue
					
					effect_succeeded = true
				
					
					if c is Node:
						# carte sur le board
						c.dead()
					else:
						destroy_card_dict(c)
						
						#if graveyard.has(c):
							#graveyard.erase(c)
			"return_back":
				for c in targets:
					# Carte alliée
					if c in battle_manager.allies_cards_on_battefield:
						if player_hand.return_max_size():
							var new_card = deck.create_card_instance(c.carddata, deck.use_card_id_stat(), 2)
							c.dead(true)  # détruit l'ancienne carte et la remplace par la nouvelle
						else:
							c.dead()  # si main pleine, on supprime simplement
					# Carte ennemie
					if c in battle_manager.opponent_cards_on_battefield:
						if opponent_hand.return_max_size():
							var new_card = opponent_deck.create_card_instance(c.carddata, opponent_deck.use_card_id_stat(), 2)
							c.dead(true)
						else:
							c.dead()
			"send_to_grave":
				for c in targets:
					deck.player_deck.erase(c)
					var index = int(deck.ratio_stat[0] * battle_manager.tombe_allie.size())
					deck.ratio_stat.remove_at(0)	
					battle_manager.tombe_allie.insert(index, c)
					print(c)
			"invocation":
				for c in targets:
					
					for i in range(3):
						if not battle_manager.slot_allie[i].card_in_slot:
							#battle_manager.tombe_allie.erase(c)
							var card_copy = c.duplicate(true)
							var new_card = deck.create_card_instance(card_copy, deck.use_card_id_stat(),0)
							
							card_manager.play_card_allie(new_card, battle_manager.slot_allie[i] )
							if new_card.opponent_slot != null \
							and is_instance_valid(new_card.opponent_slot) \
							and new_card.opponent_slot.card_slot_card_is_in != null:
								new_card.jauge_attack -= 10
							
							destroy_card_dict(c)
						
							break  # On passe directement au c suivant
			"send_to_ex_pocket":
				for c in targets:
				# On supprime la carte de sa zone d'origine si nécessaire
					if c in battle_manager.tombe_allie:
						battle_manager.tombe_allie.erase(c)
					# On pourrait ajouter d'autres zones comme le deck si besoin
					# Crée une instance de la carte (soit depuis deck, soit depuis création) 
					var new_card = deck.create_card_instance(c, deck.use_card_id_stat(),2)

			"sacrifice_hp":
				for c in targets:
					if c.has_method("change_health"):
						battle_manager.sacrified_hp[0] +=amount
						c.appliquer_degat(amount)
						
			"boost_game":
				var boost_type = cap.get("boost_type", "")
				var v_index = cap.get("value", 0)
				var amt = cap.get("amount", 0)
				
				if boost_type == "Spell":
					# On booste les dégâts/stats des cartes Action dans le tableau global
					battle_manager.boost_allie_Spell[v_index] += amt
			"turn_into":
				for c in targets:
					if c == null:
						continue
						
					var new_name = cap.get("amount", "")
					if new_name == "":
						continue
						
					c.turn_into(new_name)	
						
				
			
			# ... autres effets à conserver tels quels
			_:
				pass

		# -------------------------
		# MÉMOIRE POUR LA CAPA SUIVANTE
		# -------------------------
		if cap.get("mot_lien", "") == "puis" and effect_succeeded:
			continue_spell = true
		if not ignore_previous_targets:
			previous_targets = targets.duplicate()
			
func destroy_card_dict(c):
	if not c.has("location"):
		return  # Ignore les cartes sans location
	var card_owner = c.get("owner_id", -1)
	var my_id = multiplayer.get_unique_id()
	

	
	# ✅ Si c'est MA carte
	if card_owner == my_id:
		if c["location"] == "deck":
			deck.player_deck.erase(c)
			var index = int(deck.ratio_stat[0] * battle_manager.tombe_allie.size())
			deck.ratio_stat.remove_at(0)
			battle_manager.tombe_allie.insert(index, c)
			print("✅ MA carte détruite du deck → cimetière:", c.get("name", "?"))
		elif c["location"] == "graveyard":
			battle_manager.tombe_allie.erase(c)
			print("✅ MA carte supprimée du cimetière:", c.get("name", "?"))
	
	# ✅ Si c'est la carte de l'ADVERSAIRE
	else:
		if c["location"] == "deck":
			opponent_deck.player_deck.erase(c)
			var index = int(opponent_deck.ratio_stat[0] * battle_manager.tombe_ennemi.size())
			opponent_deck.ratio_stat.remove_at(0)
			battle_manager.tombe_ennemi.insert(index, c)
			print("✅ Carte ENNEMIE détruite du deck → cimetière:", c.get("name", "?"))
		elif c["location"] == "graveyard":
			battle_manager.tombe_ennemi.erase(c)
			print("✅ Carte ENNEMIE supprimée du cimetière:", c.get("name", "?"))
			
func turn_into(new_card_name: String):
	var new_data
	if deck.card_database_reference.CARDS.has(new_card_name):
		new_data =  deck.card_database_reference.CARDS[new_card_name].duplicate(true)
	else:
		new_data = deck.extra_card_database_reference.CARDS[new_card_name].duplicate(true)


	# -------------------------
	# remplacement des données
	# -------------------------
	cardname = new_card_name
	carddata = new_data

	# -------------------------
	# reset stats
	# -------------------------
	attack = new_data.get("attack", 0)
	attack_max = attack

	health = new_data.get("health", 0)
	health_max = health

	cost = new_data.get("cost", 0)
	color = new_data.get("color", "")
	tribes = new_data.get("tribe", [])
	rarety = new_data.get("rarety", "")

	# -------------------------
	# reset capacités
	# -------------------------
	if new_data.has("capacities"):
		capacity_card = new_data["capacities"].duplicate(true)
	else:
		capacity_card = null

	# -------------------------

	# -------------------------
	# update UI
	# -------------------------
	update_attack()
	update_health()

	# changer les deux images dans tous les cas
	if has_node("CardImage"):
		$CardImage.texture = load("res://Card/%s.png" % new_card_name)
	if has_node("SpellImage"):
		$SpellImage.texture = load("res://CardImage/%s.png" % new_card_name)
	activate_card("on_field")

	print(cardname, " s'est transformé en ", new_card_name)

func check_condition_game(cond: Dictionary) -> bool:
	# cond = {"count": {"zone": "deck", "type": "Unit", "color": "Green"}, "operator": ">=", "value": 10}

	if not cond.has("count"):
		return true  # pas de condition, toujours vrai

	var zone_name = cond["count"].get("zone", "")
	var c_type   = cond["count"].get("type", "")
	var c_color  = cond["count"].get("color", "")
	var c_tribe  = cond["count"].get("tribe", "")
	var op = cond.get("operator","==")
	var value = cond.get("value",0)

	var cards_in_zone: Array = []

	# --- récupérer la zone correspondante ---
	match zone_name:
		"deck":
			cards_in_zone = deck.player_deck
		"tombe_allie":
			cards_in_zone = battle_manager.tombe_allie
		"field":
			cards_in_zone = all_cards_on_field
		"allied_actions":
				var count_cards = battle_manager.action_used[0]
				match op:
					"==": return count_cards == value
					"<=": return count_cards <= value
					"<":  return count_cards < value
					">=": return count_cards >= value
					">":  return count_cards > value
		_:
			return false  # zone inconnue

	# --- filtrer par type / couleur / tribu si nécessaire ---
	var filtered = []
	for c in cards_in_zone:
		var ok = true
		if c_type != "" and ((c is Node and c.type != c_type) or (c is Dictionary and c.get("type","") != c_type)):
			ok = false
		if c_color != "" and ((c is Node and c.color != c_color) or (c is Dictionary and c.get("color","") != c_color)):
			ok = false
		if c_tribe != "" and ((c is Node and not c.tribe.has(c_tribe)) or (c is Dictionary and not c.get("tribe", []).has(c_tribe))):
			ok = false
		if ok:
			filtered.append(c)

	var count_cards = filtered.size()

	match op:
		"==": return count_cards == value
		"<=": return count_cards <= value
		"<":  return count_cards < value
		">=": return count_cards >= value
		">":  return count_cards > value

	return false

func resolve_amount(value, cap: Dictionary) -> int:
	if typeof(value) == TYPE_STRING and "X" in value:
		var x_val: int = 0
		var target_override: Array = []

		# 1️⃣ Récupération de la source
		var source_name: String = cap.get("source", "")
		match source_name:
			"allied_actions":
				x_val = battle_manager.action_used[0]
			"hero_hp":
				x_val = hero.hp
			"attack":
				x_val = attack
			"cimetiere_allie":
				target_override = battle_manager.tombe_allie.duplicate()
			"deck_allie":
				target_override = deck.player_deck.duplicate()
			"sacrified_hp":
				x_val = battle_manager.sacrified_hp[0]
			"boost_allie_Spell":
				x_val = battle_manager.boost_allie_Spell[0]
			"level_up":
				x_val = battle_manager.level_up[0]
			_:
				x_val = 0
		print("la cap est",cap)
		print("size:", target_override.size())
		print("has condition_source:", cap.has("condition_source"))
		# 2️⃣ Appliquer build_targets si on a un tableau et une condition_source
		if target_override.size() > 0 and cap.has("condition_source"):
			print("amant")
			var fake_cap: Dictionary = cap.duplicate(true)
			fake_cap["condition"] = cap["condition_source"]
			print("DEBUG avant filtre:", target_override)
			target_override = build_targets(fake_cap, false, target_override)
			print("DEBUG après filtre:", target_override)

		# 3️⃣ Déterminer la valeur finale
		var final_val: int = 0
		if target_override.size() > 0:
			print("resulat final",final_val)
			final_val = target_override.size()
		else:
			# si pas de liste filtrée, utiliser x_val par défaut
			final_val = x_val
		if cap.has("modifiers"):
			for mod in cap["modifiers"]:
				var op = mod.get("op", "")
				var val = mod.get("value", 0)

				match op:
					"multiply":
						final_val *= val
					"divide":
						final_val = int(final_val / val)
					"add":
						final_val += val
					"subtract":
						final_val -= val


		
		# 4️⃣ Gérer le "-" dans la string
		
		if "-" in value:
			return -final_val
		return final_val

	# --- valeur directe si ce n'est pas un X ---
	return int(value)

func affichage_description():
	textcapa =  deck.generate_card_description(capacity_card,carddata)
	$Description.text = textcapa
	$Description.visible = true
	$ColorRect.visible = not $ColorRect.visible
	print(textcapa)
	if used and not moovetext:
		# Déplace le ColorRect et le RichTextLabel vers le bas de 200 pixels
		moovetext=true
		$ColorRect.position.y += 250
		$Description.position.y += 250

func hide_description():
	$ColorRect.visible = false
	$Description.visible = false
	
func update_temporary_boosts(use_second_duration: bool = false):
	if capacity_card == null:
		return

	var new_caps = []

	for cap in capacity_card:
		if typeof(cap) != TYPE_DICTIONARY:
			continue

		# Choix de la durée à décrémenter
		var duration_key = "duration_seconde" if use_second_duration else "duration"

		if cap.has(duration_key) and cap[duration_key] > 0:
			cap[duration_key] -= 1

			# Quand la durée arrive à 0 → appliquer l’effet puis retirer
			if cap[duration_key] == 0:
				match cap.get("type",""):
					"boost_damage":
						if cap.has("amount"):
							change_attack(-cap["amount"])
					"destroy_after_attack":
						dead()
					# autres types avec duration → suppression automatique
				continue  # ne pas ajouter à new_caps

		# Toutes les capacités sans durée ou encore actives restent
		new_caps.append(cap)

	capacity_card = new_caps
# Affiche les previews sur les cartes ciblées
func show_last_preview():
	battle_manager.spell_lancer[-1].show_preview(battle_manager.spell_lancer[-1].preview)
	

func show_preview(preview_data: Array):
	for spell in battle_manager.spell_lancer:
		if spell.has_method("clear_all_targets_preview"):
			spell.clear_all_targets_preview(spell.preview)
	battle_manager.get_node("SpellMap").texture = load("res://CardImage/%s.png" %cardname)
	for data in preview_data:
		var target = data.target
		if target:
			match data.type:
				"damage":
					target.add_preview_effect("-" + str(data.value))
				"boost_damage":
					target.add_preview_effect("+" + str(data.value) + " ATK")
				"boost_health":
					target.add_preview_effect("+" + str(data.value) + " HP")
				"boost_stats":
					target.add_preview_effect("+" + str(data.attack) + "/" + str(data.health))


func has_capacity(capacity_name: String) -> bool:
	if capacity_card == null:
		return false
	for cap in capacity_card:
		if cap.get("type", "") == capacity_name:
			return true
	return false

# Suppression du shield sur la carte actuelle
func consume_capacity(capacity_name: String) -> void:
	# 1️⃣ décrémente amount si présent
	for cap in capacity_card:
		if cap.get("type", "") == capacity_name and cap.has("amount"):
			cap.amount -= 1

	# 2️⃣ recrée la liste en gardant uniquement les éléments valides
	var new_capacity_card = []
	for cap in capacity_card:
		if cap.has("amount") and cap.amount <= 0:
			continue  # supprimer si amount <= 0
		if cap.get("type", "") == capacity_name and not cap.has("amount"):
			continue  # supprimer les flags simples du type
		new_capacity_card.append(cap)

	capacity_card = new_capacity_card  # réaffecte proprement

func consume_capacity_from_carddata(capacity_name: String) -> void:
	
	if not carddata.has("capacities"):
		return

	# 1️⃣ décrémente amount si présent
	for cap in carddata["capacities"]:
		if cap.get("type", "") == capacity_name and cap.has("amount"):
			cap["amount"] -= 1

	# 2️⃣ recrée la liste en gardant uniquement les éléments valides
	var new_capacities = []
	for cap in carddata["capacities"]:
		
		# supprime si amount <= 0
		if cap.has("amount") and cap["amount"] <= 0:
			continue
			
		# supprime les capacités simples sans amount (ex: shield simple)
		if cap.get("type", "") == capacity_name and not cap.has("amount"):
			continue
			
		new_capacities.append(cap)

	carddata["capacities"] = new_capacities

func give_xp(amount_xp: int) -> void:

	if not capacity_card:
		return
	for cap in capacity_card:
		if cap.get("type","") != "Level-up":
			continue
		# retire l'XP
		cap["xp_need"] -= amount_xp
		# vérifie si niveau supérieur
		if cap["xp_need"] <= 0:
			cap["level_actuel"] += 1
			cap["xp_need"] = cap["xp_base"]
			battle_manager.level_up[0] +=1
			activate_card("Level-up") 
			 # active uniquement le niveau actuel

func has_ascension():
	for cap in capacity_card:
		if cap.type == "Ascension":
			return true
	return false 

func activate_ascension():
	# Vérifie si la carte a la capacité Ascension
	if has_capacity("Ascension"):
	# Ajoute l’état "Eveillé"
		if capacity_card == null:
			capacity_card = []
		capacity_card.append({"type": "Eveillé"})
		activate_card("Ascension")

	   
