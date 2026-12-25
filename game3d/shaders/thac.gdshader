shader_type spatial;
// Thác nước: nhiều lớp sợi nước rơi nhanh chậm khác nhau, rìa tơi, càng xuống càng thành bụi. UV: ngang 0..1, mét rơi. UV2.x: bề rộng (mét), UV2.y: 0 đỉnh 1 đáy.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 body : source_color = vec3(0.58, 0.77, 0.84);
uniform vec3 foam : source_color = vec3(0.95, 0.97, 0.98);
uniform float dim = 1.0;
uniform vec4 veil = vec4(0.0);         // màu và mức ngả theo chiêu đổi trời đất
void vertex() {
	float n = textureLod(noise, vec2(UV.x * 0.31, UV.y * 0.012 - TIME * 0.21), 0.0).r - 0.5;
	VERTEX += NORMAL * n * 0.9 * UV2.y;
}
void fragment() {
	float x = UV.x * UV2.x, fall = UV.y;
	float a = texture(noise, vec2(x * 0.085, fall * 0.0085 - TIME * 0.17)).r;
	float b = texture(noise, vec2(x * 0.23 + 0.4, fall * 0.016 - TIME * 0.29)).r;
	float c = texture(noise, vec2(x * 0.62 + a * 0.05, fall * 0.030 - TIME * 0.46)).r;
	float s = a * 0.45 + b * 0.33 + c * 0.22;
	float white = smoothstep(0.36, 0.68, s + UV2.y * 0.05);
	float edge = min(UV.x, 1.0 - UV.x) * 2.0;
	float ragged = smoothstep(0.0, 0.60, edge + (b - 0.55) * 0.55);
	ALBEDO = mix(body * (0.72 + 0.5 * s), foam, white) * dim * 1.25;
	ALBEDO = mix(ALBEDO, dot(ALBEDO, vec3(0.30, 0.55, 0.15)) * veil.rgb, veil.a);
	ALPHA = ragged * mix(0.80, 0.96, white) * mix(1.0, smoothstep(0.30, 0.58, s), 0.35 + 0.5 * UV2.y) * smoothstep(1.0, 0.72, UV2.y);
	ALPHA *= smoothstep(1.6, 3.6, UV.y);     // phần nước còn nằm bẹt trên mép cỏ thì giấu đi, chỉ hiện từ chỗ bắt đầu rơi
}
