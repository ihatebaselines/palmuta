shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
float hash(vec2 p) {
	vec3 z=fract(p.xyx*vec3(.1031,.11369,.13787));
	z+=dot(z,z.yzx+19.19);
	return fract((z.x+z.y)*z.z);
}
float noise(vec2 p){
	vec2 n=floor(p);
	vec2 s=fract(p);
	s=s*s*(3.-2.*s);
	return mix(mix(hash(n),hash(n+vec2(1.,0.)),s.x),mix(hash(n+vec2(0.,1.)),hash(n+vec2(1.)),s.x),s.y);
}
void fragment(){
	float age=TIME+MODEL_MATRIX[3].z*6.2;
	float h=1.-UV.y;
	float x=UV.x*2.-1.;
	vec2 p=vec2(4.*x,4.*h-3.1*age);
	p.x+=noise(vec2(x*2.,p.y*.6))*.95+sin(h*8.0-age*1.7+x*3.)*.28;
	float f=noise(p)*.54+noise(p*2.091)*.31+noise(p*4.18)*.15;
	float body=.34+f*.79-pow(h,.80)-pow(abs(x),2.)*.38;
	float envelope=smoothstep(.0,.11,h)*(1.-smoothstep(.59,.98,abs(x)))*(1.-smoothstep(.72,.975,h));
	vec3 col=mix(vec3(1.,.049,.005),vec3(1.,.474,.031),smoothstep(.01,.46,body));
	col=mix(col,vec3(1.,.93,.48),smoothstep(.29,.72,body));
	vec2 dust=vec2(x*17.+sin(h*10.+age*3.),h*9.-age*5.);
	float sparks=(1.-smoothstep(.019,.098,length(fract(dust)-.5)))*step(.89,hash(floor(dust)));
	ALBEDO=col*2.06+vec3(2.,.36,.009)*sparks;
	ALPHA=envelope*(smoothstep(-.075,.23,body)*.79+sparks);
}