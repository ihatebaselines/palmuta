shader_type spatial;
render_mode cull_back,depth_draw_never,shadows_disabled;
uniform vec3 tint: source_color;
uniform float clock;
uniform float height;
uniform float low;
uniform float tilt;
uniform float impulse;
varying vec3 local;
void vertex(){
	local=VERTEX;
	VERTEX+=NORMAL*height*.0012;
}
void fragment(){
	vec3 p=local/height;
	float h=p.y-low/height;
	if(h<.065 || h>.75) discard;
	float level=.43+(.034+.031*abs(impulse))*sin(p.x*11.+clock*6.)+.012*sin(p.z*18.-clock*4.);
	float d=level-(h-.41)*cos(tilt)-.41-p.x*(sin(tilt)+impulse*.22);
	float edge=1.-smoothstep(.0,.012,abs(d));
	float mask=smoothstep(.065,.13,h)*(1.-smoothstep(.68,.75,h));
	ALBEDO=tint;
	ALPHA=mask*(.115*smoothstep(-.012,.013,d)+.38*edge);
	ROUGHNESS=.12;
	EMISSION=tint*(.48+edge*.6);
}
