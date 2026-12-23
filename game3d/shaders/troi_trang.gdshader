shader_type spatial;
// Trời giông: mây xám cuộn nhiều lớp có khối sáng tối, sáng lên ở khe mây sau lưng linh thú.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 0.0;
uniform float flash = 0.0;
uniform vec3 deep = vec3(0.045, 0.058, 0.066);
uniform vec3 mist = vec3(0.235, 0.270, 0.280);
uniform vec3 shine = vec3(0.62, 0.66, 0.62);
float cloud(vec2 p) {
	float s = 0.0, a = 0.5;
	for (int i = 0; i < 5; i++) {
		s += a * texture(noise, p + vec2(TIME * 0.004 * float(i + 1), 0.0)).r;
		p = p * 2.03 + vec2(0.37, 0.61); a *= 0.5;
	}
	return s / 0.97;
}
void fragment() {
	vec2 u = (UV - 0.5) * vec2(2.3, 1.2);
	vec2 p = u * vec2(0.17, 0.26);
	float n = cloud(p), m = cloud(p + vec2(0.012, -0.020));      // lệch về phía sáng để mây có khối
	float d = length((u - vec2(0.10, -0.08)) * vec2(0.80, 1.15));
	float lit = exp(-d * d * 3.5), body = smoothstep(0.36, 0.64, n);
	vec3 c = mix(deep, mist, body * (0.45 + 0.75 * lit));
	c += shine * clamp((n - m) * 5.0, 0.0, 1.0) * body * (0.15 + 0.55 * lit);
	c = mix(c, shine * 0.80, smoothstep(0.50, 0.36, n) * lit * 0.75);
	c += vec3(0.34, 0.44, 0.52) * flash * body * 0.7;
	ALBEDO = c;
	vec2 e = abs(UV - 0.5) * 2.0;
	ALPHA = fade * smoothstep(1.0, 0.55, e.x) * smoothstep(1.0, 0.60, e.y) * 0.97;
}
