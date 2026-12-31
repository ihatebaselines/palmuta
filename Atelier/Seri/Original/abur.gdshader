shader_type canvas_item;
uniform float strength=0.;
uniform float stil=0.;

void fragment(){
 vec4 card=texture(TEXTURE,UV);
 if(strength>.001){
  vec2 p=UV-.5;
  float time=TIME;
  float s=strength*strength;
  float focus=.62+.38*sin(time*2.7+stil);
  vec2 axis=vec2(cos(stil*.42),.46*sin(time*2.+stil));
  vec2 motion=vec2(.009*sin(p.y*8.+time*2.6),.007*cos(time*1.77+p.x*9.));
  if(stil==2. || stil==6.)motion+=vec2(-p.y,p.x)*.04*sin(time*2.);
  if(stil==7.)motion.y+=p.y*.042*sin(time*2.);
  if(stil==1.)motion.x+=.014*sign(sin(9.*p.y+3.*p.x+time*.7));
  vec2 at=clamp(UV+motion*s,.001,.999);
  vec2 offset=(axis+.37*vec2(sin(time*2.72),cos(time*2.53)))*s*focus*(stil==3.?.081:.058);
  vec3 body=texture(TEXTURE,at).rgb;
  vec3 high=texture(TEXTURE,clamp(at+offset,.001,.999)).rgb;
  vec3 low=texture(TEXTURE,clamp(at-offset,.001,.999)).rgb;
  vec3 ghost=mix(high,low,vec3(.26,.5,.75));
  card.rgb=mix(body,ghost,s*(.32+.29*focus));
 }
 COLOR*=card;
}