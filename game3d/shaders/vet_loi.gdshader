shader_type spatial;
// Vệt quét của kiếm sét: hình quạt, sáng nhất sát lưỡi kiếm, đuôi rách thành sợi điện.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.32, 0.58, 1.0);
instance uniform float head = 0.0;
instance uniform float fade = 1.0;
void fragment() {
	float b = head - UV.x;
	float tail = step(0.0, b) * exp(-b * 2.6);
	float n = texture(noise, vec2(UV.x * 0.5, UV.y * 2.2)).r;
	float thread = smoothstep(0.045, 0.0, abs(n - 0.5)) + smoothstep(0.025, 0.0, abs(texture(noise, vec2(UV.x * 0.9 + 0.3, UV.y * 4.7)).r - 0.5));
	float rim = smoothstep(0.90, 0.985, UV.y) * smoothstep(1.0, 0.99, UV.y);
	float body = smoothstep(0.03, 0.5, UV.y) * smoothstep(1.0, 0.96, UV.y);
	ALBEDO = (tint * body * (0.22 + 0.6 * n) + vec3(0.8, 0.92, 1.0) * (thread * 0.5 * body + rim * 1.2)) * tail * fade * smoothstep(0.04, 0.32, abs(dot(NORMAL, VIEW)));
}
