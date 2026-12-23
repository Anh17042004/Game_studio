shader_type spatial;
// Đường kiếm rạch trên biển mây: chạy từ chân trời lên đỉnh đầu, giữ sáng một nhịp rồi nở ra và tan. UV.y: 0 gần, 1 xa.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float run = 0.0;
instance uniform float wide = 0.0;
void fragment() {
	float on = smoothstep(1.0 - run * 1.05, 1.0 - run * 1.05 + 0.03, UV.y) * smoothstep(1.0, 0.94, UV.y);
	float n = texture(noise, vec2(UV.y * 1.6, 0.3)).r - 0.5, m = texture(noise, vec2(UV.y * 9.0, UV.x * 0.8 + TIME * 0.2)).r;
	float x = abs(UV.x - 0.5 + n * 0.012) * 2.0;
	float w = mix(0.012, 0.16, wide);
	float core = smoothstep(w, w * 0.3, x), glow = exp(-x * mix(13.0, 5.0, wide)) * (0.6 + 0.7 * m);
	float head = exp(-abs(UV.y - (1.0 - run * 1.05)) * 26.0) * step(run, 0.99);
	ALBEDO = (vec3(1.0, 0.97, 0.88) * core * 1.3 + vec3(1.0, 0.66, 0.26) * glow * (0.75 + 1.2 * head)) * on * smoothstep(1.0, 0.75, x) * (1.0 - wide);
}
