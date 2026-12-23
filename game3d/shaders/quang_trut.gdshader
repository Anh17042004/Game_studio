shader_type spatial;
// Thiên quang đổ xiên từ lòng cổng trời xuống sân. UV.y: 0 chạm đất, 1 ở cửa. fall: ánh sáng đã đi được bao xa.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fall = 0.0;
instance uniform float fade = 1.0;
varying vec3 axis;
void vertex() { axis = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
void fragment() {
	// đo theo mặt cắt ngang của chùm, nên nhìn dọc theo chùm vẫn thấy sáng
	vec3 across = normalize(VIEW - axis * dot(VIEW, axis) + vec3(0.0001));
	vec3 nn = normalize(NORMAL - axis * dot(NORMAL, axis) + vec3(0.0001));
	float side = pow(abs(dot(nn, across)), 1.7);
	float n = texture(noise, vec2(UV.x * 3.0, UV.y * 0.9 + TIME * 1.7)).r * 0.6 + texture(noise, vec2(UV.x * 8.0 + 0.3, UV.y * 1.7 + TIME * 2.6)).r * 0.4;
	float on = smoothstep(1.0 - fall, 1.0 - fall + 0.10, UV.y + 0.10 * step(1.0, fall));
	float v = side * (0.14 + 0.95 * smoothstep(0.36, 0.76, n)) * on * smoothstep(1.0, 0.90, UV.y) * mix(1.0, 0.34, sqrt(UV.y));
	ALBEDO = (vec3(1.0, 0.70, 0.30) * v + vec3(1.0, 0.95, 0.82) * pow(side, 5.0) * 0.16 * on) * fade;
}
