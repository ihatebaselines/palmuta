shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen : source_color,filter_linear_mipmap_anisotropic;
void vertex(){
 // UV wraps around the brass rail. Pin both sides of the fold.
 float weight=smoothstep(.21,1.,UV.y);
 float air=.5*sin(TIME*1.52+VERTEX.x+VERTEX.z)+.28*sin(TIME*2.35+UV.x*4.);
 VERTEX.xz+=NORMAL.xz*(.018*air+.004*sin(UV.x*18.+TIME))*weight;
 VERTEX.y+=.004*weight*air;
}
void fragment(){
 vec3 weave=texture(linen,UV).rgb;
 ALBEDO=weave*vec3(.99,.93,.84);
 ROUGHNESS=.89;
 SPECULAR=.14;
 if(!FRONT_FACING) NORMAL=-NORMAL;
}
