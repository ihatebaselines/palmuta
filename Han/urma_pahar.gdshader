shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled;
uniform float wet=1.;
void fragment(){
	vec2 p=UV*2.-1.;
	float a=atan(p.y,p.x+.00001);
	float d=length(p)+.009*sin(a*13.)+.015*sin(a*6.);
	float ring=(1.-smoothstep(.028,.103,abs(d-.72)))*smoothstep(-1.,-.28,sin(a*4.2)+.32*sin(a*9.));
	float dot1=1.-smoothstep(.041,.064,length(p-vec2(.65,.54)));
	float dot2=1.-smoothstep(.023,.037,length(p-vec2(.68,.65)));
	ALBEDO=vec3(.061,.026,.008);
	ROUGHNESS=.075;
	SPECULAR=1.;
	ALPHA=wet*(max(ring,max(dot1,dot2))*.67+.11*(1.-smoothstep(.6,.72,d)));
}
