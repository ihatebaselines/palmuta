shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D back_art: source_color, filter_linear_mipmap;
varying float shade;
void vertex(){
	float curl=INSTANCE_CUSTOM.x;
	float edge=abs(UV.x-.5)*2.;
	VERTEX.z+=curl*edge*edge*18.;
	VERTEX.x*=1.-abs(curl)*.08;
	shade=INSTANCE_CUSTOM.y*(1.-edge*.21*abs(curl));
}
void fragment(){
	vec3 ink=texture(back_art,UV).rgb;
	float margin=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	ALBEDO=mix(vec3(.86,.64,.27),ink,smoothstep(.005,.017,margin))*shade;
}
