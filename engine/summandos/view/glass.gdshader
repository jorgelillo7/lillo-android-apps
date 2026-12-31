// Tinted plastic one can see through, lighter where it catches the light: a boss's protractor.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 tint : source_color = vec4(1.0, 0.6, 0.83, 0.45);
varying vec3 at;
void vertex() {
	at = VERTEX;
}
void fragment() {
	float shine = smoothstep(0.05, 0.08, abs(fract((at.x + at.y) * 0.8) - 0.5)) ;
	ALBEDO = mix(vec3(1.0), tint.rgb, shine);
	ALPHA = mix(0.7, tint.a, shine);
}
