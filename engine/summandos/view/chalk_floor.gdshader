// A gate's patch of floor, rubbed on the ruler with the side of a chalk of `colour`: solid in the middle,
// so its colour reads from far, and worn at its edges.
shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform vec4 colour : source_color;
uniform vec2 size = vec2(4.85, 7.0);
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = (UV - 0.5) * size;
	vec2 inside = size * 0.5 - abs(p);
	float rough = texture(grain, vec2(p.x * 0.5 + p.y * 0.45, p.y * 0.12 - p.x * 0.1)).r;
	ALBEDO = colour.rgb * mix(0.94, 1.1, rough);
	ALPHA = mix(0.82, 0.96, rough) * smoothstep(0.02, 0.3, min(inside.x, inside.y) + (rough - 0.5) * 0.35);
}
