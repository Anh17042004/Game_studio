shader_type spatial;
// Mặt hồ máu: lớp sẫm đặc quánh trôi chậm, vệt nóng đỏ luồn bên dưới, bóng trăng máu lấp loáng, viền sủi bọt ở bờ. COLOR.r: độ sâu 0..1.
render_mode unshaded, shadows_disabled, blend_mix, depth_draw_always;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float dim = 1.0;
uniform vec4 veil = vec4(0.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float swell(vec2 g) { return texture(noise, g * 0.050 + vec2(TIME * 0.008, 0.0)).r * 0.65 + texture(noise, g * 0.145 - vec2(0.0, TIME * 0.017)).r * 0.35; }
void fragment() {
	vec2 g = wp.xz;
	vec2 w = (vec2(texture(noise, g * 0.021 + TIME * 0.004).r, texture(noise, g * 0.021 + 0.5 - TIME * 0.003).r) - 0.5) * 7.0;
	float h = swell(g), hx = swell(g + vec2(0.35, 0.0)), hz = swell(g + vec2(0.0, 0.35));
	float a = texture(noise, (g + w) * 0.030).r, b = texture(noise, (g + w * 1.6) * 0.075 + 0.3).r;
	float k = a * 0.6 + b * 0.4;
	vec3 c = mix(vec3(0.055, 0.001, 0.008), vec3(0.30, 0.006, 0.016), smoothstep(0.36, 0.64, k));
	float vein = smoothstep(0.035, 0.0, abs(a - 0.5) + 0.35 * abs(b - 0.5)) * (0.55 + 0.45 * sin(TIME * 0.8 + a * 20.0));
	c += vec3(0.78, 0.030, 0.030) * vein * 0.60;
	vec3 n = normalize(vec3((h - hx) * 5.0, 1.0, (h - hz) * 5.0));
	vec3 v = normalize(INV_VIEW_MATRIX[3].xyz - wp);
	float fr = pow(1.0 - max(dot(n, v), 0.0), 3.0);
	vec3 r = reflect(-v, n);
	c += mix(vec3(0.20, 0.035, 0.04), vec3(0.56, 0.16, 0.17), smoothstep(0.35, 0.65, texture(noise, r.xz * 0.35 + 0.2).r)) * fr * 0.85;
	c += vec3(1.0, 0.50, 0.44) * pow(max(dot(r, normalize(vec3(1.0, 0.40, 0.0))), 0.0), 90.0) * 0.8;
	float foam = texture(noise, g * 0.28 + w * 0.10).r;
	float lap = smoothstep(0.42, 0.10, COLOR.r + (foam - 0.5) * 0.7 + 0.08 * sin(TIME * 1.1 + a * 14.0));
	c = mix(c, vec3(0.52, 0.050, 0.055) * (0.6 + 0.8 * foam), lap * 0.85);
	ALBEDO = mix(c, dot(c, vec3(0.30, 0.55, 0.15)) * veil.rgb, veil.a) * dim;
	ALPHA = smoothstep(0.0, 0.10, COLOR.r + 0.06);
}
