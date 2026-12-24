shader_type spatial;
// Vệt tốc độ bị hút xoắn từ mặt đất vào miệng tay áo. Một lần vẽ; quỹ đạo tính ngay trong shader. INSTANCE_CUSTOM: bốn số ngẫu nhiên.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 base;
uniform vec3 mouth;
uniform float wide = 9.0;
uniform float run = 0.0;    // quãng đã chảy, cộng dồn theo sức hút
uniform float pull = 0.0;
uniform float lua = 0.0;    // 1: dòng xoáy lửa của Thao Thiết
varying vec4 col;
vec3 path(float k, vec4 r) {
	vec3 ax = mouth - base;
	// gom thành sáu luồng xoắn, mỗi vệt lệch khỏi luồng một chút
	float a = (floor(r.y * 6.0) + (fract(r.y * 6.0) - 0.5) * 0.62) / 6.0 * TAU + k * 2.6 + k * k * 4.4;
	float rad = mix(wide * (0.42 + 0.66 * r.w), 0.5 + 2.3 * r.w, pow(k, 0.55));
	return base + ax * pow(k, 1.55) + vec3(cos(a), 0.0, sin(a)) * rad + vec3(0.0, 0.15, 0.0);
}
void vertex() {
	vec4 r = INSTANCE_CUSTOM;
	float k = fract(run * (0.55 + 0.6 * r.z) + r.x);
	float len = (0.09 + 0.11 * r.z) * (0.6 + 0.4 * min(pull, 1.6));
	float q = max(k - len * (1.0 - UV.x), 0.0);
	vec3 p = path(q, r);
	vec3 d = normalize(path(q + 0.012, r) - p + vec3(0.0001));
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 s = normalize(cross(d, cam - p));
	float w = (0.030 + 0.085 * r.w * r.w) * (0.25 + 0.75 * UV.x) * (1.0 + 0.012 * distance(cam, p));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + s * (UV.y - 0.5) * w * 2.0, 1.0);
	vec3 c = r.z < 0.45 ? vec3(0.46, 0.28, 1.0) : (r.z < 0.85 ? vec3(0.42, 0.60, 1.0) : vec3(1.0, 0.72, 0.34));
	c = mix(c, r.z < 0.5 ? vec3(1.0, 0.36, 0.09) : (r.z < 0.8 ? vec3(0.75, 0.15, 0.05) : vec3(1.0, 0.76, 0.36)), lua);
	col = vec4(c, smoothstep(0.0, 0.08, k) * smoothstep(1.0, 0.86, k) * min(pull * 0.62, 0.85));
}
void fragment() {
	float y = 1.0 - abs(UV.y * 2.0 - 1.0);
	ALBEDO = (col.rgb * y + vec3(1.0) * pow(y, 6.0) * 0.30) * pow(UV.x, 1.6) * smoothstep(1.0, 0.93, UV.x) * col.a;
}
