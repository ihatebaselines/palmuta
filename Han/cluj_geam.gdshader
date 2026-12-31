shader_type spatial;
render_mode cull_disabled,unshaded,blend_mix,depth_draw_never;
uniform sampler2D pane:repeat_enable,filter_linear_mipmap;
uniform float running;
void fragment(){
	vec2 p=UV-.5;
	float edge=smoothstep(.19,.52,max(abs(p.x),abs(p.y)));
	float speck=texture(pane,UV*3.).r;
	float streak=texture(pane,UV*vec2(4.,.27)+vec2(0.,-.0012*running)).b;
	float ice=smoothstep(.41,.67,.67*speck+.33*streak)*(.74*edge+.09);
	float glow=exp(-pow(10.*(p.x-.22*(running-10.43)+.26*p.y),2.));
	ALBEDO=mix(vec3(.64,.82,.96),vec3(1.,.75,.39),glow);
	ALPHA=ice+.019+.055*glow;
}