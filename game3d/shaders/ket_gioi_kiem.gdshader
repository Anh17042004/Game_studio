shader_type spatial;
// Vách kiếm khí giữa hai cửa: bóng kiếm dựng san sát, hai màu trộn dần, chạy ngang.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 c0 : source_color = vec3(1.0);
uniform vec3 c1 : source_color = vec3(1.0);
instance uniform float fade = 1.0;
void fragment() {
	float x = UV.x * 16.0 + TIME * 0.6, f = fract(x) - 0.5, id = floor(x);
	float y = 1.0 - UV.y;
	float tip = 0.55 + 0.35 * fract(sin(id * 12.9) * 43758.5);
	float w = 0.16 * smoothstep(tip, tip - 0.25, y);
	float blade = smoothstep(w, w * 0.35, abs(f)) * step(y, tip) + smoothstep(0.03, 0.0, abs(f)) * step(y, tip) * 0.8;
	float n = texture(noise, vec2(UV.x * 1.3 - TIME * 0.2, y * 0.6 - TIME * 0.5)).r;
	vec3 c = mix(c0, c1, UV.x);
	float veil = smoothstep(1.0, 0.0, y) * smoothstep(0.35, 0.75, n) * 0.35 + smoothstep(0.06, 0.0, y) * 0.8;
	ALBEDO = (c * (blade * 0.55 + veil) + vec3(1.0) * blade * 0.10) * fade * smoothstep(0.0, 0.03, UV.x) * smoothstep(1.0, 0.97, UV.x);
}
