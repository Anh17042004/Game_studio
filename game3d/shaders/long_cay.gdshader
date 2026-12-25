shader_type spatial;
// Vách trong lòng rỗng Thế Giới Thụ: thớ gỗ ngậm linh quang vàng, sáng rực ở đáy, tối dần lên cao. UV: quanh vách, độ cao 0..1; COLOR.r: độ rực.
render_mode unshaded, shadows_disabled, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float ragged = 0.0;            // 1: miệng hang nhỏ dán ngoài thân, viền rách
void fragment() {
	float n = texture(noise, vec2(UV.x * 3.0, UV.y * 0.55)).r, m = texture(noise, vec2(UV.x * 9.0, UV.y * 1.3 - TIME * 0.006)).r;
	float s = texture(noise, vec2(UV.x * 1.4, UV.y * 0.9 - TIME * 0.015)).r;
	vec3 c = mix(vec3(0.075, 0.032, 0.020), vec3(0.78, 0.36, 0.11), smoothstep(0.05, 1.0, COLOR.r + (s - 0.5) * 0.45));
	c *= 0.35 + 1.05 * smoothstep(0.34, 0.66, n * 0.6 + m * 0.4);
	c += vec3(1.0, 0.70, 0.30) * pow(COLOR.r, 3.0) * 0.55;
	if (ragged > 0.0) {
		vec2 e = UV * 2.0 - 1.0;
		float d = length(e) + (texture(noise, vec2(abs(atan(e.x, -e.y)) * 0.42, 0.3)).r - 0.5) * 0.5;
		if (d > 0.95) discard;
		c = mix(vec3(1.2, 0.74, 0.30), vec3(0.10, 0.05, 0.03), smoothstep(0.15, 0.85, d));
	}
	ALBEDO = c;
}
