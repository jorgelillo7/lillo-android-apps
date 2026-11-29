// A footballer's skin with the team's kit: the mask's red marks the shirt, green the shorts and blue
// the socks; there the skin's light and shade (its luminance) take the kit colour, elsewhere (face,
// hair, hands, boots, the shirt's number) the skin shows as drawn.
shader_type spatial;
render_mode diffuse_toon, specular_toon;
uniform sampler2D skin : source_color, filter_linear_mipmap;
uniform sampler2D mask : filter_linear_mipmap;
uniform vec4 shirt : source_color;
uniform vec4 shorts : source_color;
uniform vec4 socks : source_color;
void fragment() {
	vec3 own = texture(skin, UV).rgb;
	vec3 m = texture(mask, UV).rgb;
	float light = dot(own, vec3(0.299, 0.587, 0.114));
	vec3 shade = vec3(0.55 + light * 0.55);
	vec3 colour = own;
	colour = mix(colour, shirt.rgb * shade, m.r);
	colour = mix(colour, shorts.rgb * shade, m.g);
	colour = mix(colour, socks.rgb * shade, m.b);
	ALBEDO = colour;
	ROUGHNESS = 0.75;
	RIM = 0.3;
	RIM_TINT = 0.5;
}
