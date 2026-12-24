// Đường bay của bầy kiếm Quy Khư, dùng chung cho thân kiếm và vệt sáng.
uniform vec3 hole;                 // tâm hắc động, tính từ chỗ đặt
uniform float suck = 0.0;          // 0..1 cả bầy bị nuốt
uniform float storm = 0.0;         // giây từ lúc phun
uniform float land_r = 11.0;
uniform float wake = 9.0;          // giây kiếm cắm dưới đất bừng sáng trước khi nổ
vec3 inward(float k, vec4 c) {
	float a = c.y * TAU + k * k * 9.0 + k * 1.5;
	float r = mix(15.0 + 17.0 * c.z, 0.2, pow(k, 1.35));
	float y = mix(-1.5 + 7.0 * c.w * c.w, hole.y, smoothstep(0.0, 0.85, k));
	return vec3(cos(a) * r, y, sin(a) * r) + vec3(hole.x, 0.0, hole.z) * k;
}
vec3 outward(float t, vec4 c) {
	// bung thành vành xoáy quanh hắc động rồi trút xuống theo hình trôn ốc từ tâm ra rìa
	float born = c.w * 0.25, fall = 0.75 + c.x * 1.15, q = clamp((t - fall) / 0.22, 0.0, 1.0);
	float a = c.y * TAU + (t - born) * (3.4 - 1.2 * c.z);
	float r = (5.0 + 11.0 * c.z) * smoothstep(0.0, 0.40, t - born);
	vec3 up = hole + vec3(cos(a) * r, (c.w - 0.5) * 5.0 + 1.5 * sin(a * 2.0), sin(a) * r);
	float la = c.x * 31.0 + c.y * 0.9, lr = land_r * sqrt(c.x * 0.92 + 0.08 * c.z);
	return mix(up, vec3(cos(la) * lr, 0.9 + 0.5 * c.w, sin(la) * lr), q * q);
}
void fly(vec4 c, out vec3 p, out vec3 d, out float big, out float evil, out float heat) {
	big = 2.6 + 2.2 * c.w * c.w;
	evil = step(0.0001, storm);
	if (evil < 0.5) {
		float k = clamp(suck * 1.9 - c.x * 0.9, 0.0, 1.0);
		p = inward(k, c); d = normalize(inward(k + 0.01, c) - p + vec3(0.0001));
		d = normalize(mix(vec3(0.0, 1.0, 0.0), d, smoothstep(0.0, 0.08, k)));
		big *= smoothstep(0.0, 0.05, suck) * (1.0 - smoothstep(0.93, 1.0, k));
		heat = smoothstep(0.55, 0.95, k);
	} else {
		p = outward(storm, c); vec3 n = outward(storm + 0.012, c) - p;
		float stuck = step(0.97 + c.x * 1.15, storm);
		vec3 lean = normalize(vec3((c.z - 0.5) * 0.7, -1.0, (fract(c.w * 17.0) - 0.5) * 0.7));
		d = stuck > 0.5 ? lean : normalize(n + vec3(0.0001));
		big *= 1.75 * smoothstep(c.w * 0.25, c.w * 0.25 + 0.12, storm);
		heat = 1.0 - 0.75 * stuck * smoothstep(0.0, 0.8, storm - 0.97 - c.x * 1.15);
		heat = max(heat, smoothstep(wake - 0.55, wake, storm) * exp(-max(storm - wake, 0.0) * 1.4) * 1.6) + 0.12;
	}
}
