// Foliage sway shared by a model and its outline, so the rim moves with what it surrounds. The
// vertex colour's alpha weighs it (0 holds a trunk still, 1 moves a crown); `sway` is the
// reach in metres, 0 for none.
uniform float sway = 0.0;
vec3 swayed(vec3 local, mat4 model, float weight, float time) {
	if (sway <= 0.0 || weight <= 0.0) {
		return local;
	}
	vec3 world = (model * vec4(local, 1.0)).xyz;
	float phase = world.x * 0.7 + world.z * 0.45;
	vec3 push = vec3(sin(time * 1.4 + phase), 0.0, cos(time * 1.1 + phase * 1.3) * 0.6) * sway * weight;
	return local + (inverse(model) * vec4(push, 0.0)).xyz;
}
