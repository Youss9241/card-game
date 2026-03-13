extends Node2D

var card_in_slot = false
var card_slot_card_is_in
var possible_spell = 0
var team = 2
var id 

@export var pulse_speed := 0.05  # vitesse très lente
var pulse_timer := 0.0

func _process(delta: float) -> void:
	var rect = get_node("ColorRect")

	# incrément du timer très lentement
	pulse_timer += delta * pulse_speed

	# alpha qui pulse lentement entre 0.2 et 0.3
	var pulse_alpha = 0.25 + 0.05 * sin(pulse_timer)

	match possible_spell:
		0:
			rect.color = Color(0, 0, 0, 0)  # invisible
		1:
			rect.color = Color(0, 1, 0, pulse_alpha)  # vert très lentement pulsé
		_:
			rect.color = Color(1, 0, 0, pulse_alpha)  # rouge très lentement pulsé



func check_spell(capacity_card: Dictionary) -> void:
	# 0 → pas concerné
	if card_slot_card_is_in == null or card_slot_card_is_in.has_capacity("Voile"):
		possible_spell = 0
		return

	# Vérifier la couleur si la capacité en a une
	var spell_color: String = capacity_card.get("color", "")
	
	if spell_color != "":
		if card_slot_card_is_in.color != spell_color:
			possible_spell = -1  # impossible, mauvaise couleur
			return

	# Si tout est ok
	possible_spell = 1
