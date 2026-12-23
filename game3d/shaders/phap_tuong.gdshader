shader_type spatial;
// Kim thân pháp tướng: chính nhân vật, phóng lớn, bằng linh quang vàng. Nét mặt và nếp áo lấy từ tranh gốc.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
varying vec3 lp;
varying vec3 wn;
void vertex() { lp = VERTEX; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float l = dot(texture(tex, UV).rgb, vec3(0.30, 0.55, 0.15));
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4);
	float n = texture(noise, lp.xy * 0.8 + vec2(0.0, -TIME * 0.12)).r;
	float lit = 0.50 + 0.50 * clamp(dot(wn, normalize(vec3(0.55, 0.60, 0.55))), 0.0, 1.0);
	vec3 c = mix(vec3(0.30, 0.13, 0.03), vec3(1.0, 0.72, 0.30), smoothstep(0.02, 0.75, l)) * lit;
	c += vec3(1.0, 0.80, 0.42) * (f * 0.85 + smoothstep(0.010, 0.0, abs(n - 0.5)) * 0.12);
	float low = smoothstep(0.02, 0.55, lp.y + (n - 0.5) * 0.35);
	float a = low * smoothstep(0.0, 0.35, fade - n * (1.0 - fade));
	if (a < 0.02) discard;
	ALBEDO = c * a;
	ALPHA = a * 0.84;
}
