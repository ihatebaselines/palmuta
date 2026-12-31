shader_type spatial;
render_mode cull_disabled;
varying float ice;
void vertex(){ice=smoothstep(.35,.64,COLOR.b);}
void fragment(){
 ALBEDO=COLOR.rgb;
 ROUGHNESS=.84;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 SSS_STRENGTH=.26*ice;
 #endif
}
void light(){
 // Compatibility: a diffuse transmission lobe for thin layers of powder.
 // The three transport lengths model how snow scatters cool backlight.
 float nl=dot(NORMAL,LIGHT);
 vec3 direct=vec3(max(nl,0.));
 vec3 transport=exp(-vec3(2.85,1.98,1.35)*(.44+.24*nl));
 float wrap=max(0.,(nl+.52)/1.52);
 vec3 indirect=mix(vec3(wrap),transport,.44*(1.-wrap));
 DIFFUSE_LIGHT+=LIGHT_COLOR*ATTENUATION*mix(direct,indirect,.59*ice)/PI;
}
