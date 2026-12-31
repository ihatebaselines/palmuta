shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D reflection: filter_linear, repeat_disable;
uniform sampler2D field: filter_linear, repeat_disable;
uniform sampler2D noise_map: filter_linear_mipmap,repeat_enable;
uniform float running;
uniform bool detailed;
varying vec2 world;
vec3 swell(vec2 p,float tick) {
	float k=mod(tick,64.);
	vec2 block=vec2(mod(k,8.),floor(k/8.));
	return textureLod(field,(block+(fract(p)*127.+.5)/128.)*.125,0.).xyz;
}
void vertex(){
	world=VERTEX.xz+vec2(0.,-20.);
	if(detailed){
		float k=running*9.24;
		vec2 uv=(world-vec2(.5*running,.06*running))*vec2(.087,.15);
		float h=mix(swell(uv,floor(k)).r,swell(uv,floor(k)+1.).r,fract(k));
		VERTEX.y+=.11*h+.012*sin(world.y*3.+running*1.2+sin(world.x*3.));
	}
}
void fragment(){
	float t=running*.77;
	float clock=t*12.;
	vec2 uv=(world-vec2(.65*t,.08*t))*vec2(.087,.15);
	vec2 wave=mix(swell(uv,floor(clock)),swell(uv,floor(clock)+1.),fract(clock)).yz;
	vec2 curl=texture(noise_map,uv*.77+vec2(.04*t,.12)).rg-.5;
	vec2 ripple=texture(noise_map,uv*vec2(1.7,3.8)-vec2(.21*t,.017*t)+.06*curl).rg-.5;
	vec2 slope=.37*wave+.29*curl+.17*ripple;
	float near_bank=1.-smoothstep(1.,13.,length(world));
	float rough=.5+near_bank*.51;
	vec2 screen=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
	vec2 q=screen+rough*vec2(.17,.43)*slope;
	vec3 mirrored=texture(reflection,q).rgb*.64;
	mirrored+=texture(reflection,q+.007*slope.yx+vec2(.0,.004)).rgb*.18;
	mirrored+=texture(reflection,q-vec2(.0,.004)).rgb*.18;
	float fresnel=pow(1.-clamp(dot(VIEW, (VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz),0.,1.),2.);
	vec3 deep=vec3(.039,.147,.194)+vec3(.045,.079,.062)*curl.x;
	vec3 water=mix(deep,mirrored*vec3(.82,.92,1.),.31+.52*fresnel);
	float sheen=pow(max(0.,1.-abs(world.x/(.1-world.y)-.96+slope.x*2.7)*3.1),4.);
	water+=vec3(1.,.51,.17)*sheen*(.12+smoothstep(.01,.105,slope.y));
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(-slope.x,1.,-slope.y));
	ALBEDO=water+.1*vec3(.66,.84,1.)*smoothstep(.06,.18,slope.x+slope.y);
}