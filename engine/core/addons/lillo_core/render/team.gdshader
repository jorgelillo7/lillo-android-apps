// Repaints a textured model in a team colour: keeps the texture's light and shade (its luminance)
// and takes the hue from `team`, so any model reads as the colour picked, whatever its own colours.
// `skin` above 0 leaves the texture's skin tones as they are (faces and hands stay faces and hands).
shader_type spatial;
render_mode diffuse_toon, specular_toon;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform vec4 team : source_color;
// How much of the texture's own colour shows through (0 = pure team colour).
uniform float keep = 0.12;
uniform float skin = 0.0;
uniform float brightness = 1.0;
// How much lighter the upward-facing surfaces are painted (hoods and shoulders seen from above).
uniform float top_light = 0.0;
// A crowd seen from behind: what is below `neck` (a height in the mesh's own units) is painted
// `body_shade` darker, fading in over `fade` (a share of `neck`), so each head stands out from the
// figure in front and the next row.
uniform float body_shade = 0.0;
uniform float neck = 1.0;
uniform float fade = 0.08;
// How strongly the edges facing away from the camera light up.
uniform float rim = 0.35;
// How much of the painted colour shines by itself, whatever the light (a warm team under a cold
// night light keeps its hue).
uniform float glow = 0.0;
varying float height;
void vertex() {
	height = VERTEX.y;
}
void fragment() {
	vec3 own = texture(albedo_texture, UV).rgb;
	float light = dot(own, vec3(0.299, 0.587, 0.114));
	float up = max((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, 0.0);
	float body = 1.0 - body_shade * (1.0 - smoothstep(neck * (1.0 - fade), neck, height));
	vec3 painted = team.rgb * (0.45 + light * 1.1) * brightness * (1.0 + top_light * up) * body;
	vec3 colour = mix(painted, own, keep);
	float tone = step(0.7, own.r) * step(0.45, own.g) * step(own.b + 0.12, own.r) * step(own.g, own.r);
	ALBEDO = mix(colour, own, tone * skin);
	EMISSION = ALBEDO * glow;
	ROUGHNESS = 0.7;
	RIM = rim;
	RIM_TINT = 0.5;
}
