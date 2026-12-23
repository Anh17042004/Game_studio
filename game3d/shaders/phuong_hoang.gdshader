shader_type spatial;
// Lông vũ phượng hoàng: mỗi mảnh là một chiếc lông có sống, thớ, viền vàng; đỏ thẫm ở gốc ra vàng trắng ở ngọn, chỉ rìa mới rực.
// UV = ngang, dọc sợi; UV2.x = dài/rộng; COLOR = loại, sắc, ngẫu nhiên, bóng.
render_mode cull_disabled, blend_mix, depth_draw_always, diffuse_burley, specular_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
uniform float fade = 1.0;
uniform float heat = 0.0;
varying vec3 q;
void vertex() {
	q = VERTEX;
	float kind = COLOR.r;
	if (kind > 0.3 && kind < 0.7) {
		// ngọn lông dài rung theo gió
		float t = UV.y * UV.y;
		VERTEX.y += sin(TIME * 9.0 + COLOR.b * 30.0 + VERTEX.x * 1.4) * 0.035 * t;
	}
}
vec3 fire(float k) {
	vec3 c = mix(vec3(0.115, 0.004, 0.008), vec3(0.50, 0.020, 0.012), smoothstep(0.0, 0.28, k));
	c = mix(c, vec3(0.95, 0.170, 0.020), smoothstep(0.24, 0.55, k));
	c = mix(c, vec3(1.0, 0.52, 0.090), smoothstep(0.50, 0.78, k));
	return mix(c, vec3(1.0, 0.86, 0.50), smoothstep(0.78, 1.0, k));
}
void fragment() {
	float kind = COLOR.r, tone = COLOR.g, rnd = COLOR.b;
	float u = (UV.x - 0.5) * 2.0, v = UV.y, au = abs(u);
	vec3 nn = FRONT_FACING ? normalize(NORMAL) : -normalize(NORMAL);
	vec3 wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(nn, VIEW), 0.0, 1.0);
	float burn = texture(noise, q.xz * 0.21 + vec2(0.0, -TIME * 0.35)).r;
	float gone = fade * 1.3 - texture(noise, q.xz * 0.16 + q.y * 0.3 + vec2(0.0, -TIME * 0.12)).r - 0.10;
	if (gone < 0.0 && fade < 0.995) discard;
	vec3 c, em = vec3(0.0);
	float rimk = 1.0;
	if (kind > 0.1 && kind < 0.66) rimk = kind < 0.3 ? 0.28 : 0.07;      // phiến phẳng: viền sáng dồn về mép lông, không phủ cả phiến
	if (kind < 0.1) {
		c = fire(tone) * 0.8;
	} else if (kind < 0.66) {
		float ratio = UV2.x, flight = step(0.3, kind) * step(kind, 0.5), crest = step(0.5, kind);
		// dáng lông: gốc thon, ngọn tròn; lông bay ngọn nhọn hơn
		float tip = mix(0.64, 0.80, flight);
		float half_w = v > tip ? pow(max(1.0 - pow((v - tip) / (1.0 - tip), 2.0), 0.0), mix(0.5, 0.7, flight)) : 1.0;
		half_w *= mix(0.30, 1.0, smoothstep(0.0, 0.30, v));
		if (crest > 0.5) half_w = 0.24 + 0.34 * smoothstep(0.0, 0.55, v) + 0.42 * exp(-pow((v - 0.84) / 0.15, 2.0));
		if (crest > 0.5) half_w *= sqrt(max(1.0 - pow(v, 14.0), 0.0));
		// thớ xiên, tơ tách thành khe nhỏ
		float barb = v * ratio * 9.0 - au * 5.0 + rnd * 7.0;
		float split = texture(noise, vec2(rnd * 3.7 + sign(u) * 0.21, v * ratio * 0.42 - au * 0.22)).r;
		float ragged = (split - 0.5) * mix(0.35, 0.50, v) * mix(1.0, 0.5, flight) + (abs(fract(barb) - 0.5) - 0.25) * 0.12;
		float e = half_w + ragged * 0.55 * smoothstep(0.15, 0.6, v) - au;
		if (e < 0.0) discard;
		if (split > 0.70 && au > 0.10 && v > 0.35 && abs(fract(v * ratio * 1.3 - au * 0.8 + rnd) - 0.5) < 0.035) discard;
		// lửa liếm ở ngọn lông bay
		if (flight > 0.5) {
			float lick = texture(noise, vec2(u * 0.35 + rnd * 5.0, v * 1.1 - TIME * 0.55)).r;
			if (v > 0.95 + (lick - 0.45) * 0.30) discard;
		}
		float fib = 0.80 + 0.20 * smoothstep(0.0, 0.35, abs(fract(barb) - 0.5));
		float stem = smoothstep(0.075, 0.025, au / max(1.25 - v, 0.2));
		float grow = mix(tone * 0.55 + v * 0.42, tone * 0.30 + pow(v, 2.2) * 0.56 + (rnd - 0.5) * 0.08, flight);
		if (crest > 0.5) grow = 0.46 + 0.42 * v;
		c = fire(clamp(grow + (split - 0.5) * 0.22, 0.0, 1.0)) * fib;
		// gốc lông bị hàng trên che nên tối, viền ngọn dát vàng
		c *= mix(0.40, 1.0, smoothstep(0.10, 0.60, v)) * COLOR.a;
		// phiến lông khum: một bên bắt sáng, một bên khuất, nên từng chiếc tách nhau
		c *= mix(1.0, mix(0.42, 1.10, smoothstep(-0.9, 0.5, u * sign(UV2.y + 0.0001))), flight);
		float gold = smoothstep(mix(0.17, 0.07, flight), 0.02, e) * smoothstep(mix(0.40, 0.62, flight), mix(0.75, 0.95, flight), v);
		c = mix(c, vec3(1.0, 0.62, 0.20), gold * mix(0.75, 0.55, flight));
		c = mix(c, vec3(1.0, 0.70, 0.30) * (0.35 + 0.65 * v), stem * mix(0.35, 0.80, flight));
		em += vec3(1.0, 0.42, 0.10) * gold * (0.22 + 0.55 * heat) + vec3(1.0, 0.50, 0.16) * pow(1.0 - ndv, 2.0) * smoothstep(0.10, 0.0, e) * 0.5;
		em += fire(0.62 + 0.38 * v) * flight * smoothstep(0.80, 1.0, v + (burn - 0.5) * 0.25) * (0.42 + 0.40 * heat);
		em += vec3(1.0, 0.24, 0.04) * smoothstep(0.52, 0.72, burn) * (0.10 + 0.55 * heat) * v;
		if (crest > 0.5) {
			em += c * 0.12;
			c *= 1.0 - 0.25 * heat;
			float d = length(vec2(u * 0.9, (v - 0.86) * 7.0));
			c = mix(c, vec3(0.30, 0.010, 0.020), smoothstep(0.50, 0.42, d));
			c = mix(c, vec3(0.05, 0.42, 0.40), smoothstep(0.30, 0.22, d));
			em += vec3(1.0, 0.55, 0.16) * smoothstep(0.10, 0.0, abs(d - 0.56)) * 0.9 + vec3(0.10, 0.75, 0.62) * smoothstep(0.24, 0.0, d) * 0.7;
		}
	} else if (kind < 0.76) {
		// chân vàng kim có khoanh vảy; đầu ngón là vuốt sẫm bóng (tone = 1 là ngón)
		float claw = tone * smoothstep(0.60, 0.68, v);
		float scute = abs(fract(v * mix(15.0, 9.0, tone)) - 0.5) * 2.0;
		c = mix(vec3(0.88, 0.50, 0.11), vec3(1.0, 0.68, 0.21), smoothstep(0.05, 0.7, scute)) * mix(0.78, 1.0, smoothstep(0.0, 0.16, scute));
		c = mix(c, mix(vec3(0.16, 0.055, 0.03), vec3(0.42, 0.17, 0.06), smoothstep(0.95, 0.65, v)), claw);
		c *= 0.80 + 0.35 * up;
		em += c * 0.18 + vec3(1.0, 0.82, 0.50) * pow(clamp(dot(reflect(-VIEW, nn), normalize((VIEW_MATRIX * vec4(moon, 0.0)).xyz)), 0.0, 1.0), 14.0) * mix(0.35, 0.8, claw);
	} else if (kind < 0.9) {
		// sừng mỏ và vuốt: vàng cũ, sẫm ở gốc
		float grain = texture(noise, vec2(UV.x * 1.5, UV.y * 3.0)).r;
		c = mix(vec3(0.34, 0.14, 0.03), vec3(1.0, 0.66, 0.22), smoothstep(0.0, 0.7, v) * tone + (grain - 0.5) * 0.35);
		c *= 0.55 + 0.6 * up;
		em += vec3(1.0, 0.80, 0.45) * pow(clamp(dot(reflect(-VIEW, nn), normalize((VIEW_MATRIX * vec4(moon, 0.0)).xyz)), 0.0, 1.0), 12.0) * 0.5;
	} else {
		// mắt vàng, con ngươi dọc
		float turn = UV.x * TAU;
		vec2 g = vec2(sin(turn), cos(turn)) * sin(min(v, 0.5) * PI) * 0.044;
		float d = length(g);
		c = vec3(0.02);
		em = mix(vec3(1.0, 0.62, 0.10), vec3(0.80, 0.16, 0.01), smoothstep(0.012, 0.034, d)) * (0.95 + 0.4 * heat);
		em *= smoothstep(0.007, 0.012, abs(g.x) + smoothstep(0.024, 0.036, abs(g.y)) * 0.02) * smoothstep(0.046, 0.036, d);
		em += vec3(1.0) * smoothstep(0.007, 0.004, length(g - vec2(-0.014, 0.014))) * 0.8;
		rimk = 0.0;
	}
	// giữ khối: bụng và nách tối, chỉ viền ngược sáng mới lóe
	float back = pow(1.0 - ndv, 2.6) * smoothstep(-0.25, 0.75, dot(wn, moon));
	c *= mix(0.62, 1.0, smoothstep(0.10, 0.85, up));
	float through = kind > 0.3 && kind < 0.5 ? smoothstep(0.1, 0.9, dot(-wn, moon)) * 0.22 : 0.0;     // cánh mỏng, trăng xuyên qua
	em += c * (0.36 + through + 0.16 * heat) + vec3(1.0, 0.66, 0.34) * back * rimk * (0.30 + 0.35 * heat);
	em += vec3(1.0, 0.55, 0.14) * smoothstep(0.14, 0.0, gone) * 2.4 * step(fade, 0.995);
	NORMAL = nn;
	ALBEDO = c * 0.55;
	ROUGHNESS = 1.0;
	EMISSION = em;
	ALPHA = 1.0;
}
