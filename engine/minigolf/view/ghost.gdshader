// A friend's ghost ball: its colour and pattern (ball_pattern.gdshaderinc), see-through in the
// middle and bright at the rim, unlit, so it reads in every look and never passes for the
// player's solid, outlined ball.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_back;
#include "res://view/ball_pattern.gdshaderinc"
uniform vec4 colour : source_color = vec4(1.0);
uniform vec4 trim : source_color = vec4(1.0);
uniform int pattern = 0;
uniform vec4 rim : source_color = vec4(1.0);
varying vec3 local;

void vertex() {
	local = normalize(VERTEX);
}

void fragment() {
	vec3 body = mix(colour.rgb, trim.rgb, ball_pattern(normalize(local), pattern) * 0.8);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float top = 0.5 + 0.5 * clamp(dot(NORMAL, vec3(0.0, 1.0, 0.0)), -1.0, 1.0);
	ALBEDO = mix(body * (0.85 + 0.3 * top), rim.rgb, smoothstep(0.35, 0.95, edge));
	ALPHA = mix(0.72, 1.0, smoothstep(0.2, 0.9, edge));
}
