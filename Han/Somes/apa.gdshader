shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform float running = 0.0;
uniform vec3 splash = vec3(0.0);
varying vec3 p;

void vertex() {
	p = VERTEX;
	VERTEX.y += 0.027*sin(p.z*3.1 + running*4.2 + p.x) + 0.022*sin(p.x*4.5 - p.z*1.3 + running*2.7);
}

void fragment() {
	vec2 uv = p.xz * vec2(.122,.19);
	float t = running*.20;
	vec2 q = texture(ripples, uv + vec2(.04*t,t)).xy*2.-1.;
	vec2 n = texture(ripples, uv*vec2(1.7,2.4) + q*.027 + vec2(-.21*t,1.9*t)).yx*2.-1.;
	float small = texture(noise_map,uv*vec2(.61,.26) + n*.025 + vec2(0.,t*.38)).r;
	vec3 normal = normalize(vec3((q.x+n.x)*.27,1.,(q.y+n.y)*.36));
	vec3 eye = normalize(CAMERA_POSITION_WORLD-p);
	float edge = smoothstep(7.5,10.3,abs(p.x)+q.x*.42);
	float fresnel = pow(1.-clamp(dot(normal,eye),0.,1.),3.);
	vec3 deep = mix(vec3(.015,.102,.127),vec3(.024,.225,.246),small);
	vec3 sky = mix(vec3(.18,.37,.45),vec3(.94,.50,.23),smoothstep(.97,1.,dot(normalize(eye.xz),normalize(vec2(.20,1.)))));
	float glitter = pow(max(0.,dot(reflect(-eye,normal),normalize(vec3(-.2,.24,-1.)))),48.);
	vec3 river = mix(deep,sky,fresnel*.86) + vec3(1.,.62,.27)*glitter*.86;
	float foam = smoothstep(.49,.65,small*.74 + q.y*.11 + n.x*.09 + edge*.25);
	if (splash.z > 0.) {
		float age = splash.z;
		float r = length(p.xz - splash.xy + .12*q);
		float rings = sin(r*27.-age*34.+q.y*2.);
		float wave = smoothstep(0.,.1,age)*(1.-smoothstep(.15,.83,abs(r-1.42*age)));
		float bubbles = max(0.,1.-r*.94)*max(0.,1.-age*.52);
		foam = clamp(foam + (wave*max(0.,rings)*.62 + bubbles)*(.65+.4*n.x),0.,1.);
	}
	ALBEDO = mix(river*(1.-edge*.55), vec3(.54,.77,.81),foam*.86);
}
