shader_type canvas_item;
render_mode unshaded;
uniform vec2 fill;
vec2 paper(vec2 p){
	// Sample a blank patch of the very same parchment with mirrored repeats.
	vec2 q=vec2(193.,710.)+vec2(40.,17.)*(4.*abs(fract(p/vec2(158.,65.)+.27)-.5)-1.);
	return q/vec2(1182.,1330.);
}
void fragment(){
	vec4 tint=COLOR;
	if(abs(1./TEXTURE_PIXEL_SIZE.x-1182.)<.1 && abs(1./TEXTURE_PIXEL_SIZE.y-1330.)<.1){
		vec2 p=UV*vec2(1182.,1330.);
		bool left=p.x<400.;
		bool right=p.x>779.;
		bool center=!left&&!right;
		if(p.y<775.){
			if((left && p.x>241. && p.x<345. && p.y>691. && p.y<730.) ||
				(right && p.x>832. && p.x<1104. && p.y>692. && p.y<731.) ||
				(center && p.x>473. && p.x<711. && p.y>688. && p.y<718. && (p.x<581. || p.x>608.)) ||
				(center && p.x>535. && p.x<654. && p.y>724. && p.y<747.)){
				tint=texture(TEXTURE,paper(p));
			}
			if(!center){
				vec2 d=p-(left?vec2(78.,733.):vec2(829.,734.));
				vec2 w=vec2(left?273.:276.,18.);
				vec2 a=abs(d-w*.5)-w*.5+vec2(8.);
				float mask=1.-smoothstep(6.6,7.8,length(max(a,vec2(0.))));
				if(mask>0.){
					float f=d.x/w.x;
					float n=left?fill.x:fill.y;
					float v=d.y/18.;
					float x=fract(d.x/47.);
					vec3 empty=texture(TEXTURE,vec2(204.+x*111.,734.+v*16.)/vec2(1182.,1330.)).rgb;
					vec3 red=texture(TEXTURE,vec2(90.+x*48.,734.+v*16.)/vec2(1182.,1330.)).rgb;
					vec3 gold=texture(TEXTURE,vec2(150.+x*36.,734.+v*16.)/vec2(1182.,1330.)).rgb;
					float curve=pow(abs(v-.5),2.)*.026;
					vec3 col=mix(empty,gold,1.-smoothstep(n+.151,n+.154,f+curve));
					col=mix(col,red,1.-smoothstep(n-.002,n+.002,f+curve));
					tint.rgb=mix(tint.rgb,col,mask);
				}
			}
		}
	}
	if(abs(1./TEXTURE_PIXEL_SIZE.x-965.)<.2){
		vec2 p=UV*vec2(965.,1629.);
		if(p.y<841.){
			float y=p.y+.097*(p.x-828.);
			float x=p.x-.114*(p.y-733.);
			bool blank=(y<710. && x>745. && x<911.) || (y>=710. && y<788.) || (y>=788. && x>762. && x<898.);
			if(blank && y>637. && y<822. && x>730. && x<927.){
				vec2 q=vec2(226.,41.)+vec2(26.,10.)*(4.*abs(fract(p/vec2(157.,57.))-.5)-1.);
				
				tint=vec4(vec3(.994,.88,.708)+.025*fract(52.982*fract(dot(p,vec2(.06711,.005837))))-.014,1.);
			}
		}else if(abs(p.x-839.)<(p.y<886.?53.:76.) && abs(p.y-(p.y<886.?862.:911.))<13.){
			tint.rgb=(p.y<886.?vec3(.536,.105,.05):vec3(.986,.872,.679))+.015*sin(p.x*3.+p.y);
		}
	}
	if(abs(1./TEXTURE_PIXEL_SIZE.x-1448.)<.1 && abs(1./TEXTURE_PIXEL_SIZE.y-1086.)<.1){
		tint.a*=1.-smoothstep(.72,.999,min(tint.r,min(tint.g,tint.b)));
	}
	COLOR=tint;
}