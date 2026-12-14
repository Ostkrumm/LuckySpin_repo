extends Control

@onready var bg: TextureRect = $bg
@onready var label_2: Label = $Label2

func _ready() -> void:
	if settings.Nightmode == true:
		bg.texture = load("res://assets/bg_nightmode.svg")
	else:
		bg.texture = load("res://assets/bg.svg")
	
	label_2.text = "YOU GOT $ " + str(settings.end_guthaben) + ". TRY AGAIN?"
	


func _on_again_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")



func _on_mainmnue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
