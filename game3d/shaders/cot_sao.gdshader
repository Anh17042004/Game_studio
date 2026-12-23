shader_type spatial;
// Cột sáng của vạn sao: vỏ xanh thẫm, ruột sáng, dòng sao đổ xuống bên trong. Đo theo mặt cắt nên nhìn dọc hay ngang đều đầy.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float heart = 0.0;     // 1: lõi trong
instance uniform float tall = 30.0;     // cao mấy mét
instance uniform float girth = 5.0;
varying vec3 axis;
varying float h;
void vertex() {
	h = VERTEX.y;
	float y = h * tall;
	VERTEX.xz *= (1.0 + 0.12 * exp(-y / (0.10 * girth))) * mix(1.0, 0.10, pow(smoothstep(0.80, 1.0, h), 1.2));      // trên thắt về tinh hạch, dưới tóe nhẹ
	axis = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
float rnd(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 43758.5); }
float rain(vec2 u, float cols, float speed) {
	float id = floor(u.x * cols), f = fract(u.x * cols) - 0.5;
	float k = rnd(vec2(id, cols)), y = u.y * mix(0.6, 1.3, k) + TIME * speed * mix(0.7, 1.4, k) + k * 9.0;
	float c = fract(y), on = step(0.35, rnd(vec2(id, floor(y))));
	return on * smoothstep(0.42, 0.0, abs(f)) * smoothstep(0.0, 0.08, c) * pow(1.0 - c, 3.0);
}
void fragment() {
	vec3 across = normalize(VIEW - axis * dot(VIEW, axis) + vec3(0.0001));
	vec3 nn = normalize(NORMAL - axis * dot(NORMAL, axis) + vec3(0.0001));
	float side = clamp(dot(nn, across), 0.0, 1.0);
	float y = h * tall;
	vec2 u = vec2(UV.x, y / (girth * 3.0));
	float n = texture(noise, vec2(u.x * 4.0, u.y * 0.35 + TIME * 1.1)).r * 0.6 + texture(noise, vec2(u.x * 9.0 + 0.3, u.y * 0.6 + TIME * 2.0)).r * 0.4;
	float str = smoothstep(0.38, 0.74, n);
	float r1 = rain(u, 34.0, 1.6), r2 = rain(u + 0.37, 61.0, 2.3);
	float low = smoothstep(0.0, 0.26 * girth, y + 0.10 * girth * n);           // chân cột tan vào vầng sáng trên đất, không thành miệng cốc
	if (heart > 0.5) {
		float b = pow(side, 1.3);
		vec3 c = mix(vec3(0.12, 0.36, 1.5), vec3(0.80, 1.55, 3.1), smoothstep(0.22, 1.0, b * (0.50 + 0.60 * str)));
		c *= 1.0 + 0.30 * pow(0.5 + 0.5 * sin(y / girth * 2.0 + TIME * 13.0), 3.0);
		c += vec3(0.6, 0.8, 1.2) * (r1 + r2);
		ALBEDO = c * b * low * fade;
		ALPHA = b * 0.92 * low * fade;
	} else {
		// ánh sáng dày theo quãng đường nhìn xuyên qua cột: giữa đặc, mép tan dần
		float thick = pow(side, 1.15);
		vec3 c = mix(vec3(0.05, 0.14, 0.85), vec3(0.22, 0.58, 1.9), thick * (0.45 + 0.75 * str));
		c += vec3(0.9, 1.2, 1.7) * (r1 + r2 * 0.7) * (0.25 + side);
		c *= 1.0 + 0.45 * pow(0.5 + 0.5 * sin(y / girth * 2.0 + TIME * 13.0), 3.0);           // từng nhịp sáng dồn xuống
		float body = thick * mix(0.62, 0.90, str);
		ALBEDO = c * thick * low * fade;
		ALPHA = body * low * fade;
	}
	float top = smoothstep(1.0, 0.985, h);
	ALBEDO *= top; ALPHA *= top;
}
