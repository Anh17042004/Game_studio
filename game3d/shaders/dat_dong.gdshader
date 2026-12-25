shader_type spatial;
// Nền Huyền Thiên Động Phủ: thạch nhũ vàng kem ở hồ bậc thang, cỏ xuân lấm tấm cánh đào ở chỗ khác.
// COLOR.r: thạch nhũ; COLOR.g: gờ hồ; COLOR.b: đá lát sân.
render_mode specular_disabled;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec2 yard = vec2(0.0, 886.0);
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	vec2 g = wp.xz;
	float a = texture(noise, g * 0.05).r, b = texture(noise, g * 0.23 + 0.4).r, d = texture(noise, g * 0.9).r;
	vec3 c = meadow(noise, g) * vec3(1.02, 1.16, 0.96);
	c = mix(c, vec3(0.90, 0.60, 0.66), smoothstep(0.60, 0.72, d * 0.55 + a * 0.45) * 0.55);      // cánh đào rụng
	vec3 t = mix(vec3(0.74, 0.60, 0.40), vec3(0.93, 0.85, 0.68), smoothstep(0.30, 0.66, b * 0.55 + a * 0.45));
	t = mix(t, vec3(0.98, 0.94, 0.84), COLOR.g * 0.7);
	t *= 0.90 + 0.14 * smoothstep(0.35, 0.60, texture(noise, vec2(wp.y * 0.9 + a * 0.4, (g.x + g.y) * 0.05)).r);      // vân lắng từng lớp
	c = mix(c, t, smoothstep(0.30, 0.62, COLOR.r + (b - 0.5) * 0.5));
	vec3 s = stone(noise, cells, g * 1.4, bend(noise, g * 1.4)) * 1.25;
	s = mix(s, meadow(noise, g), smoothstep(0.50, 0.66, a * 0.4 + b * 0.6) * 0.6);
	vec2 y = g - yard; float r = length(y), w = atan(y.y, y.x);                       // sân tròn khắc hoa sen tám cánh, chữ đã mòn
	float petal = 4.6 + 1.5 * abs(cos(w * 4.0)), line = 0.0;
	line = max(smoothstep(0.10, 0.03, abs(r - petal)), smoothstep(0.08, 0.02, abs(r - petal * 0.62)));
	line = max(line, max(smoothstep(0.09, 0.03, abs(r - 1.5)), smoothstep(0.07, 0.02, abs(r - 6.75))));
	line = max(line, smoothstep(0.07, 0.02, abs(fract(w / 6.28318 * 24.0) - 0.5) / 24.0 * 6.28318 * r) * step(6.9, r));
	s = mix(vec3(0.62, 0.62, 0.58), vec3(0.80, 0.77, 0.68), smoothstep(0.35, 0.65, a * 0.5 + b * 0.5)) * (0.88 + 0.2 * d) * mix(1.0, 0.92, step(6.75, r));
	s = mix(s, vec3(0.30, 0.42, 0.40), line * (0.45 + 0.5 * b) * step(r, 9.6));
	s = mix(s, meadow(noise, g) * 1.1, smoothstep(0.58, 0.72, a * 0.4 + b * 0.6) * 0.6);
	c = mix(c, s, smoothstep(0.4, 0.6, COLOR.b));
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(clamp(l, 0.0, 1.0), smoothstep(0.02, 0.40, l), 0.5) * ATTENUATION;
}
