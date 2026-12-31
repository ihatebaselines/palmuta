shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_add;
uniform float seconds;
uniform float power;
uniform float consumed;
#include "res://Han/ardere.gdshaderinc"

// The glow is a second pass over the very same curled mesh. The root
// stays glued to the ash line even as the corners fold up.
void vertex(){
	float h=max(0.,mix(-.16,1.16,consumed)-.84*UV.y-.16*(1.-UV.x));
	VERTEX.y+=.001+.044*smoothstep(-.05,.26,h);
	VERTEX.x+=.004*sin(58.*UV.x+seconds*12.)*smoothstep(.0,.11,h);
}
void fragment(){
	float h=-distance_to_ember(UV);
	if(h<-.062 || h>.32) discard;
	float t=seconds*3.;
	vec2 at=UV*vec2(13.,6.)+vec2(.15*t,t*2.);
	float bend=noise2(at*.76);
	at.x+=bend*1.6;
	float f=.58*noise2(at)+.32*noise2(at*2.3)+.10*noise2(at*5.);
	float trail=smoothstep(-.02,.022,h)*(1.-smoothstep(.021,.34,h));
	float billow=smoothstep(.22,.65,f-.94*h+.10*bend);
	float core=exp(-38.*abs(h));
	float aura=exp(-19.*abs(h));
	float tip=smoothstep(.0,.034,min(UV.x,1.-UV.x))*smoothstep(.0,.08,UV.y);
	ALBEDO=mix(vec3(1.,.092,.007),vec3(1.,.78,.17),core*.83+.24*billow);
	ALPHA=power*min(1.,core*.72+aura*.25+trail*billow*tip*1.75);
}
