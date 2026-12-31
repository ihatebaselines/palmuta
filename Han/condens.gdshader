shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled;
uniform float slope;
void vertex(){
	float phase=fract(TIME*.126+INSTANCE_CUSTOM.g);
	float fall=INSTANCE_CUSTOM.r*smoothstep(.22,.92,phase);
	float fade=smoothstep(.0,.08,phase)*(1.-smoothstep(.88,1.,phase));
	if(INSTANCE_CUSTOM.r>0.){
		VERTEX*=fade;
		vec2 radial=INSTANCE_CUSTOM.ba*2.-1.;
		VERTEX.xz-=radial*slope*fall/length(MODEL_MATRIX[0].xyz);
		VERTEX.y-=fall/length(MODEL_MATRIX[1].xyz);
	}
}
void fragment(){
	float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.8);
	ALBEDO=vec3(.69,.86,.95);
	ROUGHNESS=.09;
	SPECULAR=.94;
	EMISSION=vec3(.22,.32,.4)*fresnel+vec3(.54)*smoothstep(.89,.99,dot(NORMAL,normalize(vec3(-.4,.65,.6))));
	ALPHA=.31+.55*fresnel;
}
