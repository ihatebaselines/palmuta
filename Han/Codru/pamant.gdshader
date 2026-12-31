shader_type spatial;
render_mode cull_disabled;
uniform sampler2D leaves : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D dirt : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D veins : hint_normal, repeat_enable, filter_linear_mipmap;
varying vec3 pos;
void vertex() { pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec2 p=pos.xz;
	vec3 cover=texture(leaves,p*.31).rgb;
	vec3 track=texture(dirt,p*.42).rgb;
	float rough=texture(dirt,p*.088).r;
	float lane=1.-smoothstep(.73,1.99,COLOR.r*5.+rough*.75);
	float wet=smoothstep(.15,.43,rough);
	ALBEDO=mix(cover*vec3(.75,.85,.77),track*vec3(1.47,1.44,1.34)+vec3(.065,.067,.067),lane)*(.79+rough*.5);
	NORMAL_MAP=texture(veins,p*.31).rgb;
	NORMAL_MAP_DEPTH=.73;
	ROUGHNESS=mix(.92,.44,wet);
	SPECULAR=.26;
}
