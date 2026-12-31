shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scena: hint_screen_texture,repeat_disable,filter_linear_mipmap;
#include "res://Han/optica.gdshaderinc"
// Exploration only. Keep the chess projection and its hit test identical.
uniform vec4 haze=vec4(0.); // peripheral loss, pulse, memory gap, breath
uniform vec4 spirits=vec4(0.); // river, gravity, summer, moon
uniform vec2 inertia=vec2(0.);
uniform bool chess_hover=false;
uniform float somnolenta=0.;
uniform float tension=0.;
uniform vec2 deplasare=vec2(0.);
uniform sampler2D cursor_cell: filter_nearest,repeat_disable;

void fragment(){
 vec2 p=SCREEN_UV-.5;
 float mask=smoothstep(.18,.67,length(p));
 float amount=clamp(ameteala,0.,2.);
 vec2 aspect=vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.);
 float edge=smoothstep(.16,.71,length(p*aspect));
 float dose=strength_lens*smoothstep(.0,.08,amount);
 vec2 bend,echo;
 vec3 light,transmission;
 float blink;
 vec2 uv=map_lens(SCREEN_UV,aspect,amount,bend,echo,light,transmission,blink);
 if(haze.x>0.){
  float wave=sin(p.x*19.+TIME*2.7)*sin(7.*p.y+TIME);
  float floor_waves=smoothstep(.03,.46,p.y)*wave;
  uv+=inertia+vec2(.004,.012)*haze.w*floor_waves;
  uv+=p*edge*(haze.y*.03+haze.w*.016*sin(TIME*1.52+9.*p.y));
  uv+=vec2(-p.y,p.x)*spirits.y*(.024+.04*sin(TIME*1.6))*edge;
  uv=mirror_uv(uv);
 }
 vec3 c=textureLod(scena,uv,0.).rgb;
 if(dot(deplasare,deplasare)>0.0000001){
  vec2 step_uv=deplasare*mix(.18,1.,smoothstep(.09,.74,length(p*aspect)));
  for(int j=1;j<=6;j++){
   c+=textureLod(scena,clamp(uv+step_uv*(float(j)/6.),vec2(0.),vec2(1.)),0.).rgb;
  }
  c/=7.;
 }
 vec3 g=textureLod(scena,uv,3.).rgb;
 vec3 t=textureLod(scena,uv,5.).rgb;
 c=mix(c,g,.91*somnolenta);
 c+=max(g-.48,vec3(0.))*.33+max(t-.26,vec3(0.))*.21;
 if(amount>.001){
  float unfocused=min(1.,amount*(.32+.68*edge));
  vec2 separation=(p*.011+bend*.051)*amount;
  c.r=mix(c.r,textureLod(scena,mirror_uv(uv+separation),.35).r,unfocused);
  c.b=mix(c.b,textureLod(scena,mirror_uv(uv-separation),.35).b,unfocused);
  vec3 twin=textureLod(scena,mirror_uv(uv+echo/aspect),.84).rgb;
  vec3 drift=textureLod(scena,mirror_uv(uv-.55*echo/aspect),1.43).rgb;
  float double_eye=mix_a.w;
  float strength=min(.66,amount*(.14+edge*.21+double_eye*.23));
  c=mix(c,twin*vec3(1.09,.86,.97),strength);
  c=mix(c,drift*vec3(.69,.95,1.14),.17*unfocused);
  c=mix(c,g,.25*unfocused*unfocused);
  if(mix_b.y>.001){
   vec3 gold=max(textureLod(scena,mirror_uv(uv-vec2(.008*sin(TIME*1.35),.023)*amount),2.).rgb-.58,vec3(0.));
   light+=dose*mix_b.y*gold*vec3(1.42,.84,.16);
  }
  c=(c*clamp(transmission,vec3(.06),vec3(1.))+light/(1.+.42*max(light,vec3(0.))))*blink;
 }
 if(haze.x>0.){
  float pool=sin(uv.x*38.+TIME+sin(uv.y*44.+TIME))+sin(uv.y*27.+TIME*1.67+sin(uv.x*22.));
  float lace=pow(max(0.,1.-abs(pool)*.82),5.);
  c+=spirits.x*vec3(.12,.29,.35)*lace*(.36+edge);
  c+=spirits.y*edge*vec3(.18,.012,.22);
  c=mix(c,c*vec3(1.23,1.08,.88)+vec3(.07,.04,.0),spirits.z);
  c=mix(c,c*vec3(.68,.87,1.28)+vec3(.02,.04,.08),spirits.w);
  c=mix(c,g,.56*haze.w*edge*(.5+.5*sin(TIME*1.82)));
  c*=(1.-haze.z)*(1.-.84*edge*edge*haze.x);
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
 c*= (vec3(1.)+prag.xyz)*(1.-prag.w*(.072+.145*mask));
 c=mix(c,vec3(.026,.043,.074),ceata);
 c*=mix(vec3(1.),vec3(.9,.77,.71)*(1.-edge*.42),tension);
 float opening=.67*(1.-pleoapa);
 float eyelid=smoothstep(opening-.085,opening+.012,abs(p.y)+.23*p.x*p.x);
 if(chess_hover){
  vec2 hit=floor(texture(cursor_cell,vec2(.5)).rg*8.);
  vec2 pos=square_at(uv);
  if(all(lessThan(hit,vec2(8.))) && all(equal(floor(pos),hit))){
   vec2 border=abs(fract(pos)-.5);
   float line=smoothstep(.405,.445,max(border.x,border.y));
   c=mix(c,vec3(1.,.79,.37),line*.94);
  }
 }
 COLOR=vec4(mix(c,vec3(.012,.006,.013),eyelid*min(1.,pleoapa*4.)),1.);
}
