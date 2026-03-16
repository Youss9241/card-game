extends ProgressBar

@export var mp_max := 10
@export var fill_speed := 0.25# MP par seconde
@export var smooth_speed := 5.0  # Vitesse de l'animation visuelle

var mp := 5.0  # valeur réelle
var display_mp := 0.0  # valeur affichée (lissée)

func _ready():
	min_value = 0
	max_value = mp_max
	value = 0

func _process(delta):
	# Incrémente la valeur réelle
	if mp < mp_max:
		mp += fill_speed * delta
		mp = clamp(mp, 0, mp_max)
	
	# ✅ INTERPOLATION FLUIDE (lerp)
	display_mp = lerp(display_mp, mp, smooth_speed * delta)
	value = display_mp

func remove_cost(amount):
	print("MP avant : ", mp)
	mp -= amount 
	mp = clamp(mp, 0, mp_max)
	print("MP après : ", mp)
	# Pas besoin de toucher display_mp, le lerp s'en occupe
	return mp
