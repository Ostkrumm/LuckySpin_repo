extends TextureRect

@export var smoothness: float = 5.0
var current_offset: Vector2 = Vector2.ZERO

func _process(delta: float) -> void:
	var viewport_size = get_viewport_rect().size
	if viewport_size == Vector2.ZERO:
		return
	
	var mouse_pos = get_viewport().get_mouse_position()
	var target_offset = (mouse_pos / viewport_size) - Vector2(0.5, 0.5)
	
	current_offset = current_offset.lerp(target_offset, smoothness * delta)
	
	if material is ShaderMaterial:
		material.set_shader_parameter("mouse_offset", current_offset)
