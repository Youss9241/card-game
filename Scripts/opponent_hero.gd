extends Node2D

var hp = 30
var hp_max = 30
var hero_name: String = ""

# --- AJOUTÉ POUR LES PREVIEWS ---
var preview_instances := [] 

@onready var battle_manager = get_node("/root/Main/PlayerField/BattleManager")

var HERO_TEXTURES = {
	"Ryu": preload("res://hero/ryu.png"),
	"Albert Wesker": preload("res://Hero/Albert Wesker.png"),
	"Nergigante": preload("res://Hero/Nergigante.png")
}

@onready var hp_label = $OpponentHealth
@onready var sprite = $Sprite2D
@onready var TombeAllietext = $TombeEnnemi

func _process(delta: float) -> void:
	TombeAllietext.text = str(battle_manager.tombe_ennemi.size())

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

# --- LOGIQUE DE PREVIEW (INDISPENSABLE) ---

func clear_preview():
	# Supprime les nœuds visuels existants
	for p in preview_instances:
		if is_instance_valid(p):
			p.queue_free()
	# Vide le tableau pour repartir de zéro
	preview_instances.clear()

func add_preview_effect(text_value: String):
	var preview_scene = preload("res://Scenes/preview_effect.tscn")
	var instance = preview_scene.instantiate()
	instance.set_text(text_value)

	add_child(instance)

	# Positionnement au-dessus de l'adversaire (0, -80)
	# On décale vers le haut si plusieurs textes s'affichent en même temps
	instance.position = Vector2(1150, 500 + (-25 * preview_instances.size()))

	# On l'ajoute à la liste pour pouvoir l'effacer plus tard
	preview_instances.append(instance)
