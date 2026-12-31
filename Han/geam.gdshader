shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D valea : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D odai : source_color, filter_linear_mipmap, repeat_disable;
uniform bool outside=false;
varying vec3 world_p;
varying vec3 viewpoint;
varying float pan;
varying vec3 pane_normal;

void vertex(){
    world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    pane_normal=n;
    vec3 right=cross(vec3(0.,1.,0.),n);
    vec3 dir=CAMERA_POSITION_WORLD-world_p;
    viewpoint=vec3(dot(dir,right),dir.y,dot(dir,n));
    pan=dot(world_p,right);
}
float hash(vec2 p){
    vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));
    a+=dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}
void fragment(){
    vec2 uv=UV-.5;
    vec2 slope=viewpoint.xy/max(.1,abs(viewpoint.z));
    vec2 ray=vec2(-1.,1.)*slope/sqrt(1.+slope*slope);
    vec2 grain=floor(world_p.xy*541.+world_p.zy*167.);
    float dust=hash(grain);
    vec2 pos=uv+ray*.43;
    vec3 c;
    if(outside){
        // Perspective intersection with a shallow room behind the exterior pane.
        vec2 travel=(.5-sign(ray)*uv)/max(abs(ray),vec2(.0001));
        float distance_to_wall=min(.49,min(travel.x,travel.y));
        vec2 p=uv+ray*distance_to_wall;
        // Stable pane centre, including the narrower facade panes.
        float width=abs(pane_normal.x)>.7?1.406:(world_p.y>3.7?1.431:1.06);
        float centre=pan-uv.x*width;
        float id=mod(floor(centre*.64+.5)+floor(abs(pane_normal.x)*2.1),4.);
        vec2 origin=vec2(mod(id,2.),floor(id*.5))*.5;
        c=texture(odai,origin+vec2(.25)+p*.478).rgb;
        if(distance_to_wall<.49){
            float d=distance_to_wall/.49;
            vec3 tint=mix(vec3(.051,.025,.013),vec3(.17,.067,.028),d);
            c=mix(tint,c*.38,d*d*d);
        }
        c*=.47+.16*mod(id,2.);
    }else{
        // The four exposures share a horizon. Look through glass onto a distant
        // plane in world space so the image continues across adjacent windows.
        bool side=abs(pane_normal.x)>.7;
        vec2 tile=side?(pane_normal.x<0.?vec2(0.,1.):vec2(1.,0.)):
            (pane_normal.z<0.?vec2(0.):vec2(1.));
        float bearing=atan(slope.x);
        float elevation=atan(slope.y);
        float horizon=side?.625:(pane_normal.z<0.?.673:.611);
        float along=pan+(side?pane_normal.x*3.1:0.);
        vec2 scene=vec2(.5+along*.0205-.312*bearing,
                        horizon+.325*elevation-.011*(world_p.y-2.));
        // Ease the extremes of grazing views without mirroring the landscape.
        vec2 q=scene-.5;
        scene=.5+q/pow(vec2(1.)+pow(abs(q)*2.14,vec2(6.)),vec2(1./6.));
        scene+=.00092*vec2(sin(world_p.y*17.+pan*13.),cos(pan*29.+pos.y*12.));
        vec3 view_color=texture(valea,.5*(tile+scene)).rgb;
        // Deep night. Retain the little amber highlights in the distant houses.
        float lamps=smoothstep(.04,.44,view_color.r-view_color.b*.67);
        c=view_color*mix(vec3(.277,.318,.378),vec3(.85,.65,.45),lamps);
    }
    float edge=max(abs(uv.x),abs(uv.y));
    float frost=smoothstep(.455,.53,edge+dust*.014);
    float fresnel=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
    vec2 highlight=vec2(uv.x+.45*ray.x,uv.y-.54*ray.y);
    float glint=pow(max(0.,cos(highlight.x*7.+highlight.y*.8)),26.);
    c=mix(c,vec3(.031,.048,.083),.16*frost+.20*fresnel);
    c+=vec3(.013,.012,.015)*(.036+dust*.04+glint*.14);
    ALBEDO=c;
}
