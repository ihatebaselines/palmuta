shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D flecks: repeat_enable, filter_linear_mipmap;
uniform float wind=0.;
varying vec3 world;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 q=vec2(world.x*.055 + world.z*.023,world.y*.31+world.z*.057);
	float f=texture(flecks,q+vec2(wind*.022,0.)).g;
	float r=texture(flecks,q*1.93-vec2(wind*.026,0.)).r;
	float edge=sin(3.141592*UV.x)*sin(3.141592*UV.y);
	float d=length(VERTEX);
	ALBEDO=vec3(.29,.48,.56);
	ALPHA=clamp((f+r)*.19,0.,.21)*edge*smoothstep(2.,6.,d)*(1.-smoothstep(16.,33.,d));
}
