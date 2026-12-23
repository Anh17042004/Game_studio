shader_type spatial;
// Không gian vỡ như gương ở cuối đường quyền: khe đen toác từ tâm, mép khe rực vàng, rồi liền lại.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
instance uniform float age = 0.0;
float hs(float x) { return fract(sin(x * 91.7 + 3.1) * 43758.5) - 0.5; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / 6.28318;
	float n = texture(noise, p * 0.45).r;
	float reach = (1.0 - pow(1.0 - clamp(age * 5.0, 0.0, 1.0), 3.0)) * 0.95;
	float heal = 1.0 - smoothstep(0.45, 1.0, age);
	float in_ = smoothstep(reach, reach * 0.55, r + (n - 0.5) * 0.4);
	// tia nứt gãy khúc tỏa từ tâm
	// mỗi tia là một đường gãy vài khúc dài, như kính vỡ
	float sp = (a + 0.5) * 13.0, id = floor(sp), seg = r * 4.5 + hs(id) * 2.0;
	float bend = mix(hs(id * 7.0 + floor(seg)), hs(id * 7.0 + floor(seg) + 1.0), fract(seg));
	float f = abs(fract(sp) - 0.5 + bend * 0.62) * r * 0.48;
	float len = 0.45 + 0.55 * fract(sin(id * 37.1) * 913.3);
	float w = 0.034 * (1.0 - smoothstep(0.0, len, r)) * heal;
	float gap = smoothstep(w, w * 0.6, f) * step(0.002, w);
	float web = smoothstep(0.045, 0.012, texture(cells, p * 0.28).r) * smoothstep(0.70, 0.15, r) * heal;
	float hole = smoothstep(0.17, 0.12, r + (n - 0.5) * 0.10) * heal;
	float dark = clamp(gap + hole, 0.0, 1.0) * in_;
	float lip = (smoothstep(w + 0.020, w, f) * step(0.002, w) * (1.0 - gap) + smoothstep(0.30, 0.13, r) * (1.0 - hole) * heal) * in_ * (1.0 - hole);
	vec3 star = vec3(0.10, 0.05, 0.20) * n + vec3(0.7, 0.6, 1.0) * smoothstep(0.80, 0.9, texture(noise, p * 3.1).r) * 0.5;
	vec3 c = star * dark + vec3(1.0, 0.74, 0.34) * (lip * 0.95 + web * in_ * (0.35 + exp(-age * 7.0))) + vec3(1.0, 0.95, 0.85) * lip * lip * exp(-age * 4.0);
	ALBEDO = c; ALPHA = clamp(dark * 0.94 + lip * 0.2, 0.0, 1.0);
}
