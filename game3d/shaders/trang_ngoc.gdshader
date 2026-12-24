shader_type spatial;
// Vầng trăng ngọc của Bích Hải: biển trăng xám lam, rìa sáng dịu.
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, blend_mix;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
varying vec3 q;
void vertex() { q = normalize(VERTEX); }
void fragment() {
	vec2 u = vec2(atan(q.x, q.z) / TAU, q.y * 0.5);
	float a = texture(noise, u * 1.6 + 0.2).r, b = texture(noise, u * 5.0).r, c = texture(noise, u * 13.0).r;
	float sea = smoothstep(0.42, 0.62, a * 0.75 + b * 0.25);
	vec3 col = mix(vec3(0.97, 0.98, 0.94), vec3(0.62, 0.74, 0.84), sea) * (0.86 + 0.20 * b + 0.10 * c);
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	col *= 0.80 + 0.28 * pow(ndv, 0.5);
	ALBEDO = col + vec3(0.55, 0.80, 1.0) * pow(1.0 - ndv, 4.0) * 0.6;
	ALPHA = fade * smoothstep(0.0, 0.18, ndv);
}
