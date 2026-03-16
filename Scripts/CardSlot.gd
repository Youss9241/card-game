extends Node2D

var card_in_slot = false
var card_slot_card_is_in
var possible_spell = 0
var team = 1

func _process(delta: float) -> void:
	var rect = get_node("ColorRect")  # remplace par le chemin réel de ton ColorRect
	match possible_spell:
			0:
				rect.color = Color(0, 0, 0, 0)  # complètement invisible
			1:
				rect.color = Color(0, 1, 0, 0.3)  # vert léger, semi-transparent
			_:
				rect.color = Color(1, 0, 0, 0.3)  # rouge léger, semi-transparent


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
