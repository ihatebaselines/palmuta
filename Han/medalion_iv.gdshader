shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 tint:source_color;
uniform float progress;
void fragment(){
	vec2 p=(UV-.5)*3.12;
	float r=length(p);
	float a=atan(p.y,p.x+.00001);
	float gleam=.5+.5*cos(a*3.+progress*13.);
	float rim=1.-smoothstep(.006,.026,abs(r-1.28));
	float cord=1.-smoothstep(.01,.025,abs(r-1.37-.024*sin(a*22.-progress*7.)));
	float ticks=step(.93,sin(a*32.+progress*7.))*(1.-smoothstep(.024,.043,abs(r-1.22)));
	vec3 metal=mix(vec3(.32,.106,.019),vec3(1.,.79,.31),gleam);
	ALBEDO=vec3(.009,.005,.021)+tint.rgb*.063*(1.-r*.41)+metal*(rim+cord+ticks);
	ALPHA=max((.89-.24*r)*(1.-smoothstep(1.23,1.56,r)),max(rim,cord));
}
