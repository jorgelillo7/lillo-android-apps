// The small things lying on the paper (assets/desk): INSTANCE_CUSTOM is the colour of what is painted in
// the squad's place (UV.x), so one mesh gives crayons and pins of every colour.
shader_type spatial;
render_mode unshaded;
uniform vec4 lit : source_color = vec4(1.0);
uniform vec4 shade : source_color = vec4(0.62, 0.5, 0.66, 1.0);
varying vec3 own;
void vertex() {
	own = INSTANCE_CUSTOM.rgb;
}
void fragment() {
	vec3 world = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	float light = smoothstep(-0.35, 0.7, dot(world, normalize(vec3(0.45, 0.75, -0.5))));
	vec3 colour = COLOR.rgb * mix(vec3(1.0), own * 1.25, UV.x) * mix(shade.rgb, lit.rgb, light);
	float spot = smoothstep(0.9, 0.95, dot(normalize(NORMAL), normalize(vec3(-0.35, 0.62, 0.7)))) * step(0.25, UV.y);
	ALBEDO = colour + lit.rgb * spot * 0.35;
}
