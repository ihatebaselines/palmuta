shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform float strength = 1.;
uniform float motion = 1.;
uniform float side = 1.;
void fragment() {
	float t = TIME*motion;
	float u = 0.5 + side*(UV.x-0.5);
	float wave = sin(6.7*u-t*2.6)*0.13 + cos(10.0*u+t*1.7)*0.055;
	float d = abs(UV.y - 0.5 - wave);
	float core = exp(-d*91.);
	float bloom = exp(-d*14.);
	float spark = exp(-46.*abs(fract(u-t*0.56)-0.5));
	ALBEDO = vec3(1.,0.46,0.07)*bloom + vec3(1.,0.84,0.39)*core;
	ALPHA = strength*(0.8 + spark*1.6)*smoothstep(0.,0.12,u)*(1.-smoothstep(0.85,1.,u));
}
