shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D movie : source_color, filter_linear, repeat_disable;

void fragment() {
	vec2 p = UV - 0.5;
	vec2 film = vec2(p.x*64.0/27.0, p.y) + 0.5;
	vec3 col = texture(movie,clamp(film, vec2(0.), vec2(1.))).rgb;
	if (abs(film.x-0.5) > 0.5) {
		col = texture(movie,vec2(0.5-p.x,p.y*0.8+0.5)).rgb*0.046+vec3(0.008,0.013,0.022);
	}
	float lines = 0.965 + 0.035 * cos(UV.y*1508.0 + TIME);
	ALBEDO = col * lines * (1.13-dot(p,p)*0.84) + vec3(0.009,0.016,0.027) * smoothstep(0.16,0.43,length(p-vec2(0.16,0.16)));
}