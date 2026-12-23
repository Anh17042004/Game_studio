shader_type spatial;
// Gương thời gian: vành đồng hồ mười hai khắc, mặt gương là nước gợn. kind 0 quá khứ, 1 tương lai, 2 mặt đồng hồ dưới đất.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
instance uniform float fade = 1.0;
instance uniform float wave = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; p.y = -p.y;
	float r = length(p), a = atan(p.x, p.y);
	vec3 hi = kind < 0.5 ? vec3(1.0, 0.66, 0.30) : (kind < 1.5 ? vec3(0.50, 0.78, 1.0) : vec3(0.95, 0.86, 0.62));
	vec3 lo = kind < 0.5 ? vec3(0.16, 0.08, 0.03) : vec3(0.02, 0.06, 0.18);
	float v = smoothstep(0.012, 0.004, abs(r - 0.96)) + smoothstep(0.010, 0.003, abs(r - 0.80));
	float s = a / TAU * 60.0; float maj = step(abs(fract(a / TAU * 12.0 + 0.5) - 0.5), 0.045);
	v += step(0.80, r) * step(r, 0.84) * step(abs(fract(s) - 0.5), 0.12) * 0.7 + step(0.80, r) * step(r, 0.955) * maj * 0.9;
	float id = floor(a / TAU * 12.0);
	vec2 q = vec2(fract(a / TAU * 12.0) - 0.5, (r - 0.90) * 12.0);
	float g1 = fract(sin(id * 41.3) * 713.1), g2 = fract(sin(id * 17.9) * 313.7);
	v += step(abs(q.x), 0.22) * step(abs(q.y), 0.42) * min(step(abs(q.x - (g1 - 0.5) * 0.3), 0.045) + step(abs(q.y - (g2 - 0.5) * 0.6), 0.10) + step(abs(q.y + g1 * 0.35), 0.08), 1.0);
	float dirn = kind < 0.5 ? -1.0 : 1.0;
	for (int i = 0; i < 2; i++) {
		float an = dirn * TIME * (i == 0 ? 7.0 : 1.1) + float(i) * 2.0;
		vec2 d = vec2(sin(an), cos(an)); float along = dot(p, d), off = abs(p.x * d.y - p.y * d.x);
		v += step(0.0, along) * step(along, i == 0 ? 0.72 : 0.50) * smoothstep(0.014 + 0.012 * float(i), 0.004, off) * (kind > 1.5 ? 1.0 : 0.45);
	}
	float n = texture(noise, p * 0.5 + vec2(TIME * 0.05 * dirn, 0.0)).r;
	float rip = 0.5 + 0.5 * sin(r * 34.0 - TIME * 9.0 * dirn + n * 7.0);
	float inn = smoothstep(0.80, 0.78, r) * (kind > 1.5 ? 0.0 : 1.0);
	vec3 c = mix(lo, hi * 0.55, n * 0.6 + rip * 0.28 * (0.4 + wave)) + hi * pow(rip, 8.0) * (0.12 + 0.6 * wave) + hi * exp(-r * r * 5.0) * 0.5;
	ALBEDO = ((hi * 0.9 + 0.25) * v + c * inn + hi * smoothstep(1.0, 0.8, r) * step(0.8, r) * 0.10) * fade;
	ALPHA = clamp(inn * 0.80 + v * 0.35, 0.0, 1.0) * fade;
}
