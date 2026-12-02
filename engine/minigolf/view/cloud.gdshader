// Puffy clouds: lit from above by hand, unshaded so they stay soft and bright: each lobe's top in
// `top`, its underside in `shade`, a bright rim where it turns away from the eye.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec4 top : source_color = vec4(1.0);
uniform vec4 shade : source_color = vec4(0.85, 0.9, 0.97, 1.0);
uniform vec4 rim : source_color = vec4(1.0);
varying vec3 world_normal;
void vertex() {
	world_normal = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}
void fragment() {
	vec3 n = normalize(world_normal);
	float up = smoothstep(-0.55, 0.75, n.y + 0.15 * n.x);
	vec3 c = mix(shade.rgb, top.rgb, up);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = mix(c, rim.rgb, edge * 0.55 * up);
}
