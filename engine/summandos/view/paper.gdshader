// The notebook's pages under the ruler, one after another towards the standing one: squared, ruled, dotted and
// squared again, each its own coloured paper, with a red margin down both sides, punched holes and the
// ruler's own soft shadow. The marks are fixed to the ground, so speed shows, and fade before they can
// shimmer.
shader_type spatial;
render_mode unshaded, fog_disabled;
// The colours of the four kinds of page, in turn.
uniform vec4 tint_a : source_color;
uniform vec4 tint_b : source_color;
uniform vec4 tint_c : source_color;
uniform vec4 tint_d : source_color;
uniform vec4 line : source_color;
uniform vec4 margin : source_color;
// A square's side, a page's length, where the margins run, in metres.
uniform float square = 1.6;
uniform float page_length = 64.0;
uniform float margin_at = 27.0;
varying vec3 world;
float ruled(float at, float width) {
	float blur = fwidth(at);
	float off = abs(fract(at + 0.5) - 0.5);
	return (1.0 - smoothstep(width, width + blur * 1.2, off)) * (1.0 - smoothstep(0.12, 0.45, blur));
}
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float number = floor(world.z / page_length);
	float along = world.z - number * page_length;
	int kind = int(mod(number, 4.0));
	vec2 at = world.xz / square;
	float across = ruled(at.y, 0.035);
	float marks = max(ruled(at.x, 0.035), across);
	if (kind == 1) {
		marks = ruled(at.y * 0.5, 0.025);
	} else if (kind == 2) {
		vec2 off = (fract(at + 0.5) - 0.5);
		float blur = max(fwidth(at.x), fwidth(at.y));
		marks = (1.0 - smoothstep(0.1, 0.1 + blur * 1.2, length(off))) * (1.0 - smoothstep(0.2, 0.6, blur));
	}
	vec3 tint = kind == 0 ? tint_a.rgb : kind == 1 ? tint_b.rgb : kind == 2 ? tint_c.rgb : tint_d.rgb;
	vec3 page = mix(tint, tint * line.rgb, 0.9 * marks);
	float edge = abs(abs(world.x) - margin_at);
	page = mix(page, margin.rgb, 0.8 * (1.0 - smoothstep(0.09, 0.09 + fwidth(world.x) * 1.5, edge)));
	// The next page lies a little under this one, and its first line shows a row of punched holes.
	page *= mix(0.72, 1.0, smoothstep(0.0, 1.6, along)) * mix(0.86, 1.0, step(0.12, page_length - along));
	vec2 hole = vec2((fract(world.x / 4.8) - 0.5) * 4.8, along - 2.6);
	page = mix(page, tint * line.rgb * 0.5, 1.0 - smoothstep(0.5, 0.5 + fwidth(along) * 1.5, length(hole)));
	// The ruler's shadow falls to the camera's right.
	float under = smoothstep(9.5, 6.0, abs(world.x + 1.3));
	page *= mix(vec3(1.0), vec3(0.6, 0.62, 0.76), under * 0.8);
	ALBEDO = page;
}
