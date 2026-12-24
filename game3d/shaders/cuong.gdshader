shader_type spatial;
// Chỉ Địa Thành Cương: đất hóa thép. Mảng đất: tấm thép lục giác loang ra từ tâm, mạch rèn còn đỏ.
render_mode blend_mix, depth_draw_never, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float age = 0.0;
float hex(vec2 p, out float id) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 h = vec4(floor(p / s) + 0.5, floor((p - vec2(0.5, 0.866)) / s) + 0.5);
	vec4 g = vec4(p - h.xy * s, p - (h.zw * s + vec2(0.5, 0.866)));
	bool one = dot(g.xy, g.xy) < dot(g.zw, g.zw);
	vec2 q = one ? g.xy : g.zw, c = one ? h.xy : h.zw + 7.3;
	id = fract(sin(dot(c, vec2(12.9898, 78.233))) * 43758.5453);
	q = abs(q);
	return 0.5 - max(q.x, dot(q, vec2(0.5, 0.8660254)));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), id, id2;
	float e = hex(p * 5.0, id);
	float n = texture(noise, p * 0.9).r, sc = texture(noise, p * vec2(4.0, 0.4) + id).r;
	float front = smoothstep(0.0, 0.16, age) * 1.05;
	float on = smoothstep(front, front - 0.10, r + (id - 0.5) * 0.22) * smoothstep(1.0, 0.78, age + (id - 0.5) * 0.2);
	float seam = smoothstep(0.05, 0.015, e);
	float glow = seam * (exp(-age * 4.5) * 1.3 + 0.12) + smoothstep(0.14, 0.0, abs(r - front)) * exp(-age * 9.0) * 0.8;
	ALBEDO = mix(vec3(0.20, 0.225, 0.26), vec3(0.42, 0.45, 0.49), 0.6 * id + 0.4 * sc) * (1.0 - 0.75 * seam) * (0.75 + 0.4 * n);
	METALLIC = 0.55;
	ROUGHNESS = 0.36 + 0.25 * sc;
	EMISSION = vec3(1.0, 0.40, 0.10) * glow * 1.5;
	ALPHA = clamp(on, 0.0, 1.0) * smoothstep(1.0, 0.94, r);
}
