shader_type spatial;
// Phượng hoàng lửa. COLOR.r: 0 thân, 0.5 cánh, 1 đuôi. Cánh vỗ và đuôi lượn ngay trên card đồ họa.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 c_low = vec3(0.42, 0.02, 0.01);
uniform vec3 c_mid = vec3(1.0, 0.22, 0.02);
uniform vec3 c_hot = vec3(1.0, 0.74, 0.28);
uniform float beat = 8.0;
instance uniform float fade = 1.0;
varying float part;
varying vec3 lp;
void vertex() {
	part = COLOR.r;
	lp = VERTEX;
	if (part > 0.25 && part < 0.75) {
		float u = UV.x, s = sign(VERTEX.x);
		float a = sin(TIME * beat - u * 1.5) * (0.35 + 0.55 * u) + 0.22;
		float len = abs(VERTEX.x);
		VERTEX.x = s * len * cos(a * 0.8);
		VERTEX.y += len * sin(a * 0.8);
	} else if (part > 0.75) {
		VERTEX.y += sin(TIME * 6.0 - UV.y * 6.0 + COLOR.g * 5.0) * 0.55 * UV.y;
		VERTEX.x += cos(TIME * 4.6 - UV.y * 5.0 + COLOR.g * 9.0) * 0.45 * UV.y;
	} else {
		VERTEX += NORMAL * (textureLod(noise, VERTEX.xz * 0.6 - vec2(0.0, TIME), 0.0).r - 0.5) * 0.12;
	}
}
void fragment() {
	float n = texture(noise, vec2(UV.x * 0.8, UV.y * 0.7 - TIME * 0.9)).r * 0.6 + texture(noise, vec2(UV.x * 2.2 + 0.3, UV.y * 1.6 - TIME * 1.6)).r * 0.4;
	float a = 1.0, hot = 0.6;
	if (part < 0.25) {
		// lông ngực xếp lớp, viền sáng, thớ lửa chạy về phía đuôi
		float m = texture(noise, vec2(lp.x + lp.y, lp.z * 0.45 - TIME * 0.7) * 0.55).r;
		vec2 g = vec2(atan(lp.x, lp.y - 0.1) / TAU * 14.0, lp.z * 5.5);
		g.x += 0.5 * mod(floor(g.y), 2.0);
		float d = length(vec2((fract(g.x) - 0.5) * 1.3, fract(g.y) * 0.8));
		float up = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		hot = 0.10 + 0.34 * up + (m - 0.5) * 1.1 + smoothstep(0.45, 0.75, d) * 0.30;
		hot = mix(hot, 0.92, smoothstep(-1.88, -1.98, lp.z));
		if (length(vec3(abs(lp.x) - 0.14, lp.y - 0.70, lp.z + 1.78)) < 0.055) hot = -0.4;
	} else if (part < 0.75) {
		float q = UV.x * 13.0, k = fract(q) - 0.5;
		float len = 0.62 + 0.34 * fract(sin(floor(q) * 12.9) * 43.7);
		float tip = 1.0 - smoothstep(len - 0.28, len, UV.y + k * k * 1.1);
		float gap = mix(1.0, smoothstep(0.50, 0.36, abs(k)), smoothstep(0.35, 0.70, UV.y));
		a = tip * gap * smoothstep(1.0, 0.94, UV.x);
		float quill = smoothstep(0.07, 0.0, abs(k)) * smoothstep(0.15, 0.4, UV.y);
		hot = 0.95 - UV.y * 0.75 + quill * 0.35 + (n - 0.5) * 1.1;
		a *= smoothstep(0.0, 0.25, 1.15 - UV.y * 0.55 + (n - 0.5) * 1.4);
	} else {
		float x = abs(UV.x - 0.5) * 2.0;
		float eye = length(vec2(x, (UV.y - 0.90) * 9.0));
		a = smoothstep(1.0, 0.65, x + (n - 0.5) * 0.8) * smoothstep(1.0, 0.97, UV.y);
		hot = 0.85 - UV.y * 0.45 + smoothstep(0.35, 0.0, x) * 0.25 + (n - 0.5) * 0.9 + smoothstep(0.45, 0.25, eye) * 0.8;
	}
	hot = clamp(hot, 0.0, 1.0);
	vec3 c = mix(c_low, c_mid, smoothstep(0.0, 0.40, hot));
	c = mix(c, c_hot, smoothstep(0.42, 0.90, hot));
	a *= smoothstep(0.0, 0.3, fade - n * (1.0 - fade));
	if (a < 0.02) discard;
	ALBEDO = c * a * 1.05;
	ALPHA = a * 0.86;
}
