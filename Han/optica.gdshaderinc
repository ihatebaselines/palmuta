uniform vec4 prag=vec4(0.);
uniform float pleoapa=0.;
uniform float ploaie=0.;
uniform float vant=0.;
uniform float ameteala=0.;
uniform float strength_lens=2.;
// At the table the camera itself moves. Keep the centre registered with the 3D props.
uniform float table_focus=0.;
uniform float val=0.;
uniform vec4 mix_a=vec4(0.);
uniform vec4 mix_b=vec4(0.);
uniform vec4 mix_c=vec4(0.);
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
// Use the very same screen-to-scene mapping for the picture and the cursor.
vec2 map_lens(vec2 uv,vec2 aspect,float amount,out vec2 bend,out vec2 echo,
              out vec3 light,out vec3 transmission,out float blink){
 vec2 p=uv-.5;
 vec2 q=p*aspect;
 float r=length(q);
 float edge=smoothstep(.16,.71,r);
 bend=vec2(0.); echo=vec2(0.);
 light=vec3(0.); transmission=vec3(1.);
 blink=1.;
 float dose=strength_lens*smoothstep(.0,.08,amount);
 if(amount>.001){
  float wave=sin(TIME*1.35+.68*sin(TIME*1.9));
  float strong=amount*min(1.,amount);
  float high=smoothstep(.85,1.92,amount);
  bend+=strong*vec2(.013*sin(TIME*1.49),.012*cos(TIME*.85));
  bend+=strong*(.025*vec2(q.y,-q.x)*wave+.047*q*cos(TIME*1.73+3.*r));
  echo+=amount*(.31+.69*edge)*vec2(.035*wave,.012*sin(TIME*1.63));
  // Shared UV and color pass. Skip completely inactive optical families.
  float energy=dot(mix_a,mix_a)+dot(mix_b,mix_b)+dot(mix_c,mix_c);
  float balance=inversesqrt(max(1.,energy*.48));
  for (int i=0;i<8;i++){
   float w=i<4?mix_a[i]:mix_b[i-4];
   if(w>.0001)lens(float(i),balance*w,q,r,edge,dose,bend,echo,light,transmission);
  }
  // Each accent modifies the existing lenses in the same frame.
  vec4 w=balance*dose*mix_c;
  float angle=atan(q.y,q.x+.00001);
  if(w.x>.0001){
   // Bora. The aurora flows with the vortex. Absinthe folds the curtains.
   vec2 polar=rotate2(q,(.14+.29*mix_a.z)*sin(TIME*.78+r*4.));
   float phase=polar.x*6.+1.57*sin(5.*polar.y+TIME*.83)+TIME*.71;
   float wavelet=sin(phase)+.42*cos(2.1*phase+TIME);
   float band=polar.y+.34+.113*wavelet+.045*mix_b.z*cos(angle*12.);
   float curtain=exp(-6.*abs(band))*(.46+.54*noise2(vec2(phase*6.,TIME*.52)));
   vec3 tint=mix(vec3(.036,1.,.71),vec3(.69,.17,1.),smoothstep(-.06,.17,band));
   light+=w.x*tint*(curtain*(.49+.51*edge)+.24*edge*sparks(polar*14.,-.55));
   transmission*=1.-edge*w.x*vec3(.26,.17,.03);
   bend+=edge*w.x*.024*vec2(cos(phase),wavelet);
  }
  if(w.y>.0001){
   // Neon trails split the second image and isolate bright edges.
   vec2 trail=.059*rotate2(q,.67*cos(TIME*1.52));
   echo+=w.y*(.3+edge)*trail*(1.+mix_a.w);
#ifndef CURSOR_ONLY
   vec2 d=(trail+.37*echo)/aspect;
   vec2 origin=uv+bend/aspect;
   vec3 red=textureLod(scena,mirror_uv(origin+d),1.2).rgb;
   vec3 blue=textureLod(scena,mirror_uv(origin-d),1.2).rgb;
   light+=w.y*(.23+edge)*abs(red-blue)*vec3(.93,.27,.87);
   transmission*=1.-w.y*edge*vec3(.22,.38,.16);
#endif
  }
  if(w.z>.0001){
   // Slow beads refract the ripple; ice gives each droplet a cold rim.
   vec2 field=q*vec2(13.,11.);
   field.y-=TIME*.41;
   field.y+=.36*sin(floor(field.x)*77.+TIME*.9);
   float seed=rnd(floor(field));
   vec2 bead=fract(field)-vec2(.28+.44*seed,.5);
   float d=length(bead*vec2(1.,.78));
   float size=.046+.145*seed;
   float lens_mask=(1.-smoothstep(.76*size,size,d))*smoothstep(.18,.73,seed)*edge*w.z;
   bend-=bead*lens_mask*(.26+.13*mix_a.x);
   float point=1.-smoothstep(.0,.42,length(bead/size+vec2(.32,.54)));
   light+=lens_mask*vec3(.48,.79,1.)*(point+.22*d/size+.13*mix_a.y);
  }
  if(w.w>.0001){
   // Thermal inversion below the tilted horizon. Smoke darkens the seams.
   float floor_line=q.y+.11*mix_b.w*sin(TIME*1.65+q.x*3.);
   float heat=mist(q*vec2(10.,4.)+vec2(.37*TIME,1.56*TIME));
   float low=smoothstep(.04,.40,floor_line+.18*(heat-.46));
   float tremor=sin(heat*22.+TIME*2.7+q.y*25.);
   float ember=w.w*low*(1.+.38*mix_b.y);
   bend+=ember*vec2(.028*tremor,-.14*(heat-.21));
   light+=ember*vec3(.95,.19,.04)*(.16+.48*sparks(q*13.,2.74));
   transmission*=1.-low*w.w*vec3(.08,.27,.51)*(.7+.24*mix_b.x);
  }
  bend=clamp(bend,vec2(-.34),vec2(.34));
  float fixed_area=table_focus*(1.-smoothstep(.49,.81,r));
  bend*=1.-.986*fixed_area;
  echo*=1.-.91*fixed_area;
  light*=1.-.57*fixed_area;
  transmission=mix(transmission,vec3(1.),.43*fixed_area);
  uv+=bend/aspect;
  float lid=abs(p.y)+.21*p.x*p.x+.063*pow(.5+.5*wave,3.);
  blink-=high*.84*smoothstep(.391,.595,lid);
 }
 uv+=p*val*.047+vec2(.0016*cos(TIME*92.),.0024*sin(TIME*115.))*val;
 return mirror_uv(uv);
}

uniform mat3 board_grid;
vec2 square_at(vec2 uv){
 vec3 pos=board_grid*vec3(uv,1.);
 return pos.z<=0. ? vec2(-1.) : pos.xy/pos.z;
}
