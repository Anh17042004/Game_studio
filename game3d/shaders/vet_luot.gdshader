shader_type spatial;
// Vệt lướt nối điểm đi và điểm đến: nhiều sợi sáng mảnh, đầu lao tới trước, đuôi tan sau. UV.x: dọc đường đi.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float age = 0.0;
void fragment() {
	float head = smoothstep(0.0, 0.22, age) * 1.15, tail = smoothstep(0.10, 1.0, age);
	float span = smoothstep(head, head - 0.10, UV.x) * smoothstep(tail - 0.05, tail + 0.30, UV.x);
	float y = abs(UV.y * 2.0 - 1.0);
	float n = texture(noise, vec2(UV.x * 0.10 - age * 0.35, UV.y * 1.9)).r;
	float thread = smoothstep(0.035, 0.0, abs(n - 0.50)) + 0.6 * smoothstep(0.020, 0.0, abs(n - 0.40)) + 0.6 * smoothstep(0.020, 0.0, abs(n - 0.60));
	vec3 t = mix(vec3(1.0, 0.74, 0.34), vec3(0.45, 0.82, 1.0), UV.x);
	ALBEDO = (t * (thread * 0.62 + 0.10 * (1.0 - y)) + vec3(1.0) * exp(-y * y * 160.0) * 0.30) * span * smoothstep(1.0, 0.6, y);
}
