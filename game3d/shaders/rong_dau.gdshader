shader_type spatial;
// Đầu, hàm, chân rồng. COLOR.a: 1 da vảy, 0.8 lông bay, 0.6 sừng răng, 0.4 trong miệng, 0 phát sáng. UV = z, y; UV2 = x, độ bay.
render_mode cull_disabled, blend_mix, depth_draw_always, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 1.0;
uniform vec4 dye = vec4(1.0, 0.72, 0.28, 0.0);      // nhuộm màu khác cho giao long, a là độ phủ
uniform float cut = 0.0;
uniform float day = 0.0;
uniform float power = 0.0;
uniform vec3 moon = vec3(0.0, 0.78, 0.62);
varying vec3 q;
varying float loose;
varying vec3 tang;
float c0(vec3 c) { return max(c.r, max(c.g, c.b)); }
vec3 dyed(vec3 c) { float l = dot(c, vec3(0.30, 0.52, 0.18)); return mix(c, dye.rgb * l * 2.1 + dye.rgb * vec3(1.0, 0.92, 0.70) * l * l * 0.9, dye.a); }
void vertex() {
	q = vec3(UV2.x, UV.y, UV.x);
	loose = UV2.y;
	VERTEX += vec3(sin(TIME * 5.0 - q.z * 3.2 + q.y * 2.0), sin(TIME * 6.3 - q.z * 2.7 + q.x * 3.0), 0.35 * sin(TIME * 4.1 + q.x * 5.0)) * 0.16 * loose;
	tang = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
}
vec3 scale_at(vec2 g) {
	float row = floor(g.y);
	for (int k = -1; k < 2; k++) {
		float r = row + float(k);
		float x = g.x + 0.5 * mod(r, 2.0);
		vec2 p = vec2((fract(x) - 0.5) / 0.62, (g.y - r) / 1.35);
		float d = length(p);
		if (p.y >= 0.0 && d < 1.0) return vec3(d, fract(sin(floor(x) * 12.9 + r * 78.2) * 437.5), p.x);
	}
	return vec3(1.0, 0.5, 0.0);
}
void fragment() {
	float n = texture(noise, q.zy * 0.8 + q.x * 0.5).r;
	if (n * 0.9 + 0.05 > fade) discard;
	if (length(VERTEX) < cut * (0.55 + 0.9 * n)) discard;
	vec3 nn = FRONT_FACING ? normalize(NORMAL) : -normalize(NORMAL);
	vec3 aura = vec3(0.16, 0.78, 0.66), c = COLOR.rgb, glow = vec3(0.0);
	float k = COLOR.a, rough = 0.7, spec = 0.35, metal = 0.0;
	if (k > 0.9) {
		float fine = mix(20.0, 11.0, smoothstep(-0.9, 0.4, q.z));                 // vảy mặt nhỏ dần về mũi
		float ang = atan(q.x, q.y - 0.08);
		vec3 sc = scale_at(vec2(ang / TAU * 36.0 + 0.55 * sin(ang * 4.0 + q.z * 5.0), q.z * fine + 0.45 * sin(q.z * 7.0 + ang * 3.0)));
		float d = sc.x, edge = smoothstep(0.78, 0.92, d) * smoothstep(1.0, 0.96, d), gap = smoothstep(0.95, 1.0, d);
		c *= (0.45 + 0.40 * d + 0.35 * sc.y) * (0.70 + 0.65 * n);
		c = mix(c, vec3(0.40, 0.36, 0.17), step(0.72, sc.y) * 0.45);
		c = mix(c, vec3(0.62, 0.52, 0.26), edge * (0.25 + 0.6 * n)) * (1.0 - 0.80 * gap);
		vec3 across = normalize(cross(nn, tang));
		nn = normalize(nn + tang * (0.55 - d) * 0.70 + across * (sc.z * 0.40 + (sc.y - 0.5) * 0.35));
		rough = 0.50 + 0.5 * (n - 0.5); metal = 0.08; spec = 0.30;
		glow = aura * (gap + edge * 0.3) * power * 0.5;
		// chóp mũi và môi là da trần nhăn, không có vảy
		float bare = max(0.9 * smoothstep(-1.26, -1.42, q.z), 0.0);
		float rib = texture(noise, vec2(q.x * 2.2, (q.y + q.z) * 1.4)).r;
		c = mix(c, mix(COLOR.rgb, vec3(0.17, 0.20, 0.13), 0.55) * (0.55 + 0.9 * rib), bare);
		nn = normalize(mix(nn, normalize(NORMAL) * (FRONT_FACING ? 1.0 : -1.0) + across * (rib - 0.5) * 0.5, bare));
	} else if (k > 0.7) {
		float hair = texture(noise, vec2((q.x + q.y) * 6.0, q.z * 0.5)).r;
		c *= 0.55 + 0.95 * hair;
		rough = 0.75; spec = 0.25;
		glow = c * 0.25 + aura * loose * loose * (0.02 + 0.10 * power);
	} else if (k > 0.5) {
		c *= 0.62 + 0.75 * texture(noise, vec2(atan(q.x, q.y) * 1.5, (q.y + q.z) * 0.35)).r;
		rough = 0.5; spec = 0.5;
	} else if (k > 0.2) {
		float wet = step(0.1, c.r), tongue = step(0.28, c.r);
		float fold = 0.5 + 0.5 * sin(q.z * 44.0 + (n - 0.5) * 5.0), vein = texture(noise, vec2(q.x * 3.0, q.z * 2.2)).r;
		// vòm miệng có gờ ngang và gân máu, lưỡi có rãnh giữa và gai nhỏ, họng tối dần
		c *= mix(0.45 + 0.75 * fold, 0.55 + 0.9 * texture(noise, q.zx * 5.0).r, tongue) * (0.55 + 0.9 * vein);
		c *= mix(1.0, smoothstep(0.0, 0.035, abs(q.x)) * 0.55 + 0.45, tongue);
		c *= mix(0.10, 1.0, smoothstep(0.05, -0.75, q.z));
		nn = normalize(nn + tang * (fold - 0.5) * 0.6 * (1.0 - tongue) * wet + cross(nn, tang) * (vein - 0.5) * 0.8 * wet);
		rough = mix(0.95, 0.34, wet); spec = 0.45 * wet;
		glow = vec3(0.10, 0.55, 0.65) * power * smoothstep(-0.9, 0.0, q.z) * 0.8 * wet;
	} else {
		// con ngươi dọc
		// mắt lục rực, lõi gần trắng
		vec2 g = vec2(q.z + 0.46, (q.y - 0.230) - (q.z + 0.46) * 0.55);
		float d = length(g * vec2(0.55, 1.4));
		float ray = texture(noise, vec2(atan(g.x, g.y) * 0.9, d * 1.4 - TIME * 0.12)).r;
		// mống mắt nhiều lớp: vành ngoài tối, thớ hổ phách, sáng dần vào con ngươi, có đốm phản quang
		vec3 iris = mix(vec3(1.0, 0.86, 0.36), vec3(0.95, 0.42, 0.04), smoothstep(0.018, 0.055, d));
		iris = mix(iris, vec3(0.16, 0.035, 0.0), smoothstep(0.058, 0.088, d));
		float fiber = pow(texture(noise, vec2(atan(g.x, g.y) * 2.6, d * 0.7)).r * 1.5, 2.2);
		glow = iris * (0.35 + 1.05 * fiber) * (1.05 + 1.3 * power);
		glow *= smoothstep(0.002, 0.012, abs(g.x) - 0.017 * smoothstep(0.075, 0.0, abs(g.y)));
		glow += vec3(1.0, 0.96, 0.85) * smoothstep(0.013, 0.005, length(g - vec2(-0.026, 0.026)));
		c = vec3(0.01); rough = 0.12;
	}

	// tối ở mặt dưới, viền ngọc ngược sáng dọc lưng, ánh bóng lấp lánh từng vảy
	vec3 wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz, wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(nn, VIEW), 0.0, 1.0);
	float back = pow(1.0 - ndv, 2.6) * smoothstep(-0.25, 0.75, dot(wn, moon));
	vec3 shine = vec3(0.70, 1.0, 0.90) * (pow(max(dot(reflect(-wv, wn), moon), 0.0), 26.0) * 0.55 + pow(max(dot(reflect(-wv, wn), normalize(vec3(0.5, 0.75, 0.45))), 0.0), 40.0) * 0.30);
	vec3 rimc = vec3(0.30, 0.95, 0.78) * back;
	c *= mix(0.42, 1.10, up);
	float gloss = step(0.9, k) + 0.12 * step(0.5, k) * step(k, 0.7) + 0.18 * step(0.7, k) * step(k, 0.9);
	glow += rimc * (0.55 * step(0.7, k) + 0.22 * step(0.5, k) * step(k, 0.7)) + shine * gloss;
	float f = pow(1.0 - ndv, 3.5);
	NORMAL = nn;
	ALBEDO = (c) * (1.0 + 1.5 * day * smoothstep(0.75, 0.15, max(c0(c), 0.0)));
	METALLIC = metal;
	ROUGHNESS = rough;
	SPECULAR = spec;
	EMISSION = dyed(c * 0.16 + glow + aura * (f * mix(0.05, 0.13, step(0.9, k)) * step(0.3, k) + smoothstep(0.12, 0.0, fade - n * 0.9) * 1.6 * step(fade, 0.995)));
	ALBEDO = dyed(ALBEDO);
	ALPHA = 1.0;
}
