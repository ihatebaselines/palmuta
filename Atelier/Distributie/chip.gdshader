shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D portrait : source_color,filter_linear,repeat_disable;
uniform vec2 pivot;
uniform int role;
uniform vec4 poses[6];
uniform int pose_index;
uniform vec4 foreground[6];
// Tapered, soft edge between the face piece, collar and outer silhouette.
// Coords are registration points in the source triptych, in pixels.
float oval(vec2 p,vec2 c,vec2 r,float lo) {
	return 1.0-smoothstep(lo,1.,length((p-c)/r));
}
void fragment() {
	vec2 size=vec2(1536.,1024.);
	vec2 pos=UV*size;
	vec4 base=texture(TEXTURE,UV);
	vec3 rgb=base.rgb;
	for(int i=0;i<6;i++) {
		if(i>=3 && pos.y<512.)continue;
		vec4 reg=poses[i];
		float t=radians(reg.w);
		vec2 pt=pos-reg.xy;
		vec2 q=vec2(cos(t)*pt.x+sin(t)*pt.y,cos(t)*pt.y-sin(t)*pt.x)/reg.z;
		vec2 uv=(q+pivot)/size;
		int f=pose_index+i;
		if(abs(q.x)>265. || abs(q.y)>235. || f==17)continue;
		vec3 tex=texture(portrait,uv).rgb;
		float mask=0.;
		vec2 eyes, lips, mouthSize;
		if(role==0){
			mask=oval(q,vec2(-7.,-56.),vec2(109.,148.),.7);
			mask=max(mask,oval(q,vec2(0.,14.),vec2(86.,110.),.79));
			mask=max(mask,oval(q,vec2(11.,80.),vec2(73.,67.),.67));
			mask=max(mask,oval(q,vec2(10.,106.),vec2(49.,46.),.53));


			eyes=vec2(40.,-8.);
			lips=vec2(14.,95.);
			mouthSize=vec2(69.,39.);
		}else if(role==1){
			mask=oval(q,vec2(21.,-62.),vec2(163.,125.),.70);
			mask=max(mask,oval(q,vec2(17.,8.),vec2(111.,119.),.75));
			mask=max(mask,oval(q,vec2(16.,62.),vec2(102.,95.),.71));
			mask=max(mask,oval(q,vec2(9.,95.),vec2(82.,86.),.74));

			eyes=vec2(50.,-3.);
			lips=vec2(2.,103.);
			mouthSize=vec2(82.,50.);
		}else{
			mask=oval(q,vec2(-12.,-4.),vec2(195.,155.),.70);
			mask=max(mask,oval(q,vec2(-43.,-3.),vec2(193.,148.),.63));
			mask=max(mask,oval(q,vec2(-4.,52.),vec2(91.,112.),.80));
			mask=max(mask,oval(q,vec2(-100.,53.),vec2(110.,100.),.69));
			mask=max(mask,oval(q,vec2(79.,62.),vec2(54.,99.),.65));
			eyes=vec2(42.,9.);
			lips=vec2(-8.,85.);
			mouthSize=vec2(66.,38.);
			if(f==5)mask*=1.-oval(pos,vec2(1333.,757.),vec2(13.,55.),.9);
			if(f==7)mask*=smoothstep(733.,748.,pos.x);
		}
		if(mask<.001)continue;
		// Only animated features open onto the underlying drawing. Keep the nose,
		// brows, skin and other identifying details on the portrait layer.
		if(f==1||f==10||f==12||f==16||f==3){
			float h=role==1?23.:29.;
			vec2 radii=vec2(eyes.x+1.,h);
			mask*=1.-max(oval(q,eyes,radii,.58),oval(q,-eyes,radii,.58));
		}
		if(f==2||f==3||f==11||f==15||f==16||(f==4&&role==1)){
			if(f==3||f==16||f==11){
				mouthSize*=vec2(1.11,1.42);
				lips.y-=11.;
			}
			mask*=1.-oval(q,lips,mouthSize,.58);
		}
		if(f==15||f==4){
			mask*=1.-oval(q,vec2(0.,-13.),vec2(98.,51.),.61);
		}
		vec4 fg=foreground[i];
		if(fg.z>0.)mask*=1.-oval(pos,fg.xy,fg.zw,.83);
		if(f==10)mask*=1.-smoothstep(33.,55.,q.y);
		if(f==11)mask*=smoothstep(-83.,-51.,q.x);
		if(f==14&&role==1)mask*=smoothstep(1206.,1221.,pos.x);
		if(f==16)mask*=smoothstep(-56.,-23.,q.x);
		if(f==3)mask*=1.-smoothstep(-52.,12.,q.y);
		if(f==11||f==16)mask*=1.-smoothstep(-50.,0.,q.y);
		if(f==15||(f==4&&role==1))mask*=1.-smoothstep(17.,34.,q.y);
		if(role==1)mask*=1.-smoothstep(91.,112.,q.x)*smoothstep(-12.,15.,q.y);
		if(role==0 && (f==4||f==12||f==15))mask*=1.-smoothstep(60.,78.,q.y);
		if(f==11||f==16)mask*=.76;
		// Fully opaque centre of the face is the original artwork, no tint.
		rgb=mix(rgb,tex,mask);
	}
	COLOR=vec4(rgb,base.a);
}
