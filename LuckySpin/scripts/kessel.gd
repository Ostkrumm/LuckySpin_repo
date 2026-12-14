extends Control

@export var Zahlen: Array = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36]

@onready var spin_button: Button = $"../UI/SpinButton"
@onready var kessel: TextureRect = $Kessel
@onready var ui: CanvasLayer = $"../UI"
@onready var tisch: Control = $"../RouletteTable"
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var progress_bar: ProgressBar = $"../UI/ProgressBar"


signal zahl_gezogen(zahl: int)

var spin_tween: Tween

func _ready() -> void:
	pass

func _on_spin_button_pressed() -> void:
	roll()

func roll() -> void:
	if spin_tween and spin_tween.is_running():
		return
	
	if tisch.platzierte_wetten.is_empty():
		return
	audio_stream_player.play()
	spin_tween = create_tween()
	spin_tween.tween_property(kessel, "rotation_degrees", 1080.0, 1.5).as_relative().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	await spin_tween.finished
	
	var zahl: int = zahl_mit_glueck_ziehen()
	zahl_gezogen.emit(zahl)
	

func zahl_mit_glueck_ziehen() -> int:
	var gezogene_zahl: int = Zahlen.pick_random()
	
	var gluecks_chance: float = (ui.gluecks_stufe - 1) * 0.09
	
	if not ist_gewinn_zahl(gezogene_zahl) and randf() < gluecks_chance:
		var gewinn_zahlen: Array[int] = []
		for z: int in Zahlen:
			if ist_gewinn_zahl(z):
				gewinn_zahlen.append(z)
				
		if not gewinn_zahlen.is_empty():
			gezogene_zahl = gewinn_zahlen.pick_random()
			
	return gezogene_zahl

func ist_gewinn_zahl(zahl: int) -> bool:
	const ROTE_ZAHLEN: Array[int] = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
	
	for feld_name: String in tisch.platzierte_wetten.keys():
		var t: String = feld_name.to_lower()
		
		if t.is_valid_int() and int(t) == zahl:
			return true
		elif t == "red" and zahl in ROTE_ZAHLEN:
			return true
		elif t == "black" and zahl != 0 and not (zahl in ROTE_ZAHLEN):
			return true
		elif t == "even" and zahl != 0 and zahl % 2 == 0:
			return true
		elif t == "odd" and zahl % 2 != 0:
			return true
		elif t == "small" and zahl >= 1 and zahl <= 18:
			return true
		elif t == "big" and zahl >= 19 and zahl <= 36:
			return true
			
	return false
