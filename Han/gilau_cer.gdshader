shader_type sky;

uniform sampler2D clouds:repeat_enable;
uniform sampler2D forest;

uniform float fulger;
#define flash fulger
float vapor(vec3 p){
 float r=texture(clouds,p.xy+p.z*vec2(.31,-.42)).x;
 r+=.46*texture(clouds,p.xy*2.85+p.z*vec2(-.49,.28)).x;
 r+=.195*texture(clouds,p.yx*6.4+p.z*.69).x;
 return smoothstep(.39,.73,r);
}
void sky(){
 vec3 d=EYEDIR;
 if(AT_CUBEMAP_PASS){
  vec3 env=texture(forest,SKY_COORDS).rgb;
  COLOR=vec3(.11,.21,.4)*min(env,vec3(3.2))+vec3(.026,.058,.091);
 }else{
  
  vec3 c=mix(vec3(.077,.132,.21),vec3(.002,.006,.028),smoothstep(.0,.48,d.y));
  float a=length(d-normalize(vec3(.33,.344,-1.)));
  c+=exp(-6.*a)*vec3(.12,.24,.34)+vec3(1.35)*(1.-smoothstep(.05,.052,a));
  float mask=smoothstep(.015,.16,d.y);
  if(mask>.001){
   float base=.19/(.07+max(.0,d.y));
   float tr=1.;
   vec3 tint=vec3(.0);
   for(int i=0;i<11;i++){
    float q=float(i)/10.;
    vec3 p=d.xzy*base*(1.+q*.85)+vec3(.007*TIME,.003*TIME,0.);
    float a=.185*vapor(p)*sin(3.14*q);
    tint+=tr*a*(.12+q*.5+flash*1.6)*vec3(.25,.43,.75);
    tr*=1.-a;
   }
   c=mix(c,c*tr+tint,mask);
  }
  COLOR=c*(1.+flash*1.95);
 }
}
