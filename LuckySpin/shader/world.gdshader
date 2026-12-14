shader_type canvas_item;

uniform vec2 direction = vec2(1.0, 0.5);
uniform float speed = 0.05;
uniform float scale = 1.0;
uniform vec4 tint_color : source_color = vec4(0.7, 0.7, 0.7, 1.0);

// Neue Parameter für den Maus-Parallax
uniform vec2 mouse_offset = vec2(0.0, 0.0);
uniform float parallax_strength = 0.05; // Klein halten (0.02 - 0.08) für einen dezenten Effekt

void fragment() {
	vec2 auto_move = direction * TIME * speed;
	vec2 parallax = mouse_offset * parallax_strength;
	
	// Kombiniert automatisches Scrollen und Maus-Verschiebung
	vec2 uv = fract((UV * scale) + auto_move + parallax);
	
	COLOR = texture(TEXTURE, uv) * tint_color;
}
