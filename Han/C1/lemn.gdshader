shader_type spatial;
uniform int surface=0;
varying vec3 p;
void vertex(){p=VERTEX;}
float hash(vec2 v){vec3 a=fract(vec3(v.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
void fragment(){
 vec2 a=p.xz;
 float fleck=hash(floor(a*393.));
 if(surface==0){
   float grain=smoothstep(.86,1.,fleck)*(1.-smoothstep(.002,.012,length(fwidth(a))));
   float light=.92+.05*sin(a.x*2.7+a.y*.16)+.035*hash(floor(a*87.));
   float seam=smoothstep(.496,.5,abs(fract(a.y*.5)-.5));
   float border=smoothstep(3.55,4.35,abs(a.x))+smoothstep(5.2,6.2,abs(a.y));
   ALBEDO=vec3(.72,.67,.53)*(light-.33*grain-.075*seam-.20*border);
   ROUGHNESS=.48+.16*fleck;
 }else{
   float band=a.y*680.+2.6*sin(a.x*9.+a.y*6.)+.37*sin(215.*a.y);
   float grain=.032*sin(band)+.059*sin(band*.16)+.026*sin(2.4*band);
   ALBEDO=vec3(.68,.405,.20)*(.92+grain+.05*fleck);
   ROUGHNESS=.37+.12*fleck;
 }
}