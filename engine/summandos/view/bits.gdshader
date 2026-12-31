// Things that fly for a moment (SummandosBits): one instance each, thrown once by the game and moved here
// from then on. The instance's transform is not a place but its flight: column 0 its speed, column
// 1 (size, gravity, spin), column 2 (floor, bounce height, 1 to rock from wing to wing instead of spinning), column 3 its start; INSTANCE_CUSTOM is
// (when it was thrown, how long it lasts, a random number, 1 in the squad's or its own colour).
shader_type spatial;
render_mode unshaded, skip_vertex_transform;
uniform float clock = 0.0;
// 0 tumbles and falls, 1 flies nose first, 2 stands and is squashed flat.
uniform int flight = 0;
uniform vec4 lit : source_color = vec4(1.0);
uniform vec4 shade : source_color = vec4(0.62, 0.5, 0.66, 1.0);
varying vec3 tint;
varying vec3 facing;

mat3 turned(vec3 axis, float angle) {
	axis = normalize(axis);
	float s = sin(angle);
	float c = cos(angle);
	vec3 a = axis * (1.0 - c);
	return mat3(a.x * axis + vec3(c, axis.z * s, -axis.y * s), a.y * axis + vec3(-axis.z * s, c, axis.x * s), a.z * axis + vec3(axis.y * s, -axis.x * s, c));
}

void vertex() {
	float age = clock - INSTANCE_CUSTOM.x;
	float life = INSTANCE_CUSTOM.y;
	float luck = INSTANCE_CUSTOM.z;
	vec3 speed = MODEL_MATRIX[0].xyz;
	float size = MODEL_MATRIX[1].x;
	float t = clamp(age, 0.0, life);
	vec3 at = MODEL_MATRIX[3].xyz + speed * t;
	at.y -= 0.5 * MODEL_MATRIX[1].y * t * t;
	at.y = max(at.y, MODEL_MATRIX[2].x);
	mat3 pose = mat3(1.0);
	if (flight == 0) {
		pose = turned(vec3(luck - 0.5, 0.6, fract(luck * 7.0) - 0.5), MODEL_MATRIX[1].z * t + luck * 6.28);
		size *= smoothstep(0.0, 0.05, age) * (1.0 - smoothstep(life * 0.7, life, age));
	} else if (flight == 1) {
		at.y += MODEL_MATRIX[2].y * abs(sin(t / life * 9.42 + 0.5));
		vec3 ahead = normalize(vec3(speed.x, 0.0, speed.z) + vec3(0.0, 0.0, 0.0001));
		mat3 aim = mat3(vec3(ahead.z, 0.0, -ahead.x), vec3(0.0, 1.0, 0.0), ahead);
		pose = aim * (MODEL_MATRIX[2].z > 0.5 ? turned(vec3(0.0, 0.0, 1.0), 0.4 * sin(MODEL_MATRIX[1].z * t + luck * 6.28)) : turned(vec3(0.0, 0.0, 1.0), MODEL_MATRIX[1].z * t));
	} else {
		float flat_now = smoothstep(0.0, life, t);
		pose = mat3(vec3(1.0 + 0.8 * flat_now, 0.0, 0.0), vec3(0.0, mix(1.15, 0.12, flat_now), 0.0), vec3(0.0, 0.0, 1.0 + 0.8 * flat_now));
	}
	if (age < 0.0 || age > life) {
		size = 0.0;
	}
	vec3 world = at + pose * VERTEX * size;
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	facing = normalize(pose * NORMAL);
	NORMAL = normalize((VIEW_MATRIX * vec4(facing, 0.0)).xyz);
	tint = mix(COLOR.rgb, COLOR.rgb * 1.25, UV.x);
}
void fragment() {
	float light = smoothstep(-0.3, 0.7, dot(normalize(facing), normalize(vec3(0.45, 0.75, -0.5))));
	vec3 colour = tint * mix(shade.rgb, lit.rgb, light);
	// A dark rim stands in for the outline the figures have.
	float rim = max(dot(normalize(NORMAL), VIEW), 0.0);
	ALBEDO = colour * mix(0.4, 1.0, smoothstep(0.12, 0.34, rim));
}
