shader_type canvas_item;
render_mode unshaded,blend_disabled;
#define CURSOR_ONLY
#include "res://Han/optica.gdshaderinc"
uniform vec2 cursor;
uniform float aspect_ratio;

void fragment(){
 vec2 bend,echo;
 vec3 light,transmission;
 float blink;
 vec2 uv=map_lens(cursor,vec2(aspect_ratio,1.),clamp(ameteala,0.,2.),bend,echo,light,transmission,blink);
 vec2 cell=floor(square_at(uv));
 bool valid=all(greaterThanEqual(cell,vec2(0.))) && all(lessThan(cell,vec2(8.)))
            && all(greaterThanEqual(cursor,vec2(0.))) && all(lessThan(cursor,vec2(1.)));
 COLOR=vec4(valid ? (cell+.5)/8. : vec2(1.),0.,1.);
}
