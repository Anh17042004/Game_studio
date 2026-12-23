shader_type spatial;
// Lông chim Bằng: xanh đen ở lưng, xanh biển sâu ở cánh, ngọn băng trắng; sao đêm còn vương trên lông phủ, lôi quang chạy dọc rìa khi vận lực.
// UV = ngang, dọc sợi; UV2.x = dài/rộng; COLOR = loại, sắc, ngẫu nhiên, bóng. Loại: 0 da, .2 lông nhỏ, .4 lông bay, .6 lụa gió, .72 chân, .8 mỏ, 1 mắt.
render_mode cull_disabled, blend_mix, depth_draw_always, diffuse_burley, specular_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
uniform float fade = 1.0;
uniform float power = 0.0;
uniform float fill = 1.15;
varying vec3 q;
void vertex() {
	q = VERTEX;
	float kind = COLOR.r;
	if (kind > 0.3 && kind < 0.5) {
		float t = UV.y * UV.y;
		VERTEX.y += sin(TIME * 7.0 + COLOR.b * 30.0 + VERTEX.x * 1.1) * 0.045 * t;
	} else if (kind > 0.5 && kind < 0.7) {
		// lụa gió lượn thành sóng dài
		float t = UV.y, s = COLOR.g * 4.0;
		VERTEX += vec3(sin(TIME * 2.4 - t * 7.0 + s) * 0.55, sin(TIME * 3.1 - t * 8.0 + s * 1.7) * 0.42, 0.0) * smoothstep(0.0, 0.7, t);
	}
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 437.58); }
vec3 sea(float k) {
	vec3 c = mix(vec3(0.006, 0.014, 0.034), vec3(0.012, 0.060, 0.150), smoothstep(0.0, 0.28, k));
	c = mix(c, vec3(0.030, 0.200, 0.400), smoothstep(0.24, 0.55, k));
	c = mix(c, vec3(0.260, 0.600, 0.780), smoothstep(0.52, 0.80, k));
	return mix(c, vec3(0.840, 0.960, 1.0), smoothstep(0.78, 1.0, k));
}
void fragment() {
	float kind = COLOR.r, tone = COLOR.g, rnd = COLOR.b;
	float u = (UV.x - 0.5) * 2.0, v = UV.y, au = abs(u);
	vec3 nn = normalize(NORMAL);
	if (dot(nn, VIEW) < 0.0) nn = -nn;
	vec3 wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz, wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(nn, VIEW), 0.0, 1.0);
	float run = texture(noise, q.xz * 0.11 + vec2(TIME * 0.22, -TIME * 0.30)).r;
	float gone = fade * 1.3 - texture(noise, q.xz * 0.13 + q.y * 0.3).r - 0.10;
	if (gone < 0.0 && fade < 0.995) discard;
	vec3 ice = vec3(0.26, 0.76, 1.0), c, em = vec3(0.0);
	float rimk = 1.0;
	if (kind > 0.1 && kind < 0.66) rimk = kind < 0.3 ? 0.34 : 0.10;
	if (kind < 0.1) {
		c = sea(tone) * 0.8;
	} else if (kind < 0.5) {
		float ratio = UV2.x, flight = step(0.3, kind), hand = flight * step(0.76, tone);
		float tip = mix(0.62, 0.84, flight);
		float half_w = v > tip ? pow(max(1.0 - pow((v - tip) / (1.0 - tip), 2.0), 0.0), mix(0.55, 0.62, flight)) : 1.0;
		half_w *= mix(0.34, 1.0, smoothstep(0.0, 0.30, v));
		// lông sơ cấp thắt lại ở nửa ngoài nên các chóp xòe rời như ngón tay
		half_w *= 1.0 - 0.42 * hand * smoothstep(0.42, 0.66, v);
		float barb = v * ratio * 9.0 - au * 5.0 + rnd * 7.0;
		float split = texture(noise, vec2(rnd * 3.7 + sign(u) * 0.21, v * ratio * 0.42 - au * 0.22)).r;
		float ragged = (split - 0.5) * mix(0.35, 0.40, v) * mix(1.0, 0.40, flight) + (abs(fract(barb) - 0.5) - 0.25) * 0.10;
		float e = half_w + ragged * 0.50 * smoothstep(0.15, 0.6, v) - au;
		if (e < 0.0) discard;
		if (split > 0.72 && au > 0.12 && v > 0.35 && abs(fract(v * ratio * 1.1 - au * 0.8 + rnd) - 0.5) < 0.030) discard;
		float fib = 0.78 + 0.22 * smoothstep(0.0, 0.35, abs(fract(barb) - 0.5));
		float stem = smoothstep(0.070, 0.025, au / max(1.25 - v, 0.2));
		// lông bay có ba vằn ngang như chim săn mồi, ngọn trắng băng
		float bar = flight * smoothstep(0.10, 0.02, abs(fract(v * 3.6 + 0.15 + (split - 0.5) * 0.10) - 0.5) - 0.12) * smoothstep(0.92, 0.75, v);
		float grow = mix(tone * 0.70 + v * 0.30, 0.20 + 0.34 * pow(v, 1.6) + (rnd - 0.5) * 0.08, flight);
		grow += flight * 0.42 * smoothstep(0.86, 0.97, v);
		c = sea(clamp(grow - 0.14 * bar + (split - 0.5) * 0.18, 0.0, 1.0)) * fib;
		c *= mix(0.36, 1.0, smoothstep(0.10, 0.60, v)) * COLOR.a;
		c *= mix(1.0, mix(0.42, 1.12, smoothstep(-0.9, 0.5, u * sign(UV2.y + 0.0001))), flight);
		float edge = smoothstep(mix(0.16, 0.07, flight), 0.02, e) * smoothstep(mix(0.35, 0.40, flight), mix(0.75, 0.90, flight), v);
		c = mix(c, vec3(0.55, 0.86, 0.98), edge * mix(0.42, 0.50, flight));
		c = mix(c, vec3(0.62, 0.80, 0.88) * (0.30 + 0.60 * v), stem * mix(0.25, 0.75, flight));
		em += ice * edge * (0.10 + 0.60 * power) + vec3(0.60, 0.90, 1.0) * edge * smoothstep(0.62, 0.70, run) * power * 1.6;
		em += sea(0.75 + 0.25 * v) * flight * smoothstep(0.88, 1.0, v) * (0.22 + 0.45 * power);
		// sao của cá Côn còn vương trên lông phủ
		float h = hash(vec2(rnd * 91.7, tone * 37.1));
		float star = kind < 0.3 && tone < 0.5 ? step(h, 0.34) * smoothstep(0.10, 0.0, length(vec2(u * 0.5 + (fract(h * 17.0) - 0.5) * 0.5, (v - 0.55 - fract(h * 31.0) * 0.25) * ratio * 0.5))) : 0.0;
		em += vec3(0.62, 0.90, 1.0) * star * (0.7 + 0.5 * sin(TIME * 3.0 + rnd * 50.0)) * (0.8 + power);
	} else if (kind < 0.66) {
		// lụa gió: mỏng, tơ dọc, tan ở ngọn
		float thread = texture(noise, vec2(u * 0.35 + rnd, v * 0.8 - TIME * 0.25)).r;
		if (thread < 0.20 + 0.45 * v * v || au > 0.97 - 0.3 * thread) discard;
		c = mix(vec3(0.03, 0.20, 0.34), vec3(0.30, 0.66, 0.80), thread);
		em += mix(vec3(0.08, 0.42, 0.72), vec3(0.60, 0.92, 1.0), smoothstep(0.4, 0.75, thread)) * (0.30 + 0.45 * power) * (1.0 - 0.6 * v);
	} else if (kind < 0.76) {
		// chân đồng cổ có khoanh vảy, vuốt đen thép
		float claw = tone * smoothstep(0.52, 0.60, v);
		float scute = abs(fract(v * mix(13.0, 11.0, tone)) - 0.5) * 2.0;
		c = mix(vec3(0.52, 0.36, 0.14), vec3(0.74, 0.53, 0.22), smoothstep(0.05, 0.9, scute)) * mix(0.78, 1.0, smoothstep(0.0, 0.14, scute)) * (0.7 + 0.6 * texture(noise, vec2(UV.x * 1.3, v * 2.0)).r);
		c = mix(c, mix(vec3(0.020, 0.028, 0.040), vec3(0.16, 0.22, 0.27), smoothstep(0.95, 0.60, v)), claw);
		em += vec3(0.75, 0.92, 1.0) * pow(clamp(dot(reflect(-wv, wn), moon), 0.0, 1.0), 14.0) * mix(0.25, 0.9, claw);
		em += ice * claw * smoothstep(0.80, 1.0, v) * power * 0.6;
	} else if (kind < 0.9) {
		// mỏ: gốc vàng cũ, chóp thép đen; tone 0 là lưỡi
		float grain = texture(noise, vec2(UV.x * 1.5, UV.y * 1.2)).r;
		c = mix(vec3(0.92, 0.62, 0.18), vec3(0.055, 0.070, 0.085), smoothstep(0.30, 0.68, v + (grain - 0.5) * 0.25)) * (0.80 + 0.4 * grain);
		c = mix(vec3(0.45, 0.13, 0.13), c, step(0.1, tone));
		em += vec3(0.80, 0.94, 1.0) * pow(clamp(dot(reflect(-wv, wn), moon), 0.0, 1.0), 16.0) * 0.7 + vec3(0.8, 0.9, 1.0) * pow(clamp(dot(reflect(-wv, wn), normalize(vec3(-moon.x, 0.8, -moon.z))), 0.0, 1.0), 22.0) * 0.4;
	} else {
		float turn = UV.x * TAU;
		vec2 g = vec2(sin(turn), cos(turn)) * sin(min(v, 0.5) * PI) * 0.088;
		float d = length(g);
		c = vec3(0.02);
		em = mix(vec3(1.0, 0.80, 0.28), vec3(0.95, 0.36, 0.03), smoothstep(0.030, 0.066, d)) * (1.35 + 1.0 * power);
		em *= smoothstep(0.026, 0.032, d) * smoothstep(0.080, 0.068, d);
		em += vec3(1.0) * smoothstep(0.015, 0.008, length(g - vec2(-0.026, 0.028))) * 0.9;
		rimk = 0.0;
	}
	float back = pow(1.0 - ndv, 2.6) * smoothstep(-0.25, 0.75, dot(wn, moon));
	c *= mix(0.55, 1.0, smoothstep(0.10, 0.85, up));
	float through = kind > 0.3 && kind < 0.5 ? smoothstep(0.1, 0.9, dot(-wn, moon)) * 0.30 : 0.0;
	em += c * (0.30 + through + 0.45 * max(dot(wn, moon), 0.0)) + c * vec3(0.85, 1.0, 1.12) * max(dot(wn, normalize(vec3(-moon.x, 0.25, -moon.z))), 0.0) * fill * 0.75;
	em += vec3(0.46, 0.82, 1.0) * back * rimk * (0.45 + 0.12 * fill + 0.3 * power);
	em += ice * smoothstep(0.16, 0.0, gone) * 2.2 * step(fade, 0.995);
	NORMAL = nn;
	ALBEDO = c * 0.40;
	ROUGHNESS = 1.0;
	EMISSION = em;
	ALPHA = 1.0;
}
