shader_type spatial;
uniform int kind;
uniform sampler2D stone_map : source_color, repeat_enable,filter_linear_mipmap;
uniform sampler2D normal_map : repeat_enable,filter_linear_mipmap;
varying vec3 point;
varying vec3 facing;
void vertex() {
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	if(kind==0) {
		float offset=textureLod(normal_map,point.xy*.21,2.).r-.48;
		VERTEX+=NORMAL*(offset*.021);
	}
}
void fragment(){
	vec3 weights=pow(abs(facing),vec3(4.));
	weights/=max(dot(weights,vec3(1.)),.001);
	vec3 p=point*(kind==0?.23:.39);
	vec3 c=texture(stone_map,p.zy).rgb*weights.x+texture(stone_map,p.xz).rgb*weights.y+texture(stone_map,p.xy).rgb*weights.z;
	vec2 texcoord=weights.x>.5?p.zy:(weights.y>.5?p.xz:p.xy);
	vec3 n=texture(normal_map,texcoord).rgb;
	float base=kind==0?.24:.45;
	ALBEDO=COLOR.rgb*(vec3(base)+c*.89);
	NORMAL_MAP=n;
	NORMAL_MAP_DEPTH=kind==0?.76:.33;
	ROUGHNESS=.74+.25*(n.x-.5);
	if(kind==0){
		float waterline=1.-smoothstep(.24,1.08,point.y+.37*n.x);
		ALBEDO=mix(ALBEDO,ALBEDO*vec3(.46,.51,.5),waterline);
		ROUGHNESS-=.34*waterline;
	}
	if(kind==2){
		float fresnel=pow(1.-abs(dot(NORMAL,VIEW)),3.);
		ALBEDO=mix(vec3(.043,.066,.131),vec3(.79,.43,.26),.11+fresnel*.87+.34*smoothstep(.5,.82,facing.x));
		ROUGHNESS=.13;
		METALLIC=.37;
	}
}