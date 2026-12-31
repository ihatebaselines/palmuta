shader_type spatial;
render_mode blend_add, unshaded, shadows_disabled, cull_disabled, depth_draw_never, fog_disabled;

uniform float motion = 1.;
varying float gain;

void vertex() {
	vec3 pos=MODEL_MATRIX[3].xyz;
	float span=length(MODEL_MATRIX[0].xyz);
	float phase=dot(pos,vec3(3.43,4.7,2.34));
	float dist=distance(CAMERA_POSITION_WORLD,pos);
	// The lamp's glass is opaque. Place the veil just in front of it and
	// retain depth testing for the wall, floor and props between us and it.
	vec4 center=VIEW_MATRIX*vec4(pos,1.);
	center.xyz-=normalize(center.xyz)*min(.11,span*.091);
	center.xy+=VERTEX.xy*span;
	POSITION=PROJECTION_MATRIX*center;
	gain=(.96+motion*(.055*sin(TIME*9.+phase)+.045*sin(TIME*13.-phase)))*smoothstep(.09,.32,dist)*(1.-smoothstep(11.,19.,dist));
}

void fragment() {
	vec2 offset=UV*2.-1.;
	float r=dot(offset,offset);
	float glow=.18*exp(-5.4*r)+.26*exp(-27.*r)+.29*exp(-145.*r);
	ALBEDO=vec3(1.,.51,.155);
	ALPHA=gain*glow*(1.-smoothstep(.60,1.,r));
}
