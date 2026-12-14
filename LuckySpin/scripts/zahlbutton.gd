extends Button
class_name WettFeld
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

enum WettTyp { ZAHL, ROT, SCHWARZ, GERADE, UNGERADE , KLEIN, GROSS}

@export var wett_typ: WettTyp = WettTyp.ZAHL
@export var zahl: int = 0

signal feld_geklickt(feld: WettFeld)

func _ready() -> void:
	if wett_typ == WettTyp.ZAHL:
		text = str(zahl)
	text = name

func _on_pressed() -> void:
	feld_geklickt.emit(self)
