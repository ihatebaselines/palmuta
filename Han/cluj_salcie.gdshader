shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float running;
varying float seed;
void vertex(){
	seed=MODEL_MATRIX[3].x*31.7;
	float s=sin(running*1.62+seed+UV.y*.77);
	VERTEX.x+=(.13*s+.07*cos(13.*UV.y+seed))*UV.y;
	VERTEX.z+=.21*s*UV.y;
}
void fragment(){
	float y=UV.y;
	float strand=UV.x-.5-(sin(y*14.+seed)*.052+sin(y*6.+seed)*.114)*y;
	float twig=1.-smoothstep(.008,.021,abs(strand));
	float row=y*14.+seed*.3+.41*sin(32.*y+seed);
	float a=abs(strand);
	vec2 leaf=vec2((a-.179)*6.11,(fract(row-.5*sign(strand)-2.4*a)-.5)*5.8);
	float cut=1.-smoothstep(.77,1.,dot(leaf,leaf));
	float sparkle=fract(sin(floor(row)*45.61+seed)*176.87);
	float shape=max(twig,cut*step(.41,sparkle));
	float light=.27+.7*sparkle+.2*a;
	ALBEDO=mix(vec3(.043,.062,.091),vec3(.31,.203,.106),light*.61);
	ALPHA=shape*(1.-smoothstep(.88,1.,y));
	ALPHA_SCISSOR_THRESHOLD=.47;
}