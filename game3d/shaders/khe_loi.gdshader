shader_type spatial;
// Dải đất: warn > 0 là vệt báo trước; còn lại là khe nứt cháy đen, lòng khe còn điện.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.36, 0.62, 1.0);
instance uniform float age = 0.0;
instance uniform float warn = 0.0;
instance uniform vec3 hue = vec3(1.0, 0.72, 0.32);
instance uniform float ratio = 5.0;    // dài gấp mấy lần bề ngang
#include "phu_van.gdshaderinc"
void fragment() {
	float x = UV.x * 2.0 - 1.0, y = UV.y;
	if (warn > 0.0) {
		float far = y * ratio * 2.0;           // tính theo nửa bề ngang
		float e = smoothstep(0.025, 0.010, abs(abs(x) - 0.965)) + 0.6 * smoothstep(0.014, 0.005, abs(abs(x) - 0.76));
		float band = (far - TIME * 0.9) / 0.20;
		float rune = glyph(vec2((abs(x) - 0.862) / 0.085, (fract(band) - 0.5) * 2.4), floor(band)) * step(0.775, abs(x)) * step(abs(x), 0.95);
		float roll = (far - TIME * 1.1) / 1.45;
		float disc = wheel(vec2(x, (fract(roll) - 0.5) * 1.45) / 0.62, TIME * 1.5);
		float link = smoothstep(0.018, 0.006, abs(x)) * step(0.62, abs((fract(roll) - 0.5) * 1.45));
		float run = smoothstep(warn - 0.10, warn, y) * step(y, warn);
		float lit = 0.40 + 0.60 * step(y, warn);
		float v = ((e + rune * 0.85 + disc * 0.50 + link * 0.5) * lit + run * 0.55 + 0.05) * smoothstep(0.0, 0.05, y) * smoothstep(1.0, 0.95, y) * smoothstep(0.0, 0.2, warn);
		ALBEDO = hue * v; ALPHA = 0.18 * smoothstep(0.0, 0.2, warn) * smoothstep(0.0, 0.05, y) * smoothstep(1.0, 0.95, y);
	} else {
		float ends = smoothstep(0.0, 0.03, y) * smoothstep(1.0, 0.82, y);
		float w = (texture(noise, vec2(0.13, y * 2.6)).r - 0.5) * 0.9 + (texture(noise, vec2(0.61, y * 8.0)).r - 0.5) * 0.28;
		float d = abs(x - w * 0.55);
		float gap = (0.05 + 0.12 * texture(noise, vec2(0.37, y * 5.0)).r) * ends;
		float web = smoothstep(0.10, 0.0, texture(cells, vec2(x * 0.5, y * 5.5)).r) * smoothstep(0.75, 0.1, d);
		float scorch = smoothstep(0.85, 0.05, d + (texture(noise, vec2(x * 0.6, y * 5.0)).r - 0.5) * 0.7);
		float cool = exp(-age * 0.75);
		float live = 0.6 + 0.4 * sin(TIME * 39.0 + y * 60.0);
		float core = smoothstep(gap, gap * 0.25, d);
		float glow = exp(-max(d - gap, 0.0) * 9.0);
		float out_ = 1.0 - smoothstep(4.0, 6.0, age);
		vec3 c = (tint * glow * 0.9 + vec3(0.85, 0.94, 1.0) * core * 1.3 * live + tint * web * 0.9 * live) * cool;
		ALBEDO = c * ends * out_;
		ALPHA = clamp(scorch * 0.72 + core * 0.9 * (1.0 - cool) + web * 0.3, 0.0, 0.95) * ends * out_;
	}
}
