shader_type sky;
void sky() {
	float y = clamp(EYEDIR.y,0.,1.);
	vec3 sun = normalize(vec3(-.2,.175,-1.));
	float d = distance(EYEDIR,sun);
	float haze = exp(-y*8.);
	vec3 blue = mix(vec3(.25,.36,.48),vec3(.033,.095,.16),smoothstep(.0,.85,y));
	vec3 dawn = mix(blue,vec3(.98,.54,.29),haze);
	dawn += vec3(1.,.49,.18)*(.42*exp(-d*6.)+.9*(1.-smoothstep(.030,.033,d)));
	COLOR = dawn;
}
