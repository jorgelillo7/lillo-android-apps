// A gate's sign on a quad of `size` metres: a rounded plate in `fill` with a `border` rim, lighter
// at the top with a glossy band, so the number on it reads as printed on a toy.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
uniform vec4 fill : source_color;
uniform vec4 border : source_color;
uniform vec2 size = vec2(4.7, 1.5);
uniform float radius = 0.4;
uniform float rim = 0.13;
void fragment() {
	vec2 p = (UV - 0.5) * size;
	vec2 q = abs(p) - (size * 0.5 - radius);
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	if (d > 0.0) {
		discard;
	}
	vec3 colour = fill.rgb * mix(1.15, 0.8, UV.y);
	float band = smoothstep(0.1, 0.16, UV.y) * (1.0 - smoothstep(0.34, 0.4, UV.y));
	colour = mix(colour, vec3(1.0), band * 0.1);
	ALBEDO = mix(colour, border.rgb, step(-rim, d));
}
