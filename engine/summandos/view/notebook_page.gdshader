// The notebook's standing page: squared paper with the crayon drawing on it. The lines tremble a little
// twice a second, as in a cartoon drawn by hand.
shader_type spatial;
render_mode unshaded, fog_disabled;
global uniform float clock;
uniform sampler2D drawing : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 paper : source_color;
uniform vec4 line : source_color;
// What the page does to the wax: white on a white page, darker on a black one.
uniform vec4 wax : source_color;
uniform vec2 size;
// The width the drawing covers, twice its height, in metres.
uniform float wide;
float ruled(float at) {
	float off = abs(fract(at + 0.5) - 0.5);
	return 1.0 - smoothstep(0.03, 0.03 + fwidth(at) * 1.3, off);
}
void fragment() {
	vec2 at = vec2((UV.x - 0.5) * size.x, (1.0 - UV.y) * size.y);
	float beat = floor(clock * 2.0);
	vec2 shake = 0.22 * vec2(sin(at.y * 0.35 + beat * 2.4), sin(at.x * 0.3 + beat * 4.1));
	vec2 spot = (at + shake) / wide;
	// Above the drawing its sky goes on, mirrored.
	float up = spot.y * 2.0;
	vec4 drawn = texture(drawing, vec2(spot.x, 1.0 - clamp(min(up, 1.99 - up), 0.002, 0.995)));
	vec3 page = mix(paper.rgb, line.rgb, 0.55 * max(ruled(at.x / 5.6), ruled(at.y / 5.6)));
	page = mix(page, drawn.rgb * wax.rgb, drawn.a);
	// The fold.
	ALBEDO = page * mix(0.78, 1.0, smoothstep(0.0, 9.0, at.y));
}
