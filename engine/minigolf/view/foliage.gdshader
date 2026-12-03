// Vertex-coloured, flat-shaded foliage that sways (core sway.gdshaderinc, weighed by the vertex
// colour's alpha); its outline pass sways the same way.
shader_type spatial;
render_mode cull_back;
#include "res://addons/lillo_core/render/sway.gdshaderinc"
void vertex() {
	VERTEX = swayed(VERTEX, MODEL_MATRIX, COLOR.a, TIME);
}
void fragment() {
	vec3 c = COLOR.rgb;
	ALBEDO = mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
	ROUGHNESS = 0.85;
}
