// A gate's sign as a small blackboard on a quad of `size` metres: a wooden frame round a slate in `fill`,
// with the cloudy smears of old chalk. The slate stays dark and even behind the number.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
uniform vec4 fill : source_color;
uniform vec4 wood : source_color;
uniform vec2 size = vec2(4.7, 1.5);
uniform float frame = 0.17;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = (UV - 0.5) * size;
	vec2 inside = size * 0.5 - abs(p);
	float edge = min(inside.x, inside.y);
	bool upright = inside.x < inside.y;
	vec2 along = upright ? p.xy : p.yx;
	float fibre = texture(grain, vec2(along.x * 1.4, along.y * 0.2)).r;
	vec3 plank = wood.rgb * mix(0.72, 1.12, fibre);
	// Lit from above: the frame's inner lip is dark at the top and bright at the bottom.
	plank *= mix(1.12, 0.78, step(frame * 0.62, edge)) * mix(0.55, 1.0, step(0.03, edge));
	float smear = texture(grain, vec2(p.x * 0.09 + p.y * 0.2, p.y * 0.35 - p.x * 0.05)).r;
	vec3 slate = fill.rgb * mix(1.08, 0.92, UV.y) + vec3(0.075) * smoothstep(0.5, 0.85, smear);
	slate *= mix(0.72, 1.0, smoothstep(frame, frame + 0.12, edge));
	ALBEDO = mix(plank, slate, step(frame, edge));
}
