extends Node2D



const CARD_WIDTH = 200
const HAND_Y_POSITION = 950
const DEFAULT_CARD_MOVE_SPEED= 0.1

var player_hand = []
var center_screen_x

const MAX_HAND_SIZE = 5
const MAX_EX_POCKET_SIZE = 2
const EX_POCKET_OFFSET_X = 100 # distance à droite de la main

var ex_pocket = []

var ultimate_hand = []
const ULTIMATE_OFFSET_X = -400


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_screen_x = get_viewport().size.x /2 - 300

func update_ultimate_positions(speed):
	for i in range(ultimate_hand.size()):
		
		var x = center_screen_x + ULTIMATE_OFFSET_X + i * CARD_WIDTH
		var y = HAND_Y_POSITION
		
		var new_position = Vector2(x, y)
		
		var card = ultimate_hand[i]
		card.starting_position = new_position
		animate_card_to_position(card, new_position, speed)

func add_card_to_ex_pocket(card, speed):
	if ex_pocket.size() >= MAX_EX_POCKET_SIZE:
		return # pleine
	
	if card not in ex_pocket:
		ex_pocket.append(card)
		update_ex_pocket_positions(speed)


func update_ex_pocket_positions(speed):
	for i in range(ex_pocket.size()):
		
		# Position fixe un peu à droite de la main
		var x = center_screen_x + 800 + i * CARD_WIDTH
		var y = HAND_Y_POSITION
		
		var new_position = Vector2(x, y)

		var card = ex_pocket[i]
		card.starting_position = new_position
		animate_card_to_position(card, new_position, speed)

func calculate_ex_pocket_position(index):
	var total_width = (ex_pocket.size() - 1) * CARD_WIDTH
	
	# On place la ex pocket juste à droite de la main
	var base_x = center_screen_x + MAX_HAND_SIZE * CARD_WIDTH + EX_POCKET_OFFSET_X 
	
	var x_offset = base_x + index * CARD_WIDTH - total_width / 2 
	return x_offset

func add_card_to_hand(card,speed):
	if card not in player_hand:
		player_hand.insert(0,card)
		update_hand_positions(speed)
	else:
		animate_card_to_position(card,card.starting_position,DEFAULT_CARD_MOVE_SPEED)

func update_hand_positions(speed):
	for i in range(player_hand.size()):
		var new_position = Vector2(calculate_card_position(i), HAND_Y_POSITION)
		var card = player_hand[i]
		card.starting_position = new_position
		animate_card_to_position(card, new_position,speed)

func calculate_card_position(index):
	var total_width = player_hand.size() -1 * CARD_WIDTH
	var x_offset  = center_screen_x + index * CARD_WIDTH - total_width / 2 - 260
	return x_offset
func add_card_to_ultimate(card, speed):
	if card not in ultimate_hand:
		ultimate_hand.append(card)
		update_ultimate_positions(speed)

func animate_card_to_position(card,new_position,speed):
	var tween = get_tree().create_tween()
	tween.tween_property(card,"position", new_position,speed)

func remove_card_from_hand(card):
	var was_in_normal_hand = card in player_hand
	if card in player_hand:
		#var deck = get_node_or_null("../Deck")
		#if deck and deck.player_deck.size() > 0:
			#deck.deck_clicked()
		player_hand.erase(card)
		update_hand_positions(DEFAULT_CARD_MOVE_SPEED)
		
	elif card in ex_pocket:
		ex_pocket.erase(card)
		update_ex_pocket_positions(DEFAULT_CARD_MOVE_SPEED)
	elif card in ultimate_hand:
		ultimate_hand.erase(card)
		update_ultimate_positions(DEFAULT_CARD_MOVE_SPEED)

func return_card_to_origin(card):
	if card in ex_pocket:
		update_ex_pocket_positions(DEFAULT_CARD_MOVE_SPEED)
	elif card in player_hand:
		add_card_to_hand(card, DEFAULT_CARD_MOVE_SPEED)
	elif card in ultimate_hand:
		update_ultimate_positions(DEFAULT_CARD_MOVE_SPEED)
		
func return_max_size():
	if ex_pocket.size()==MAX_EX_POCKET_SIZE:
		return false
	else:
		return true
