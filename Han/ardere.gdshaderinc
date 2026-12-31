float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p) {
	vec2 f=fract(p), a=floor(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),
	           mix(hash(a+vec2(0,1)),hash(a+vec2(1)),f.x),f.y);
}
float distance_to_ember(vec2 uv) {
	vec2 p=uv*vec2(6.,10.);
	float soot=.51*noise2(p)+.26*noise2(p*2.7)+.15*noise2(6.7*p)+.08*noise2(p*18.);
	return .84*uv.y+.16*(1.-uv.x)+.31*(soot-.5) - mix(-.16,1.16,consumed);
}
