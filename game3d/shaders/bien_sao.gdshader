shader_type spatial;
// Biển sao dựng sau lưng linh thú: dải ngân hà cuộn quanh tâm, nhiều lớp sao to nhỏ nhấp nháy.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float swirl = 0.0;
float h1(vec2 p) { p = fract(p * vec2(0.1031, 0.1130)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float layer(vec2 p, float k, float cut) {
	vec2 q = p * k, i = floor(q), g = fract(q) - 0.5;
	float r = h1(i), s = h1(i + 71.0);
	g -= (vec2(h1(i + 13.0), h1(i + 29.0)) - 0.5) * 0.6;
	float d = length(g), big = pow(s, 6.0);
	float star = smoothstep(0.05 + 0.13 * big, 0.0, d) + big * 0.35 * smoothstep(0.32, 0.0, d);
	star += big * 0.8 * (smoothstep(0.018, 0.0, abs(g.x)) + smoothstep(0.018, 0.0, abs(g.y))) * smoothstep(0.40, 0.0, d);
	return step(cut, r) * star * (0.55 + 0.45 * sin(TIME * (1.5 + 4.0 * s) + r * 60.0));
}
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(2.0, 1.0);
	float r = length(p), a = r > 0.001 ? atan(p.y, p.x) : 0.0;
	float turn = swirl * exp(-r * 1.6) * 2.6 + TIME * 0.02;
	vec2 q = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
	float n = texture(noise, q * 0.21 + 0.31).r * 0.6 + texture(noise, q * 0.55 + 0.17).r * 0.4;
	float band = exp(-pow(q.y * 1.5 + q.x * 0.35 + (n - 0.5) * 0.9, 2.0) * 5.0);
	float milk = band * smoothstep(0.28, 0.78, n);
	vec3 c = vec3(0.10, 0.20, 0.52) * band * 0.45 + mix(vec3(0.20, 0.30, 0.85), vec3(0.62, 0.80, 1.0), milk) * milk * 0.75;
	float s = layer(q, 9.0, 0.55) * 1.2 + layer(q + 3.7, 19.0, 0.62 - 0.3 * band) * 0.9 + layer(q + 9.1, 38.0, 0.70 - 0.4 * band) * 0.6;
	c += vec3(0.80, 0.90, 1.0) * s;
	ALBEDO = c * fade * smoothstep(1.0, 0.72, abs(UV.x * 2.0 - 1.0)) * smoothstep(1.0, 0.70, abs(UV.y * 2.0 - 1.0));
}
