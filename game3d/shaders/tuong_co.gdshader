shader_type spatial;
// Tượng thần thú bằng đá ngàn năm: mảng đẽo, vết nứt, rêu phủ mặt trên, chân tượng ngấm nước độc. Vân bám theo khối tượng.
render_mode diffuse_burley, specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float size = 10.0;
uniform float pool = -22.0;
uniform vec3 eye_glow = vec3(0.0);
uniform vec4 eye_at = vec4(0.0, -99.0, 0.0, 0.1);      // mắt: x (hai bên), y, z, bán kính, tính theo khối tượng
varying vec3 lp;
varying vec3 ln;
#include "res://shaders/bong_tan.gdshaderinc"
varying vec3 wp;
varying vec3 wn;
varying vec4 own;
void vertex() {
	lp = VERTEX * size;
	ln = NORMAL;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	own = COLOR;
}
void fragment() {
	vec3 k = abs(ln);
	vec2 q = k.y > max(k.x, k.z) ? lp.xz : (k.x > k.z ? lp.zy : lp.xy);
	float a = texture(noise, q * 0.047).r, b = texture(noise, q * 0.21 + 0.3).r, p = texture(noise, q * 0.75).r;
	float crack = min(texture(cells, q * 0.030 + a * 0.05).r, 0.4);
	vec3 c = mix(vec3(0.20, 0.215, 0.23), vec3(0.56, 0.545, 0.49), smoothstep(0.30, 0.68, a * 0.55 + b * 0.45));
	c *= 0.80 + 0.40 * smoothstep(0.35, 0.65, p);
	c *= mix(0.40, 1.0, smoothstep(0.004, 0.035, crack));
	c = mix(c, vec3(0.27, 0.185, 0.12), smoothstep(0.58, 0.74, texture(noise, vec2(q.x * 0.22, q.y * 0.030)).r) * 0.45);     // vệt nước chảy
	vec3 n = normalize(wn);
	float m1 = texture(noise, wp.xz * 0.055 + wp.y * 0.04).r;
	float g = smoothstep(0.38, 0.80, n.y + (m1 - 0.47) * 1.7 + (b - 0.5) * 0.7);
	c = mix(c, mix(vec3(0.05, 0.14, 0.085), vec3(0.25, 0.37, 0.13), smoothstep(0.32, 0.70, b * 0.6 + m1 * 0.4)), g * 0.94);
	float low = smoothstep(pool + 12.0, pool, wp.y);
	c *= mix(1.0, 0.55, smoothstep(pool + 3.0, pool, wp.y));
	ALBEDO = c;
	float ed = distance(vec3(abs(lp.x), lp.yz) / size, eye_at.xyz) / eye_at.w;
	float eye = smoothstep(0.10, 0.02, own.a) * smoothstep(1.0, 0.25, ed) * (0.8 + 0.2 * sin(TIME * 1.1));
	EMISSION = vec3(0.08, 0.62, 0.36) * low * low * (0.10 + 0.25 * clamp(0.4 - n.y, 0.0, 1.0)) + eye_glow * eye;
	ROUGHNESS = 1.0;
	lit = dapple(noise, wp);
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(smoothstep(-0.35, 0.95, l), smoothstep(-0.02, 0.24, l), 0.45) * ATTENUATION * lit * 1.35;
}
