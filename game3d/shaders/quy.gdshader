shader_type spatial;
// Oan hồn: mũ trùm rách, mắt và miệng cháy lạnh, vạt áo tan thành khói về phía sau (+Z).
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_opaque, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 lp;
varying float id;
void vertex() {
	id = float(INSTANCE_ID);
	lp = VERTEX;
	float k = smoothstep(0.0, 2.4, VERTEX.z);
	VERTEX.y += sin(TIME * 7.0 + id * 1.7 - VERTEX.z * 2.6) * 0.30 * k;
	VERTEX.x += cos(TIME * 5.0 + id * 2.3 - VERTEX.z * 2.1) * 0.26 * k;
}
void fragment() {
	float n = texture(noise, vec2(lp.x * 0.9 + id * 0.13, lp.z * 0.28 - TIME * 0.5)).r;
	float strip = texture(noise, vec2(atan(lp.y - 0.2, lp.x) * 0.9 + id * 0.31, lp.z * 0.10)).r;
	float w = 1.0 - smoothstep(-0.1, 2.3, lp.z + (strip - 0.5) * 3.2);
	float f = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.4);
	vec3 c = mix(vec3(0.030, 0.018, 0.050), vec3(0.16, 0.10, 0.25), smoothstep(0.40, 0.70, n));
	c += vec3(0.34, 0.20, 0.62) * f * 0.75;
	float front = step(lp.z, -0.30);
	vec2 q = vec2(abs(lp.x) - 0.115, lp.y - 0.76 - (abs(lp.x) - 0.1) * 0.5);
	float eye = length(q * vec2(1.0, 1.8));
	float mouth = length(vec2(lp.x, lp.y - 0.55) * vec2(1.7, 1.0));
	c *= mix(1.0, smoothstep(0.10, 0.34, length(vec2(lp.x, lp.y - 0.70) * vec2(1.0, 0.8))), front);
	c += front * (vec3(0.75, 1.0, 0.95) * smoothstep(0.075, 0.03, eye) * 1.6 + vec3(0.25, 0.75, 0.70) * smoothstep(0.20, 0.05, eye) * 0.6 + vec3(0.25, 0.80, 0.70) * smoothstep(0.10, 0.03, mouth) * 0.7);
	ALBEDO = c * w;
	ALPHA = w * 0.94;
}
