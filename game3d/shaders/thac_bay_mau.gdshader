shader_type spatial;
// Thác bảy màu: rèm nước sáng ngả dần từ đỏ tới tím theo bề ngang, sợi trắng chạy trong, chân tan thành bụi cầu vồng.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float hue = 1.0;               // 0 là thác thường, trắng xanh
vec3 bow(float x) { return clamp(abs(fract(x + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }
void fragment() {
	float x = UV.x * UV2.x, fall = UV.y;
	float a = texture(noise, vec2(x * 0.085, fall * 0.0085 - TIME * 0.15)).r;
	float b = texture(noise, vec2(x * 0.23 + 0.4, fall * 0.016 - TIME * 0.27)).r;
	float c = texture(noise, vec2(x * 0.62 + a * 0.05, fall * 0.030 - TIME * 0.44)).r;
	float s = a * 0.45 + b * 0.33 + c * 0.22, white = smoothstep(0.46, 0.62, s + UV2.y * 0.06);
	float ragged = smoothstep(0.0, 0.42, min(UV.x, 1.0 - UV.x) * 2.0 + (b - 0.55) * 0.55);
	vec3 r = bow(UV.x * 0.80 + (a - 0.5) * 0.16 - 0.02);
	vec3 body = mix(vec3(0.40, 0.66, 0.76), r * 0.75 + 0.20, hue);
	ALBEDO = mix(body * (0.70 + 0.6 * s), vec3(1.0, 0.98, 0.97), white * mix(1.0, 0.60, hue)) * 1.2;
	ALPHA = ragged * mix(0.74, 0.95, white) * mix(1.0, smoothstep(0.30, 0.58, s), 0.30 + 0.5 * UV2.y) * smoothstep(1.0, 0.80, UV2.y) * smoothstep(0.0, 0.04, UV2.y);
}
