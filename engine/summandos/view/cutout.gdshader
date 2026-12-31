// Paper cut-outs from one sheet of drawings. INSTANCE_CUSTOM is the drawing's number, what it is (0 paper, 0.5
// the sun or moon, lit by itself, 1 only the shadow cast on the page behind), a phase, and whether it lies folded on the page until the
// camera comes near, when it springs up.
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
global uniform float clock;
uniform sampler2D drawings : source_color, filter_linear_mipmap;
uniform vec2 cells;
uniform vec4 card : source_color;
uniform vec4 paper : source_color;
uniform vec4 shadow : source_color;
uniform float up_from = 92.0;
uniform float up_by = 62.0;
varying flat float kind;
varying float far;
void vertex() {
	float number = floor(INSTANCE_CUSTOM.r + 0.5);
	UV = (vec2(mod(number, cells.x), floor(number / cells.x)) + UV) / cells;
	kind = INSTANCE_CUSTOM.g;
	float sway = sin(clock * 1.3 + INSTANCE_CUSTOM.b * 6.28);
	if (INSTANCE_CUSTOM.a > 0.5) {
		float away = MODEL_MATRIX[3].z - CAMERA_POSITION_WORLD.z;
		float up = clamp((up_from - INSTANCE_CUSTOM.b * 12.0 - away) / (up_from - up_by), 0.0, 1.0);
		// Past upright and back, like a sprung page.
		float back = up - 1.0;
		float turn = 1.5 * (1.0 - (1.0 + 2.7 * back * back * back + 1.7 * back * back)) + 0.05 * sway * up;
		VERTEX = vec3(VERTEX.x, VERTEX.y * cos(turn) + 0.02, VERTEX.y * sin(turn));
		far = smoothstep(95.0, 135.0, away);
	} else {
		float turn = 0.05 * sway;
		vec2 hung = VERTEX.xy - vec2(0.0, 1.0);
		VERTEX.xy = vec2(hung.x * cos(turn) - hung.y * sin(turn), hung.x * sin(turn) + hung.y * cos(turn)) + vec2(0.0, 1.0);
		far = 0.0;
	}
}
void fragment() {
	vec4 drawn = texture(drawings, UV);
	vec3 colour = kind > 0.75 ? shadow.rgb : drawn.rgb * (kind > 0.25 ? vec3(1.0) : card.rgb);
	ALBEDO = mix(colour * (FRONT_FACING ? 1.0 : 0.9), paper.rgb, far);
	ALPHA = drawn.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
