// The bite of chalk on a board: specks of the slate over the letters, along the stroke of a hand. They
// melt away before they get smaller than a pixel, so a far number is plain and solid.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
uniform vec4 fill : source_color;
uniform vec2 size = vec2(4.4, 1.4);
float speck(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}
void fragment() {
	vec2 p = UV * size;
	vec2 hand = vec2(p.x * 0.8 + p.y * 0.6, p.y * 0.8 - p.x * 0.6) * vec2(11.0, 34.0);
	float fine = max(fwidth(hand.x), fwidth(hand.y));
	float hole = step(0.82, speck(floor(hand)));
	ALBEDO = fill.rgb;
	ALPHA = hole * 0.24 * (1.0 - smoothstep(0.35, 0.9, fine));
}
