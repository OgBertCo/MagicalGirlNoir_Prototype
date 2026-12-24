shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear, repeat_disable;
uniform bool rain;
float hash(vec2 co) {
	return fract(52.982 * fract(dot(co, vec2(.06711056, .00583715))));
}
void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 src = textureLod(frame,uv,0.0).rgb;
	float y = dot(src,vec3(.285,.59,.125));
	float grain = hash(FRAGCOORD.xy + 115.0 * floor(TIME*24.));
	y = clamp((y-.36)*1.28+.33,0.,1.);
	vec3 ink = mix(vec3(.026,.026,.048),vec3(1.,.985,.944),y);
	ink += (grain-.5)*.083;
	vec2 corner = (uv-.5)*1.45;
	ink *= 1.0 - dot(corner,corner)*.46;
	if(rain){
		vec2 stream = vec2((uv.x+uv.y*.16)*470., uv.y*12.+TIME*10.);
		float drop = hash(floor(stream));
		ink += step(.975,drop)*(1.0-smoothstep(.0,.5,abs(fract(stream.y)-.5)))*.18;
	}
	COLOR = vec4(ink,1.);
}
