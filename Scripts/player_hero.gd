extends Node2D

var hp = 30
var hp_max = 30
var hero_name: String = ""

# --- AJOUTE BIEN CETTE LIGNE EN HAUT ---
var preview_instances := [] 

const HERO_TEXTURES = {
	"Ryu": preload("res://hero/ryu.png"),
	"Albert Wesker": preload("res://Hero/Albert Wesker.png"),
	"Nergigante": preload("res://Hero/Nergigante.png")
}

@onready var hp_label: RichTextLabel = $PlayerHealth
@onready var sprite: Sprite2D = $Sprite2D
@onready var TombeAllietext : RichTextLabel = $TombeAllie

func _ready() -> void:
	hp_label.text = str(hp)

func change_health(amount: int) -> void:
	hp += amount
	hp_label.text = str(hp)

func appliquer_degat(amount):
	hp -= amount
	hp_label.text = str(hp)

func change_hero(new_hero_name: String) -> void:
	if HERO_TEXTURES.has(new_hero_name):
		hero_name = new_hero_name
		sprite.texture = HERO_TEXTURES[new_hero_name]
	else:
		push_warning("Héros inconnu : %s" % new_hero_name)

# --- LES DEUX FONCTIONS QUI DOIVENT ÊTRE CORRIGÉES ---

func clear_preview():
	# On supprime chaque instance stockée dans le tableau
	for p in preview_instances:
		if is_instance_valid(p):
			p.queue_free()
	# On vide le tableau pour les prochaines previews
	preview_instances.clear()

func add_preview_effect(text_value: String):
	var preview_scene = preload("res://Scenes/preview_effect.tscn")
	var instance = preview_scene.instantiate()
	instance.set_text(text_value)

	add_child(instance)

	# Position : au-dessus du héros (0, -80)
	# S'empile de 25 pixels si plusieurs effets sont actifs
	instance.position = Vector2(0, 500 + (-25 * preview_instances.size()))

	# ON AJOUTE L'INSTANCE AU TABLEAU (Indispensable pour le clear)
	preview_instances.append(instance)
