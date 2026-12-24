shader_type spatial;
// Thiên thể khổng lồ. nguyet 0: mặt trời plasma sôi, có sợi lửa và vết đen; nguyet 1: trăng máu, tối dần khi che mặt trời.
// Vân tính theo hướng nhìn nên không bị túm ở hai cực khi quả cầu chiếm nửa trời.
render_mode blend_mix, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float nguyet = 0.0;
uniform float hot = 0.0;               // bừng sáng trước cú giáng
uniform float mau = 0.0;               // nhuộm huyết sắc
uniform float dark = 0.0;              // trăng: đã che kín
uniform vec4 cut = vec4(0.0);          // mặt phẳng ép vào chiêu đối phương: hướng và độ lệch, hướng 0 là không ép
uniform vec3 seam = vec3(1.0, 0.8, 0.6);
uniform float burn = 0.0;              // 0 nguyên vẹn, 1 cháy rách hết
instance uniform float fade = 1.0;
void fragment() {
	vec3 n = normalize(NORMAL);
	float mu = clamp(dot(n, VIEW), 0.0, 1.0);
	vec2 q = vec2(atan(n.x, max(n.z, 0.02)), asin(clamp(n.y, -1.0, 1.0))) * 0.30;
	float t = TIME;
	if (nguyet < 0.5) {
		q.x += t * 0.004;
		vec2 w = vec2(texture(noise, q * 1.1 + t * 0.008).r, texture(noise, q * 1.3 + 0.37 - t * 0.007).r) - 0.5;
		float big = texture(noise, q * 0.9 + w * 0.10 + vec2(0.13, t * 0.004)).r;            // vùng hoạt động
		float a = texture(noise, q * 3.1 + w * 0.22 + vec2(0.0, t * 0.010)).r;
		float b = texture(noise, q * 9.0 + w * 0.30 - t * 0.014).r;
		float c = texture(noise, q * 24.0 + w * 0.4 + t * 0.02).r;                              // hạt sôi li ti
		float act = smoothstep(0.50, 0.72, big * 0.6 + a * 0.4);
		float fil = smoothstep(0.050, 0.0, abs(a - 0.45)) * smoothstep(0.52, 0.36, big);       // sợi tối mảnh
		float h = 0.30 + 0.60 * (b - 0.5) + 0.75 * (c - 0.5) + 0.50 * act + 0.30 * (a - 0.5) - 0.26 * fil + 0.55 * hot;
		h *= mix(0.55, 1.0, pow(mu, 0.6));
		vec3 col = mix(vec3(0.16, 0.008, 0.0), vec3(0.80, 0.115, 0.006), smoothstep(-0.05, 0.24, h));
		col = mix(col, vec3(1.35, 0.42, 0.030), smoothstep(0.22, 0.52, h));
		col = mix(col, vec3(2.6, 1.45, 0.28), smoothstep(0.50, 0.95, h));
		col = mix(col, vec3(4.2, 3.0, 1.1), smoothstep(0.90, 1.35, h));
		col += vec3(1.6, 0.50, 0.07) * pow(1.0 - mu, 4.0);                                      // viền sắc cầu
		col = mix(col, vec3(dot(col, vec3(0.42, 0.40, 0.18))) * vec3(1.25, 0.10, 0.06), mau * 0.75);
		ALBEDO = col;
	} else {
		float a = texture(noise, q * 1.7 + 0.21).r;
		float b = texture(noise, q * 5.0 + (a - 0.5) * 0.3).r;
		float c = texture(noise, q * 15.0).r;
		float sea = smoothstep(0.36, 0.60, a * 0.7 + b * 0.3);
		float bump = texture(noise, q * 5.0 + (a - 0.5) * 0.3 + vec2(-0.012, 0.014)).r - b;      // hắt sáng từ một phía cho có khối
		vec3 col = mix(vec3(0.10, 0.006, 0.006), vec3(0.62, 0.075, 0.045), sea) * (0.72 + 0.55 * c);
		col += vec3(0.75, 0.16, 0.09) * clamp(bump * 4.0, -0.35, 0.8) * sea;
		col *= 0.25 + 0.85 * pow(mu, 0.7);
		col = mix(col, col * 0.045 + vec3(0.004, 0.001, 0.002), dark);
		col += vec3(1.0, 0.13, 0.05) * pow(1.0 - mu, 6.0) * mix(0.55, 0.9, dark);
		ALBEDO = col;
	}
	if (dot(cut.xyz, cut.xyz) > 0.0) {
		float out_ = dot((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, cut.xyz) - cut.w;
		if (out_ > 0.0) discard;
		float n9 = texture(noise, q * 7.0 + t * 0.12).r;
		ALBEDO += seam * (exp(out_ * 0.55) * (0.35 + 0.9 * n9) + exp(out_ * 2.6) * 1.6);
	}
	if (burn > 0.0) {
		float hole = texture(noise, q * 2.3 + 0.61).r * 0.65 + texture(noise, q * 8.0 + 0.17).r * 0.35 - mix(0.22, 0.80, burn);
		if (hole < 0.0) discard;
		ALBEDO += seam * vec3(2.4, 1.7, 1.1) * exp(-hole * 26.0) + seam * 0.6 * burn;
	}
	ALPHA = fade;
}
