// The deck as a wooden school ruler: grain along it, millimetre ticks on both edges, longer every
// fifth and tenth, and the centimetres numbered beside them, all fixed to the ground so speed shows.
// The ink fades with distance before it can shimmer, and stays far paler than a gate's number.
shader_type spatial;
render_mode diffuse_toon, specular_disabled;
uniform vec4 wood : source_color;
uniform vec4 grain_dark : source_color;
// 1 for steel: no grain, and grain_dark is the colour of two highlights along it.
uniform float steel = 0.0;
uniform vec4 ink : source_color;
uniform vec4 rim : source_color;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
// 0 to 9 in ten equal cells.
uniform sampler2D digits : repeat_disable, filter_linear_mipmap;
uniform float half_width = 5.0;
// A millimetre of the ruler, in metres of ours.
uniform float millimetre = 0.2;
// A digit's width and height, and how far from the edge a number's middle stands.
uniform vec2 digit = vec2(0.42, 0.63);
uniform float number_at = 1.35;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float edge = half_width - abs(world.x);
	float fibre = texture(grain, vec2(world.x / 3.2, world.z / 26.0)).r;
	vec3 colour = mix(grain_dark.rgb, wood.rgb, smoothstep(0.2, 0.62, fibre));
	float gleam = 1.0 - smoothstep(0.0, 0.12, abs(abs(world.x + 0.35) - 1.75) - mix(0.5, 0.16, step(0.0, world.x + 0.35)));
	colour = mix(colour, mix(wood.rgb, grain_dark.rgb, gleam), steel);
	float blur = fwidth(world.z);
	float at = world.z / millimetre;
	float tick = floor(at + 0.5);
	float ten = 1.0 - step(0.5, abs(tick - 10.0 * floor(tick / 10.0 + 0.5)));
	float five = 1.0 - step(0.5, abs(tick - 5.0 * floor(tick / 5.0 + 0.5)));
	float reach = mix(mix(0.38, 0.6, five), 0.85, ten);
	float thick = mix(mix(0.018, 0.024, five), 0.036, ten);
	float off = abs(at - tick) * millimetre;
	float mark = (1.0 - smoothstep(thick, thick + blur * 1.2, off)) * step(edge, reach) * step(0.1, edge);
	mark *= mix(1.0 - smoothstep(0.03, 0.08, blur), 1.0 - smoothstep(0.2, 0.7, blur), ten);
	// The centimetre this spot is nearest to, written the way the camera reads it (its right is -x).
	float centimetre = floor(at / 10.0 + 0.5);
	float value = mod(centimetre, 1000.0);
	float count = value < 10.0 ? 1.0 : (value < 100.0 ? 2.0 : 3.0);
	float middle = sign(world.x) * (half_width - number_at);
	vec2 spot = vec2((middle - world.x) / digit.x + count * 0.5, 0.5 - (world.z - centimetre * millimetre * 10.0) / digit.y);
	vec2 cell = vec2(digit.x * 10.0, digit.y);
	vec2 along = dFdx(world.xz) / cell;
	vec2 down = dFdy(world.xz) / cell;
	if (spot.x > 0.0 && spot.x < count && spot.y > 0.0 && spot.y < 1.0) {
		float place = count - 1.0 - floor(spot.x);
		float shown = mod(floor(value / pow(10.0, place) + 0.001), 10.0);
		vec2 uv = vec2((shown + fract(spot.x)) / 10.0, spot.y);
		mark = max(mark, textureGrad(digits, uv, along, down).r * (1.0 - smoothstep(0.12, 0.3, blur)));
	}
	colour = mix(colour, ink.rgb, mark * ink.a);
	colour = mix(rim.rgb, colour, smoothstep(0.08, 0.1, edge));
	// The day's light is warm; steel keeps its own cold colour under it.
	ALBEDO = colour * mix(vec3(1.0), vec3(0.72, 0.89, 1.12), steel);
	ROUGHNESS = 0.9;
}
