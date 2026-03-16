extends Node2D



var estEntrainSurvoler = false
const COLLISION_MASK_CARD_SLOT_OPPONENT = 16
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
		pass
	
func connect_card_signals(card):
	card.connect("survoler",QuandSurvoler		)
	card.connect("survoler_non",NonSurvoler		)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

	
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
		

	estEntrainSurvoler = false  # Reset le flag

	# Vérifie s’il y a une autre carte sous le curseur
	var newcarsurvoler = raycast_check_for_card()
	if newcarsurvoler:
		highlight(newcarsurvoler, true)
		estEntrainSurvoler = true  # On remet le flag pour cette nouvelle carte


func highlight(card,survoler):
	
	if card.rarety != "Ultime":
		if survoler:
			card.scale = Vector2(1.05,1.05)
			card.z_index = 2
		else:
			card.scale = Vector2(1,1)
			card.z_index = 1	
	else:
		if survoler:
			card.scale =  Vector2(0.8, 0.8)
			card.z_index = 2
		else:
			card.scale = Vector2(0.7, 0.7)
			card.z_index = 1	

func raycast_check_for_card():
	
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	

	parameters.collision_mask = COLLISION_MASK_CARD_SLOT_OPPONENT

	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()

	return null

	
