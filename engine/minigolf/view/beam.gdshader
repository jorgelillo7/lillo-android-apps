// The lighthouse's beam: light added over whatever is behind it, never hiding it, strongest at the
// lamp and gone at the far end and towards its edges. The cone runs along its local y, the lamp at
// +half_length (the narrow end).
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 colour : source_color = vec4(1.0, 0.89, 0.6, 1.0);
uniform float strength = 0.35;
uniform float half_length = 3.0;
varying float from_lamp;
void vertex() {
	from_lamp = (half_length - VERTEX.y) / (2.0 * half_length);
}
void fragment() {
	float along = 1.0 - clamp(from_lamp, 0.0, 1.0);
	float side = abs(dot(NORMAL, VIEW));
	ALBEDO = colour.rgb * strength * along * along * side;
}
