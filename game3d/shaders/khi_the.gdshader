shader_type spatial;
// Khí thế bọc quanh chiêu khi lao vào nhau: vỏ sao chổi, mũi nén sáng, thớ khí chảy ngược về sau. UV.y từ mũi (0) tới đuôi (1).
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.6, 0.2);
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;      // đang dồn sức
instance uniform float press = 0.0;    // 1: mũi đang ép vào chiêu đối phương
void vertex() {
	// thân khí phập phồng, mũi bẹt ra khi bị ghì
	float back = smoothstep(0.15, 1.0, UV.y);
	float w = sin(UV.y * 13.0 - TIME * 9.0 + UV.x * 12.566) * 0.05 * back;
	VERTEX.xz *= 1.0 + w + press * 0.30 * exp(-UV.y * 9.0);
}
void fragment() {
	float side = 1.0 - abs(dot(NORMAL, VIEW));
	vec2 p = vec2(UV.x * 5.0, UV.y * 0.8 - TIME * (0.9 + 0.5 * hot));
	float n = texture(noise, p).r * 0.6 + texture(noise, p * vec2(2.0, 1.7) + 0.37).r * 0.4;
	float streak = smoothstep(0.50, 0.78, n);
	float nose = exp(-UV.y * 7.0), tail = smoothstep(1.0, 0.35, UV.y);
	float v = (pow(side, 2.2) * (0.30 + 1.1 * streak) + 0.10 * streak) * tail;
	v += nose * (0.12 + 0.55 * streak + 0.5 * pow(side, 1.5)) * (0.7 + 0.9 * press);
	ALBEDO = (tint * v * (0.75 + 0.8 * hot) + mix(tint, vec3(1.0), 0.7) * pow(streak, 3.0) * (nose + 0.25 * side) * tail * 0.6) * fade;
}
