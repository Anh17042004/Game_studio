shader_type spatial;
// Xương cự thú của Cốt Sơn Huyết Táng: ngà cũ rạn, chân xương thấm máu, khe nứt hắt đỏ.
// COLOR.a theo cách của đầu rồng: trên 0.9 là xương, 0.8 lông (bỏ đi), 0.6 sừng và răng, 0.4 hốc miệng, 0 là mắt.
render_mode cull_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float skull = 0.0;
uniform float ground = 0.0;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 q;
varying vec3 wp;
void vertex() { q = VERTEX; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float k = COLOR.a;
	if (skull > 0.5 && k > 0.7 && k < 0.9) discard;
	vec3 p = skull > 0.5 ? q * 3.0 : wp * 0.55;
	float n = texture(noise, p.xy * 0.30 + p.z * 0.17).r, f = texture(noise, p.zy * vec2(1.1, 0.5) + p.x * 0.3).r, g = texture(noise, p.xz * 1.9 + p.y).r;
	if (fade < 0.995 && n * 0.7 + 0.15 > fade) discard;
	float v = n * 0.45 + f * 0.35 + g * 0.20;
	vec3 c = mix(vec3(0.60, 0.50, 0.38), vec3(0.92, 0.85, 0.71), smoothstep(0.28, 0.66, v)) * (0.80 + 0.35 * g);
	float crack = smoothstep(0.020, 0.0, abs(f - 0.50)) * smoothstep(0.35, 0.6, n);
	c *= 1.0 - 0.75 * crack;
	float low = skull > 0.5 ? smoothstep(-0.05, -0.35, q.y) * 0.6 : smoothstep(1.2 + 3.2 * n, 0.0, wp.y - ground);
	float blood = clamp(low * (0.55 + 0.9 * g), 0.0, 1.0);
	c = mix(c, vec3(0.20, 0.010, 0.008), blood * 0.85);
	vec3 glow = vec3(1.0, 0.10, 0.04) * crack * (0.25 + 1.5 * hot);
	if (skull > 0.5) {
		if (k < 0.1) { c = vec3(0.0); glow = vec3(1.0, 0.13, 0.04) * (2.6 + 2.0 * hot); }
		else if (k < 0.5) c = vec3(0.035, 0.010, 0.010);
		else if (k < 0.7) c *= vec3(0.86, 0.80, 0.70);
	}
	vec3 N = normalize(NORMAL);
	if (dot(N, VIEW) < 0.0) N = -N;
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(N, 0.0)).xyz);
	float rim = pow(1.0 - clamp(dot(N, VIEW), 0.0, 1.0), 3.0);
	NORMAL = N;
	ALBEDO = c * (0.78 + 0.30 * wn.y);
	ROUGHNESS = mix(0.62, 0.22, blood);
	SPECULAR = 0.4;
	EMISSION = c * 0.34 + glow + vec3(0.85, 0.16, 0.09) * rim * (0.16 + 0.55 * hot);
}
