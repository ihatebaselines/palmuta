shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D camera : source_color, filter_linear, repeat_disable;
uniform vec3 origin;
varying vec3 world_p;
void vertex(){world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 d=(world_p-origin).zy;
 vec2 p=vec2(d.x,-d.y)/vec2(.88,1.1)+.5;
 float film=.5+.5*sin(p.x*24.+p.y*7.+sin(p.y*10.));
 float patina=smoothstep(.72,.975,length((p-.5)*2.32))*(.2+.22*film);
 vec3 c=texture(camera,p).rgb;
 ALBEDO=mix(c*vec3(.77,.85,.85)+vec3(.07,.08,.105),vec3(.53,.458,.29),patina)+.035*film;
}