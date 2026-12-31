shader_type spatial;
render_mode unshaded;
uniform vec3 ink:source_color=vec3(.35,.82,1.);
uniform float on=0.;
void fragment(){
 vec2 p=UV-.5;
 float g=(1.-smoothstep(.12,.5,length(p*.96)));
 float scan=.94+.06*sin(UV.y*357.);
 float line=exp(-abs(fract(UV.y-TIME*.42)-.5)*82.);
 ALBEDO=vec3(.007,.012,.021)+vec3(.012,.036,.064)*g+ink*scan*(.029+on*(.094+.07*g+.08*line));
}