shader_type spatial;
// Đuôi khí sau nắm đấm: trục vàng kim chói ở giữa, sáu dải lụa mảnh trầm màu quấn quanh. COLOR.r: dải số mấy (1.0 là trục).
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
const vec3 HI[6] = {vec3(0.86, 0.60, 0.24), vec3(0.22, 0.44, 0.60), vec3(0.62, 0.15, 0.09), vec3(0.24, 0.44, 0.19), vec3(0.34, 0.24, 0.56), vec3(0.68, 0.32, 0.08)};
void vertex() {
	float x = -TIME * 4.0 * step(COLOR.r, 0.95) , c = cos(x), s = sin(x);
	VERTEX.xz = mat2(vec2(c, s), vec2(-s, c)) * VERTEX.xz;
	NORMAL.xz = mat2(vec2(c, s), vec2(-s, c)) * NORMAL.xz;
}
void fragment() {
	float y = UV.y;
	if (COLOR.r > 0.95) {
		float n = texture(noise, vec2(UV.x * 2.0, y * 0.9 - TIME * 3.0)).r;
		float f = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.4);
		float v = f * (0.55 + 0.75 * n) * pow(1.0 - y, 1.1) * smoothstep(0.0, 0.03, y) * fade;
		ALBEDO = (vec3(1.0, 0.68, 0.26) * v + vec3(1.0, 0.93, 0.76) * pow(f, 3.0) * v * 0.9);
		ALPHA = v * 0.55;
	} else {
		int i = int(COLOR.r * 6.0 + 0.5);
		float mid = 1.0 - abs(UV.x - 0.5) * 2.0;
		float n = texture(noise, vec2(UV.x * 0.35 + float(i) * 0.17, y * 1.6 - TIME * 1.4)).r;
		float v = smoothstep(0.0, 0.35, mid) * smoothstep(0.24, 0.55, n + 0.12) * pow(1.0 - y, 0.9) * smoothstep(0.0, 0.10, y) * fade;
		ALBEDO = (mix(HI[i], vec3(0.55, 0.38, 0.17), 0.30) * (0.45 + 0.6 * n) + vec3(0.85, 0.66, 0.36) * pow(mid, 5.0) * 0.45) * v;
		ALPHA = v * 0.72;
	}
}
