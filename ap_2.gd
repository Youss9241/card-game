extends Node2D



@onready var ap_have: RichTextLabel = $AP_have
@onready var ap_need: RichTextLabel = $AP_need


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	ap_have.text = str($"../BattleManager".ap_have)
	ap_need.text = str($"../BattleManager".ap_need)
