extends Control

@onready var kessel: Control = $"../Kessel"
@onready var ui: CanvasLayer = $"../UI"
@onready var guthaben_label: Label = $"../UI/Guthaben"
@onready var label: Label = $"../UI/Label"
@onready var progress_bar: ProgressBar = $"../UI/ProgressBar"
@onready var cpu_particles_2d: CPUParticles2D = $"../CPUParticles2D"

const CHIP_SZENE: PackedScene = preload("res://scenes/chip.tscn")

var platzierte_wetten: Dictionary = {}
var sichtbare_chips: Dictionary = {}
const ROTE_ZAHLEN: Array[int] = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]

func _ready() -> void:
	kessel.zahl_gezogen.connect(gewinn_auswerten)
	guthaben_label.text = "$ " + str(ui.guthaben)
	
	for button: Button in find_children("*", "Button", true, false):
		button.pressed.connect(_on_wette_gesetzt.bind(button))

func _on_wette_gesetzt(button: Button) -> void:
	if ui.guthaben != 0:
		var audio_stream_player := button.get_node_or_null("AudioStreamPlayer") as AudioStreamPlayer
		if audio_stream_player:
			audio_stream_player.pitch_scale = randf_range(0.9, 1.1)
			audio_stream_player.volume_db = randf_range(-3.0, 1.0)
			audio_stream_player.play()
	var einsatz: int = ui.Einsatz
	if einsatz <= 0 or ui.guthaben < einsatz:
		return
		
	ui.guthaben -= einsatz
	
	var feld_name: String = button.text.strip_edges()
	var neuer_gesamtbetrag: int = platzierte_wetten.get(feld_name, 0) + einsatz
	platzierte_wetten[feld_name] = neuer_gesamtbetrag
	guthaben_label.text = "$ " + str(ui.guthaben)
	
	chip_anzeigen(button, feld_name, neuer_gesamtbetrag)

func chip_anzeigen(button: Button, feld_name: String, betrag: int) -> void:
	var chip: PanelContainer
	
	if not sichtbare_chips.has(feld_name):
		chip = CHIP_SZENE.instantiate()
		button.add_child(chip)
		chip.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		sichtbare_chips[feld_name] = chip
	else:
		chip = sichtbare_chips[feld_name]
		
	chip.get_node("Label").text = str(betrag)

func gewinn_auswerten(gezogene_zahl: int) -> void:
	var gewinn: int = 0
	
	for feld_name: String in platzierte_wetten.keys():
		var einsatz: int = platzierte_wetten[feld_name]
		var text_klein: String = feld_name.to_lower()
		
		if text_klein.is_valid_int():
			if int(text_klein) == gezogene_zahl:
				gewinn += einsatz * 36
				
		elif text_klein == "red":
			if gezogene_zahl in ROTE_ZAHLEN:
				gewinn += einsatz * 2
		elif text_klein == "black":
			if gezogene_zahl != 0 and not (gezogene_zahl in ROTE_ZAHLEN):
				gewinn += einsatz * 2
				
		elif text_klein == "even":
			if gezogene_zahl != 0 and gezogene_zahl % 2 == 0:
				gewinn += einsatz * 2
		elif text_klein == "odd":
			if gezogene_zahl % 2 != 0:
				gewinn += einsatz * 2
				
		elif text_klein == "small":
			if gezogene_zahl >= 1 and gezogene_zahl <= 18:
				gewinn += einsatz * 2
		elif text_klein == "big":
			if gezogene_zahl >= 19 and gezogene_zahl <= 36:
				gewinn += einsatz * 2
			
	ui.guthaben += gewinn
	guthaben_label.text = "$ " + str(ui.guthaben)
	label.text = "Rolled: " + str(gezogene_zahl) + " | Won: " + str(gewinn)
	
	for chip in sichtbare_chips.values():
		chip.queue_free()
	sichtbare_chips.clear()
	platzierte_wetten.clear()
	
	if progress_bar.value == progress_bar.max_value or ui.guthaben == 0 and not progress_bar.value == progress_bar.min_value:
		settings.end_guthaben = ui.guthaben
		get_tree().change_scene_to_file("res://scenes/lose_screen.tscn")
	elif ui.guthaben == 0:
		settings.end_guthaben = ui.guthaben
		get_tree().change_scene_to_file("res://scenes/lose_screen.tscn")
		
	elif gewinn > 0:
		cpu_particles_2d.emitting = true
		ui.verdacht_erhoehen()
