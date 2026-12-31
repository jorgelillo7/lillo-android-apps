// A ball of ink flying at the squad: over everything it is drawn after, with a light rim that parts it from the ink on
// the ground.
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never;
uniform vec4 ink : source_color;
void fragment() {
	float facing = dot(normalize(NORMAL), VIEW);
	float light = smoothstep(-0.2, 0.9, dot(normalize(NORMAL), normalize(vec3(-0.5, 0.8, 0.6))));
	vec3 colour = mix(ink.rgb * 0.45, ink.rgb * 1.5 + 0.06, light);
	colour += vec3(0.9) * smoothstep(0.93, 0.96, dot(normalize(NORMAL), normalize(vec3(-0.4, 0.55, 0.75))));
	ALBEDO = mix(vec3(1.0), colour, smoothstep(0.3, 0.38, facing));
	ALPHA = 1.0;
}
