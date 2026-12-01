// The river under the bridge: deep in the middle of each bank's reach and lighter near the banks,
// with bands of shine drifting downstream, and a glow under the bridge (the city's lights at night).
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec4 shallow : source_color;
uniform vec4 deep : source_color;
uniform vec4 shine : source_color;
uniform vec4 glow : source_color;
uniform float glow_width = 11.0;
uniform float bank = 15.0;
// Seconds the water has flowed, set by the game (it stops while the game is paused, unlike TIME).
uniform float flow = 0.0;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float x = abs(world.x);
	float depth = smoothstep(bank, bank - 5.0, x) * 0.6 + 0.2;
	vec3 colour = mix(shallow.rgb, deep.rgb, depth);
	float wave = sin(world.z * 0.9 + sin(world.x * 0.35) * 2.0 - flow * 1.6);
	float ripple = sin(world.z * 0.37 - world.x * 0.21 + flow * 0.8);
	float streak = smoothstep(0.93, 0.99, wave * 0.6 + ripple * 0.4);
	colour = mix(colour, shine.rgb, streak * 0.55);
	colour = mix(colour, glow.rgb, glow.a * smoothstep(glow_width, 0.0, x));
	ALBEDO = colour;
}
