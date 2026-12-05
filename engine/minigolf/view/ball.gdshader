// The player's ball: its colour with its pattern in the trim colour (ball_pattern.gdshaderinc),
// drawn on the ball's own surface so it rolls with it. `glow` lights it from inside for the
// night twist.
shader_type spatial;
#include "res://view/ball_pattern.gdshaderinc"
uniform vec4 base : source_color = vec4(1.0);
uniform vec4 trim : source_color = vec4(1.0, 0.3, 0.37, 1.0);
uniform int pattern = 0;
uniform float glow = 0.0;
varying vec3 local;

void vertex() {
	local = normalize(VERTEX);
}

void fragment() {
	ALBEDO = mix(base.rgb, trim.rgb, ball_pattern(normalize(local), pattern));
	ROUGHNESS = 0.35;
	EMISSION = ALBEDO * glow;
}
