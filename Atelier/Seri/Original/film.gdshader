shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scena: hint_screen_texture,repeat_disable,filter_linear_mipmap;
uniform float ploaie=0.;
uniform float vant=0.;
uniform float ameteala=0.;
uniform float val=0.;
uniform float stil=0.;
uniform vec2 ecouri=vec2(-1.);
uniform float bezna=0.;
uniform float vinieta=0.1;
uniform float ceata=0.;
float rnd(vec2 x){return fract(sin(dot(mod(x, 512.),vec2(61.7,13.3)))*15345.53);}
float fulgi(vec2 uv, float k){
 vec2 at=uv*vec2(16.,9.)*k;
 at.y-=TIME*(1.+.21*k);
 at.x+=.45*sin(uv.y*3.+TIME*.9)+.166*vant-TIME*.44;
 vec2 j=floor(at);
 float a=rnd(j);
 vec2 f=fract(at)-vec2(.26+.43*a+.14*sin(TIME*1.3+47.*a),.22+.56*rnd(j+1.));
 float size=.009+.041*a*a;
 return (1.-smoothstep(.28*size,size,length(f)))*smoothstep(.42,.91,a);
}
// Coordinates are in screen heights. Keep the table in focus, let the edges drift.
float noise2(vec2 xy){
 vec2 a=floor(xy),f=fract(xy);
 f=f*f*(3.-2.*f);
 return mix(mix(rnd(a),rnd(a+vec2(1.,0.)),f.x),mix(rnd(a+vec2(0.,1.)),rnd(a+1.),f.x),f.y);
}
float mist(vec2 q){
 mat2 spin=mat2(vec2(1.7,-1.2),vec2(1.2,1.7));
 float n=.55*noise2(q);
 q=spin*q+4.1;
 n+=.29*noise2(q);
 return n+.16*noise2(spin*q);
}
vec2 rotate2(vec2 v,float a){
 return cos(a)*v+sin(a)*vec2(-v.y,v.x);
}
vec2 mirror_uv(vec2 uv){
 return 1.-abs(mod(uv,2.)-1.);
}
// The two nearest seeds give each shard a stable tilt and a fine bevel.
vec3 ice(vec2 q){
 vec2 f=fract(q),cell=floor(q),normal=vec2(0.);
 float first=10.,second=10.;
 for(int i=-1;i<=1;i++){
  for(int j=-1;j<=1;j++){
   vec2 ij=vec2(float(i),float(j)),k=cell+ij;
   vec2 seed=vec2(rnd(k),rnd(k+27.1))-.5;
   vec2 d=ij+.5+seed*.83-f;
   float t=dot(d,d);
   if(t<first){second=first;first=t;normal=seed;}
   else second=min(second,t);
  }
 }
 return vec3(normal,sqrt(second)-sqrt(first));
}
float sparks(vec2 q,float speed){
 q.y+=TIME*speed;
 q.x+=.22*sin(TIME*1.35+q.y*1.56);
 float j=rnd(floor(q));
 vec2 d=fract(q)-.21-.58*vec2(j,rnd(floor(q)+71.));
 float glow=1.-smoothstep(.0,.088+.043*j,length(d));
 float ray=max(0.,1.-abs(d.x*d.y)*920.)*(1.-smoothstep(.014,.22,length(d)));
 return (glow*glow+ray*.7)*smoothstep(.45,1.,j)*(.6+.4*sin(TIME*2.7+j*31.));
}
void lens(float id,float weight,vec2 q,float r,float edge,float amt,
          inout vec2 bend,inout vec2 echo,inout vec3 light,inout vec3 transmission){
 float time=TIME;
 float a=atan(q.y,q.x+.00001);
 float w=weight*amt;
 float rim=edge*w;
 vec2 radial=q/max(.001,r);
 vec2 orth=vec2(-q.y,q.x);
 if(id<.5){
  // Concentric waves bounce off the rim of the glass.
  vec2 p=q+vec2(.11*cos(time*.84),.19+.047*sin(time*.89));
  float d=length(p);
  float x=d*29.-time*3.4+sin(7.*p.x+time);
  float y=length(q-vec2(.39,.21))*22.-time*2.46;
  float caustic=.5+.3*cos(x)+.2*cos(y);
  bend+=w*(.27+.73*edge)*(.021*sin(x)*p/max(.07,d)+.012*cos(y)*radial);
  echo+=w*.014*orth*sin(y);
  light+=rim*vec3(.39,.86,1.)*(.032+.40*pow(caustic,9.));
  transmission*=1.-rim*vec3(.42,.09,.04);
 }else if(id<1.5){
  vec3 facet=ice(q*vec2(6.5,5.)+.25*vec2(sin(time*.5),cos(time*.72))+.023*sin(q.yx*59.));
  float fringe=smoothstep(.22,.74,r+.04*sin(a*7.+time));
  float line=1.-smoothstep(.0,.024,facet.z);
  float frost=mist(q*13.+time*.13);
  bend+=w*fringe*facet.xy*(.10+.021*cos(time*1.44));
  echo+=w*fringe*vec2(.02,.016);
  transmission*=1.-w*fringe*vec3(.53,.19,.09);
  light+=w*fringe*vec3(.61,.86,1.)*(line*(.27+.36*frost)+.26*frost*frost+.12*(facet.x+.5));
 }else if(id<2.5){
  float twist=(.24+.15*sin(time*1.5))*edge;
  float x=a*3.+r*13.-time*2.2+sin(8.*r-time*.9);
  float curl=.5+.5*sin(x);
  bend+=w*(rotate2(q,twist+.083*sin(time*1.76+r*7.))-q-.047*q*sin(x));
  echo+=w*orth*(.089+.051*cos(x));
  vec3 hue=mix(vec3(.23,.31,1.),vec3(1.,.092,.205),curl);
  transmission*=1.-rim*vec3(.19,.62,.22);
  light+=rim*hue*(.126+.21*pow(curl,14.)+.22*sparks(rotate2(q,time*.19)*11.,.43));
 }else if(id<3.5){
  // Two eyes converge, overshoot, and fall out of register.
  float focus=.64+.36*sin(time*1.71+sin(time*.88));
  echo+=w*vec2(.115*focus,.025*sin(time*1.23));
  bend+=w*vec2(-.047*focus,.012*sin(time*1.61))+.057*rim*orth;
  light+=rim*vec3(.19,.037,.096)*(.54+focus*.52);
  transmission*=1.-rim*vec3(.12,.31,.06);
 }else if(id<4.5){
  vec2 flow=vec2(q.x*4.+sin(time*.53),q.y*4.+time*.58);
  float haze=mist(flow+.76*mist(flow+q.yx*3.));
  float curtain=smoothstep(.22,.64,r+(haze-.45)*.43+.036*cos(time*1.82));
  bend+=w*(q*(-.18*curtain)+.06*orth*(haze-.4));
  echo-=w*.097*q;
  transmission*=1.-w*curtain*vec3(.98,.95,.89);
  light+=w*curtain*(.03+.7*pow(haze,3.))*vec3(.71,.55,.82);
 }else if(id<5.5){
  float heat=mist(vec2(q.x*7.,q.y*3.+time*.71)+.31*sin(q.yx*14.+time));
  float pool=sin(heat*22.+3.*q.y-time*.8);
  bend+=w*(.18+.82*edge)*vec2(.027*pool,.095*(heat-.46));
  echo+=rim*vec2(.008,-.034);
  transmission*=1.-rim*vec3(.12,.38,.72);
  float flecks=sparks(q*11.,1.46)+.45*sparks(q*19.,1.97);
  light+=rim*vec3(1.,.52,.083)*(.065+.19*heat+.17*pow(.5+.5*pool,11.)+flecks*.63);
 }else if(id<6.5){
  float wedge=.523599;
  float spin=.54*sin(time*.64);
  float section=floor((a+spin)/wedge);
  float local=mod(a+spin,wedge);
  float fold=abs(local-wedge*.5)*2.-wedge*.5;
  float theta=section*wedge+wedge*.5+fold-spin;
  float petals=1.-smoothstep(.0,.022,min(local,wedge-local));
  float glass=smoothstep(.23,.64,r+.04*sin(6.*(a+spin)));
  bend+=w*glass*(r*vec2(cos(theta),sin(theta))-q);
  echo+=w*.039*orth;
  transmission*=1.-w*glass*vec3(.51,.08,.28);
  light+=w*glass*vec3(.18,.94,.62)*(.073+.19*petals+.062*cos(a*12.+12.*spin));
 }else{
  // A listing horizon with a brief drop and a foreshortened floor.
  float step_wave=sin(1.75*time+.43*sin(1.75*time));
  float floor_mask=smoothstep(-.19,.47,q.y);
  vec2 v=q-vec2(.15*step_wave,-.123);
  float rays=sin(92.*atan(v.y,v.x+.00001)+1.4*sin(27.*v.x+time));
  bend+=w*(rotate2(q,.134*step_wave)-q-.16*v*floor_mask*(.62+.38*step_wave));
  bend.y+=w*.039*sin(time*2.27+q.x*3.7);
  echo-=w*.116*floor_mask*v;
  transmission*=1.-rim*vec3(.1,.34,.49);
  light+=rim*vec3(.98,.39,.17)*(.081+.18*floor_mask*pow(.5+.5*rays,6.));
 }
}
void fragment(){
 vec2 uv=SCREEN_UV, p=uv-.5;
 float mask=smoothstep(.18,.67,length(p));
 float amount=clamp(ameteala,0.,1.);
 vec2 aspect=vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.);
 vec2 q=p*aspect;
 float r=length(q);
 float edge=smoothstep(.16,.71,r);
 vec2 bend=vec2(0.),echo=vec2(0.);
 vec3 light=vec3(0.),transmission=vec3(1.);
 float blink=1.;
 if(amount>.001){
  float wave=sin(TIME*1.35+.68*sin(TIME*1.9));
  float strong=amount*amount;
  float high=smoothstep(.65,1.,amount);
  bend+=strong*vec2(.013*sin(TIME*1.49),.012*cos(TIME*.85));
  bend+=strong*(.025*vec2(q.y,-q.x)*wave+.047*q*cos(TIME*1.73+3.*r));
  echo+=amount*(.31+.69*edge)*vec2(.035*wave,.012*sin(TIME*1.63));
  lens(stil,1.,q,r,edge,amount,bend,echo,light,transmission);
  if(ecouri.x>=0. && ecouri.x!=stil)lens(ecouri.x,.56,q,r,edge,amount,bend,echo,light,transmission);
  if(ecouri.y>=0. && ecouri.y!=stil && ecouri.y!=ecouri.x)lens(ecouri.y,.34,q,r,edge,amount,bend,echo,light,transmission);
  uv+=bend/aspect;
  float lid=abs(p.y)+.21*p.x*p.x+.063*pow(.5+.5*wave,3.);
  blink-=high*.84*smoothstep(.391,.595,lid);
 }
 uv+=p*val*.047+vec2(.0016*cos(TIME*92.),.0024*sin(TIME*115.))*val;
 uv=mirror_uv(uv);
 vec3 c=textureLod(scena,uv,0.).rgb;
 vec3 g=textureLod(scena,uv,3.).rgb;
 vec3 t=textureLod(scena,uv,5.).rgb;
 c+=max(g-.48,vec3(0.))*.33+max(t-.26,vec3(0.))*.21;
 if(amount>.001){
  float unfocused=amount*(.32+.68*edge);
  vec2 separation=(p*.011+bend*.051)*amount;
  c.r=mix(c.r,textureLod(scena,mirror_uv(uv+separation),.35).r,unfocused);
  c.b=mix(c.b,textureLod(scena,mirror_uv(uv-separation),.35).b,unfocused);
  vec3 twin=textureLod(scena,mirror_uv(uv+echo/aspect),.84).rgb;
  vec3 drift=textureLod(scena,mirror_uv(uv-.55*echo/aspect),1.43).rgb;
  float double_eye=stil==3.?1.:0.;
  float strength=amount*(.14+edge*.21+double_eye*.23);
  c=mix(c,twin*vec3(1.09,.86,.97),strength);
  c=mix(c,drift*vec3(.69,.95,1.14),.17*unfocused);
  c=mix(c,g,.25*unfocused*unfocused);
  c=(c*transmission+light)*blink;
 }
 c+=vec3(.26,.088,.011)*val*mask;
 c*=1.-mask*(vinieta+bezna*.48);
 // Warm cell highlights and a cool ink tone for night shadows.
 float lum=dot(c,vec3(.24,.66,.10));
 vec3 near_light=max(g-vec3(.48,.39,.46),vec3(0.));
 c=mix(vec3(lum),c,1.145)+.125*near_light;
 c+=vec3(.008,.015,.037)*(1.-smoothstep(.015,.33,lum));
 c+=.014*(rnd(floor(uv/SCREEN_PIXEL_SIZE)+floor(TIME*12.))-.5);
 if(ploaie>0.0) {
  float snow=fulgi(uv,1.15)+fulgi(uv,2.1)*.84+fulgi(uv,.58)*.79;
  c=mix(c,vec3(.84,.93,1.),clamp(snow*ploaie*.84,0.,.95));
 }
 c=mix(c,vec3(.026,.043,.074),ceata);
 COLOR=vec4(c,1.);
}