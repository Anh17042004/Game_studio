shader_type spatial;
// Cự chưởng: khối linh khí vàng gần như đặc, có sáng tối theo mặt trời, vân tay phát sáng, cổ tay tan vào mây.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.66, 0.24);
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 lp;
varying vec3 wn;
void vertex() { lp = VERTEX; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = texture(noise, lp.xy * 0.9 + vec2(TIME * 0.05, -TIME * 0.12)).r * 0.6 + texture(noise, lp.zy * 2.1 + vec2(0.0, -TIME * 0.2)).r * 0.4;
	float vein = smoothstep(0.012, 0.0, abs(n - 0.5)) + 0.22 * smoothstep(0.07, 0.0, abs(n - 0.5));
	float lit = 0.45 + 0.45 * clamp(dot(wn, normalize(vec3(0.5, 0.35, 0.6))), 0.0, 1.0) + 0.30 * clamp(-wn.y, 0.0, 1.0) * hot;
	vec3 c = tint * (0.55 + 0.50 * n) * lit;
	c += tint * vein * (0.45 + hot * 0.9);
	c += mix(tint, vec3(1.0, 0.95, 0.8), 0.45) * pow(f, 2.4) * 0.95;
	float wrist = 1.0 - 0.55 * smoothstep(-0.42, -0.68, lp.y + (n - 0.5) * 0.3);
	float a = wrist * smoothstep(0.0, 0.3, fade - (1.0 - n) * (1.0 - fade));
	ALBEDO = c * a;
	ALPHA = a * 0.90;
}
