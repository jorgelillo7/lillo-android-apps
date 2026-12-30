// A soft round shadow on the ground, for a flat quad under each member of a crowd.
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
uniform vec4 colour : source_color = vec4(0.12, 0.05, 0.16, 0.5);
void fragment() {
	ALBEDO = colour.rgb;
	ALPHA = colour.a * smoothstep(1.0, 0.35, length(UV * 2.0 - 1.0));
}
