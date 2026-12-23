shader_type spatial;
// Cự kiếm bằng vàng ròng: thân soi trời đất có sáng có tối, rãnh giữa rực lõi trắng, mép mài bén, chữ triện khắc chìm.
// COLOR.r: 0 chuôi, 0.5 chắn kiếm, 1 lưỡi. UV.x: ngang thân -1..1 (đổi về 0..1), UV.y dọc thân.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
#include "thep.gdshaderinc"
#include "phu_van.gdshaderinc"
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 ax;
varying vec3 ay;
void vertex() {
	ax = normalize((MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	ay = normalize((MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float sx = UV.x * 2.0 - 1.0, x = abs(sx), y = UV.y;
	float blade = step(0.75, COLOR.r), grip = 1.0 - step(0.25, COLOR.r);
	float grain = texture(noise, vec2(sx * 0.9, y * 2.0)).r - 0.5, wave = texture(noise, vec2(0.31, y * 5.0)).r - 0.5;
	vec3 m = normalize(n + ax * (sx * 0.35 + grain * 0.30) + ay * (wave * 0.55 + grain * 0.12));
	vec3 r = reflect(-v, m);
	vec3 env = scene_at(r, 0.12);
	float l = dot(env, vec3(0.3, 0.5, 0.2));
	vec3 c = mix(vec3(0.10, 0.035, 0.006), vec3(1.0, 0.60, 0.18), smoothstep(0.08, 0.80, l));     // vàng: chỗ tối ngả nâu đỏ
	c += vec3(1.0, 0.86, 0.55) * (sun_at(r, 60.0) * 1.3 + smoothstep(0.80, 1.15, l) * 0.45);
	// rãnh giữa: viền tối rồi tới lõi sáng, nhờ vậy lõi nổi lên chứ không hòa vào thân
	float flow = texture(noise, vec2(sx * 0.4, y * 3.0 - TIME * 1.6)).r;
	float rim = smoothstep(0.42, 0.34, x) * smoothstep(0.16, 0.26, x);
	float core = smoothstep(0.17, 0.05, x);
	c = mix(c, c * 0.28, rim * blade);
	c = mix(c, vec3(1.0, 0.93, 0.74) * (0.80 + 0.5 * flow), core * blade);
	c += blade * vec3(1.0, 0.62, 0.20) * exp(-x * 5.0) * 0.28;
	c = mix(c, vec3(1.0, 0.90, 0.64), smoothstep(0.90, 0.985, x) * blade * 0.85);
	float cell = y * 46.0;
	float rune = glyph(vec2((x - 0.63) / 0.20, (fract(cell) - 0.5) * 2.6), floor(cell)) * step(abs(x - 0.63), 0.20) * blade * step(y, 0.62);
	c += vec3(1.0, 0.72, 0.30) * rune * 0.55 * (1.0 - smoothstep(0.02, 0.05, fwidth(cell)));
	float wrap = abs(fract(y * 420.0 + sx * 0.8) - 0.5) * 2.0;
	c = mix(c, vec3(0.20, 0.055, 0.025) * (0.35 + 0.9 * wrap) * (0.6 + l), grip * 0.85);
	float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);
	c += vec3(1.0, 0.70, 0.28) * f * 0.35 + vec3(1.0, 0.78, 0.42) * hot * 0.22 * blade;
	float tip = smoothstep(1.0, 0.96, y);
	ALBEDO = c * fade; ALPHA = fade * mix(0.7, 1.0, tip);
}
