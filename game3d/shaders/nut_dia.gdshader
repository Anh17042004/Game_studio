shader_type spatial;
// Mặt sân nứt toác quanh chỗ nện: khe chạy ra ngoài theo tia, nối nhau bằng vành gãy khúc, lòng khe rực cam rồi nguội.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float age = 0.0;      // giây
instance uniform float inner = 0.33;   // nửa cạnh khối vừa nện, theo tỉ lệ tấm
instance uniform float turn = 0.0;
instance uniform float hold = 5.0;
float h(float n) { return fract(sin(n * 127.1 + 3.7) * 43758.5453); }
// trả về (khoảng cách tới khe gần nhất, bề rộng khe tại đó)
vec2 rays(float r, float a, float n, float from, float to, float seed, float w) {
	vec2 best = vec2(9.0, 0.0);
	float id = floor(a * n), q = r * 11.0, j = floor(q), f = fract(q);
	for (float k = -1.0; k < 1.5; k += 1.0) {
		float i = mod(id + k + n, n);
		float b0 = h(i * 17.0 + j * 3.1 + seed) - 0.5, b1 = h(i * 17.0 + (j + 1.0) * 3.1 + seed) - 0.5;
		float c = (i + 0.5 + (h(i + seed) - 0.5) * 0.7 + mix(b0, b1, f) * 0.34 / max(r * 1.6, 0.4)) / n;
		float da = abs(fract(a - c + 0.5) - 0.5) * 6.28318 * r;
		float end = mix(mix(from, to, 0.35), to, h(i * 5.3 + seed));
		float ww = w * (1.0 - smoothstep(from, end, r)) * step(r, end);
		if (da - ww < best.x - best.y && ww > 0.0) best = vec2(da, ww);
	}
	return best;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
	float r = length(p), a = atan(p.y, p.x) / 6.28318 + 0.5, sq = max(abs(p.x), abs(p.y));
	float run = inner + (1.02 - inner) * (1.0 - exp(-age * 9.0));
	vec2 A = rays(r, a, 15.0, inner, 0.98, 1.0, 0.0185), B = rays(r, a, 37.0, inner, 0.74, 41.0, 0.0085);
	vec2 d = A.x - A.y < B.x - B.y ? A : B;
	for (float i = 0.0; i < 2.5; i += 1.0) {        // vành gãy khúc nối các tia
		float n = 47.0, x = a * n + i * 0.37, s = floor(x), g = floor(s / 4.0);
		float r0 = inner * (1.32 + i * 0.42), rr = r0 + (mix(h(s + i * 31.0), h(mod(s + 1.0, n) + i * 31.0), fract(x)) - 0.5) * 0.085 + (h(g + i * 13.0) - 0.5) * 0.06 * (1.0 - abs(fract(x / 4.0) * 2.0 - 1.0));
		float on = step(h(g * 3.0 + i * 7.0), 0.56 - i * 0.16), ww = 0.0062 * (1.0 - i * 0.28) * on * (0.35 + 0.65 * h(s + 5.0)), dd = abs(r - rr);
		if (on > 0.0 && dd - ww < d.x - d.y) d = vec2(dd, ww);
	}
	float go = smoothstep(run, run - 0.05, r) * smoothstep(inner - 0.03, inner + 0.01, sq);
	float gone = 1.0 - smoothstep(hold - 1.4, hold, age);
	float heat = exp(-age * 0.62) * pow(smoothstep(0.92, inner, r), 1.5), n = texture(noise, UV * 5.0 + age * 0.05).r;
	float aa = fwidth(r) + 0.0008;
	float core = (1.0 - smoothstep(-aa, aa, d.x - d.y)) * step(0.0005, d.y);
	float deep = clamp(1.0 - d.x / max(d.y, 0.0005), 0.0, 1.0);
	float glow = exp(-max(d.x - d.y, 0.0) * 34.0) * step(0.0005, d.y);
	float lip = exp(-max(d.x - d.y, 0.0) * 130.0) * step(0.0005, d.y) * (1.0 - core);
	vec3 hot = mix(vec3(0.85, 0.14, 0.02), vec3(1.0, 0.72, 0.30), deep * (0.5 + n * 0.6));
	vec3 c = core * hot * (heat * 1.9) * (0.55 + 0.9 * n) + vec3(1.0, 0.30, 0.07) * glow * heat * 0.30 + vec3(0.30, 0.27, 0.24) * lip * 0.35;
	ALBEDO = c * go * gone;
	ALPHA = clamp(core * 0.94 + glow * 0.22 + lip * 0.25, 0.0, 1.0) * go * gone;
}
