shader_type canvas_item;
render_mode unshaded;
void fragment() {
 vec2 p=UV*vec2(1280.,720.);
 vec2 f=(p-vec2(10.,0.))/vec2(420.,331.);
 vec2 l=fract(f)-0.5;
 float d=length(l*vec2(1.48,1.0));
 vec3 amber=vec3(.39,.19,.075);
 if(floor(f.x)==1.) amber=f.y>1.?vec3(.43,.053,.019):vec3(.18,.22,.21);
 if(floor(f.x)==2.) amber=f.y>1.?vec3(.064,.16,.245):vec3(.1,.23,.145);
 vec3 c=vec3(.047,.031,.034)+amber*(1.-smoothstep(.085,.69,d));
 c+=.036*fract(52.982*fract(dot(floor(p),vec2(.06711,.005837))));
 c+=vec3(.18,.1,.049)*(1.-smoothstep(.001,.006,abs(d-.419)));
 c*=1.-.78*smoothstep(.22,.439,l.y);
 float line=abs(abs(l.y)-.493);
 if(p.y>663.)c=vec3(.058,.034,.033);
 else if(line<.0017||abs(l.x)>.4985)c=vec3(.43,.267,.119);
 else if(abs(abs(l.x)-.362)*1.25+abs(l.y-.405)<.017)c=vec3(.87,.285,.119);
 COLOR=vec4(c,1.);
}