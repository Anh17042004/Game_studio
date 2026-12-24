shader_type spatial;
// Bóng Nguyên Anh: thân hư ảnh bằng linh quang, sáng ở viền, khí cuộn bên trong, tan dần xuống dưới.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform vec3 tint = vec3(0.62, 0.42, 1.0);
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 q;
void vertex() { q = VERTEX; }
void fragment() {
	float v = 1.0 - clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	float n = texture(noise, vec2(q.x * 0.7 + q.z * 0.5, q.y * 0.6 - TIME * 0.22)).r;
	float rim = pow(v, 1.7), veil = smoothstep(0.40, 0.75, n);
	float g = rim * (0.55 + 0.9 * veil) + 0.075 + 0.16 * veil * (0.3 + hot);
	g *= smoothstep(-0.02, 0.42, q.y + (n - 0.5) * 0.25);
	g = min(g, 1.6);
	ALBEDO = (tint * g * (1.05 + 0.8 * hot) + vec3(1.0) * pow(rim, 4.0) * (0.20 + 0.4 * hot)) * fade;
	ALPHA = clamp(g * 0.62, 0.0, 0.72) * min(fade, 1.0);      // che bớt nền để giữa trời sáng vẫn thấy hình
}
