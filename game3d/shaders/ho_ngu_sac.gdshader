shader_type spatial;
// Hồ ngũ sắc: mỗi bậc một màu, nước trong thấy lưới sáng dưới đáy; chỗ tràn qua gờ thì thành rèm nước trắng.
// COLOR.r: độ sâu; COLOR.g: đang tràn xuống; COLOR.b: bậc thứ mấy (0..1).
render_mode unshaded, shadows_disabled, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec3 sky : source_color = vec3(0.98, 0.82, 0.84);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec3 tone(float k) {
	vec3 c = mix(vec3(0.62, 0.86, 0.50), vec3(0.24, 0.82, 0.60), smoothstep(0.05, 0.25, k));
	c = mix(c, vec3(0.08, 0.78, 0.78), smoothstep(0.28, 0.50, k));
	c = mix(c, vec3(0.14, 0.62, 0.95), smoothstep(0.52, 0.75, k));
	return mix(c, vec3(0.52, 0.52, 0.98), smoothstep(0.78, 1.0, k));
}
void fragment() {
	vec2 g = wp.xz;
	float a = texture(noise, g * 0.10 + vec2(TIME * 0.018, 0.0)).r, b = texture(noise, g * 0.27 - vec2(0.0, TIME * 0.03)).r;
	vec2 w = vec2(a, b) - 0.5;
	vec3 t = tone(COLOR.b);
	float ca = smoothstep(0.11, 0.0, texture(cells, g * 0.12 + w * 0.10 + TIME * 0.006).r);
	vec3 c = mix(mix(vec3(0.95, 0.88, 0.70), t, 0.45), t * t * 0.42 + t * 0.34, smoothstep(0.0, 0.8, COLOR.r + (a - 0.5) * 0.3));
	c += (t * 0.5 + 0.35) * ca * 0.40;
	vec3 n = normalize((VIEW_MATRIX * vec4(w.x * 0.45, 1.0, w.y * 0.45, 0.0)).xyz);
	float f = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0);
	c = mix(c, sky * (0.72 + 0.5 * a), f * 0.62);
	c += vec3(1.0, 0.95, 0.85) * smoothstep(0.69, 0.77, b * 0.6 + a * 0.4) * 0.55;
	float s = texture(noise, vec2(g.x * 0.62, wp.y * 0.16 + TIME * 0.42)).r * 0.6 + texture(noise, vec2(g.x * 1.7, wp.y * 0.3 + TIME * 0.7)).r * 0.4;
	c = mix(c, mix(t * 0.7 + 0.12, vec3(1.0), smoothstep(0.40, 0.62, s)), smoothstep(0.1, 0.6, COLOR.g) * 0.85);
	ALBEDO = c;
}
