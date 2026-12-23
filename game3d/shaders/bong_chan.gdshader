shader_type spatial;
// Bóng tiếp đất mềm dưới thân linh thú: một mảng bụng và bốn chân.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
instance uniform float fade = 1.0;
float blob(vec2 p, vec2 c, vec2 r) { vec2 d = (p - c) / r; return exp(-dot(d, d) * 2.0); }
void fragment() {
	vec2 p = (UV - 0.5) * vec2(3.2, 5.2);
	p.x = abs(p.x);
	float k = 0.62 * blob(p, vec2(0.0, 0.1), vec2(0.62, 1.35)) + 0.55 * blob(p, vec2(0.30, -0.72), vec2(0.26, 0.34)) + 0.55 * blob(p, vec2(0.26, 0.86), vec2(0.24, 0.34));
	ALBEDO = vec3(0.006, 0.010, 0.020);
	ALPHA = clamp(k, 0.0, 0.88) * fade;
}
