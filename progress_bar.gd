extends ProgressBar

@export var mp_max := 100
@export var fill_speed := 0.1  # MP par seconde

var mp := 100.0  # valeur réelle
var display_mp := 0.0  # valeur affichée

func _ready():
	min_value = 0
	max_value = mp_max
	value = display_mp

func _process(delta):
	# incrémente la valeur réelle
	if mp < mp_max:
		mp += fill_speed * delta
		mp = clamp(mp, 0, mp_max)
	
	# interpole la valeur affichée pour lisser
	
	value = mp

func remove_cost(amount):
	print(value)
	value -=amount
	print(value)
	return value
	
	
	
