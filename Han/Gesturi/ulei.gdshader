shader_type spatial;
render_mode cull_disabled;
uniform sampler2D canvas : source_color, filter_linear_mipmap;
uniform vec4 pupils;
uniform float span;
uniform vec2 glance;
uniform float waking;

void fragment() {
	vec2 pixel=UV*vec2(textureSize(canvas,0));
	vec2 a=pixel-pupils.xy, b=pixel-pupils.zw;
	vec2 eye=dot(a,a)<dot(b,b)?a:b;
	vec2 q=eye/span;
	float mask=1.-smoothstep(.48,1.,length(q*vec2(1.,1.65)));
	vec2 iris=q-glance*vec2(.52,.23);
	vec3 paint=texture(canvas,UV-waking*mask*glance*span*vec2(.51,.21)/vec2(textureSize(canvas,0))).rgb;
	float lens=length(iris);
	float gold=(1.-smoothstep(.31,.44,lens))*smoothstep(.135,.255,lens);
	float shine=1.-smoothstep(.06,.18,length(iris-vec2(-.105,-.145)));
	ALBEDO=paint*(1.-waking*.68*(1.-smoothstep(.16,.29,lens)));
	EMISSION=waking*mask*(gold*vec3(.39,.152,.036)+shine*vec3(1.,.79,.39));
	ROUGHNESS=.87;
}