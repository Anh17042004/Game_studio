shader_type spatial;
// Lá bùa định thân: giấy vàng cũ, khung triện đỏ, nét phù chạy dọc, mép cháy sáng.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 2.1);          // nửa rộng 0.5, nửa cao 1.05
	vec2 q = abs(p);
	float n = texture(noise, UV * vec2(0.6, 1.2)).r;
	float edge = max(q.x - 0.36, q.y - 0.90) + (n - 0.5) * 0.03;
	float body = smoothstep(0.010, -0.010, edge);
	vec3 paper = mix(vec3(0.95, 0.72, 0.26), vec3(1.0, 0.88, 0.50), n) * (1.0 - 0.25 * smoothstep(-0.10, 0.0, edge));
	float frame = smoothstep(0.012, 0.0, abs(edge + 0.055)) + smoothstep(0.007, 0.0, abs(edge + 0.085));
	// đầu và chân bùa: ba chấm, nét xoắn
	float dots = 0.0;
	for (int i = -1; i < 2; i++) { dots += smoothstep(0.040, 0.026, length(p - vec2(float(i) * 0.13, -0.72))); }
	float coil = smoothstep(0.018, 0.004, abs(p.x - 0.13 * sin(p.y * 26.0) * smoothstep(0.80, 0.50, abs(p.y - 0.0))) - 0.004) * step(0.40, p.y) * step(p.y, 0.76);
	float lead = smoothstep(0.016, 0.004, abs(p.x)) * step(-0.66, p.y) * step(p.y, -0.46);
	float ink = clamp(frame + dots + coil + lead, 0.0, 1.0);
	vec3 c = mix(paper, vec3(0.72, 0.05, 0.02), ink);
	c += vec3(1.0, 0.55, 0.12) * hot * (0.25 + ink * 0.9);
	float halo = exp(-max(edge, 0.0) * 13.0) * (1.0 - body) * (0.30 + 0.35 * hot) * smoothstep(0.5, 0.40, q.x) * smoothstep(1.05, 0.94, q.y);
	ALBEDO = (c * body + vec3(1.0, 0.66, 0.22) * halo) * fade;
	ALPHA = body * fade;
}
