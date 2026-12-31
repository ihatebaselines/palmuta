shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying vec4 tint;
void vertex(){
	tint=COLOR;
	MODELVIEW_MATRIX=mat4(vec4(length(MODEL_MATRIX[0].xyz),0.,0.,0.),vec4(0.,length(MODEL_MATRIX[1].xyz),0.,0.),vec4(0.,0.,1.,0.),MODELVIEW_MATRIX[3]);
}
void fragment(){
	float r=length(UV-.5);
	ALBEDO=tint.rgb;
	ALPHA=tint.a*(.6*(1.-smoothstep(.0,.48,r))+.4*(1.-smoothstep(.01,.08,r)));
}