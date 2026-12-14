extends Control
@onready var bg: TextureRect = $bg


func _ready() -> void:
	if settings.Nightmode == true:
		bg.texture = load("res://assets/bg_nightmode.svg")
	else:
		bg.texture = load("res://assets/bg.svg")
	
	
