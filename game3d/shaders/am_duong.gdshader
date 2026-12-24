shader_type spatial;
// Thái Cực Đồ trải trên đất: hai nửa trắng đen như mực loang, mắt cá, vòng bát quái vàng quay ngược chiều. spin: góc quay; up 1 là tấm dựng đứng.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float spin = 0.0;
instance uniform float hot = 0.0;
instance uniform float age = 0.0;
vec2 rot(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(p.x * c - p.y * s, p.x * s + p.y * c); }
void fragment() {
	vec2 u = UV * 2.0 - 1.0;
	float R = length(u);
	vec2 p = rot(u, spin) / 0.72;
	float r = length(p);
	float ink = texture(noise, p * 0.55 + 0.02 * TIME).r, flow = texture(noise, rot(p, r * 1.6) * 0.42 + vec2(TIME * 0.03, 0.0)).r;
	vec2 w = p + (vec2(ink, texture(noise, p * 0.55 + 0.4).r) - 0.5) * 0.030;
	float up = length(w - vec2(0.0, 0.5)), dn = length(w + vec2(0.0, 0.5));
	float d = up < 0.5 ? up - 0.5 : (dn < 0.5 ? 0.5 - dn : -w.x);
	float lite = smoothstep(0.012, -0.012, d);
	lite = mix(lite, 0.0, smoothstep(0.13, 0.115, up));
	lite = mix(lite, 1.0, smoothstep(0.13, 0.115, dn));
	vec3 white = mix(vec3(0.44, 0.52, 0.62), vec3(0.86, 0.87, 0.84), smoothstep(0.30, 0.70, flow)) , black = mix(vec3(0.010, 0.012, 0.022), vec3(0.09, 0.11, 0.18), smoothstep(0.45, 0.8, flow));
	float disc = smoothstep(1.0, 0.985, r);
	vec3 c = mix(black, white, lite) * disc;
	float al = disc * mix(0.92, 0.80, lite);
	float seam = exp(-abs(d) * 60.0) * disc;
	// hai vòng vàng và tám quẻ
	float g = exp(-abs(R - 0.735) * 170.0) + exp(-abs(R - 0.955) * 170.0) + 0.6 * exp(-abs(R - 0.765) * 260.0);
	vec2 b = rot(u, -spin * 0.6);
	float ang = atan(b.y, b.x) / TAU * 8.0, id = floor(ang), f = fract(ang) - 0.5;
	float bar = 0.0;
	for (int i = 0; i < 3; i++) {
		float rr = 0.80 + float(i) * 0.055, bit = mod(floor((id + 8.0) / exp2(float(i))), 2.0);
		float on = smoothstep(0.017, 0.012, abs(R - rr)) * smoothstep(0.27, 0.255, abs(f));
		bar += on * (bit > 0.5 ? 1.0 : smoothstep(0.035, 0.05, abs(f)));
	}
	vec3 gold = vec3(1.0, 0.76, 0.34);
	c += gold * (min(g, 1.2) + bar * 0.95) * (0.8 + 0.8 * hot) + mix(gold, vec3(0.7, 0.9, 1.0), lite) * seam * (0.35 + 1.1 * hot);
	al = max(al, clamp(bar + g * 0.6, 0.0, 1.0) * 0.8);
	al = max(al, smoothstep(0.98, 0.94, R) * 0.42);
	float show = fade * smoothstep(1.02, 0.99, R);
	float open = smoothstep(age * 1.25, age * 1.25 - 0.12, R + (ink - 0.5) * 0.16);
	ALBEDO = c * show * open;
	ALPHA = al * show * open;
}
