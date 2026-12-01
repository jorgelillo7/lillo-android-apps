// Fades a picture out towards its bottom edge (`vertical` 1) or its right edge (0), so key art
// melts into the screen behind it.
shader_type canvas_item;
uniform float vertical = 1.0;
void fragment() {
	vec4 colour = texture(TEXTURE, UV);
	float t = mix(UV.x, UV.y, vertical);
	colour.a *= 1.0 - smoothstep(0.7, 1.0, t);
	COLOR = colour;
}
