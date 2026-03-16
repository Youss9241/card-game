extends Node2D

const CARD_WIDTH = 200
const HAND_Y_POSITION = -300
const DEFAULT_CARD_MOVE_SPEED = 0.1

const MAX_EX_POCKET_SIZE = 2
const EX_POCKET_OFFSET_X = 500  # ajuste si trop loin / trop proche

var opponent_hand = []
var opponent_ex_pocket = []

var center_screen_x = 0

var ultimate_hand = []
const ULTIMATE_OFFSET_X = 720

@onready var pocketex0 = $"../OpponentPocketEx/pocketex0/image"
@onready var pocketex1 = $"../OpponentPocketEx/pocketex1/image"
var deck_img = preload("res://Assets/Deck.png")
var empty_img = preload("res://Assets/CardSlot.png")



func update_ex_pocket_ui():

	if opponent_ex_pocket.size() == 2:
		pocketex0.texture = deck_img
		pocketex1.texture = deck_img

	elif opponent_ex_pocket.size() == 1:
		pocketex0.texture = deck_img
		pocketex1.texture = empty_img

	else:
		pocketex0.texture = empty_img
		pocketex1.texture = empty_img

func _ready() -> void:
	center_screen_x = get_viewport().size.x / 2


# -------------------------
# MAIN

func add_card_to_ultimate(card, speed):
	if card not in ultimate_hand:
		ultimate_hand.append(card)
		update_ultimate_positions(speed)
# -------------------------
func update_ultimate_positions(speed):
	for i in range(ultimate_hand.size()):
		
		var x = center_screen_x + ULTIMATE_OFFSET_X + i * CARD_WIDTH
		var y = 230
		
		var new_position = Vector2(x, y)
		
		var card = ultimate_hand[i]
	
	
		card.get_node("AnimationPlayer").play("card_flip")
		card.scale = Vector2(0.7, 0.7)
		card.get_node("CardImage").visible = true
		card.starting_position = new_position
		animate_card_to_position(card, new_position, speed)


func return_max_size():
	if opponent_ex_pocket.size()==MAX_EX_POCKET_SIZE:
		return false
	else:
		return true

func add_card_to_hand(card, speed):
	if card not in opponent_hand:
		opponent_hand.insert(0, card)
		update_hand_positions(speed)
	else:
		animate_card_to_position(card, card.starting_position, DEFAULT_CARD_MOVE_SPEED)

func update_hand_positions(speed):
	for i in range(opponent_hand.size()):
		var new_position = Vector2(calculate_card_position(i), HAND_Y_POSITION)
		var card = opponent_hand[i]
		card.starting_position = new_position
		animate_card_to_position(card, new_position, speed)

func calculate_card_position(index):
	var total_width = (opponent_hand.size() - 1) * CARD_WIDTH
	var x_offset = center_screen_x + index * CARD_WIDTH - total_width / 2
	return x_offset

func remove_card_from_hand(card):
	if card in opponent_hand:
		opponent_hand.erase(card)
		update_hand_positions(DEFAULT_CARD_MOVE_SPEED)
	if card in opponent_ex_pocket:
		opponent_ex_pocket.erase(card)
		update_ex_pocket_positions(DEFAULT_CARD_MOVE_SPEED)
		update_ex_pocket_ui()
	elif card in ultimate_hand:
		ultimate_hand.erase(card)
		update_ultimate_positions(DEFAULT_CARD_MOVE_SPEED)


# -------------------------
# EX POCKET
# -------------------------

func add_card_to_ex_pocket(card, speed):
	if opponent_ex_pocket.size() >= MAX_EX_POCKET_SIZE:
		return
	
	if card not in opponent_ex_pocket:
		opponent_ex_pocket.append(card)
		update_ex_pocket_positions(speed)
		update_ex_pocket_ui()

func update_ex_pocket_positions(speed):
	for i in range(opponent_ex_pocket.size()):
		var x = center_screen_x + EX_POCKET_OFFSET_X + i * CARD_WIDTH
		var y = HAND_Y_POSITION
		
		var new_position = Vector2(x, y)
		
		var card = opponent_ex_pocket[i]
		card.starting_position = new_position
		animate_card_to_position(card, new_position, speed)


# -------------------------
# ANIMATION
# -------------------------

func animate_card_to_position(card, new_position, speed):
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, speed)


# -------------------------
# RETURN SYSTEM

# -------------------------

func return_card_to_origin(card):
	if card in opponent_ex_pocket:
		update_ex_pocket_positions(DEFAULT_CARD_MOVE_SPEED)
	elif card in opponent_hand:
		add_card_to_hand(card, DEFAULT_CARD_MOVE_SPEED)
	elif card in ultimate_hand:
		update_ultimate_positions(DEFAULT_CARD_MOVE_SPEED)
