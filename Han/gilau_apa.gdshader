shader_type spatial;
uniform sampler2D field : filter_linear,repeat_disable;
uniform float time;
varying vec2 wp;
// Height and two derivatives from the Someș spectrum, 64 samples at 20 Hz.
vec3 wave(vec2 p,float t){
 float i=mod(floor(t),64.);
 vec2 q=vec2(mod(i,8.),floor(i/8.));
 return textureLod(field,(q+(fract(p)*127.+.5)/128.)*.125,0.).rgb;
}
vec3 surface_wave(vec2 uv) {
 float t=clamp((time-2.9)*11.,0.,63.);
 return mix(wave(uv,t),wave(uv,t+1.),fract(t));
}
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xz/12.;
 VERTEX.y+=surface_wave(wp).r;
}
void fragment(){
 vec2 d=surface_wave(wp).yz+.33*surface_wave(wp*2.43-.12).yz;
 NORMAL=normalize((VIEW_MATRIX*vec4(-d.x,1.,-d.y,0.)).xyz);
 ALBEDO=vec3(.014,.089,.129);
 ROUGHNESS=.14;
 SPECULAR=.95;
 METALLIC=.28;
}
