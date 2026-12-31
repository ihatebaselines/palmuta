shader_type sky;
uniform float fulger = 0.0;
float hash(vec2 p) { return fract(sin(dot(mod(p,256.0), vec2(41.173, 73.118)))*19378.237); }
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void sky(){
 vec3 d=EYEDIR;
 vec2 p=d.xz/(max(d.y,0.)+.135)*1.5+vec2(.012,0.)*TIME;
 float n=.5*noise(p)+.25*noise(2.12*p)+.14*noise(4.4*p)+.065*noise(9.*p)+.032*noise(17.*p);
 float a=length(d-normalize(vec3(.33,.344,-1)));
 float halo=exp(-6.*a);
 vec3 c=mix(vec3(.046,.103,.155),vec3(.002,.006,.028),smoothstep(.0,.48,d.y));
 c+=halo*vec3(.127,.263,.36);
 vec3 m=vec3(.87,.914,.78)*2.1*(1.-smoothstep(.051,.052,a))*(.75+.25*noise(d.xy*162.));
 float clouds=smoothstep(.33,.68,n);
 vec3 storm=vec3(.008,.015,.045)+vec3(.036,.073,.12)*halo;
 COLOR=mix(c+m,storm,clouds*.94)+fulger*(1.-n)*.44;
}