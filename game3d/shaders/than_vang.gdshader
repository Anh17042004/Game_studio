shader_type spatial;
// Linh quang phủ thân khổng lồ: viền vàng kim dày, kinh mạch sáng chảy ngược lên, giữ nguyên mặt mũi và vải áo.
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.72, 0.30);
instance uniform vec3 sway = vec3(0.0);
instance uniform vec3 robe = vec3(1.0);   // giữ chỗ, trùng thứ tự với nhan_vat
instance uniform float hit = 0.0;         // giữ chỗ
instance uniform float glow = 0.0;
uniform vec3 head = vec3(0.0, 1.70, 0.0);   // vị trí đầu theo tư thế hiện tại
uniform vec3 nape = vec3(0.0, 1.25, -0.16);  // chỗ đuôi tóc xõa xuống lưng
float off_hair(vec3 p) {
	vec3 d = nape - head;
	return distance(p, head + d * clamp(dot(p - head, d) / max(dot(d, d), 0.0001), 0.0, 1.0));
}
varying vec3 lp;
varying float skin;
void vertex() {
	lp = VERTEX; skin = COLOR.g;
	float w = COLOR.r, t = TIME * 2.1 + COLOR.b * 6.28;
	VERTEX += sway * w * 0.040 + vec3(sin(t) * 0.008, 0.0, cos(t * 0.8) * 0.010) * w + NORMAL * sin(t * 3.1 + VERTEX.y * 12.0) * 0.004 * w * min(length(sway), 7.0);
	VERTEX.y += w * min(length(sway), 6.0) * 0.010;
}
void fragment() {
	float v = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float f = pow(1.0 - v, 2.1);
	float n = texture(noise, vec2(lp.x * 1.3 + lp.z, lp.y * 0.7 - TIME * 0.35)).r;
	float m = texture(noise, vec2(lp.x * 0.75 - lp.z * 0.6, lp.y * 0.55 - TIME * 0.05)).r;
	float vein = smoothstep(0.016, 0.0, abs(m - 0.5)) + 0.30 * smoothstep(0.060, 0.0, abs(m - 0.5));
	float run = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(lp.y * 5.0 - TIME * 4.2), 2.0);
	vec3 c = tint * f * (0.60 + 0.9 * smoothstep(0.30, 0.75, n));
	c += vec3(1.0, 0.94, 0.78) * pow(f, 3.0) * 0.55;
	c += tint * vein * run * mix(0.75, 0.30, skin);
	c += tint * 0.07;
	ALBEDO = c * glow * mix(0.16, 1.0, smoothstep(0.12, 0.27, off_hair(lp))) + tint * 0.20 * skin * glow;   // đầu và tóc nhiều lớp chồng nhau nên phải nhẹ hơn
}
