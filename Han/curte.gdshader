shader_type sky;

// A cold, still sky above the open courtyard. No animated noise or reflections.
void sky() {
	vec3 d=EYEDIR;
	vec3 horizon=vec3(.039,.071,.139);
	vec3 zenith=vec3(.004,.009,.038);
	vec3 night=mix(horizon,zenith,smoothstep(.03,.94,d.y));
	vec2 uv=d.xz/(1.+max(0.,d.y))*135.;
	vec2 id=floor(uv);
	vec3 p=fract(vec3(id.xyx)*vec3(.1031,.103,.0973));
	p+=dot(p,p.yzx+33.33);
	vec3 random=fract((p.xxy+p.yxx)*p.zyx);
	float dist=length(fract(uv)-(.16+.68*random.xy));
	night+=vec3(.45,.65,1.)*smoothstep(.95,1.,random.z)*(1.-smoothstep(.006,.154,dist))*smoothstep(.05,.4,d.y);
	float r=length(d-normalize(vec3(-1.,.78,.008)));
	night+=vec3(.17,.31,.53)*(.28*exp(-r*6.)+.41*exp(-r*27.));
	night+=vec3(.86,.95,1.)*(1.-smoothstep(.032,.035,r));
	COLOR=night;
}
