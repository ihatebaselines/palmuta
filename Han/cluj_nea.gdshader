shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D grain_map:repeat_enable,filter_linear_mipmap;
varying vec3 point;
varying vec3 facing;
void vertex(){
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float r=textureLod(grain_map,point.xz*.87+point.y*.23,2.).r;
	VERTEX+=NORMAL*((r-.42)*.164);
	facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	float fine=texture(grain_map,point.xz*4.8+point.y*.21).r;
	float thick=smoothstep(-.4,.74,facing.y);
	vec3 snow=mix(vec3(.37,.46,.6),vec3(.87,.914,1.),thick);
	ALBEDO=snow*COLOR.rgb*(.82+.41*fine);
	ROUGHNESS=.79;
	// Thin patches transmit warm dawn light into the cooler shadow side.
	float back=pow(max(.0,dot(-facing,normalize(vec3(.96,.403,-1.)))),2.);
	EMISSION=vec3(.305,.14,.07)*back*exp(-2.2*thick)*(.8+.4*fine);
	SPECULAR=.18;
}