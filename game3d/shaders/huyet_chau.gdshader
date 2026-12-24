shader_type spatial;
// Huyết Phách Châu: ngọc máu trong, bên trong cuộn mây đỏ sẫm, giữa có con ngươi dọc sáng rực, viền loang.
render_mode unshaded, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
void fragment() {
	float z = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec2 p = NORMAL.xy;
	float n = texture(noise, p * 0.45 + vec2(TIME * 0.05, -TIME * 0.08)).r, m = texture(noise, p * 1.1 - TIME * 0.06).r;
	float beat = 0.75 + 0.45 * pow(max(sin(TIME * 3.2), 0.0), 6.0);
	vec3 c = mix(vec3(0.10, 0.0, 0.006), vec3(0.72, 0.020, 0.020), smoothstep(0.36, 0.66, n * 0.6 + m * 0.4));
	c += vec3(1.0, 0.18, 0.06) * smoothstep(0.30, 0.0, abs(p.x) * 3.2 + abs(p.y) * 0.55) * 1.3 * beat;
	c += vec3(1.0, 0.16, 0.08) * pow(1.0 - z, 2.4) * 1.1;
	c += vec3(1.0, 0.85, 0.80) * pow(clamp(dot(NORMAL, normalize(vec3(-0.45, 0.62, 0.64))), 0.0, 1.0), 40.0) * 0.9;
	ALBEDO = c;
}
