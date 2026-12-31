shader_type spatial;
render_mode unshaded;
uniform vec3 pigment : source_color;
void fragment() {
	vec3 n=normalize(NORMAL);
	float edge=pow(1.-clamp(dot(n,VIEW),0.,1.),2.);
	float light=clamp(dot(n,normalize(vec3(-.6,.7,.62))),0.,1.);
	float shine=pow(max(0.,dot(n,normalize(vec3(-.31,.32,.88)))),18.);
	vec3 base=pigment*(.39+light*.83);
	ALBEDO=base+vec3(1.,.51,.115)*edge*.85+vec3(1.,.93,.7)*shine*.56;
}
