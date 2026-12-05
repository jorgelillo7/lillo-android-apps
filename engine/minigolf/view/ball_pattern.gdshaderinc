// How much of the trim colour a ball shows at `p` (a point of the unit sphere, in the ball's own
// space) for `pattern` (MinigolfCosmetics.PATTERNS): 0 plain, 1 a band round the middle, 2 dots,
// 3 two halves.
const vec3 BALL_DOTS[14] = vec3[](
	vec3(1.0, 0.0, 0.0), vec3(-1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0), vec3(0.0, -1.0, 0.0),
	vec3(0.0, 0.0, 1.0), vec3(0.0, 0.0, -1.0),
	vec3(0.577, 0.577, 0.577), vec3(-0.577, 0.577, 0.577), vec3(0.577, -0.577, 0.577), vec3(0.577, 0.577, -0.577),
	vec3(-0.577, -0.577, 0.577), vec3(-0.577, 0.577, -0.577), vec3(0.577, -0.577, -0.577), vec3(-0.577, -0.577, -0.577));

float ball_pattern(vec3 p, int pattern) {
	if (pattern == 1) {
		return smoothstep(0.31, 0.27, abs(p.y));
	}
	if (pattern == 2) {
		float near = 0.0;
		for (int i = 0; i < 14; i++) {
			near = max(near, dot(p, BALL_DOTS[i]));
		}
		return smoothstep(0.9, 0.92, near);
	}
	if (pattern == 3) {
		return smoothstep(-0.03, 0.03, p.x);
	}
	return 0.0;
}
