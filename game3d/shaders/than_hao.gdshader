shader_type spatial;
// Lớp hư ảnh ôm ngoài thân khổng lồ: vỏ nở ra quanh người, cháy như lửa linh lực, tan mềm ở mép ngoài.
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.66, 0.24);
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
void vertex() {
	lp = VERTEX;
	float n = textureLod(noise, vec2(VERTEX.x + VERTEX.z * 0.7, VERTEX.y * 0.8 - TIME * 0.55), 0.0).r;
	VERTEX += sway * COLOR.r * 0.040;
	float near = smoothstep(0.17, 0.36, off_hair(VERTEX));
	VERTEX += (NORMAL * (0.022 + 0.060 * n) + vec3(0.0, 0.05 * n, 0.0)) * mix(0.25, 1.0, near);
}
void fragment() {
	float v = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float band = smoothstep(0.0, 0.30, v) * smoothstep(0.80, 0.25, v);
	float n = texture(noise, vec2(lp.x * 1.1 + lp.z * 0.8, lp.y * 0.9 - TIME * 0.7)).r;
	ALBEDO = tint * band * smoothstep(0.30, 0.72, n) * 0.55 * glow * mix(0.03, 1.0, smoothstep(0.17, 0.36, off_hair(lp)));
}
