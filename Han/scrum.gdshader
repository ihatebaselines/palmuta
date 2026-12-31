shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D picture : source_color, filter_linear, repeat_disable;
uniform float consumed = 0.0;
uniform float seconds = 0.0;
#include "res://Han/ardere.gdshaderinc"
void fragment() {
	vec4 ink=texture(picture,UV);
	if(ink.a < .44) discard;
	vec2 p=UV*vec2(6.,10.);
	float soot=noise2(p*18.);
	float distance_to_fire=distance_to_ember(UV);
	if(distance_to_fire<0.) discard;
	float charred=1.-smoothstep(.028,.115,distance_to_fire);
	float ember=1.-smoothstep(.009,.049,distance_to_fire);
	float core=1.-smoothstep(.0,.015,distance_to_fire);
	float flicker=.65+.35*noise2(vec2(p.x*3.,seconds*16.));
	vec3 coal=vec3(.05,.016,.009)*soot;
	ALBEDO=mix(ink.rgb,coal,charred)+vec3(2.,.28,.01)*ember*flicker+vec3(1.,.98,.25)*core;
}