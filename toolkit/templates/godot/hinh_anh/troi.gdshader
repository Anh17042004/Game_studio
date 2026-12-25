shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
// Vòm trời là một quả cầu lưới, không dùng Sky: Sky động bắt engine dựng lại ánh trời mỗi khung.
global uniform sampler2D van : repeat_enable, filter_linear_mipmap;
global uniform float binh_minh;
uniform vec3 trang = vec3(-0.6, 0.35, -0.6);
uniform vec3 nang = vec3(-0.8, 0.1, -0.5);
varying vec3 h;
float bac(float x, float moc, float mem) { return smoothstep(moc - mem, moc + mem, x); }
float bam(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
// Một dải mây bông: nhiều cục tròn chồng nhau, đáy phẳng. x: có mây, y: phần được chiếu sáng
vec2 may(float a, float e, float so, float day, float co, float hat) {
	vec2 kq = vec2(0.0);
	float x = a * so;
	for (int i = -1; i <= 1; i++) {
		float o = floor(x) + float(i);
		float oc = mod(o, so); // nối khít ở chỗ góc quay hết vòng
		if (bam(vec2(oc, hat)) < 0.42) continue;
		float giua = o + 0.5 + (bam(vec2(oc, hat + 1.0)) - 0.5) * 0.4;
		for (int k = 0; k < 8; k++) {
			float f = float(k) / 7.0 * 2.0 - 1.0;
			float r = co * (0.30 + 0.62 * (1.0 - f * f)) * (0.55 + 0.6 * bam(vec2(oc * 7.0 + float(k), hat + 2.0)));
			vec2 d = vec2((x - giua - f * 0.40) / so * TAU, e - day - r * 0.35);
			float l = length(d);
			float trong = bac(r - l, 0.0, 0.0022) * bac(e, day, 0.0025);
			float sang = bac(r * 0.90 - length(d - vec2(0.12, 0.26) * r), 0.0, 0.004); // phần tối là vành khuyết ở đáy cục mây
			kq = mix(kq, vec2(1.0, sang), trong);
		}
	}
	return kq;
}
void vertex() { h = VERTEX; }
void fragment() {
	vec3 d = normalize(h);
	float e = d.y;
	float a = atan(d.z, d.x) / TAU + 0.5;
	vec3 cao = mix(vec3(0.028, 0.055, 0.19), vec3(0.24, 0.50, 0.80), binh_minh);
	vec3 giua = mix(vec3(0.06, 0.15, 0.38), vec3(0.95, 0.68, 0.60), binh_minh);
	vec3 thap = mix(vec3(0.16, 0.34, 0.56), vec3(1.0, 0.83, 0.55), binh_minh);
	vec3 c = mix(thap, giua, smoothstep(-0.01, 0.16, e));
	c = mix(c, cao, smoothstep(0.10, 0.55, e));
	// Sao: chấm to nhỏ khác nhau, nhấp nháy nhẹ
	vec2 o = vec2(a * 90.0, asin(clamp(e, -1.0, 1.0)) * 16.0);
	vec2 id = floor(o);
	vec2 tam = vec2(bam(id), bam(id + 7.0)) * 0.6 + 0.2;
	float co = mix(0.018, 0.065, pow(bam(id + 3.0), 6.0));
	vec2 l = (fract(o) - tam) * vec2(max(cos(asin(clamp(e, -1.0, 1.0))), 0.2), 1.0);
	float sao = bac(co - length(l), 0.0, 0.008) * step(0.45, bam(id + 11.0));
	sao *= 0.75 + 0.25 * sin(TIME * 2.0 + bam(id) * 30.0);
	c += sao * vec3(0.85, 0.92, 1.0) * (1.0 - binh_minh) * smoothstep(0.03, 0.2, e);
	// Trăng và quầng
	float gt = distance(d, normalize(trang));
	c += vec3(0.20, 0.34, 0.50) * (bac(gt, 0.125, 0.005) * -1.0 + 1.0) * 0.28 * pow(1.0 - binh_minh, 3.0);
	c += vec3(0.20, 0.34, 0.50) * exp(-gt * 5.0) * 0.8 * (1.0 - binh_minh);
	float vet = texture(van, d.xy * 1.9 + 0.2).r;
	vec3 mt = mix(vec3(0.80, 0.88, 0.94), vec3(0.98, 0.99, 0.93), bac(vet, 0.47, 0.03));
	c = mix(c, mt, (1.0 - bac(gt, 0.062, 0.0025)) * pow(1.0 - binh_minh, 2.0));
	// Mặt trời
	float gn = distance(d, normalize(nang));
	c += vec3(1.0, 0.62, 0.25) * exp(-gn * 4.0) * 0.55 * binh_minh;
	c = mix(c, vec3(1.0, 0.97, 0.80), (1.0 - bac(gn, 0.085, 0.004)) * binh_minh);
	// Mây: dải xa nhỏ, dải gần lớn
	float troi_may = TIME * 0.00035;
	vec2 m1 = may(a + troi_may, e, 17.0, 0.022, 0.050, 3.0);
	vec2 m2 = may(a + troi_may * 2.0, e, 8.0, 0.085, 0.105, 9.0);
	vec3 may_toi = mix(vec3(0.13, 0.25, 0.47), vec3(0.86, 0.55, 0.58), binh_minh);
	vec3 may_sang = mix(vec3(0.33, 0.50, 0.73), vec3(1.0, 0.90, 0.78), binh_minh);
	c = mix(c, mix(mix(may_toi, thap, 0.35), mix(may_sang, thap, 0.25), m1.y), m1.x * 0.9);
	c = mix(c, mix(may_toi, may_sang, m2.y), m2.x * 0.95);
	ALBEDO = c;
}
