// The plain under the ruler: sheets of squared paper laid end to end on a wooden desk, each a little out
// of line, with a margin down both sides and the ruler's own soft shadow. The squares are fixed to the
// ground, so speed shows, and fade before they can shimmer.
shader_type spatial;
render_mode unshaded;
uniform vec4 paper : source_color;
uniform vec4 line : source_color;
uniform vec4 margin : source_color;
uniform vec4 desk : source_color;
uniform vec4 desk_dark : source_color;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
// A square's side, a sheet's half width and length, in metres.
uniform float square = 1.1;
uniform float half_sheet = 25.0;
uniform float sheet = 58.0;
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
	float number = floor(world.z / sheet);
	float luck = fract(sin(number * 12.7) * 437.5) - 0.5;
	vec2 at = vec2(world.x + luck * 5.0 + (world.z - number * sheet) * luck * 0.04, world.z - number * sheet);
	float inside = min(half_sheet - abs(at.x), min(at.y - 0.7, sheet - 0.7 - at.y));
	float fibre = texture(grain, vec2(world.x / 14.0, world.z / 90.0)).r;
	vec3 wood = mix(desk_dark.rgb, desk.rgb, smoothstep(0.25, 0.65, fibre)) * mix(0.7, 1.0, smoothstep(-2.2, 0.0, -inside - 0.4));
	vec3 page = mix(paper.rgb, line.rgb, 0.75 * max(ruled(at.x / square, 0.035), ruled(at.y / square, 0.035)));
	float edge = abs(abs(at.x) - half_sheet + 5.5);
	page = mix(page, margin.rgb, 0.8 * (1.0 - smoothstep(0.07, 0.07 + fwidth(at.x) * 1.5, edge)));
	vec3 colour = mix(wood, page, smoothstep(0.0, 0.06, inside));
	// The ruler's shadow falls to the camera's right.
	float under = smoothstep(9.5, 6.0, abs(world.x + 1.3));
	ALBEDO = colour * mix(vec3(1.0), vec3(0.56, 0.5, 0.64), under * 0.85);
}
