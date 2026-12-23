shader_type spatial;
// Quạt sáng sau nhát chém ngược từ mặt đất lên đỉnh trời. UV.x: góc (0 thấp, 1 đỉnh đầu); UV.y: từ tay ra mũi.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float run = 0.0;
instance uniform float fade = 1.0;
void fragment() {
	float back = run - UV.x;
	float on = step(0.0, back) * exp(-back * 2.2);
	float n = texture(noise, vec2(UV.y * 5.0, UV.x * 0.5)).r, m = texture(noise, vec2(UV.y * 14.0, UV.x * 0.8 + 0.3)).r;
	float fib = smoothstep(0.36, 0.72, n * 0.6 + m * 0.4);
	float rim = smoothstep(0.90, 0.985, UV.y) * smoothstep(1.0, 0.99, UV.y);
	float lead = exp(-max(back, 0.0) * 20.0);
	float v = (0.10 + fib * 0.55 * UV.y + rim * 0.9 + lead * 0.6) * smoothstep(0.02, 0.25, UV.y) * on * fade;
	ALBEDO = mix(vec3(1.0, 0.62, 0.20), vec3(1.0, 0.95, 0.82), clamp(lead * 0.7 + rim * 0.6, 0.0, 1.0)) * v;
}
