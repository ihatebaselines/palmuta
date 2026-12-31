shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D picture : source_color, filter_linear, repeat_disable;
uniform float highlight = 0.0;
uniform float shade = 1.0;
uniform float clock = 0.0;

void fragment() {
	// Four subpixel samples keep the printed type legible on a tilted card.
	vec2 dx = dFdx(UV) * 0.25;
	vec2 dy = dFdy(UV) * 0.25;
	vec4 ink = (texture(picture,UV-dx-dy) + texture(picture,UV+dx-dy)
		+ texture(picture,UV-dx+dy) + texture(picture,UV+dx+dy)) * 0.25;
	if (ink.a < 0.44) discard;
	vec2 edge = min(UV,1.0-UV);
	float rim = 1.0-smoothstep(0.027,0.062,min(edge.x,edge.y*1.65));
	float glint = 1.0-smoothstep(0.0,0.105,abs(UV.x*0.65+UV.y-fract(clock*0.26)*2.1+0.22));
	float gold = smoothstep(0.05,0.40,ink.r-ink.b) * smoothstep(0.15,0.62,ink.g);
	float shine = gold*(rim*0.45 + glint*0.65)*highlight;
	ALBEDO = ink.rgb * shade + vec3(1.,0.78,0.34)*shine;
}
