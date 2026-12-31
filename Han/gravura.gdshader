shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ink : source_color, filter_linear_mipmap_anisotropic;
uniform int bottle;
uniform float time;
uniform float metal;
uniform float rough;

float rand(vec2 v) { return fract(sin(dot(v,vec2(12.37,63.3)))*1562.48); }
void fragment(){
	vec2 p=UV*vec2(1536.,1024.);
	float a=smoothstep(.0,.42,time)*(1.-smoothstep(1.86,2.49,time));
	vec3 light=vec3(0.);
	if(bottle==24){
		light+=vec3(.23,.29,.43)*a*(1.-smoothstep(41.,63.,length(p-vec2(663.,213.))))*(1.-smoothstep(212.,246.,p.y));
		vec2 f=p/26.+vec2(sin(time*3.+floor(p.x/26.))*.14,-time*2.6);
		float snow=(1.-smoothstep(.019,.085,length(fract(f)-vec2(.23+.52*rand(floor(f)),.5))));
		light+=snow*a*vec3(.8,.92,1.)*(1.-smoothstep(95.,155.,distance(p,vec2(624.,284.))));
	} else if(bottle==25){
		light+=a*vec3(1.,.36,.018)*(1.-smoothstep(18.,63.,distance(p,vec2(970.,285.-55.*smoothstep(.0,1.3,time)))));
	} else if(bottle==27){
		vec2 d=(p-vec2(233.,739.))/vec2(1.,.48);
		float swirl=1.-smoothstep(22.,135.,length(d));
		float r=a*swirl*(1.+time*3.);
		p=vec2(233.,739.)+vec2(1.,.48)*mat2(vec2(cos(r),sin(r)),vec2(-sin(r),cos(r)))*d;
		light+=vec3(.65,.12,.95)*swirl*a;
	} else if(bottle==28){
		float palm=(1.-smoothstep(18.,77.,length(p-vec2(641.,738.))));
		p.x+=sin(time*6.+p.y*.029)*6.*palm*a;
		float sea=smoothstep(808.,818.,p.y)*(1.-smoothstep(844.,868.,p.y));
		p.y+=sea*a*3.*sin(time*9.+p.x*.06+p.y*.27);
		float sun=1.-smoothstep(22.,53.,distance(p,vec2(563.,782.)));
		p.y+=sun*a*(17.-30.*smoothstep(.2,2.,time));
		light+=a*vec3(1.,.34,.04)*(sun*.65+sea*.28*max(0.,cos(p.y*.64+time*8.)));
	} else if(bottle==29){
		light+=a*vec3(.43,.06,.12)*(1.-smoothstep(33.,85.,distance(p,vec2(904.,705.))));
	}
	vec3 pigment=texture(ink,p/vec2(1536.,1024.)).rgb;
	ALBEDO=pigment;
	ROUGHNESS=rough;
	METALLIC=metal;
	EMISSION=light+pigment*.26;
}
