shader_type spatial;
// Con mắt vàng giữa mây. instance open: 0 khép, 1 mở to.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float open = 1.0;
instance uniform vec2 gaze = vec2(0.0);
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, -1.0);
	float lid = 0.42 * open * pow(clamp(1.0 - p.x * p.x / 0.72, 0.0, 1.0), 0.85);
	float in_e = smoothstep(0.0, 0.025, lid - abs(p.y));
	vec2 q = p - gaze * 0.16;
	float r = length(q), a = atan(q.y, q.x);
	float fib = texture(noise, vec2(a / TAU * 5.0, r * 0.7 - TIME * 0.05)).r;
	vec3 c = mix(vec3(0.95, 0.86, 0.66), vec3(0.75, 0.42, 0.14), smoothstep(0.35, 0.85, abs(p.x)) * 0.8);
	vec3 iris = mix(vec3(0.75, 0.22, 0.02), vec3(1.0, 0.84, 0.32), smoothstep(0.30, 0.65, fib)) * (0.55 + 1.2 * smoothstep(0.36, 0.12, r));
	c = mix(c, iris, smoothstep(0.37, 0.35, r));
	c = mix(c, vec3(0.10, 0.03, 0.0), smoothstep(0.03, 0.0, abs(r - 0.355)));
	float slit = smoothstep(0.012, 0.0, abs(q.x) - 0.055 * (1.0 - pow(abs(q.y) / 0.30, 2.0)));
	c = mix(c, vec3(0.03, 0.01, 0.0), slit * step(abs(q.y), 0.30));
	c *= 0.55 + 0.45 * smoothstep(0.0, 0.16, lid - abs(p.y));
	float d = max(abs(p.y) - lid, 0.0) + max(abs(p.x) - 0.85, 0.0);
	float ray = 0.55 + 0.9 * texture(noise, vec2(atan(p.y, p.x) / TAU * 6.0, TIME * 0.05)).r;
	float glow = exp(-d * 9.0) * ray * smoothstep(1.0, 0.6, length(p)) * smoothstep(0.0, 0.3, open);
	ALBEDO = c * in_e * 1.1 + vec3(1.0, 0.66, 0.22) * glow * (1.0 - in_e);
	ALPHA = in_e * 0.97;
}
