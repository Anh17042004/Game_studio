shader_type spatial;
// Đất co lại: những nếp sáng dồn từ hai đầu vào giữa. UV.y chạy dọc đường đi.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float age = 0.0;
varying float crest;
// nếp đất: sóng tam giác dồn từ hai đầu, dày dần rồi xẹp phẳng
float wave(float y, float len) {
	float squeeze = mix(1.0, 2.6, smoothstep(0.0, 0.30, age));
	float v = sign(y) * pow(abs(y), 0.75) * squeeze * len * 0.42;
	return abs(fract(v) - 0.5) * 2.0;
}
void vertex() {
	float y = UV.y * 2.0 - 1.0, x = UV.x * 2.0 - 1.0;
	crest = wave(y, UV2.x);
	float up = smoothstep(0.0, 0.10, age) * smoothstep(0.62, 0.20, age);
	VERTEX.y += (1.0 - crest) * 0.55 * up * (1.0 - x * x * 0.6) * smoothstep(1.0, 0.85, abs(y));
}
void fragment() {
	float x = UV.x * 2.0 - 1.0, y = UV.y * 2.0 - 1.0;
	float n = texture(noise, vec2(UV.x * 0.8, UV.y * 2.0)).r;
	float line = smoothstep(0.24, 0.0, crest) + 0.22 * smoothstep(0.75, 0.0, crest);
	float edge = smoothstep(1.0, 0.62, abs(x)) * smoothstep(1.0, 0.88, abs(y));
	float rail = smoothstep(0.06, 0.0, abs(abs(x) - 0.80)) * 0.8 * smoothstep(1.0, 0.9, abs(y));
	float life = smoothstep(0.0, 0.08, age) * pow(1.0 - age, 1.5);
	vec3 t = mix(vec3(1.0, 0.74, 0.34), vec3(0.45, 0.82, 1.0), UV.y);
	ALBEDO = mix(t, vec3(1.0), line * 0.30) * (line * edge * (0.65 + 0.7 * n) + rail) * life;
}
