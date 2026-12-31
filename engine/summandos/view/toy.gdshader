// A toy soldier (assets/soldiers): painted cloth, glossy enamel and shiny metal from vertex colours,
// with the light worked out here instead of by the scene's sun, so a crowd of hundreds costs one
// cheap pass and its backs, all the chase camera sees, are never in shadow.
// COLOR is the part's colour (or a grey where the squad's goes); UV.x is 1 where the squad's colour
// goes; UV.y is how it shines: 0 cloth, 0.08 bare wood, 0.2 a pencil's lead, 0.3 silk, 0.5 enamel, 0.6 lacquer with one
// long streak down the side facing the light, 1 metal.
shader_type spatial;
render_mode unshaded;
uniform vec4 team : source_color;
uniform vec4 light_tint : source_color = vec4(1.0);
uniform vec4 shade_tint : source_color = vec4(0.62, 0.5, 0.66, 1.0);
// The key light's direction, in the world: over the camera's left shoulder.
uniform vec3 key = vec3(0.45, 0.75, -0.5);
uniform float shine = 1.0;
// The colour of a pencil's bare wood.
uniform vec4 wood : source_color = vec4(1.0);
uniform vec4 trim : source_color = vec4(1.0);
// How far a pencil's rubber and ferrule (UV.y 0.35 and 0.9) are painted over in its own colour, 0 to 1.
uniform float plain = 0.0;
void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 world = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	vec3 base = mix(COLOR.rgb, team.rgb * COLOR.rgb * 1.25, UV.x);
	base *= mix(vec3(1.0), wood.rgb, step(0.04, UV.y) * step(UV.y, 0.12));
	float banded = step(0.16, UV.y) * step(UV.y, 0.24);
	base *= mix(vec3(1.0), trim.rgb, banded);
	float belt = plain * (step(0.33, UV.y) * step(UV.y, 0.37) + step(0.87, UV.y) * step(UV.y, 0.93));
	base = mix(base, team.rgb * 0.55, belt);
	float polish = mix(UV.y, 0.5, max(banded, belt));
	float metal = smoothstep(0.65, 0.88, UV.y) * (1.0 - belt);
	float lacquer = smoothstep(0.54, 0.58, UV.y) * (1.0 - metal);
	float gloss = smoothstep(0.1, 0.45, polish);
	float lit = smoothstep(-0.25, 0.65, dot(world, normalize(key)));
	vec3 colour = base * mix(shade_tint.rgb, light_tint.rgb * (1.06 + 0.22 * max(world.y, 0.0)), lit);
	// Metal mirrors a painted scene: warm ground below, a dark horizon, then a bright sky that cools
	// upwards. It turns with the camera, so every helmet in a crowd shows the whole of it.
	float up = n.y * 0.92 - n.x * 0.3;
	vec3 ground = mix(vec3(0.3, 0.27, 0.34), vec3(0.75, 0.62, 0.55), smoothstep(-0.2, -0.85, up));
	vec3 sky = mix(vec3(1.35), vec3(0.62, 0.72, 0.88), smoothstep(0.0, 0.62, up));
	sky = mix(sky, vec3(1.2), smoothstep(0.7, 0.95, up));
	vec3 mirror = base * light_tint.rgb * mix(ground, sky, smoothstep(-0.24, -0.12, up));
	colour = mix(colour, mirror, metal);
	// A crisp highlight towards the key light, with a soft bloom round it.
	vec3 toward = normalize((VIEW_MATRIX * vec4(normalize(key), 0.0)).xyz + VIEW);
	float facing = max(dot(n, toward), 0.0);
	float spot = smoothstep(0.955, 0.975, facing) * smoothstep(0.3, 0.45, polish);
	float bloom = pow(facing, 14.0);
	colour += light_tint.rgb * shine * gloss * (spot * mix(0.55, 0.9, metal) + bloom * mix(0.14, 0.3, metal));
	// A streak on upright sides, a soft wide one beside a crisp thin one, turned with the camera.
	float aside = n.x + 0.42;
	float upright = 1.0 - smoothstep(0.35, 0.6, abs(world.y));
	colour += light_tint.rgb * shine * lacquer * upright * (0.5 * (1.0 - smoothstep(0.07, 0.1, abs(aside))) + 0.12 * (1.0 - smoothstep(0.05, 0.4, abs(aside))));
	// Edges catch the sky.
	float edge = pow(1.0 - max(dot(n, VIEW), 0.0), 3.0) * max(world.y * 0.5 + 0.5, 0.0);
	colour += base * light_tint.rgb * edge * 0.6;
	ALBEDO = colour;
}
