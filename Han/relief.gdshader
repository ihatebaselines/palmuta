shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D picture: source_color, filter_linear,repeat_disable;
uniform vec4 crop;
uniform vec4 pigment:source_color;
uniform float age;
uniform float direction;
void vertex(){
	vec3 ink=textureLod(picture,crop.xy+UV*crop.zw,0.).rgb;
	float depth=dot(ink,vec3(.32,.54,.14));
	float wave=sin(age*14.+UV.y*5.)*direction;
	float edge=1.-smoothstep(.31,.53,length((UV-vec2(.5,.46))*vec2(1.,.96)));
	float open=sin(3.14159*smoothstep(0.,.66,age));
	VERTEX.z+=open*edge*(35.+depth*11.+7.*wave);
	VERTEX.y+=edge*wave*open*9.;
	VERTEX.x+=UV.x*wave*open*4.;
}
void fragment(){
	vec4 ink=texture(picture,crop.xy+UV*crop.zw);
	float brightest=max(max(ink.r,ink.g),ink.b);
	float mask=length((UV-vec2(.5,.44))*vec2(1.05,1.14));
	float cut=smoothstep(.31,.52,mask)+smoothstep(.43,.66,age);
	float opacity=smoothstep(.008,.088,brightest-cut*.82)*smoothstep(.0,.11,age)*(1.-smoothstep(.43,.65,age));
	if(ink.a<.32 || mask>.51 || opacity<.01)discard;
	float foil=pow(max(0.,cos(UV.y*6.-age*22.+UV.x*direction*2.)),9.);
	ALBEDO=ink.rgb*(1.04+.21*foil)+pigment.rgb*(.047+.57*foil*brightest);
	ALPHA=opacity;
}
