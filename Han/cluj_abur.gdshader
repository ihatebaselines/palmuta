shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never, fog_disabled;
uniform sampler2D mist:repeat_enable,filter_linear_mipmap;
uniform float running;
varying vec3 local_entry;
varying vec3 local_eye;
void vertex() {
	local_entry=VERTEX;
	local_eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
}
// Integrate a moving layer of river mist from the near face to the exit
// face of a 180 x 3 x 34 m volume. Stop at the opaque water and banks.
void fragment() {
	vec3 d=normalize(local_entry-local_eye);
	vec3 exit_d=(sign(d)*vec3(90.,1.5,17.)-local_entry)/(d+vec3(.000001));
	float step_length=min(exit_d.x,min(exit_d.y,exit_d.z))/12.;
	vec3 p=local_entry+d*step_length*.5;
	float transmittance=1.;
	vec3 lighting=vec3(0.);
	for(int i=0;i<12;i++){
		vec2 q=(p.xz+vec2(-running*.74,0.))*.048;
		float n=textureLod(mist,q+p.y*.095,1.).r*.72+textureLod(mist,q*2.7-p.y*.17+running*.015,1.).b*.28;
		float height=clamp(.5-p.y/3.,0.,1.);
		float density=.078*smoothstep(.22,.55,n)*height*height*smoothstep(-17.,-11.,p.z)*(1.-smoothstep(8.,17.,p.z));
		float opacity=1.-exp(-density*step_length);
		lighting+=transmittance*opacity*mix(vec3(.39,.46,.61),vec3(.9,.56,.42),smoothstep(.15,.83,d.x));
		transmittance*=1.-opacity;
		p+=d*step_length;
	}
	ALBEDO=lighting/max(.0001,1.-transmittance);
	ALPHA=clamp(1.-transmittance,0.,.66);
}