shader_type spatial;
// Ba pháp thân: 0 Tiên (ngọc lam), 1 Ma (đá đen nứt dung nham), 2 Phật (vàng đúc). Tự tính sáng để vẽ sau màn giông mà không chìm tối.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
uniform int kind = 0;
uniform int part = 0;            // 0 da thịt, 1 vải, 2 tóc sừng hạt, 3 lụa bay
uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float gilt = 0.0;   // nhuộm ánh vàng: 0 giữ màu gốc
instance uniform float rage = 0.0;   // bừng sáng lúc ra đòn
varying vec3 lp;
void vertex() {
	if (part == 3) {
		float t = TIME * 1.7;
		VERTEX += vec3(sin(UV.y * 15.0 - t * 2.0) * 0.035, sin(UV.y * 11.0 - t * 2.6 + 1.0) * 0.045, cos(UV.y * 13.0 - t * 2.2) * 0.055);
	}
	if (part == 1) VERTEX += NORMAL * sin(UV.y * 9.0 - TIME * 2.6 + UV.x * 25.0) * 0.010 * UV.y;
	lp = VERTEX;
}
void fragment() {
	vec3 n = NORMAL;
	if (part == 0) {
		vec3 q = texture(nrm, UV).xyz * 2.0 - 1.0;
		q.z = sqrt(max(1.0 - dot(q.xy, q.xy), 0.0));
		n = normalize(TANGENT * q.x * 1.35 + BINORMAL * q.y * 1.35 + NORMAL * q.z);
	}
	float ns = texture(noise, lp.xy * 0.55 + lp.z * 0.3).r;
	// hiện hình và tan đi: cháy dần theo vân mây, mép sáng rực
	float gone = ns * 0.75 + 0.25 * (1.0 - clamp(lp.y / 2.0, 0.0, 1.0)) - fade * 1.08 + 0.04;
	if (gone > 0.0 || fade < 0.01) discard;
	float edge = smoothstep(-0.07, 0.0, gone) * step(fade, 0.995);
	vec3 L = normalize(vec3(-0.50, 0.66, 0.56));
	float d = clamp(dot(n, L) * 0.5 + 0.5, 0.0, 1.0);
	float f = pow(1.0 - clamp(abs(dot(n, VIEW)), 0.0, 1.0), 3.0);
	float sp = max(dot(n, normalize(L + VIEW)), 0.0);
	vec3 R = reflect(-VIEW, n);
	vec3 raw = texture(tex, UV).rgb;
	float l = dot(raw, vec3(0.30, 0.55, 0.15));
	float shade = COLOR.r;
	vec3 c; vec3 hot; float a = 1.0;
	if (kind == 2) {
		float env = smoothstep(-0.25, 0.95, R.y + 0.22 * sin(R.x * 5.0));
		float ao = part == 0 ? mix(0.52, 1.0, smoothstep(0.05, 0.42, l)) : mix(0.35, 1.0, shade);
		if (part == 1) {
			// cà sa đỏ thẫm, đường may ô ruộng chỉ vàng
			vec2 g = UV * vec2(14.0, 6.0); g.x += step(1.0, mod(g.y, 2.0)) * 0.5;
			vec2 e = min(fract(g), 1.0 - fract(g));
			float seam = max(smoothstep(0.075, 0.045, e.x), smoothstep(0.045, 0.025, e.y));
			float hem = smoothstep(0.955, 0.962, UV.y);
			c = mix(vec3(0.115, 0.010, 0.010), vec3(0.56, 0.075, 0.035), d * d) * ao;
			vec3 au = mix(vec3(0.24, 0.10, 0.02), vec3(1.0, 0.74, 0.34), pow(d, 1.7)) * mix(0.55, 1.0, ao);
			c = mix(c, au, clamp(seam * 0.85 + hem, 0.0, 1.0));
			c += vec3(1.0, 0.45, 0.20) * f * 0.16;
		} else {
			c = mix(vec3(0.085, 0.028, 0.008), vec3(0.86, 0.49, 0.125), pow(d, 1.7));
			c = mix(c, vec3(1.0, 0.80, 0.40), pow(env, 2.0) * 0.85 * d);
			c += vec3(1.0, 0.94, 0.76) * pow(sp, 46.0) * 0.75;
			c *= ao;
			if (part == 2) c = mix(c, vec3(0.05, 0.11, 0.20) * (0.4 + 1.3 * d) + vec3(0.5, 0.7, 1.0) * pow(sp, 30.0) * 0.5, step(COLOR.g, 0.5));
			c += vec3(1.0, 0.66, 0.24) * f * 0.45;
		}
		c += vec3(1.0, 0.62, 0.20) * rage * (0.10 + 0.5 * f);
		hot = vec3(1.0, 0.80, 0.40);
	} else if (kind == 1) {
		float crack = 0.0;
		float ce = texture(cells, vec2(lp.x + lp.z * 0.7, lp.y) * 1.15).r;
		float fl = texture(noise, lp.xy * 1.7 + vec2(0.0, -TIME * 0.10)).r;
		if (part == 0) {
			c = mix(vec3(0.012, 0.009, 0.014), vec3(0.215, 0.150, 0.155), pow(d, 1.8)) * mix(0.55, 1.15, smoothstep(0.05, 0.42, l));
			c += vec3(0.62, 0.50, 0.55) * pow(sp, 24.0) * 0.32;
			float v = abs(texture(noise, vec2(lp.x + lp.z * 0.8, lp.y) * 0.62 + 0.17).r - 0.5) + 0.35 * abs(texture(noise, vec2(lp.x - lp.z, lp.y) * 1.5).r - 0.5);
			crack = smoothstep(0.050, 0.012, v);
			float heat = smoothstep(0.30, 0.62, fl);
			c = mix(c, c * 0.35, smoothstep(0.10, 0.04, v));
			c += mix(vec3(0.95, 0.10, 0.01), vec3(1.0, 0.62, 0.18), crack * heat) * crack * (0.55 + 0.75 * heat + 0.9 * rage);
		} else if (part == 1) {
			float rag = texture(noise, vec2(UV.x * 5.0, UV.y * 0.5)).r;
			if (UV.y > 0.70 + 0.55 * (rag - 0.30)) discard;
			c = mix(vec3(0.010, 0.006, 0.009), vec3(0.165, 0.030, 0.032), pow(d, 1.6)) * mix(0.30, 1.0, shade);
			float brim = smoothstep(0.045, 0.0, 0.70 + 0.55 * (rag - 0.30) - UV.y);
			c += vec3(1.0, 0.22, 0.03) * brim * (0.7 + 0.5 * fl);
		} else if (part == 4) {
			float st = texture(noise, vec2(UV.x * 9.0, UV.y * 0.7 - TIME * 0.12)).r;
			c = mix(vec3(0.012, 0.006, 0.008), vec3(0.17, 0.055, 0.050), pow(d, 1.6)) * (0.5 + st);
			c += vec3(1.0, 0.24, 0.03) * smoothstep(0.60, 0.74, st) * 0.75;
		} else {
			c = mix(vec3(0.020, 0.012, 0.014), vec3(0.30, 0.215, 0.19), pow(d, 1.7)) * mix(0.45, 1.0, shade);
			c += vec3(1.0, 0.28, 0.05) * COLOR.g * (0.65 + 0.5 * fl);
			c += vec3(0.7, 0.55, 0.55) * pow(sp, 30.0) * 0.22;
		}
		c += vec3(0.95, 0.085, 0.045) * f * (0.55 + 0.6 * rage);
		hot = vec3(1.0, 0.36, 0.06);
	} else {
		if (part == 0) {
			c = mix(vec3(0.050, 0.095, 0.185), mix(raw * vec3(0.80, 0.95, 1.12), vec3(l) * vec3(0.78, 0.94, 1.10), 0.45), smoothstep(0.0, 0.22, l) * 0.92 + 0.08);
			c *= mix(0.36, 1.12, pow(d, 1.35));
			c += vec3(0.80, 0.94, 1.0) * pow(sp, 34.0) * 0.18;
		} else if (part == 2) {
			c = COLOR.rgb * (0.16 + 0.95 * pow(d, 1.6)) * vec3(0.86, 0.97, 1.08);
			c += vec3(0.85, 0.95, 1.0) * pow(sp, 26.0) * 0.55;
		} else {
			c = mix(vec3(0.16, 0.34, 0.60), vec3(0.88, 0.97, 1.0), pow(d, 1.2)) * mix(0.55, 1.0, shade);
			float trim = smoothstep(0.10, 0.06, min(UV.x, 1.0 - UV.x));
			c = mix(c, vec3(0.45, 0.82, 1.0), trim * 0.7);
			a = 0.86 * smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.90, UV.y);
		}
		c += vec3(0.24, 0.66, 1.0) * f * (0.75 + 0.6 * rage);
		c += vec3(0.30, 0.65, 1.0) * rage * 0.10;
		hot = vec3(0.55, 0.88, 1.0);
	}
	if (gilt > 0.0) {
		float g = dot(c, vec3(0.30, 0.50, 0.20));
		c = mix(c, mix(vec3(0.10, 0.035, 0.010) * smoothstep(0.0, 0.25, g), kind == 2 ? vec3(0.95, 0.56, 0.17) : vec3(1.0, 0.78, 0.42), smoothstep(0.05, kind == 2 ? 0.46 : 0.95, g)) + vec3(1.0, 0.50, 0.14) * f * 0.35, gilt);
		hot = mix(hot, vec3(1.0, 0.72, 0.30), gilt);
	}
	c = mix(c, hot * 1.6, edge);
	ALBEDO = c;
	ALPHA = a;
}
