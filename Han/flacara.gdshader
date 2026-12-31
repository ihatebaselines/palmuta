shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
varying float seed;
void vertex(){
 seed=MODEL_MATRIX[3].x*31.+MODEL_MATRIX[3].z*12.;
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.),vec4(0.,length(MODEL_MATRIX[1].xyz),0.,0.),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
 float t=TIME*7.+seed;
 float y=(1.-UV.y)*(1.15+.09*sin(t)+.05*cos(t*2.7));
 float x=(UV.x-.5)*1.57+y*y*(.21*sin(t-y*4.)+.099*sin(t*2.3-y*7.));
 float width=.022+.274*(1.-smoothstep(.13,1.,y))*smoothstep(-.03,.22,y);
 float dist=length(vec2(x/width,(y-.415)*1.71));
 float core=(1.-smoothstep(.52,.98,dist))*smoothstep(.0,.128,y);
 float glow=max(0.,1.-length(vec2(x*1.35,(y-.4)*1.6)));
 ALBEDO=mix(vec3(1.,.112,.009),vec3(1.,.84,.395),pow(core,2.))*1.56;
 ALPHA=min(1.,core+glow*glow*.52)*smoothstep(.0,.077,y);
}
