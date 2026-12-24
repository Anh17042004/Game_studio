shader_type spatial;
// Bích Hải Minh Nguyệt: mặt biển đêm, sóng lăn tăn, đường trăng lấp lánh, mép tan vào sương.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon = vec3(0.0, 0.3, -1.0);
instance uniform float fade = 1.0;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += (sin(wp.x * 0.7 + TIME * 1.9) + sin(wp.z * 0.9 - TIME * 1.6 + wp.x * 0.3)) * 0.07;
}
void fragment() {
	vec2 p = wp.xz;
	float a = texture(noise, p * 0.050 + TIME * vec2(0.020, 0.014)).r, b = texture(noise, p * 0.13 - TIME * vec2(0.030, 0.022)).r, c1 = texture(noise, p * 0.41 + TIME * vec2(-0.05, 0.04)).r;
	vec2 sl = vec2(texture(noise, p * 0.13 + vec2(0.02, 0.0) - TIME * vec2(0.030, 0.022)).r - b, texture(noise, p * 0.13 + vec2(0.0, 0.02) - TIME * vec2(0.030, 0.022)).r - b);
	vec3 n = normalize(vec3(-sl.x * 5.0, 1.0, -sl.y * 5.0));
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp), h = normalize(v + normalize(moon));
	float glit = pow(max(dot(n, h), 0.0), 90.0), wide = pow(max(dot(n, h), 0.0), 14.0);
	float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);
	vec3 c = mix(vec3(0.008, 0.055, 0.11), vec3(0.03, 0.24, 0.33), a * 0.7 + 0.3 * b);
	c += vec3(0.20, 0.42, 0.55) * fres * 0.7 + vec3(0.55, 0.78, 0.95) * wide * 0.35 + vec3(1.0, 0.98, 0.90) * glit * (0.6 + 1.6 * smoothstep(0.5, 0.75, c1));
	float line = smoothstep(0.030, 0.0, abs(b - 0.52)) * smoothstep(0.45, 0.65, c1);
	c += vec3(0.65, 0.90, 1.0) * line * 0.35;
	float r = length(UV * 2.0 - 1.0);
	ALBEDO = c;
	ALPHA = fade * smoothstep(1.0, 0.72, r + (a - 0.5) * 0.18) * 0.94;
}
