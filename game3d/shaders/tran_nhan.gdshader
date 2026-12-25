shader_type spatial;
// Trận nhãn: đĩa sáng khắc trên mặt sân, hai vành, tám quẻ xoay ngược nhau, giữa là linh khí cuộn theo màu của hệ. lit: 0 chưa giẫm, 1 đã giẫm đúng.
render_mode unshaded, shadows_disabled, depth_draw_never, fog_disabled, blend_premul_alpha, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform float lit = 0.0;
float ring(float r, float at, float w) { return smoothstep(w, w * 0.35, abs(r - at)); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x);
	float k = ring(r, 0.93, 0.035) + ring(r, 0.60, 0.030);
	float b = fract((a + TIME * 0.25) / 6.28318 * 8.0), row = floor((r - 0.665) / 0.075);
	float seg = step(0.12, b) * step(b, 0.88) * step(0.0, row) * step(row, 2.0) * smoothstep(0.036, 0.022, abs(r - 0.665 - (row + 0.5) * 0.075));
	float yin = step(1.0, mod(floor((a + TIME * 0.25) / 6.28318 * 8.0) + row, 2.0));
	k += seg * (1.0 - yin * step(abs(b - 0.5), 0.07)) * 0.85;
	float swirl = texture(noise, vec2(a / 6.28318 * 2.0 + r * 0.8 - TIME * 0.12, r * 0.6 + TIME * 0.10)).r;
	float core = smoothstep(0.58, 0.0, r) * (0.35 + 1.1 * smoothstep(0.36, 0.66, swirl));
	float fill = smoothstep(1.0, 0.94, r) * 0.42;
	float glow = k * (0.95 + 0.6 * lit) + core * (0.55 + 0.9 * lit);
	ALBEDO = tint * glow + vec3(1.0) * k * 0.22 + tint * 0.10 * fill;
	ALPHA = clamp(fill + k * 0.6, 0.0, 0.92);
}
