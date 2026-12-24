shader_type canvas_item;
uniform vec4 tone : source_color;
void fragment() {
	vec2 cell = fract(UV * vec2(320., 150.)) - .5;
	COLOR = vec4(tone.rgb, tone.a * (1.0 - smoothstep(.10,.24,length(cell))));
}
