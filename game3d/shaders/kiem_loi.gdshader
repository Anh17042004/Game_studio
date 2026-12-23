shader_type spatial;
// Lưỡi kiếm kết bằng sét: thân xanh thẳm trong mờ, mép và sống kiếm nóng trắng, tia điện chạy dọc thân.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.30, 0.56, 1.0);
uniform vec3 deep : source_color = vec3(0.10, 0.26, 0.72);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;
instance uniform float hot = 0.0;
void vertex() {
	float n = textureLod(noise, vec2(UV.y * 3.0 - TIME * 2.4, UV.x * 0.3 + TIME * 0.7), 0.0).r - 0.5;
	VERTEX.x += n * 0.22 * smoothstep(0.06, 0.3, UV.y) * step(0.05, abs(VERTEX.x));
}
float arc(vec2 p, float w) {
	float n = texture(noise, p).r;
	return smoothstep(w, 0.0, abs(n - 0.5));
}
void fragment() {
	float x = abs(UV.x - 0.5) * 2.0, y = UV.y;
	float edge = pow(x, 9.0);
	float ridge = smoothstep(0.10, 0.0, x);
	float a1 = arc(vec2(UV.x * 0.35 + TIME * 0.31, y * 1.9 - TIME * 2.1), 0.030);
	float a2 = arc(vec2(UV.x * 0.6 - TIME * 0.43, y * 4.3 - TIME * 3.3), 0.022);
	float fl = 0.82 + 0.18 * sin(TIME * 57.0 + y * 20.0);
	float front = smoothstep(grow - 0.10, grow, y);
	float on = step(y, grow);
	float body = 0.34 + 0.30 * texture(noise, vec2(UV.x * 0.5, y * 1.2 - TIME * 1.4)).r;
	vec3 c = deep * body + tint * edge * 1.5 + vec3(0.85, 0.94, 1.0) * (edge * 0.75 + ridge * 0.65 + a1 * 0.95 + a2 * 0.55 + front * 0.9) * fl;
	c += vec3(0.6, 0.8, 1.0) * hot * 0.16;
	float al = clamp(0.70 + edge + ridge, 0.0, 1.0) * smoothstep(0.0, 0.03, y);
	ALBEDO = c * on * fade * smoothstep(0.0, 0.03, y);
	ALPHA = al * on * fade;
}
