// A friend's ghost ball: its colour, see-through in the middle and bright at the rim, unlit, so it
// reads in day and dusk alike and never passes for the player's solid, outlined ball.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_back;
uniform vec4 colour : source_color = vec4(1.0);
uniform vec4 rim : source_color = vec4(1.0);
void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float top = 0.5 + 0.5 * clamp(dot(NORMAL, vec3(0.0, 1.0, 0.0)), -1.0, 1.0);
	ALBEDO = mix(colour.rgb * (0.85 + 0.3 * top), rim.rgb, smoothstep(0.35, 0.95, edge));
	ALPHA = mix(0.72, 1.0, smoothstep(0.2, 0.9, edge));
}
