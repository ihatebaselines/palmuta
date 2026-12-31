shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float running=0.;
uniform sampler2D ripples:repeat_enable,filter_linear_mipmap;
uniform sampler2D grain_map:repeat_enable,filter_linear_mipmap;
varying vec3 world;
void vertex(){
	world=VERTEX;
	VERTEX.y+=.043*sin(3.2*world.x-running*4.+sin(world.z*4.))+.03*cos(7.*world.z+running*3.-world.x*4.);
}
void fragment(){
	vec2 stream=world.xz*vec2(.115,.36);
	float t=running*.146;
	vec3 a=texture(ripples,stream-vec2(t,.04*sin(t))).rgb*2.-1.;
	vec3 b=texture(ripples,stream*vec2(2.7,1.9)-vec2(t*2.35,t*.12)+a.xy*.029).rgb*2.-1.;
	vec2 n=a.xy+b.yx*.61;
	float flicker=sin(world.z*9.+n.y*6.-running*2.1)*.067;
	vec3 up=normalize(vec3(n.x*.57,.76,n.y*.69+flicker));
	float rim=pow(1.-clamp(dot(up,VIEW*mat3(VIEW_MATRIX)),0.,1.),3.);
	float eddy=texture(grain_map,stream*vec2(.71,.95)-vec2(t*.67,.0)+n*.06).r;
	float foam=smoothstep(.39,.55,eddy+abs(n.y)*.19+smoothstep(5.,6.5,abs(world.z))*.29);
	float gloss=smoothstep(.48,.92,n.x*.42+n.y+eddy*.5);
	vec3 water=mix(vec3(.016,.09,.122),vec3(.118,.35,.415),rim*.96+eddy*.41);
	ALBEDO=mix(water,vec3(.53,.78,.85),foam*.68+gloss*.43);
}
