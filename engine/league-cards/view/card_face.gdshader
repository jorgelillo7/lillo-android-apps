shader_type canvas_item;
// A shop card's face: the type colour lighter at the top, thin diagonal stripes, and for a star a
// band of light that sweeps across now and then.

uniform vec4 fill : source_color = vec4(0.2, 0.4, 0.9, 1.0);
uniform float foil = 0.0;

void fragment() {
	vec3 top = mix(fill.rgb, vec3(1.0), 0.3);
	vec3 bottom = fill.rgb * 0.72;
	vec3 colour = mix(top, bottom, UV.y);
	float stripe = step(0.5, fract((UV.x * 1.0 + UV.y * 1.6) * 9.0));
	colour = mix(colour, colour * 1.1 + 0.03, stripe * 0.5);
	float sweep = fract(TIME * 0.35);
	float band = 1.0 - smoothstep(0.0, 0.09, abs(UV.x + UV.y * 0.6 - sweep * 2.4 + 0.3));
	colour += vec3(0.45) * band * foil;
	COLOR = vec4(colour, 1.0);
}
