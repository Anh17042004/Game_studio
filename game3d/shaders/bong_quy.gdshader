shader_type spatial;
// Bóng tiếp đất dưới bụng rùa và bốn chân.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float fade = 1.0;
float blob(vec2 p, vec2 c, vec2 r) { vec2 d = (p - c) / r; return exp(-dot(d, d) * 2.0); }
void fragment() {
	vec2 p = (UV - 0.5) * vec2(6.4, 8.0);
	p.x = abs(p.x);
	float k = 0.80 * blob(p, vec2(0.0), vec2(1.7, 2.2)) + 0.75 * blob(p, vec2(1.32, -1.35), vec2(0.62, 0.72)) + 0.75 * blob(p, vec2(1.32, 1.0), vec2(0.62, 0.72));
	ALBEDO = vec3(0.003, 0.008, 0.014);
	ALPHA = clamp(k, 0.0, 0.90) * fade;
}
