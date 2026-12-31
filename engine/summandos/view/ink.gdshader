// A living blot of ink (assets/desk/toys.glb): glossy and dark, hopping along with a squash as it lands
// and a stretch as it rises. Each one's own size sets its beat, so a wave never hops in step.
shader_type spatial;
render_mode unshaded;
global uniform float clock;
uniform vec4 ink : source_color;
uniform vec4 shine : source_color = vec4(0.85, 0.75, 1.0, 1.0);
uniform float hop = 0.3;
void vertex() {
	float beat = clock * 7.0 + length(MODEL_MATRIX[0].xyz) * 251.0;
	float up = abs(sin(beat));
	float tall = mix(0.8, 1.14, up);
	VERTEX.y = VERTEX.y * tall + hop * up * up;
	VERTEX.xz *= mix(1.16, 0.93, up);
	VERTEX.x += sin(beat) * 0.12 * VERTEX.y;
}
void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 world = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	float light = smoothstep(-0.4, 0.9, dot(world, normalize(vec3(0.45, 0.75, -0.5))));
	vec3 wet = ink.rgb * COLOR.rgb * mix(0.62, 1.4, light);
	vec3 colour = mix(COLOR.rgb * mix(0.75, 1.0, light), wet, UV.x);
	// Wet: one crisp highlight and a cool rim against whatever is behind.
	float spot = smoothstep(0.93, 0.96, dot(n, normalize(vec3(-0.35, 0.62, 0.7))));
	float rim = pow(1.0 - max(dot(n, VIEW), 0.0), 3.0);
	ALBEDO = colour + shine.rgb * UV.x * (spot * 0.75 + rim * 0.3);
}
