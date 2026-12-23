shader_type spatial;
// Vòng thời gian trên đất: mười hai khắc, hai kim, vành chữ.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(0.60, 0.85, 1.0);
instance uniform float fade = 1.0;
instance uniform float turn = 0.0;
float ln(float d, float w) { return smoothstep(w, w * 0.35, abs(d)); }
float hand(vec2 p, float a, float l, float w) {
	vec2 d = vec2(sin(a), cos(a));
	float t = dot(p, d);
	return smoothstep(w, w * 0.4, abs(p.x * d.y - p.y * d.x) * (1.0 + 2.0 * step(l * 0.8, t))) * step(-0.06, t) * step(t, l);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.x, p.y);
	float v = ln(r - 0.97, 0.010) + ln(r - 0.80, 0.007) + ln(r - 0.40, 0.006);
	float k = a / TAU * 12.0;
	v += step(abs(fract(k + 0.5) - 0.5), 0.05 / max(r, 0.2)) * step(0.80, r) * step(r, 0.97);
	float g = (a + turn * 0.12) / TAU * 60.0, id = floor(g);
	v += step(0.84, r) * step(r, 0.93) * step(abs(fract(g) - 0.5), 0.28) * step(0.42, fract(sin(id * 41.3 + floor((r - 0.84) * 55.0) * 7.7) * 713.1)) * 0.55;
	for (int i = 0; i < 6; i++) v += ln(length(p - 0.60 * vec2(sin(float(i) * 1.0472 - turn * 0.2), cos(float(i) * 1.0472 - turn * 0.2))) - 0.17, 0.006) * 0.6;
	v += hand(p, turn, 0.78, 0.012) + hand(p, turn / 12.0 + 2.0, 0.52, 0.020);
	v += smoothstep(1.0, 0.0, r) * 0.05;
	ALBEDO = tint * v * fade * step(r, 1.0);
}
