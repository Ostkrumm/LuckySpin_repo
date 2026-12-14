extends CanvasLayer

@onready var spin_button: Button = $SpinButton
@onready var cranck: Control = $Cranck/Crancktext
@onready var luck_label: Label = $Cranck/Label
@onready var gluecks_buttons: Node = $Cranck/buttons
@onready var progress_bar: ProgressBar = $ProgressBar

var guthaben: int = 100
var gluecks_stufe: int = 1

enum Einsaetze {EINSATZ_10 = 10, EINSATZ_50 = 50, EINSATZ_100 = 100, EINSATZ_500 = 500}
@export var Einsatz: Einsaetze = Einsaetze.EINSATZ_10

func _ready() -> void:
	if cranck:
		cranck.pivot_offset = cranck.size / 2.0
		cranck.rotation_degrees = -90.0
	
	if luck_label:
		luck_label.text = "Luck: 1"
		
	if gluecks_buttons:
		for btn: Button in gluecks_buttons.get_children():
			var stufe: int = int(btn.text)
			btn.pressed.connect(_on_glueck_button_pressed.bind(stufe))

func _on_glueck_button_pressed(stufe: int) -> void:
	gluecks_stufe = stufe
	if luck_label:
		luck_label.text = "Luck: " + str(gluecks_stufe)
		
	var ziel_winkel: float = -90.0 + ((stufe - 1) * 18.0)
	
	# Rad sanft dorthin drehen
	if cranck:
		var tween: Tween = create_tween()
		tween.tween_property(cranck, "rotation_degrees", ziel_winkel, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func verdacht_erhoehen() -> void:
	
	if not progress_bar or gluecks_stufe <= 1:
		return
		
	var min_anstieg: int = (gluecks_stufe - 1) * 2
	var max_anstieg: int = (gluecks_stufe - 1) * 6
	
	var zufalls_wert: int = randi_range(min_anstieg, max_anstieg)
	
	var ziel_wert: float = min(progress_bar.value + zufalls_wert, progress_bar.max_value)
	var tween: Tween = create_tween()
	tween.tween_property(progress_bar, "value", ziel_wert, 0.3).set_trans(Tween.TRANS_SINE)
	
	await tween.finished
	


func _on_spin_button_pressed() -> void:
	pass

func _on_10_pressed() -> void:
	Einsatz = Einsaetze.EINSATZ_10

func _on_50_pressed() -> void:
	Einsatz = Einsaetze.EINSATZ_50

func _on_100_pressed() -> void:
	Einsatz = Einsaetze.EINSATZ_100

func _on_500_pressed() -> void:
	Einsatz = Einsaetze.EINSATZ_500

func _on_mainmenu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
