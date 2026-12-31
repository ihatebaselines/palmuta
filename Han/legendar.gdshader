shader_type canvas_item;
uniform vec2 grid = vec2(1.0);
uniform float motion = 1.0;
void fragment() {
	vec2 p = fract(UV*grid);
	float edge = min(min(p.x,1.0-p.x),1.5*min(p.y,1.0-p.y));
	float angle = p.x+0.48*p.y;
	float shine = 1.-smoothstep(.0,.13,abs(fract(angle*.54 - TIME*motion*.33)-.5));
	vec3 hue = .6+.4*cos(6.283*(angle+TIME*motion*.15+vec3(.0,.33,.67)));
	vec3 foil = vec3(1.,.65,.16)+.45*hue*shine;
	COLOR.rgb += (.08+.27*shine)*hue;
	COLOR.rgb = mix(foil,COLOR.rgb,smoothstep(.011,.026,edge));
}