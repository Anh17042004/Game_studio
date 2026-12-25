shader_type spatial;
// Linh thạch: tinh thể trong, mặt cắt sáng tối khác nhau, ruột có vân sáng, ngọn rực. COLOR.r độ sáng mặt, COLOR.g ngọn.
render_mode unshaded, shadows_disabled, cull_back;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 q;
varying float own;
varying float hue;                     // ngả tím, dùng trong Thủy Liêm Động
void vertex() { q = VERTEX; own = INSTANCE_CUSTOM.x; hue = INSTANCE_CUSTOM.y; }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float n = texture(noise, q.xy * 0.9 + q.z + own).r, m = texture(noise, q.zy * 2.3 - vec2(0.0, TIME * 0.05)).r;
	float up = clamp(q.y / 0.9, 0.0, 1.0);
	vec3 c = mix(vec3(0.010, 0.12, 0.17), vec3(0.10, 0.62, 0.62), COLOR.r * 0.70 + up * 0.30);
	c = mix(c, vec3(0.62, 1.0, 0.92), smoothstep(0.56, 0.72, n * 0.6 + m * 0.4) * 0.28 + f * 0.40);
	c += vec3(0.30, 0.85, 0.75) * COLOR.g * 0.22 * (0.8 + 0.2 * sin(TIME * 2.0 + own * 30.0));
	c = mix(c, vec3(c.g * 0.72, c.r + c.g * 0.22, c.b * 1.12), hue);
	float glint = pow(max(sin(TIME * 0.9 + own * 40.0 + q.y * 3.0), 0.0), 40.0);
	ALBEDO = c + vec3(0.9, 1.0, 0.95) * glint * 0.5;
}
