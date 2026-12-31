shader_type spatial;
render_mode cull_disabled;
uniform float deposition = 0.0;
uniform bool river_bank = false;
varying vec3 world;
varying float up;
float grain(vec2 p) {
 vec3 f = fract(vec3(p.xyx)*.1031);
 f+=dot(f,f.yzx+33.33);
 return fract((f.x+f.y)*f.z);
}
float frost(vec2 p) {
 vec2 b=floor(p), d=fract(p);
 d=d*d*(3.-2.*d);
 return mix(mix(grain(b),grain(b+vec2(1.,0.)),d.x),mix(grain(b+vec2(0.,1.)),grain(b+vec2(1.)),d.x),d.y);
}
void vertex() {
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 up=(MODEL_NORMAL_MATRIX*NORMAL).y;
 if(deposition<1.5) VERTEX+=NORMAL*(.006+.021*max(0.,up));
}
void fragment() {
 if (river_bank && world.x>19.5 && world.z>35.0) discard;
 vec2 q=world.xz+world.y*vec2(.17,.3);
 float wind=frost(q*2.7)*.55+.29*frost(q*10.)+.16*frost(q*42.);
 if(deposition<1.5 && up+wind*.43 < (deposition>.5?.54:.83)) discard;
 float powder=smoothstep(.22,.74,wind);
 vec3 snow=mix(vec3(.48,.64,.82),vec3(.93,.975,1.),powder);
 float ice=0.;
 if(deposition>2.5){
   float z=world.z;
   float x=world.x;
   float road=(.68*sin((z-11.)*.19)+.65*sin((z-12.)*.36))*smoothstep(11.,12.8,z);
   if(x>65.) {
    float edge=clamp(min((z-11.)/13.,(175.-z)/15.),0.,1.);
    road=132.+(7.5*sin((z-15.)*.126)+1.62*sin(z*.238))*smoothstep(0.,1.,edge);
   }
   float track=abs(abs(x-road+.045*sin(3.*z))-.76);
   ice=1.-smoothstep(.055,.36,track+(wind-.5)*.49);
   if(deposition>3.5) ice=max(ice,.77);
   snow=mix(snow,vec3(.16,.255,.37)+.15*wind,ice);
 }
 ALBEDO=snow;
 ROUGHNESS=.89-.52*ice;
 SPECULAR=.24+.37*ice;
 EMISSION=snow*vec3(.066,.095,.15)*(1.-.4*ice);
}
