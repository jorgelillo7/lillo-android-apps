// A cartoon outline: the mesh again with its front faces culled, each vertex pushed out on screen
// along its normal by `width` pixels, so a dark rim of the same thickness shows around the model
// at any distance and any model scale. Used as the next pass of a material.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
uniform vec4 colour : source_color = vec4(0.1, 0.08, 0.18, 1.0);
uniform float width = 3.0;
void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 normal = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 push = (PROJECTION_MATRIX * vec4(normal, 0.0)).xy;
	if (length(push) > 0.0001) {
		clip.xy += normalize(push) * width * 2.0 / VIEWPORT_SIZE * clip.w;
	}
	POSITION = clip;
}
void fragment() {
	ALBEDO = colour.rgb;
}
