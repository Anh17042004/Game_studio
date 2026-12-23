shader_type spatial;
// Vòng kiếm trận sau lưng: ba vành, vạch khắc và ngôi sao năm cánh, quay ngược chiều nhau.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.78, 0.40);
instance uniform float age = 0.0;
float line(float d, float w) { return smoothstep(w, w * 0.25, abs(d)) + 0.22 * smoothstep(w * 7.0, 0.0, abs(d)); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x);
	float open = smoothstep(0.0, 0.22, age);
	r /= mix(0.55, 1.0, open);
	float a1 = a + age * 2.4, a2 = a - age * 3.2;
	float v = line(r - 0.93, 0.010) + line(r - 0.78, 0.007) + line(r - 0.42, 0.008);
	float cell = floor((a1 / TAU + 0.5) * 36.0);
	float in_cell = abs(fract((a1 / TAU + 0.5) * 36.0) - 0.5);
	float h = fract(sin(cell * 47.3) * 917.7);
	v += step(0.80, r) * step(r, 0.80 + 0.03 + 0.08 * h) * smoothstep(0.34, 0.20, in_cell) * 0.8;
	float s = TAU / 5.0;
	for (int i = 0; i < 5; i++) {
		float b = a2 + s * float(i);
		vec2 q = r * vec2(cos(b), sin(b));
		v += line(q.y - 0.24, 0.007) * step(abs(q.x), 0.74) * step(r, 0.78) * 0.7;
	}
	v *= step(r, 1.0) * open * (1.0 - smoothstep(0.65, 1.0, age));
	ALBEDO = tint * v * 0.52;
}
