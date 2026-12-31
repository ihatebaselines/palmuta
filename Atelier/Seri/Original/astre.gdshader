shader_type spatial;
render_mode unshaded;
uniform int planet=0;
varying vec3 local;
void vertex(){local=VERTEX;}
float hash(vec3 p){
 p=fract(p*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);
}
float noise(vec3 p){
 vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 vec3 x=vec3(1.,0.,0.),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),
 mix(mix(hash(i+z),hash(i+z+x),f.x),mix(hash(i+z+y),hash(i+x+y+z),f.x),f.y),f.z);
}
float ridges(vec3 p){
 return noise(p)*.49+noise(p*2.15)*.25+noise(p*4.32)*.14+noise(p*9.3)*.07+noise(p*18.)*.05;
}
void fragment(){
 vec3 n=normalize(local);
 float f=ridges(n*4.7);
 float a=ridges(n*23.);
 float sun=smoothstep(-.2,.9,dot(NORMAL,normalize(vec3(-.84,.57,.45))));
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 vec3 tint;
 vec3 air=vec3(.08,.14,.32);
 if(planet==0){
  float m=smoothstep(.34,.52,f)*.36+.2+.46*a;
  for(int j=0;j<3;j++){
   vec3 grid=n*(5.+float(j)*6.);
   float d=length(fract(grid)-.5);
   float radius=.12+.22*hash(floor(grid));
   m+=.18*(1.-smoothstep(.0,.046,abs(d-radius)))-.15*(1.-smoothstep(radius-.054,radius,d));
  }
  tint=vec3(.89,.88,1.)*m;
 }else if(planet==1){
   vec3 ocean=mix(vec3(.019,.085,.29),vec3(.015,.43,.72),f);
   vec3 earth=mix(vec3(.081,.29,.21),vec3(.78,.57,.38),smoothstep(.36,.65,a));
   tint=mix(ocean,earth,smoothstep(.507,.534,f));
   float cloud=ridges(n*9.+f*4.+vec3(TIME*.02,0.,0.));
   tint=mix(tint,vec3(.91,.97,1.),smoothstep(.49,.69,cloud)+.2*smoothstep(.68,.81,abs(n.y)));
   air=vec3(.21,.56,1.);
 }else{
   float b=n.y+a*.05;
   tint=mix(vec3(.66,.27,.12),vec3(.98,.85,.67),.4+.22*sin(b*37.)+.11*sin(b*111.)+.18*a);
   air=vec3(.48,.15,.13);
 }
 ALBEDO=tint*(sun*.96+.085)+air*(rim+.067);
}