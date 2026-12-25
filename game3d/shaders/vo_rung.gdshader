shader_type spatial;
// Vỏ cổ thụ Nam Cương: thớ vỏ xoắn sâu, rêu nhung phủ mặt trên, chân cây hắt ánh lục của hồ độc. UV tính bằng mét: quanh thân, dọc thân. COLOR.r: khe tối 0..1.
render_mode specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec3 dark : source_color = vec3(0.105, 0.085, 0.10);
uniform vec3 pale : source_color = vec3(0.37, 0.285, 0.235);
uniform vec3 moss_a : source_color = vec3(0.045, 0.135, 0.085);
uniform vec3 moss_b : source_color = vec3(0.205, 0.325, 0.110);
uniform float moss = 1.0;
uniform float pool = -22.0;             // mặt hồ độc
uniform vec3 toxic = vec3(0.08, 0.62, 0.36);
uniform vec3 inner = vec3(0.0);        // gỗ trong lòng cây hắt sáng vàng
uniform float big = 1.0;                // vân to ra theo cỡ cây
#include "res://shaders/bong_tan.gdshaderinc"
varying vec3 wp;
varying vec3 wn;
float bark(vec2 q, float w) {
	float a = texture(noise, vec2(q.x * 0.16 + w * 0.22, q.y * 0.020)).r;
	float b = texture(noise, vec2(q.x * 0.47 + w * 0.12, q.y * 0.055 + 0.4)).r;
	float ridge = 1.0 - abs(texture(noise, vec2(q.x * 0.105 + w * 0.30, q.y * 0.0085 + 0.2)).r * 2.0 - 1.0) * 2.2;
	return a * 0.42 + b * 0.30 + 0.28 * clamp(ridge, 0.0, 1.0);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	if (COLOR.g + (texture(noise, UV * 0.021).r - 0.5) * 0.22 > 0.5) discard;      // cửa hang khoét vào thân
	vec2 q = UV / big;
	float w = texture(noise, q * vec2(0.030, 0.022)).r;
	float h = bark(q, w);
	float far = -VERTEX.z;
	vec3 c = mix(dark, pale, smoothstep(0.32, 0.66, h));
	c = mix(c, pale * vec3(1.32, 1.22, 1.08), smoothstep(0.60, 0.74, h) * 0.45);
	c *= mix(0.26, 1.0, smoothstep(0.30, 0.50, h));
	c = mix(c, c * vec3(0.72, 0.92, 1.10), smoothstep(0.42, 0.62, w) * 0.5);
	vec3 n = normalize(wn);
	float m1 = texture(noise, wp.xz * 0.060 + wp.y * 0.031).r, m2 = texture(noise, wp.xz * 0.31 + wp.y * 0.17).r;
	float m3 = texture(noise, wp.xz * 1.35 + wp.y * 0.6).r;
	float g = smoothstep(0.10, 0.72, n.y + (m1 - 0.46) * 2.1 + (m2 - 0.5) * 0.7) * moss;
	vec3 mo = mix(moss_a, moss_b, smoothstep(0.30, 0.72, m1 * 0.36 + m2 * 0.34 + m3 * 0.34 + n.y * 0.08));
	mo = mix(mo, vec3(0.11, 0.33, 0.30), smoothstep(0.56, 0.72, texture(noise, wp.xz * 0.017 + 0.3).r) * 0.5);
	g *= 1.0 - 0.85 * smoothstep(0.35, 0.65, COLOR.b * 0.75 + (m2 - 0.5) * 0.9 + (m1 - 0.5) * 0.8);      // lối mòn giữa cầu lộ vỏ cây
	c = mix(c, mo, clamp(g, 0.0, 0.96));
	c *= mix(0.30, 1.0, COLOR.r);
	if (far < 60.0) {                   // thớ vỏ nổi khối khi nhìn gần
		float k = (h * (1.0 - g) + (m2 * 0.6) * g) * smoothstep(60.0, 20.0, far) * 0.32;
		vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
		vec3 r1 = cross(dy, NORMAL), r2 = cross(NORMAL, dx);
		float det = dot(dx, r1);
		vec3 gr = sign(det) * (dFdx(k) * r1 + dFdy(k) * r2);
		NORMAL = normalize(abs(det) * NORMAL - clamp(gr, vec3(-abs(det) * 1.6), vec3(abs(det) * 1.6)));
	}
	float low = smoothstep(pool + 17.0, pool - 1.0, wp.y);
	ALBEDO = c;
	EMISSION = toxic * low * low * (0.10 + 0.26 * clamp(0.45 - n.y, 0.0, 1.0)) * (0.55 + 0.9 * h) + inner * (0.25 + 0.9 * h) * (0.45 + 0.55 * clamp(0.5 - n.y * 0.5, 0.0, 1.0));
	ROUGHNESS = 1.0;
	lit = dapple(noise, wp);
}
void light() {
	float l = dot(NORMAL, LIGHT);
	float s = mix(smoothstep(-0.35, 0.95, l), smoothstep(-0.02, 0.24, l), 0.45);
	float rim = pow(max(dot(-VIEW, LIGHT), 0.0), 2.0) * pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 3.0) * 1.1;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (s + rim) * ATTENUATION * lit * 1.35;
}
