shader_type spatial;
// Ấn ký trời in xuống đất chỗ thiên quang chạm tới: bánh xe sen, vành chữ triện, nóng rồi nguội dần.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "phu_van.gdshaderinc"
instance uniform float age = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) + age * 1.2;
	float grow = 0.55 + 0.45 * (1.0 - pow(1.0 - clamp(age * 4.0, 0.0, 1.0), 3.0));
	r /= grow;
	float cell = a / 6.28318 * 20.0;
	float v = wheel(p / grow / 0.70, age * 2.0) + smoothstep(0.022, 0.008, abs(r - 0.97)) + 0.7 * smoothstep(0.016, 0.005, abs(r - 0.74));
	v += glyph(vec2((fract(cell) - 0.5) * 2.6, (r - 0.855) / 0.085), floor(cell)) * step(0.765, r) * step(r, 0.945) * 0.9;
	v += exp(-r * r * 3.0) * 0.5 * exp(-age * 7.0);
	ALBEDO = mix(vec3(1.0, 0.60, 0.20), vec3(1.0, 0.92, 0.72), exp(-age * 6.0)) * v * step(r, 1.0) * smoothstep(0.0, 0.05, age) * pow(1.0 - age, 1.5) * 0.95;
}
