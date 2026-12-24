shader_type spatial;
// Tượng Ma Tôn bằng đá núi lửa: nứt nẻ, gờ mòn bắt sáng, máu rỉ thành vệt từ mắt và miệng, mắt và khe nứt âm ỉ đỏ.
// COLOR như tượng nặn: r bóng hốc, g chất liệu (3 mắt, 4 họng, 5 vàng, 2 răng, 1 sừng), a độ lồi.
render_mode specular_schlick_ggx, diffuse_burley;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float floor_y = 0.5;
uniform float dim = 1.0;
uniform float awake = 0.0;             // mở mắt khi có người động vào huyết châu
varying vec3 q;
varying vec3 wn;
varying vec3 wp;
varying flat int mt;
void vertex() { mt = int(COLOR.g * 255.0 / 32.0); q = VERTEX; wn = NORMAL; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 n = normalize(wn), w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	vec3 p = q * 7.0;
	vec2 uv = w.z > max(w.x, w.y) ? p.xy : (w.x > w.y ? p.zy : p.xz);
	float a = texture(noise, uv * 0.060).r, b = texture(noise, uv * 0.31 + 0.4).r, d = texture(noise, uv * 1.1).r;
	float crack = min(texture(cells, bend(noise, uv) * 0.045).r, 0.4);
	vec3 c = mix(vec3(0.050, 0.043, 0.050), vec3(0.20, 0.165, 0.165), smoothstep(0.30, 0.68, a * 0.5 + b * 0.35 + d * 0.15));
	if (mt == 1 || mt == 2) c = mix(vec3(0.11, 0.080, 0.075), vec3(0.33, 0.25, 0.21), b);
	if (mt == 5) c = mix(vec3(0.10, 0.075, 0.05), vec3(0.30, 0.17, 0.085), smoothstep(0.35, 0.7, b));
	c *= mix(0.30, 1.0, smoothstep(0.05, 0.75, COLOR.r));
	c = mix(c, vec3(0.36, 0.28, 0.26), smoothstep(0.56, 0.76, COLOR.a + (b - 0.5) * 0.2) * 0.55);
	c *= mix(0.35, 1.0, smoothstep(0.004, 0.045, crack));
	// máu rỉ: vệt dọc loang từ hốc mắt, khóe miệng xuống ngực
	float run = texture(noise, vec2(q.x * 0.95 + a * 0.10, q.y * 0.045 + 0.2)).r;
	float blood = smoothstep(0.55, 0.62, run + 0.05 * b) * smoothstep(0.1, 0.5, n.z) * smoothstep(0.9, 0.3, q.y) * 0.9;
	float tide = smoothstep(floor_y + 3.2, floor_y + 0.4, wp.y + (a - 0.5) * 3.0);
	blood = max(blood, tide);
	c = mix(c, vec3(0.20, 0.006, 0.010) * (0.6 + 0.8 * b), blood);
	vec3 e = vec3(0.0);
	float beat = 0.75 + 0.25 * sin(TIME * 1.3);
	if (mt == 3) e = vec3(1.0, 0.13, 0.03) * (0.9 + 1.1 * awake) * beat;
	if (mt == 4) { e = vec3(0.70, 0.05, 0.02) * (0.5 + b) * beat; c *= 0.3; }
	e += vec3(1.0, 0.14, 0.03) * smoothstep(0.045, 0.008, crack) * smoothstep(0.50, 0.64, a) * (0.55 + 0.9 * awake) * beat;
	ALBEDO = c;
	EMISSION = e * dim;
	ROUGHNESS = mix(0.92, 0.28, blood);
	SPECULAR = mix(0.2, 0.6, blood);
}
