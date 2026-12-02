// Falling water: bands of foam sliding down the sheet (UV.y grows downwards). `flow` 0 holds it
// still, for "Calm camera".
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec4 water : source_color = vec4(0.31, 0.76, 0.91, 1.0);
uniform vec4 foam : source_color = vec4(0.91, 0.98, 1.0, 1.0);
uniform float flow = 1.0;
void fragment() {
	float t = TIME * 0.9 * flow;
	float wave = sin(UV.x * 9.0 + UV.y * 2.0) * 0.06;
	float s = fract(UV.y * 2.5 - t + wave);
	float band = smoothstep(0.0, 0.08, s) * smoothstep(0.32, 0.2, s);
	float edge = smoothstep(0.35, 0.5, abs(UV.x - 0.5));
	ALBEDO = mix(water.rgb, foam.rgb, clamp(band * 0.75 + edge * 0.6, 0.0, 1.0));
}
