shader_type spatial;
// Cổng trời: bạch ngọc, ngói lưu ly, nẹp vàng; ngược sáng nên viền rực, chân cổng tan trong mây.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float glow = 0.0;
varying vec3 wn;
varying vec3 lp;
void vertex() { wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); lp = VERTEX; }
void fragment() {
	vec3 n = normalize(NORMAL) ;
	vec3 base = COLOR.rgb;
	float tile = COLOR.a < 0.5 ? 1.0 : 0.0;
	float row = 1.0;
	if (tile > 0.5) {
		float r = abs(fract(UV.x) - 0.5) * 2.0;
		row = 0.35 + 0.75 * sqrt(max(1.0 - r * r, 0.0));
		row *= 0.75 + 0.25 * smoothstep(0.0, 0.25, fract(UV.y));
	}
	float up = 0.5 + 0.5 * wn.y;
	float f = pow(1.0 - abs(dot(n, VIEW)), 2.2);
	float v = texture(noise, lp.xy * 0.05 + lp.z * 0.03).r;
	vec3 c = base * row * (0.30 + 0.42 * up + 0.18 * v);
	c += vec3(1.0, 0.74, 0.36) * (f * 0.65 + 0.10) * (0.5 + glow);
	c += base * vec3(1.0, 0.80, 0.48) * glow * 0.35 * smoothstep(26.0, 0.0, abs(lp.x));
	c = mix(c, vec3(0.95, 0.70, 0.40), 0.16 + 0.16 * smoothstep(30.0, 0.0, lp.y));      // sương vàng giữa mắt và cổng
	float low = smoothstep(1.0, 11.0, lp.y + (texture(noise, lp.xz * 0.02 + vec2(lp.x * 0.03, TIME * 0.02)).r - 0.5) * 12.0);
	ALBEDO = c;
	ALPHA = low * fade;
}
