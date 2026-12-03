// Puffy clouds drawn as round puffs that always face the camera, so their outline is a true
// circle at any size: each puff is one quad (all four corners at its centre, UV the corner, UV2
// its radius and squash) shaded as the sphere it stands for. Lit from above by hand and unshaded:
// the top in `top`, the underside in `shade`, a bright rim where it turns away from the eye.
shader_type spatial;
render_mode unshaded, shadows_disabled, skip_vertex_transform, cull_disabled;
uniform vec4 top : source_color = vec4(1.0);
uniform vec4 shade : source_color = vec4(0.85, 0.9, 0.97, 1.0);
uniform vec4 rim : source_color = vec4(1.0);
varying vec2 corner;
varying vec3 centre;
varying float radius;
void vertex() {
	centre = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	radius = UV2.x;
	corner = UV;
	VERTEX = centre + vec3(UV.x * radius, UV.y * radius * UV2.y, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float r2 = dot(corner, corner);
	if (r2 > 1.0) {
		discard;
	}
	vec3 eye_normal = vec3(corner, sqrt(1.0 - r2));
	vec3 n = (INV_VIEW_MATRIX * vec4(eye_normal, 0.0)).xyz;
	float up = smoothstep(-0.55, 0.75, n.y + 0.15 * n.x);
	vec3 c = mix(shade.rgb, top.rgb, up);
	float edge = pow(1.0 - eye_normal.z, 2.5);
	ALBEDO = mix(c, rim.rgb, edge * 0.55 * up);
	// The sphere's own depth, so puffs meet along curves rather than stack as flat discs.
	vec4 clip = PROJECTION_MATRIX * vec4(centre + vec3(corner.x, corner.y * 0.85, eye_normal.z) * radius, 1.0);
	DEPTH = clip.z / clip.w;
}
