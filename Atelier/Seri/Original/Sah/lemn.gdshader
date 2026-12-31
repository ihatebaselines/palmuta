shader_type spatial;
render_mode unshaded;
uniform bool ivory;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	vec3 n=normalize(NORMAL);
	float key=max(0.,dot(n,normalize(vec3(-0.49,0.65,0.64))));
	float rim=pow(1.-max(0.,dot(n,VIEW)),2.0);
	float grain=0.029*sin(local.y*1250.+2.*sin(local.x*315.)+local.z*552.);
	float highlight=pow(max(0.,dot(n,normalize(vec3(-.25,.25,1.)))),15.);
	vec3 color=mix(vec3(.055,.078,.115),vec3(.24,.21,.23),key)+rim*vec3(.44,.33,.23)+.25*highlight;
	if(ivory){color=mix(vec3(.49,.29,.145),vec3(1.,.945,.768),key)+.21*highlight-.11*rim;}
	ALBEDO=(color+grain)*(.73+.27*smoothstep(.0,.012,local.y));
}