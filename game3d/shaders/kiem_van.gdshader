shader_type spatial;
// Trận đồ kiếm văn giữa vầng kiếm: tám mũi kiếm nét mảnh xoay chậm, vành khắc, lõi linh quang tụ dần; ngoài là vành mờ đỡ các tầng kiếm.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 0.0;
instance uniform float suck = 0.0;     // 0..1 linh quang dồn vào tâm
float line(float d, float w) { return smoothstep(w, w * 0.25, abs(d)); }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * 9.6;
	float r = length(p), a = atan(p.y, p.x);
	float v = line(r - 2.45, 0.045) + 0.7 * line(r - 2.18, 0.028) + 0.6 * line(r - 1.12, 0.03);
	float cell = (a - TIME * 0.35) / TAU * 48.0;
	v += step(2.23, r) * step(r, 2.40) * step(abs(fract(cell) - 0.5), 0.27) * step(0.35, fract(sin(floor(cell) * 41.3) * 713.1)) * 0.7;
	// tám thanh kiếm vẽ nét, mũi quay ra
	float seg = (a + TIME * 0.28) / TAU * 8.0;
	float t = (fract(seg) - 0.5) * TAU / 8.0;
	vec2 q = vec2(sin(t), cos(t)) * r;
	float half_w = 0.10 * smoothstep(2.12, 1.70, q.y) * step(0.62, q.y) + 0.0;
	v += line(abs(q.x) - half_w, 0.028) * step(0.62, q.y) * step(q.y, 2.12) * 0.9;
	v += line(q.y - 0.72, 0.035) * step(abs(q.x), 0.24) * 0.9;
	for (int i = 0; i < 3; i++) { v += 0.16 * line(r - (4.15 + float(i) * 1.45), 0.035); }
	float ray = texture(noise, vec2(a / TAU * 6.0, r * 0.10 + TIME * 0.5)).r;
	float pull = smoothstep(0.52, 0.85, ray) * smoothstep(6.5, 1.0, r) * 0.32 * suck;
	float core = exp(-r * r * 2.4) * (0.55 + 0.9 * suck) + exp(-r * 0.85) * 0.22;
	ALBEDO = (vec3(0.34, 0.70, 1.0) * (v + pull) + mix(vec3(0.30, 0.62, 1.0), vec3(0.95, 0.98, 1.0), core * 0.6) * core) * fade;
}
