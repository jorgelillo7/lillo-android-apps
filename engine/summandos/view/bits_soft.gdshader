// See-through marks and puffs, thrown like bits.gdshader's: the same instance data, on a flat quad.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never;
uniform float clock = 0.0;
// 0 a splat on the ground, 1 a puff facing the camera, 2 a painted streak behind a shot, white-hot in its
// middle, 3 the star of a hit.
uniform int look = 0;
// The dark edge of streaks and stars.
uniform vec4 edge : source_color = vec4(0.1, 0.05, 0.05, 1.0);
varying float age;
varying float luck;
varying vec3 tint;
// A streak's kind: 0 whole, 1 double, 2 broken into dabs; and its length, in metres.
varying float kind;
varying float reach;
void vertex() {
	float passed = clock - INSTANCE_CUSTOM.x;
	float life = INSTANCE_CUSTOM.y;
	luck = INSTANCE_CUSTOM.z;
	age = clamp(passed / life, 0.0, 1.0);
	float size = MODEL_MATRIX[1].x * step(0.0, passed) * step(passed, life);
	vec3 start = MODEL_MATRIX[3].xyz;
	vec3 speed = MODEL_MATRIX[0].xyz;
	vec3 world;
	if (look == 0) {
		float turn = luck * 6.28;
		vec2 p = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * VERTEX.xy;
		world = start + vec3(p.x, 0.0, p.y) * size * smoothstep(-0.1, 0.12, age);
		VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	} else if (look == 1 || look == 3) {
		vec3 at = start + speed * passed * (1.0 - 0.45 * age);
		at.y -= 0.5 * MODEL_MATRIX[1].y * passed * passed;
		VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz + vec3(VERTEX.xy, 0.0) * size * (0.45 + 0.75 * sqrt(age));
	} else {
		// The shot lands after MODEL_MATRIX[2].x of the streak's life; its tail, MODEL_MATRIX[1].y seconds
		// long, follows it in.
		float landed = MODEL_MATRIX[2].x * life;
		float head = min(passed, landed);
		float tail = max(0.0, passed - MODEL_MATRIX[1].y);
		kind = MODEL_MATRIX[2].y;
		reach = length(speed) * max(0.0, head - min(tail, landed));
		vec3 ahead = normalize(speed);
		vec3 side = vec3(ahead.z, 0.0, -ahead.x);
		world = start + speed * mix(min(tail, landed), head, VERTEX.y + 0.5) + side * VERTEX.x * size;
		VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
	tint = COLOR.rgb;
}
void fragment() {
	ALBEDO = tint;
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (look == 0) {
		float a = atan(p.y, p.x) + luck * 9.0;
		float brim = 0.62 + 0.16 * sin(a * 5.0) + 0.1 * sin(a * 8.0 + luck * 20.0);
		float drops = smoothstep(0.09, 0.05, length(p - 0.86 * vec2(cos(luck * 40.0), sin(luck * 40.0))));
		ALPHA = 0.85 * max(1.0 - smoothstep(brim - 0.04, brim, r), drops) * (1.0 - smoothstep(0.45, 1.0, age));
	} else if (look == 1) {
		float lumps = 0.78 + 0.12 * sin(atan(p.y, p.x) * 5.0 + luck * 30.0);
		ALPHA = 0.8 * (1.0 - smoothstep(lumps - 0.3, lumps, r)) * (1.0 - age) * (1.0 - age * 0.4);
	} else if (look == 2) {
		// Narrow at the tail; white, then the paint, a dark edge that lifts it off the wood and a thin light one
		// that lifts it off a floor of its own colour.
		float along = 1.0 - UV.y;
		float off = abs(p.x);
		if (kind > 0.5 && kind < 1.5) {
			off = abs(off - 0.55) / 0.42;
		}
		off /= mix(0.25, 1.0, sqrt(along));
		if (kind > 1.5) {
			float dash = abs(fract((1.0 - along) * reach / 1.0) - 0.45) / 0.42;
			off = length(vec2(off, dash));
		}
		float blur = max(fwidth(off), 0.02) * 1.5;
		ALBEDO = mix(mix(mix(tint, vec3(1.0), 0.85), tint, smoothstep(0.2, 0.3, off)), edge.rgb, smoothstep(0.58, 0.66, off));
		ALBEDO = mix(ALBEDO, vec3(1.0), smoothstep(0.8, 0.86, off));
		ALPHA = (1.0 - smoothstep(1.0 - blur, 1.0, off)) * smoothstep(0.0, 0.25, along);
	} else {
		float turn = atan(p.y, p.x) + luck * 6.28;
		float point = 0.62 + 0.36 * abs(fract(turn * 7.0 / 6.283) * 2.0 - 1.0);
		float blur = fwidth(r) * 1.5;
		ALBEDO = mix(mix(vec3(1.0), tint, smoothstep(point * 0.35, point * 0.35 + 0.08, r)), edge.rgb, smoothstep(point * 0.8, point * 0.8 + 0.05, r));
		ALPHA = (1.0 - smoothstep(point - blur, point, r)) * (1.0 - smoothstep(0.7, 1.0, age));
	}
}
