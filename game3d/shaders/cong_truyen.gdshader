shader_type spatial;
// Màn nước xoáy giữa Cổng Truyền Tống: dải mây sáng cuộn vào tâm, sâu trong là bầu trời sao, viền rực.
render_mode unshaded, shadows_disabled, cull_disabled, blend_mix, depth_draw_never;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float open = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p) / max(open, 0.001), a = atan(p.y, p.x);
	float tw = a + 1.6 / (r + 0.35) + TIME * 0.35;
	vec2 s = vec2(cos(tw), sin(tw)) * r;
	float n = texture(noise, s * 0.42 + TIME * 0.02).r, m = texture(noise, s * 1.05 - TIME * 0.03).r;
	float arm = smoothstep(0.44, 0.68, n * 0.6 + m * 0.4);
	vec3 deep = mix(vec3(0.010, 0.045, 0.10), vec3(0.02, 0.22, 0.28), smoothstep(0.0, 1.0, r));
	float star = smoothstep(0.80, 0.92, texture(noise, p * 3.1 + s * 0.2).r);
	vec3 c = deep + vec3(0.8, 1.0, 1.0) * star * 0.8 * (1.0 - r);
	c = mix(c, vec3(0.26, 0.88, 0.78), arm * smoothstep(0.05, 0.55, r) * 0.85);
	c += vec3(0.85, 1.0, 0.93) * smoothstep(0.72, 1.0, r + (m - 0.5) * 0.16) * 0.9;
	c += vec3(0.55, 1.0, 0.90) * exp(-r * r * 22.0) * 0.8;
	ALBEDO = c;
	ALPHA = smoothstep(1.0, 0.93, r) * 0.94 * step(0.01, open);
}
