shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D picture: source_color, filter_linear,repeat_disable;
uniform vec4 crop;
uniform float consumed;
uniform float lift;
uniform float seconds;
uniform bool gilded;
#include "res://Han/ardere.gdshaderinc"
void vertex(){
	float fold=smoothstep(.0,.4,consumed);
	float edge=1.-UV.y;
	float pop=1.-smoothstep(.17,.48,length(UV-vec2(.5,.41)));
	float stamp=textureLod(picture,crop.xy+UV*crop.zw,0.).g;
	VERTEX.z+=lift*pop*(27.+stamp*15.)+fold*(edge*edge*28.+sin(UV.x*6.)*7.);
	VERTEX.y-=fold*edge*edge*19.;
	VERTEX.x*=1.+.38*lift*pop;
}
void fragment(){
	vec4 ink=texture(picture,crop.xy+UV*crop.zw);
	float fire=distance_to_ember(UV);
	if(ink.a<.32 || fire<.0)discard;
	float margin=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	float charred=1.-smoothstep(.025,.123,fire);
	float flame=(1.-smoothstep(.008,.064,fire))*(.66+.34*noise2(vec2(UV.x*16.,seconds*20.)));
	vec3 edge=gilded && margin<.017 ? vec3(1.,.62,.12):ink.rgb;
	ALBEDO=mix(edge,vec3(.04,.019,.012)*noise2(UV*86.),charred)+vec3(2.4,.36,.025)*flame+vec3(1.,.91,.54)*(1.-smoothstep(.0,.024,fire));
}
