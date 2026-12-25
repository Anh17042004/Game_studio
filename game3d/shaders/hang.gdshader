shader_type spatial;
// Lòng hang: đá ẩm vân lớp, rêu lác đác chỗ bằng, vũng ướt bóng, ánh nước linh tuyền gợn lên vách và trần.
// COLOR.r: độ sáng khe đá.
render_mode specular_disabled;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec3 tint = vec3(0.62, 0.82, 0.92);
uniform vec3 spring = vec3(0.0);       // tâm linh tuyền
uniform float grain = 1.0;
uniform float dim = 1.0;
uniform float lift = 0.0;              // khối đá rời không có độ sáng khe trong COLOR
varying float lit;
varying vec3 wp;
varying vec3 wn;
void vertex() { lit = mix(COLOR.r, 0.95, lift); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 n = normalize(wn);
	vec3 a = abs(n);
	float flat_ = smoothstep(0.60, 0.80, a.y);
	vec2 uv = mix(mix(wp.zy, wp.xy, step(a.x, a.z)), wp.xz, step(0.70, a.y)) * grain;
	vec2 q = bend(noise, uv);
	vec3 c = stone(noise, cells, uv * 1.25, q * 1.25);
	float g0 = dot(c, vec3(0.34, 0.5, 0.16));
	c = mix(c, vec3(g0), 0.55) * tint * mix(0.42, 1.12, lit);
	float big = texture(noise, uv * 0.031 + 0.2).r, mid = texture(noise, uv * 0.13).r, fine = texture(noise, uv * 0.61).r;
	// lớp trầm tích ngang trên vách, vệt nước chảy dọc
	float strata = smoothstep(0.42, 0.60, texture(noise, vec2(uv.x * 0.02, wp.y * 0.21 + big * 0.5)).r);
	float drip = smoothstep(0.52, 0.70, texture(noise, vec2(uv.x * 0.36, wp.y * 0.022)).r);
	c *= mix(mix(0.80, 1.14, strata) * mix(1.0, 0.66, drip), 1.0, flat_);
	float grit = texture(noise, uv * 2.3).r, crack = texture(cells, uv * 0.42 + (mid - 0.5) * 0.12).r;
	c *= mix(0.80, 1.16, smoothstep(0.35, 0.65, fine)) * mix(0.74, 1.20, smoothstep(0.36, 0.64, grit));
	c *= mix(1.0, mix(0.50, 1.0, smoothstep(0.0, 0.07, crack)), 0.75 * flat_);      // khe nứt giữa các phiến đá nền
	// nền: rêu thành mảng, chỗ trũng ướt sẫm
	float moss = flat_ * smoothstep(0.54, 0.64, big * 0.55 + mid * 0.33 + grit * 0.12) * step(0.0, n.y);
	c = mix(c, vec3(0.050, 0.150, 0.075) * mix(0.6, 1.7, smoothstep(0.35, 0.7, fine * 0.4 + grit * 0.6)), moss * 0.85);
	float wet = flat_ * smoothstep(0.50, 0.40, big * 0.55 + mid * 0.45) * step(0.0, n.y);
	c *= mix(1.0, 0.55, wet);
	ALBEDO = c * 1.55 * dim;
	ROUGHNESS = 1.0;
	// ánh nước gợn: vân tế bào trôi, đậm quanh linh tuyền rồi nhạt dần
	float d = length((wp - spring) * vec3(1.0, 0.8, 1.0));
	vec2 r = (abs(n.y) > 0.7 ? wp.xz : vec2(wp.x + wp.z, wp.y)) * 0.16;
	vec2 w = vec2(texture(noise, r * 0.7 + TIME * 0.021).r, texture(noise, r * 0.7 - TIME * 0.017 + 0.4).r) - 0.5;
	float ca = smoothstep(0.13, 0.0, texture(cells, r + w * 0.22).r);
	float near = smoothstep(21.0, 3.0, d);
	vec3 e = vec3(0.10, 0.52, 0.50) * (0.13 + 0.85 * ca) * near * near * mix(1.0, 0.45, flat_);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	e += vec3(0.10, 0.30, 0.34) * rim * (0.20 + wet * 1.3) * (0.4 + 0.6 * near);
	EMISSION = e * (0.35 + 0.65 * lit) * dim;
}
