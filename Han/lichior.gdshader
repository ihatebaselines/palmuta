shader_type spatial;
render_mode cull_disabled;
uniform vec3 liquid : source_color;
uniform float style = 1.0;
uniform float level=1.;
uniform vec2 slope = vec2(0.);
uniform float wave = 0.0;
uniform float play_speed=1.;
uniform vec3 infusion : source_color = vec3(.38,1.,.02);
uniform float impact = -1.;
varying vec2 point;

void vertex(){
	point = VERTEX.xz / .0368;
	VERTEX.y-=(1.-level)*.033;
	VERTEX.xz*=.71+.29*level;
	VERTEX.y += dot(VERTEX.xz, slope);
	NORMAL = normalize(NORMAL - vec3(slope.x, 0., slope.y) * NORMAL.y);
	float t = TIME*play_speed + style;
	VERTEX.y += (sin(6.*point.x+t*3.)+cos(point.y*4.-t*3.1))*(.00038+.00074*wave);
	if(impact>=0.) {
		float r=length(point);
		VERTEX.y+=.004*cos(r*10.-impact*26.)*(1.-smoothstep(0.,.56,impact))*(1.-smoothstep(.22,1.,r));
	}
}
void fragment(){
	float t = TIME*play_speed+style*7.;
	float radius = length(point);
	vec2 p = point - slope * .72 + .042*vec2(sin(5.*point.y+t*1.6),cos(7.*point.x-t*1.56));
	float swirl = (.52+.48*sin(t*1.3-radius*14.+dot(p,vec2(3.,-4.))));
	float depth = clamp(1.0-radius*.37+.17*swirl,0.,1.15);
	vec3 color=liquid*depth*(.66+.22*p.y);
	float glow = smoothstep(.5,.96,radius)*(1.-smoothstep(.87,1.,radius));
	float caustic = pow(max(0.,1.-abs(length(p*vec2(.88,1.3)+vec2(.27,.29))-.72)),39.);
	float gleam = pow(max(0.,1.-length(p*vec2(.68,1.84)+vec2(.23,-.81))),11.);
	float pearls=0.;
	for (int k=0;k<8;k++){
		float i=float(k);
		float phase=fract(i*.618+t*(.21+.047*mod(i,3.)));
		float a=i*2.39+phase*.47+style;
		vec2 center=(.27+.54*fract(i*.381))*vec2(cos(a),sin(a));
		float r=length(point-center);
		pearls+=sin(3.14159*phase)*(1.-smoothstep(.003,.025,abs(r-.047*phase)));
	}
	float spec = .19*caustic+.85*gleam+.52*pearls +.14*glow;
	ALBEDO=color*.48;
	EMISSION=color*.66+spec*vec3(1.,.86,.68)+glow*liquid*.28;
	if(impact>=0.) {
		float front=radius+.08*sin(9.*p.x+impact*12.)+.09*cos(12.*p.y+impact*8.);
		float wet=1.-smoothstep(impact*4.8-.13,impact*4.8+.15,front);
		float ripple=(1.-smoothstep(.0,.13,abs(front-fract(impact*2.7))))*(1.-smoothstep(.0,.68,impact));
		ALBEDO=mix(ALBEDO,infusion*.57,wet);
		EMISSION+=infusion*(wet*(.46+.47*swirl)+ripple)+ripple*.25;
	}
	ROUGHNESS=.21;
	SPECULAR=.46;
}
