shader_type sky;
uniform sampler2D noise_map:repeat_enable,filter_linear_mipmap;
void sky(){
	vec3 ray=EYEDIR;
	float elevation=max(.0,ray.y);
	vec3 sun=normalize(vec3(.96,.403,-1.));
	float d=length(ray-sun);
	float haze=exp(-d*2.7);
	vec3 c=mix(vec3(.98,.61,.44),vec3(.51,.42,.55),smoothstep(.04,.31,elevation));
	c=mix(c,vec3(.075,.193,.36),smoothstep(.18,.73,elevation));
	c+=vec3(.44,.237,.081)*haze;
	vec2 uv=ray.xz*(.09/(.15+elevation));
	uv.y*=2.;
	float w=texture(noise_map,uv).r;
	w+=.46*texture(noise_map,uv*2.8+vec2(.33,.0)).g;
	w+=.19*texture(noise_map,uv*6.6).r;
	float cloud=smoothstep(.31,.77,w)*smoothstep(.03,.26,elevation);
	vec3 cloud_color=mix(vec3(.36,.306,.451),vec3(1.,.61,.39),haze);
	c=mix(c,cloud_color,.75*cloud);
	c+=vec3(1.,.55,.181)*exp(-17.*d)+vec3(2.,2.,1.5)*(1.-smoothstep(.022,.025,d));
	COLOR=c;
}