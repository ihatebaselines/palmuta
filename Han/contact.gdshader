shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;

// The Compatibility renderer provides depth but no normal buffer. Compare the
// two horizons along each diameter so slopes cancel on flat boards and walls.
uniform sampler2D depths : hint_depth_texture, filter_nearest, repeat_disable;
varying vec2 inverse_z;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
	inverse_z = vec2(INV_PROJECTION_MATRIX[2].w, INV_PROJECTION_MATRIX[3].w);
}

float depth_at(vec2 uv) {
	float z = textureLod(depths,uv,0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	z = z*2.0-1.0;
#endif
	return 1.0 / max(z*inverse_z.x + inverse_z.y, .0001);
}

float valley(vec2 uv, vec2 delta, float depth, float radius) {
	vec2 gap=depth-vec2(depth_at(uv+delta), depth_at(uv-delta));
	vec2 slope=gap*inversesqrt(gap*gap+vec2(radius*radius));
	float near_edge=1.0-smoothstep(.12, .55, max(gap.x,gap.y));
	return clamp(slope.x+slope.y-.088,0.,1.0)*near_edge;
}

void fragment() {
	vec2 uv=SCREEN_UV;
	float d=depth_at(uv);
	vec2 proj=vec2(PROJECTION_MATRIX[0][0],abs(PROJECTION_MATRIX[1][1]))*.5;
	float radius=clamp(.015*d,.014,.067);
	vec2 step_uv=proj*radius/d;
	float occlusion=0.;
	// A fixed pattern avoids shimmer on moving cameras without temporal history.
	for (int i=0; i<4; i++) {
		float angle=.785398*float(i);
		vec2 dir=vec2(cos(angle),sin(angle));
		occlusion+=valley(uv,dir*step_uv,d,radius);
		occlusion+=.85*valley(uv,vec2(.924*dir.x-.383*dir.y,.383*dir.x+.924*dir.y)*step_uv*2.85,d,radius*2.85);
	}
	ALBEDO=vec3(.008,.003,.006);
	ALPHA=min(.61,occlusion*.126)*(1.-smoothstep(8.,16.,d));
}
