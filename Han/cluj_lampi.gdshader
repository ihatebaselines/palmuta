shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
void fragment(){
	float r=length(UV-.5)*2.;
	ALBEDO=COLOR.rgb;
	ALPHA=.92*exp(-9.*r)+.12*pow(max(0.,1.-r),2.);
}