extends ProgressBar

@export var zitter_schwelle: float = 75.0
@export var zitter_staerke: float = 3.0

var farbe_gruen: Color = Color(0.08, 0.45, 0.12)
var farbe_gelb: Color = Color(0.8, 0.65, 0.0)
var farbe_rot: Color = Color(0.6, 0.05, 0.05)

var fill_style: StyleBoxFlat
var start_position: Vector2
var zitter_tween: Tween
var zittert_gerade: bool = false

func _ready() -> void:
	await get_tree().process_frame
	start_position = position
	
	var vorhandener_style = get_theme_stylebox("fill")
	if vorhandener_style is StyleBoxFlat:
		fill_style = vorhandener_style.duplicate()
	else:
		fill_style = StyleBoxFlat.new()
		fill_style.corner_radius_top_left = 4
		fill_style.corner_radius_top_right = 4
		fill_style.corner_radius_bottom_right = 4
		fill_style.corner_radius_bottom_left = 4
		
	add_theme_stylebox_override("fill", fill_style)
	
	value_changed.connect(_on_value_changed)
	_on_value_changed(value)

func _on_value_changed(neuer_wert: float) -> void:
	var anteil: float = clampf((neuer_wert - min_value) / (max_value - min_value), 0.0, 1.0)
	
	if fill_style:
		if anteil < 0.5:
			fill_style.bg_color = farbe_gruen.lerp(farbe_gelb, anteil * 2.0)
		else:
			fill_style.bg_color = farbe_gelb.lerp(farbe_rot, (anteil - 0.5) * 2.0)
	
	var prozent: float = anteil * 100.0
	if prozent >= zitter_schwelle and not zittert_gerade:
		zittern_starten()
	elif prozent < zitter_schwelle and zittert_gerade:
		zittern_stoppen()

func zittern_starten() -> void:
	zittert_gerade = true
	start_position = position
	
	zitter_tween = create_tween().set_loops()
	zitter_tween.tween_property(self, "position", start_position + Vector2(zitter_staerke, -zitter_staerke * 0.5), 0.04)
	zitter_tween.tween_property(self, "position", start_position + Vector2(-zitter_staerke, zitter_staerke * 0.5), 0.04)
	zitter_tween.tween_property(self, "position", start_position + Vector2(zitter_staerke * 0.5, zitter_staerke), 0.04)
	zitter_tween.tween_property(self, "position", start_position, 0.04)

func zittern_stoppen() -> void:
	zittert_gerade = false
	if zitter_tween and zitter_tween.is_running():
		zitter_tween.kill()
	position = start_position
