shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never;
varying vec3 local;
void vertex(){local=VERTEX;}
float hash(vec2 p){vec3 q=fract(p.xyx*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float field(vec2 p){
 vec2 q=floor(p),u=fract(p);u*=u*(3.-2.*u);
 return mix(mix(hash(q),hash(q+vec2(1.,0.)),u.x),mix(hash(q+vec2(0.,1.)),hash(q+1.),u.x),u.y);
}
void fragment(){
 vec3 s=normalize(local);
 vec2 uv=vec2(atan(s.x,-s.z),asin(s.y));
 vec3 c=vec3(.016,.017,.068);
 float v=field(uv*5.)*.39+field(uv*10.)*.24+field(uv*23.)*.21+field(uv*49.)*.1+field(uv*96.)*.06;
 float neb=pow(v,2.)*exp(-abs(uv.y+.44*uv.x+.39*v)*4.7);
 c+=neb*mix(vec3(.25,.36,.95),vec3(.91,.22,.46),v);
 for(int j=0;j<3;j++){
  vec2 p=uv*(119.-float(j)*43.);
  vec2 f=floor(p);
  float h=hash(f);
  float d=length(fract(p)-vec2(.14+.72*hash(f+4.),.13+.74*hash(f+17.)));
  c+=mix(vec3(.5,.71,1.),vec3(1.,.89,.59),hash(f+8.))*smoothstep(.85,.99,h)*(.93+.07*sin(TIME*3.+f.x))*exp(-d*(10.+float(j)*5.));
 }
 ALBEDO=c;
}