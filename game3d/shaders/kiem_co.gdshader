shader_type spatial;
// Cự kiếm cổ: thép xỉn, đá hay sắt rỉ. Gờ lưỡi bắt sáng, khe sẫm, rêu bám mặt trên và quanh chắn tay, chữ khắc trong rãnh giữa thở ánh lam, chân chìm vào sương.
// COLOR.r: gờ sáng, COLOR.g: rãnh khắc chữ, COLOR.b: độ cao 0..1. UV: mét ngang, mét dọc.
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec3 dark : source_color = vec3(0.2);
uniform vec3 light : source_color = vec3(0.6);
uniform float runes = 1.0;
uniform vec3 rune = vec3(0.16, 0.52, 0.95);
uniform float moss = 0.5;
uniform float shine = 0.5;
uniform float floor_y = 1.4;
uniform float dim = 1.0;
varying vec3 wp;
varying vec3 wn;
varying flat float own;
varying float big;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	own = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.98, 78.23))) * 437.5);
	big = length(MODEL_MATRIX[1].xyz);
}
void fragment() {
	vec2 uv = UV * big + own * 7.0;
	float a = texture(noise, uv * vec2(0.16, 0.022)).r, b = texture(noise, uv * vec2(0.85, 0.11) + 0.4).r;      // vệt thép kéo dọc lưỡi, không loang lổ
	float pit = texture(noise, uv * 1.7 + 0.13).r;
	float crack = min(texture(cells, uv * vec2(0.085, 0.055) + own).r, 0.4);
	float k = a * 0.62 + b * 0.38;
	vec3 c = mix(dark, light, 0.18 + 0.62 * smoothstep(0.32, 0.66, k));
	c *= 1.0 - 0.20 * smoothstep(0.54, 0.72, pit) * (1.0 - 0.5 * shine);                            // rỗ
	c = mix(c, light * vec3(1.35, 1.10, 0.86), smoothstep(0.52, 0.72, texture(noise, uv * vec2(0.30, 0.18)).r) * 0.22 * (1.0 - shine));      // loang màu
	c *= 0.62 + 0.58 * COLOR.r;
	c = mix(c, light * 1.28, smoothstep(0.86, 1.0, COLOR.r) * (0.35 + 0.35 * b));                 // gờ lưỡi mòn sáng
	c *= mix(0.45, 1.0, smoothstep(0.004, 0.040, crack));
	c = mix(c, c * vec3(0.70, 0.86, 1.12), smoothstep(0.55, 0.40, k) * 0.45);
	vec3 n = normalize(wn);
	float g = smoothstep(0.42, 0.72, n.y * 0.75 + (a - 0.45) * 1.5) + smoothstep(0.57, 0.66, a) * smoothstep(0.35, 0.75, COLOR.b) * 0.8;
	g += smoothstep(0.20, 0.0, COLOR.b) * smoothstep(0.42, 0.6, b) * 0.8;
	g = clamp(g * moss, 0.0, 0.92);
	c = mix(c, meadow(noise, wp.xz + wp.y) * (0.75 + 0.55 * b), g);
	vec3 e = vec3(0.0);
	if (COLOR.g > 0.5 && runes > 0.0) {
		// vân mây khắc nối nhau dọc rãnh: mỗi nhịp hai móc cuộn đảo chiều, một sợi chỉ uốn xuyên suốt
		vec2 q = vec2(UV.x * 7.0, UV.y * 1.05);
		float s = mod(floor(q.y), 2.0) * 2.0 - 1.0;
		vec2 f = vec2(q.x * s, fract(q.y) - 0.5);
		float soft = 0.03 + fwidth(q.y);
		float hook = max(abs(length(f - vec2(0.12, 0.10)) - 0.25), -(f.y - 0.10 + f.x * 0.8) - 0.12);
		float curl = max(abs(length(f - vec2(0.17, 0.14)) - 0.10), f.x - 0.24);
		float vine = abs(q.x + 0.26 * cos(UV.y * 1.05 * PI));
		float ink = smoothstep(0.050 + soft, 0.030, min(min(hook, curl), vine));
		ink *= smoothstep(0.12, 0.25, COLOR.b) * (1.0 - g);
		c *= 1.0 - 0.55 * ink;
		float breathe = 0.5 + 0.5 * sin(TIME * 0.9 + own * 30.0 - UV.y * 0.5);
		e = rune * ink * runes * (0.25 + 0.95 * breathe * breathe) * (1.0 - smoothstep(0.1, 0.5, fwidth(q.y)));
	}
	float low = smoothstep(floor_y + 5.0, floor_y - 0.5, wp.y + (a - 0.5) * 4.0) * 0.42;
	ALBEDO = c * (1.0 - low);
	EMISSION = e + vec3(0.50, 0.56, 0.62) * low * 0.62 * dim;
	ROUGHNESS = mix(0.95, 0.42, shine * (1.0 - g));
	METALLIC = shine * 0.35 * (1.0 - g);
	SPECULAR = 0.15 + 0.4 * shine * (1.0 - g);
}
