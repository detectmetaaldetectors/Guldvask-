// Ochtend-, avond- en nachtlicht over een geschilderd plaatje.
// Werkt als de "multiply"-lagen uit de webversie: mix(kleur, kleur * tint, sterkte).
shader_type canvas_item;

uniform float dawn = 0.0;
uniform float dusk = 0.0;
uniform float night = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	vec3 col = c.rgb;
	col = mix(col, col * vec3(1.0, 0.725, 0.541), dawn * 0.35);
	col = mix(col, col * vec3(1.0, 0.624, 0.408), dusk * 0.55);
	col = mix(col, col * vec3(0.204, 0.251, 0.494), night * 0.85);
	col = mix(col, vec3(0.043, 0.071, 0.22), night * 0.3);
	COLOR = vec4(col, c.a);
}
