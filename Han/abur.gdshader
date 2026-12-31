shader_type canvas_item;
uniform float strength=0.;
uniform vec4 mix_a=vec4(0.);
uniform vec4 mix_b=vec4(0.);
uniform vec4 mix_c=vec4(0.);

void fragment(){
 vec4 card=texture(TEXTURE,UV);
 if(strength>.001){
  vec2 p=UV-.5;
  float time=TIME;
  float s=min(2.15,strength*strength);
  float focus=.62+.38*sin(time*2.7);
  vec2 axis=vec2(1.,.46*sin(time*2.));
  vec2 motion=vec2(.009*sin(p.y*8.+time*2.6),.007*cos(time*1.77+p.x*9.))*(.6+mix_a.x);
  motion+=vec2(-p.y,p.x)*.04*sin(time*2.)*(mix_a.z+mix_b.z);
  motion.y+=p.y*.042*sin(time*2.)*mix_b.w;
  motion.x+=.014*sign(sin(9.*p.y+3.*p.x+time*.7))*mix_a.y;
  motion.y+=.012*sin(p.x*19.+time)*mix_b.y;
  motion-=p*.06*mix_b.x;
  motion.x+=.014*mix_c.w*sin(22.*p.y+time*3.)+.008*mix_c.z*cos(32.*p.x-time);
  motion+=vec2(-p.y,p.x)*.04*mix_c.x*cos(time*1.3);
  focus+=.17*mix_c.y*sin(time*1.3);
  // Let the rank drift out of focus and resolve again between waves.
  float pulse=.5+.5*cos(time*2.17+1.4*sin(time));
  vec2 at=clamp(UV+motion*s*(.9+.68*pulse),.001,.999);
  vec2 offset=(axis+.37*vec2(sin(time*2.72),cos(time*2.53)))*s*focus*(.058+.023*mix_a.w);
  vec3 body=texture(TEXTURE,at).rgb;
  vec3 high=texture(TEXTURE,clamp(at+offset,.001,.999)).rgb;
  vec3 low=texture(TEXTURE,clamp(at-offset,.001,.999)).rgb;
  vec3 ghost=mix(high,low,vec3(.26,.5,.75));
  float blur=s*(.002+.014*pulse);
  vec2 d=vec2(blur,-blur*.83);
  vec3 soft=(texture(TEXTURE,clamp(at+d,.001,.999)).rgb+texture(TEXTURE,clamp(at-d,.001,.999)).rgb
           +texture(TEXTURE,clamp(at+vec2(d.x,0.),.001,.999)).rgb+texture(TEXTURE,clamp(at-vec2(d.x,0.),.001,.999)).rgb)*.25;
  card.rgb=mix(mix(body,soft,min(.73,.38*s)),ghost,min(.76,s*(.19+.23*focus)));
  card.rgb+=s*vec3(.16,.28,.32)*mix_c.x*pow(.5+.5*cos(p.y*18.-time*2.+3.*sin(p.x*7.+time)),4.);
 }
 COLOR*=card;
}