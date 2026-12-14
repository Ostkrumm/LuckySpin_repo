extends Control
@onready var options: VBoxContainer = $Options
@onready var tutorial: VBoxContainer = $Tutorial
@onready var bg: TextureRect = $bg
@onready var nightmode: CheckButton = $Options/nightmode
@onready var volume: HSlider = $Options/volume


var op_vis = false
var tut_vis = false
var bus_index: int

func _ready() -> void:
	if settings.Nightmode == true:
		nightmode.toggle_mode = true
	options.visible = false
	op_vis = false
	tutorial.visible = false
	tut_vis = false
	bus_index = AudioServer.get_bus_index("Master")
	

func _physics_process(delta: float) -> void:
	if settings.Nightmode == true:
		bg.texture = load("res://assets/bg_nightmode.svg")
	else:
		bg.texture = load("res://assets/bg.svg")
	
	

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")


func _on_options_pressed() -> void:
	if not op_vis:
		if not tut_vis:
			options.visible = true
			op_vis = true
		else:
			tut_vis = false
			tutorial.visible = false
			options.visible = true
			op_vis = true
	else:
		op_vis = false
		options.visible = false


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_tutorial_pressed() -> void:
	if not tut_vis:
		if not op_vis:
			tutorial.visible = true
			tut_vis = true
		else:
			op_vis = false
			options.visible = false
			tutorial.visible = true
			tut_vis = true
	else:
		tut_vis = false
		tutorial.visible = false


func _on_nightmode_toggled(toggled_on: bool) -> void:
	if toggled_on == true:
		settings.Nightmode = true
	else:
		settings.Nightmode = false

func _on_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))
	AudioServer.set_bus_mute(bus_index, value < 0.01)
