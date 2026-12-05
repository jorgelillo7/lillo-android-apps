// A footballer's skin with the team's kit: the mask's red marks the shirt, green the shorts and blue
// the socks; there the skin's light and shade (its luminance) take the kit colour, elsewhere (face,
// hair, hands, boots, the shirt's number) the skin shows as drawn.
// With `vary` on (a crowd drawn as a MultiMesh), each member takes its own skin tone, hair colour,
// height and long hair or not from a hash of where it stands; long hair is geometry whose UVs sit
// past u = 1.5 (Models.add_long_hair), folded away on the members without it.
shader_type spatial;
render_mode diffuse_toon, specular_toon;
uniform sampler2D skin : source_color, filter_linear_mipmap;
uniform sampler2D mask : filter_linear_mipmap;
uniform sampler2D look : filter_linear_mipmap;
uniform vec4 shirt : source_color;
uniform vec4 shorts : source_color;
uniform vec4 socks : source_color;
uniform bool vary = false;
uniform float long_hair_share = 0.45;

const vec3 TONES[6] = vec3[6](vec3(0.98, 0.80, 0.68), vec3(0.96, 0.66, 0.52), vec3(0.85, 0.56, 0.40),
	vec3(0.70, 0.45, 0.30), vec3(0.52, 0.33, 0.22), vec3(0.36, 0.23, 0.16));
const vec3 HAIRS[7] = vec3[7](vec3(0.10, 0.08, 0.07), vec3(0.30, 0.09, 0.05), vec3(0.45, 0.27, 0.13),
	vec3(0.88, 0.70, 0.36), vec3(0.72, 0.30, 0.12), vec3(0.62, 0.62, 0.62), vec3(0.18, 0.11, 0.08));
// The skin and hair as drawn in kit.png, whose luminance the new colours keep.
const float SKIN_LUMA = 0.674;

varying float tone;
varying float hair_kind;
varying float is_long;

float hash(vec3 p, float salt) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719)) + salt) * 43758.5453);
}

void vertex() {
	tone = -1.0;
	hair_kind = -1.0;
	is_long = UV.x > 1.5 ? 1.0 : 0.0;
	if (vary) {
		vec3 at = floor(MODEL_MATRIX[3].xyz * 20.0);
		tone = floor(hash(at, 1.0) * 6.0);
		hair_kind = floor(hash(at, 2.0) * 7.0);
		bool long_hair = hash(at, 3.0) < long_hair_share;
		VERTEX *= (long_hair ? 0.93 : 1.0) * (0.92 + 0.16 * hash(at, 4.0));
		if (is_long > 0.5 && !long_hair) {
			VERTEX = vec3(0.0);
		}
	} else if (is_long > 0.5) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	vec3 own = texture(skin, UV).rgb;
	vec3 m = texture(mask, UV).rgb;
	float light = dot(own, vec3(0.299, 0.587, 0.114));
	vec3 shade = vec3(0.55 + light * 0.55);
	vec3 colour = own;
	if (tone >= 0.0) {
		vec3 l = texture(look, UV).rgb;
		vec3 hair = HAIRS[int(hair_kind)];
		colour = mix(colour, TONES[int(tone)] * clamp(light / SKIN_LUMA, 0.7, 1.15), l.r);
		colour = mix(colour, hair, l.g);
		if (is_long > 0.5) {
			colour = hair * 1.1;
		}
	}
	colour = mix(colour, shirt.rgb * shade, m.r);
	colour = mix(colour, shorts.rgb * shade, m.g);
	colour = mix(colour, socks.rgb * shade, m.b);
	ALBEDO = colour;
	ROUGHNESS = 0.75;
	RIM = 0.3;
	RIM_TINT = 0.5;
}
