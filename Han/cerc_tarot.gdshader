shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
uniform vec3 tint:source_color;
uniform float time;
uniform float spokes;
uniform float direction;
uniform float motif;
float line(float dist,float w){return 1.-smoothstep(w,w+.013,abs(dist));}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=atan(p.y,p.x+.00001)+direction*time*(.32+.24*motif);
	float wedge=fract(a*spokes/6.2831853+.5)-.5;
	float runes=abs(wedge)*.32+abs(r-.77);
	float trim=line(r-.69,.006)+line(r-.865,.004);
	float mark=line(runes-.068,.010)+.9*line(runes,.023);
	float pulse=line(r-.14-.83*clamp(time*1.9,0.,1.),.015)*(1.-smoothstep(.20,.56,time));
	float glow=exp(-19.*abs(r-.73));
	float shine=pow(max(0.,cos(3.*a+time*direction*4.)),12.);
	float field=trim*(.4+shine)+mark+glow*.42+pulse;
	ALBEDO=tint+vec3(1.,.94,.76)*(.34*mark+.56*shine);
	ALPHA=min(field,1.)*smoothstep(-.06,.08,time)*(1.-smoothstep(.46,1.08,time));
}
