shader_type spatial;
// Dải vẽ từng khung: 0 lụa đỏ Hỗn Thiên Lăng, 1 dây vàng Khổn Tiên Thằng. UV.x dọc dải tính bằng mét, UV.y ngang.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_opaque, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
instance uniform float fade = 1.0;
varying vec3 wn;
void vertex() { wn = NORMAL; }
void fragment() {
	float y = UV.y * 2.0 - 1.0;
	vec3 c; float a;
	if (kind < 0.5) {
		vec3 nn = normalize(wn) * (FRONT_FACING ? 1.0 : -1.0);
		float weave = texture(noise, vec2(UV.x * 0.22, UV.y * 0.9)).r;
		float fold = 0.5 + 0.5 * sin(y * 5.5 + sin(UV.x * 1.3) * 2.2 + weave * 5.0);
		float lit = clamp(dot(nn, normalize(vec3(0.35, 0.80, 0.45))) * 0.5 + 0.5, 0.0, 1.0);
		c = mix(vec3(0.17, 0.004, 0.012), vec3(0.98, 0.115, 0.075), smoothstep(0.10, 0.95, lit * (0.45 + 0.55 * fold) * 1.25));
		c += vec3(1.0, 0.48, 0.36) * pow(lit * fold, 4.0) * 0.75;      // ánh lụa
		float hem = smoothstep(0.80, 0.86, abs(y)) * smoothstep(1.0, 0.97, abs(y));
		c = mix(c, vec3(1.0, 0.76, 0.34) * (0.55 + 0.6 * lit), hem);
		// mây vàng thêu
		float m = texture(noise, vec2(UV.x * 0.5, y * 0.45 + 0.5)).r;
		c = mix(c, vec3(1.0, 0.70, 0.28) * (0.5 + 0.5 * lit), smoothstep(0.018, 0.0, abs(m - 0.55)) * (1.0 - hem) * 0.35);
		a = smoothstep(1.0, 0.96, abs(y));
	} else {
		float z = sqrt(max(1.0 - y * y, 0.0));
		float tw = fract(UV.x * 3.2 + y * 0.55);
		float groove = smoothstep(0.0, 0.20, tw) * smoothstep(1.0, 0.72, tw);
		c = mix(vec3(0.30, 0.13, 0.02), vec3(1.0, 0.74, 0.26), z * (0.35 + 0.65 * groove));
		c += vec3(1.0, 0.92, 0.66) * pow(z * groove, 7.0) * 0.8;
		c += vec3(1.0, 0.62, 0.20) * (0.30 + 0.30 * sin(UV.x * 5.0 - TIME * 16.0));
		a = smoothstep(1.0, 0.90, abs(y));
	}
	if (a * fade < 0.02) { discard; }
	ALBEDO = c * a * fade;
	ALPHA = a * fade;
}
