// Ice: a cold glossy surface with faint streaks and a bright sheen where it turns away from the eye.
shader_type spatial;
render_mode cull_back;
uniform vec4 sheen : source_color = vec4(1.0);
// How much the sheen glows by itself: more at dusk, when the warm sun would turn ice grey.
uniform float glow = 0.1;
varying vec3 world_position;
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 c = COLOR.rgb;
	vec3 base = mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
	float streak = smoothstep(0.93, 1.0, sin((world_position.x * 0.8 + world_position.z) * 2.7))
		+ 0.6 * smoothstep(0.96, 1.0, sin((world_position.x - world_position.z * 0.6) * 4.1));
	ALBEDO = base + vec3(0.12) * streak;
	ROUGHNESS = 0.12;
	SPECULAR = 0.9;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = sheen.rgb * (glow + 0.35 * fresnel);
}
