// The desk world's far things (assets/desk): clouds and landmarks, painted by which way they face and
// melted into the sky by `haze`, whatever their distance. Vertex colours carry the paint and creases.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform vec4 lit : source_color = vec4(1.0);
uniform vec4 shade : source_color = vec4(0.7, 0.6, 0.8, 1.0);
uniform vec4 sky : source_color;
uniform float haze = 0.0;
// Towards the sun, in the world.
uniform vec3 key = vec3(0.4, 0.8, -0.5);
void fragment() {
	vec3 world = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	float light = smoothstep(-0.35, 0.75, dot(world, normalize(key)));
	ALBEDO = mix(COLOR.rgb * mix(shade.rgb, lit.rgb, light), sky.rgb, haze);
}
