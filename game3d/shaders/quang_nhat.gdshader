shader_type spatial;
// Quầng mặt trời vẽ trên tấm phẳng quay về mắt nhìn: hào quang, lưỡi lửa liếm quanh rìa, vòng từ trường, tia dài.
// thuc 1: nhật thực, chỉ còn vòng sáng mảnh, tơ hào quang đỏ và hạt kim cương lóe ở rìa. Rìa đĩa nằm ở bán kính 0.30.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float thuc = 0.0;
uniform float hot = 0.0;
uniform float ngoc = 0.0;              // độ lóe của hạt kim cương
uniform float goc = -0.10;              // hạt kim cương nằm ở góc nào
instance uniform float fade = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float R = length(p), r = R / 0.30, a = atan(p.y, p.x) / TAU;
	float t = TIME, h = r - 1.0;
	float out_ = smoothstep(0.985, 1.01, r);
	float x = max(h, 0.0);
	// lưỡi lửa liếm quanh rìa
	float n1 = texture(noise, vec2(a * 5.0 + 0.10 * sin(t * 0.7 + a * 25.13), x * 0.55 - t * 0.085)).r;
	float n2 = texture(noise, vec2(a * 13.0, x * 1.1 - t * 0.16)).r;
	float f = n1 * 0.65 + n2 * 0.35;
	float tongue = smoothstep(0.40 + x * 0.62, 0.60 + x * 0.62, f + 0.06 * hot) * smoothstep(0.75, 0.0, x);
	// tia dài tỏa ra
	float ray = texture(noise, vec2(a * 3.0 + 0.013 * t, x * 0.05 - t * 0.02)).r * 0.6 + texture(noise, vec2(a * 11.0 - 0.008 * t, x * 0.04)).r * 0.4;
	ray = smoothstep(0.40, 0.78, ray);
	float near = exp(-x * 7.0), mid = exp(-x * 2.1), wide = exp(-x * 0.95);
	// vòng từ trường cong lên khỏi mặt trời
	float loops = 0.0;
	for (int i = 0; i < 4; i++) {
		float k = float(i);
		float ai = fract(k * 0.27 + 0.06);
		float da = (fract(a - ai + 0.5) - 0.5) * TAU;
		float big = 0.17 + 0.07 * sin(k * 2.7 + t * 0.35);
		float d = abs(length(vec2(da * 0.85, h)) - big);
		float grain = 0.45 + 1.1 * smoothstep(0.35, 0.7, texture(noise, vec2(da * 0.9 + t * 0.05 * (k - 1.5), k * 0.31 + h * 0.8)).r);
		loops += exp(-d * d * 2600.0) * grain + exp(-d * d * 300.0) * 0.22 * grain;
	}
	vec3 day = vec3(1.0, 0.40, 0.09) * (near * 1.0 + mid * 0.42) + vec3(1.0, 0.30, 0.05) * wide * (0.10 + 0.42 * ray)
		+ mix(vec3(1.0, 0.72, 0.26), vec3(1.0, 0.16, 0.02), clamp(x * 2.2, 0.0, 1.0)) * tongue * 1.15 + vec3(1.0, 0.48, 0.13) * loops * 0.85;
	day *= 1.0 + 0.7 * hot;
	// nhật thực
	float silk = texture(noise, vec2(a * 7.0 + (n1 - 0.5) * 0.10, x * 0.035 + 0.2)).r;
	silk = smoothstep(0.36, 0.72, silk * 0.65 + ray * 0.35);
	float petal = 0.55 + 0.45 * cos(a * TAU * 2.0 + 0.7);                       // tơ hào quang dài ở hai bên, ngắn trên dưới
	vec3 ecl = vec3(1.0, 0.86, 0.74) * exp(-abs(h) * 55.0) * 1.3 + vec3(1.0, 0.36, 0.20) * exp(-x * 11.0) * 0.95
		+ vec3(1.0, 0.10, 0.05) * exp(-x * mix(3.4, 1.5, petal)) * (0.25 + 1.25 * silk) * 0.85 + vec3(1.0, 0.16, 0.08) * tongue * 0.55 * exp(-x * 6.0) + vec3(1.0, 0.20, 0.10) * loops * 0.40;
	vec3 c = mix(day, ecl * (1.0 + 0.6 * hot), thuc) * out_;
	c *= smoothstep(1.0, 0.62, R);
	if (ngoc > 0.0) {
		vec2 o = p - 0.30 * vec2(cos(goc * TAU), sin(goc * TAU));
		float d = length(o);
		float cross_ = exp(-abs(o.x) * 70.0) * exp(-abs(o.y) * 4.5) + exp(-abs(o.y) * 70.0) * exp(-abs(o.x) * 2.8);
		c += (vec3(1.0, 0.95, 0.86) * exp(-d * d * 900.0) * 2.2 + vec3(1.0, 0.62, 0.36) * exp(-d * 9.0) * 0.9 + vec3(1.0, 0.72, 0.5) * cross_ * 0.9) * ngoc;
	}
	ALBEDO = c * fade;
	ALPHA = clamp(max(c.r, c.g) * 0.55 * fade, 0.0, 1.0) * (1.0 - ngoc * 0.3);
}
