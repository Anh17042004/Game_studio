shader_type spatial;
// Sen ngọc cánh tròn, trong như có đèn bên trong: gốc vàng kem, ngọn hồng, gân mảnh. COLOR.r gốc tới ngọn, g lớp trong, UV.x ngang cánh.
render_mode unshaded, shadows_disabled, cull_disabled;
varying vec3 wn;
void vertex() { wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float x = abs(UV.x * 2.0 - 1.0), v = COLOR.r;
	vec3 c = mix(vec3(1.0, 0.92, 0.66), vec3(1.0, 0.80, 0.82), smoothstep(0.0, 0.45, v));
	c = mix(c, vec3(0.95, 0.40, 0.58), smoothstep(0.40, 1.0, v + x * 0.18) * (0.90 - 0.25 * COLOR.g));
	c = mix(c, c * vec3(0.93, 0.72, 0.80), smoothstep(0.35, 0.5, abs(fract(UV.x * 9.0) - 0.5)) * 0.35 * smoothstep(0.1, 0.5, v));
	float in_ = FRONT_FACING ? 1.0 : 0.0;
	c *= mix(0.80, 1.04, in_) * (0.88 + 0.14 * abs(wn.y));
	c = mix(c, vec3(1.0, 0.93, 0.92), smoothstep(0.80, 1.0, x) * 0.45);
	ALBEDO = c * (1.02 + 0.25 * COLOR.g);
}
