// A page of the notebook filling the screen, seen from above: squares, a red margin and the holes of its edge.
shader_type canvas_item;
uniform vec4 paper : source_color;
uniform vec4 line : source_color;
uniform vec4 margin : source_color;
uniform vec2 size = vec2(720.0, 1600.0);
void fragment() {
	vec2 at = UV * size;
	vec2 off = abs(fract(at / 45.0 + 0.5) - 0.5) * 45.0;
	float marks = 1.0 - smoothstep(0.8, 1.8, min(off.x, off.y));
	vec3 page = mix(paper.rgb, paper.rgb * line.rgb, marks * 0.75);
	page = mix(page, margin.rgb, 0.7 * (1.0 - smoothstep(1.2, 2.4, abs(at.x - 68.0))));
	float hole = length(vec2(at.x - 32.0, (fract(at.y / 180.0) - 0.5) * 180.0));
	page = mix(page, paper.rgb * line.rgb * 0.45, 1.0 - smoothstep(12.0, 13.5, hole));
	COLOR = vec4(page, 1.0);
}
