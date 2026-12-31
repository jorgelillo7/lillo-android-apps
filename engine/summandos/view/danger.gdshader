// The ground a ball of ink will land on: a bright ring, and inside it only a tint, so whoever stands there shows.
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never;
uniform vec4 colour : source_color;
uniform float radius = 1.0;
varying vec2 at;
void vertex() {
	at = VERTEX.xz / radius;
}
void fragment() {
	float far = length(at);
	float blur = fwidth(far);
	float ring = smoothstep(0.84 - blur, 0.84, far) * (1.0 - smoothstep(1.0 - blur, 1.0, far));
	float line = smoothstep(0.8 - blur, 0.8, far) * (1.0 - smoothstep(0.84, 0.84 + blur, far));
	ALBEDO = mix(colour.rgb, vec3(1.0), line * 0.9);
	ALPHA = max(max(ring * 0.95, line * 0.8), 0.16 * step(far, 1.0));
}
