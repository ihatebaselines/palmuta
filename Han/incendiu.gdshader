shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
varying float seed;
varying vec3 local;
float hash(vec3 p){
 p=fract(p*vec3(.1031,.11369,.13787));
 p+=dot(p,p.yzx+19.19);
 return fract((p.x+p.y)*p.z);
}
float noise3(vec3 p){
 vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 vec2 z=vec2(0.,1.);
 vec2 xy=mix(vec2(hash(i),hash(i+z.xxy)),vec2(hash(i+z.yxx),hash(i+z.yxy)),f.x);
 vec2 zw=mix(vec2(hash(i+z.xyx),hash(i+z.xyy)),vec2(hash(i+z.yyx),hash(i+z.yyy)),f.x);
 vec2 c=mix(xy,zw,f.y);
 return mix(c.x,c.y,f.z);
}
void vertex(){
 seed=MODEL_MATRIX[3].x*2.15+MODEL_MATRIX[3].z*2.07;
 local=VERTEX;
 float h=local.y+.5,t=TIME*4.8+seed;
 float pulse=sin(t+h*5.+local.z*5.)+cos(t*1.67-h*6.);
 VERTEX.xz*=1.24-h*.59+.17*pulse;
 VERTEX.x+=h*(.145*sin(t-6.*h)+h*.13);
 VERTEX.y+=.135*h*pulse;
 VERTEX.z+=.13*h*cos(t*.81-h*5.);
}
void fragment(){
 vec3 coord=local*vec3(7.,4.,7.)+vec3(seed,-TIME*3.1,seed*.15);
 float f=.62*noise3(coord)+.29*noise3(coord*2.17)+.09*noise3(coord*5.13);
 float h=local.y+.5;
 float facing=clamp(dot(NORMAL,VIEW),0.,1.);
 float temp=2.24*f-1.12*h+.45*facing-.45;
 vec3 c=mix(vec3(.84,.018,.002),vec3(1.,.276,.012),smoothstep(.0,.56,temp));
 c=mix(c,vec3(1.,.92,.323),smoothstep(.63,1.22,temp));
 ALBEDO=1.17*c;
 ALPHA=smoothstep(.09,.54,temp)*smoothstep(.0,.19,h)*smoothstep(.03,.52,facing)*.86;
}
