// A sun or a moon: a crisp disc in a soft halo, on a quad kept flat to the screen, so that
// it stays round wherever it stands.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never;
uniform vec4 disc : source_color;
uniform vec4 halo : source_color;
// The disc's share of the quad.
uniform float size = 0.42;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float inside = 1.0 - smoothstep(size - 0.012, size + 0.012, r);
	float ring = 1.0 - smoothstep(size * 1.4 - 0.02, size * 1.4 + 0.02, r);
	float soft = pow(max(0.0, 1.0 - r), 1.6);
	ALBEDO = mix(halo.rgb, disc.rgb, inside);
	ALPHA = max(inside * disc.a, halo.a * max(soft, ring * 0.45));
}
