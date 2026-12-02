// A cartoon outline: the mesh again with its front faces culled, each vertex pushed out on screen
// along its normal by `width` pixels, so a dark rim of the same thickness shows around the model
// at any distance and any model scale. Used as the next pass of a material.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
uniform vec4 colour : source_color = vec4(0.1, 0.08, 0.18, 1.0);
uniform float width = 3.0;
// Pushes the rim back by this share of the view depth, so it loses to the model's own faces where
// they lie together (a two-sided model's open edges, the inside of a cape) and shows only round it.
uniform float depth_push = 0.0;
#include "res://addons/lillo_core/render/sway.gdshaderinc"
void vertex() {
	vec3 local = swayed(VERTEX, MODEL_MATRIX, COLOR.a, TIME);
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(local, 1.0);
	vec3 normal = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 push = (PROJECTION_MATRIX * vec4(normal, 0.0)).xy;
	if (length(push) > 0.0001) {
		clip.xy += normalize(push) * width * 2.0 / VIEWPORT_SIZE * clip.w;
	}
	// Reverse depth: a smaller z is farther away.
	clip.z -= clip.z * depth_push;
	POSITION = clip;
}
void fragment() {
	ALBEDO = colour.rgb;
}
