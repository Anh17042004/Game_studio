shader_type spatial;
// Lôi Dực: cánh kết bằng sét. UV: x ngang lông (0..1), y từ gốc tới ngọn; COLOR.r số thứ tự lông.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float flash = 0.0;
void fragment() {
	float y = UV.x * 2.0 - 1.0, v = UV.y, id = COLOR.r;
	float w = pow(1.0 - v, 0.55);
	float j = (texture(noise, vec2(id * 3.7 + floor(TIME * 18.0) * 0.137, v * 1.1)).r - 0.5);
	float spine = exp(-pow((y - j * 0.55) * 7.0, 2.0));
	float j2 = (texture(noise, vec2(id * 5.1 + floor(TIME * 24.0) * 0.211, v * 2.3 + 0.4)).r - 0.5);
	float vein = exp(-pow((y - j2 * 1.6) * 13.0, 2.0));
	float barb = smoothstep(0.35, 0.95, texture(noise, vec2(y * 0.55 + id, v * 2.6 - abs(y) * 0.9)).r + 0.30 * (1.0 - abs(y)));
	float body = smoothstep(1.0, 0.72, abs(y) / max(w, 0.05)) ;
	float g = body * (0.20 + 0.34 * barb) * (1.0 - 0.45 * v);
	float edge = body * smoothstep(0.62, 0.95, abs(y) / max(w, 0.05)) * 0.55;
	float up = smoothstep(0.0, 0.05, fade - v * 0.6 * (1.0 - fade));
	vec3 deep = mix(vec3(0.30, 0.18, 0.95), vec3(0.25, 0.60, 1.0), smoothstep(0.0, 0.8, id));
	vec3 c = deep * (g + edge) + vec3(0.72, 0.86, 1.0) * (vein * 0.55 * body) + vec3(1.0) * spine * 0.95 * (1.0 - v * 0.6);
	c *= 1.0 + 0.9 * flash;
	ALBEDO = c * fade * up;
	ALPHA = clamp(g * 0.9 + spine * 0.4, 0.0, 0.65) * fade * up;
}
