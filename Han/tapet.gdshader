shader_type spatial;
render_mode unshaded;
uniform int surface=0;
varying vec3 pos;
varying vec3 norm;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 norm=MODEL_NORMAL_MATRIX*NORMAL;
}
float hash(vec2 p){
 vec3 p3=fract(p.xyx*.1031);
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
 vec2 a=floor(p),b=fract(p);b=b*b*(3.-2.*b);
 return mix(mix(hash(a),hash(a+vec2(1.,0.)),b.x),mix(hash(a+vec2(0.,1.)),hash(a+1.),b.x),b.y);
}
void fragment(){
 vec2 uv=surface==0?vec2(abs(norm.x)>.5?pos.z:pos.x,pos.y):pos.xz;
 vec2 center=pos.xz/3.2;
 vec2 group=floor(center+.5);
 vec2 light=fract(center+.5)-.5;
 float strength=.28+.64*step(.5,mod(group.x+group.y,2.));
 float lamp=exp(-dot(light,light)*4.)*strength;
 float grain=noise(uv*116.);
 float stains=noise(uv*1.35)*.6+noise(uv*3.)*.28+noise(uv*13.)*.12;
 float flicker=.98+.011*sin(123.*TIME)+.012*sin(56.*TIME);
 vec3 c;
 if(surface==0){
   vec2 f=abs(fract(uv*vec2(6.6,3.8))-.5);
   float thread=abs(f.x-.40*f.y);
   float pattern=smoothstep(.011,.028,thread)*.08+.07*step(.27,f.x);
   float bleach=pow(clamp(.08+pos.y*.29,0.,1.),.43);
   c=mix(vec3(.48,.33,.13),vec3(.97,.88,.51),stains);
   c*=.81+pattern+.067*grain;
   c*=bleach*(.70+.39*lamp+.12*abs(norm.z));
   c*=.88+.12*smoothstep(.011,.046,abs(fract(uv.x*1.65)-.5));
   if(pos.y<.122)c=vec3(.34,.235,.093)*(.71+.5*grain);
   if(pos.y>3.01)c*=.65;
 }else if(surface==1){
   float wet=smoothstep(.47,.67,stains);
   c=mix(vec3(.61,.46,.23),vec3(.35,.25,.109),wet)*(.61+grain*.36+noise(uv*31.)*.13);
   c*=.71+.62*lamp;
   c+=.11*wet*lamp;
 }else{
   vec2 f=abs(fract(uv/vec2(.8,.8))-.5);
   c=vec3(.80,.73,.52)*(.55+.16*grain+.22*stains+.45*lamp);
   c*=1.-.53*smoothstep(.481,.496,max(f.x,f.y));
   c+=.44*pow(lamp,3.);
 }
 float dist=length(pos-CAMERA_POSITION_WORLD);
 float fall=1.-exp(-dist*.044);
 ALBEDO=mix(c*flicker,vec3(.169,.117,.034),fall);
}