shader_type spatial;
// Thần binh mọc từ hạt đậu: tượng vàng đúc, giáp vảy cá trên thân và vạt áo, khe giáp cháy linh quang.
render_mode cull_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float power = 0.0;
uniform float low = -9.0;              // dưới cao độ này thân tan thành khói vàng
uniform vec3 hue = vec3(1.0);
varying vec3 lp;
varying vec3 wn;
void vertex() { lp = VERTEX; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float l = dot(texture(tex, UV).rgb, vec3(0.30, 0.55, 0.15));
	float n = texture(noise, lp.xy * 0.8 + lp.z * 0.5).r, fine = texture(noise, lp.xy * 4.0 + lp.z * 2.0).r;
	// vảy giáp so le, chỉ phủ từ cổ xuống gối
	float a0 = atan(lp.x, lp.z);
	vec2 u = vec2(a0 * 4.6, lp.y * 13.0);
	u.x += 0.5 * mod(floor(u.y), 2.0);
	vec2 p = vec2(fract(u.x) - 0.5, fract(u.y));
	float d = length(vec2(p.x * 1.15, (1.0 - p.y) * 0.80));
	float body = smoothstep(0.42, 0.50, lp.y) * smoothstep(1.46, 1.40, lp.y) * smoothstep(0.42, 0.34, abs(lp.x));
	float gap = smoothstep(0.80, 0.92, d) * body * 0.7, lip = smoothstep(0.55, 0.78, d) * (1.0 - gap) * body;
	vec3 c = mix(vec3(0.19, 0.075, 0.016), vec3(0.80, 0.46, 0.12), smoothstep(0.05, 0.85, l * 0.8 + 0.25 * n));
	c = mix(c, c * (0.62 + 0.55 * (1.0 - d)), body);
	c = mix(c, vec3(1.0, 0.74, 0.32), lip * 0.32);
	c = mix(c, vec3(0.10, 0.030, 0.008), gap * 0.85);
	vec3 nn = normalize(NORMAL);
	float up = wn.y * 0.5 + 0.5, key = clamp(dot(wn, normalize(vec3(0.55, 0.60, 0.55))), 0.0, 1.0);
	float rim = pow(1.0 - abs(dot(nn, VIEW)), 3.0);
	float env = smoothstep(0.42, 0.66, texture(noise, reflect(-VIEW, nn).xy * 0.40 + 0.2).r);
	ALBEDO = c;
	METALLIC = 0.45;
	ROUGHNESS = 0.34 + 0.25 * fine;
	SPECULAR = 0.7;
	EMISSION = c * (0.16 + 0.30 * up + 0.45 * key + 0.75 * env) + vec3(1.0, 0.66, 0.24) * (rim * 0.55 + gap * (0.25 + 1.5 * power) * (0.5 + 0.5 * sin(TIME * 4.0 + lp.y * 9.0)) + power * 0.25);
	float melt = lp.y - low + (n - 0.5) * 0.35;
	if (melt < 0.0) discard;
	ALBEDO *= hue;
	EMISSION = EMISSION * hue + hue * vec3(1.0, 0.70, 0.30) * smoothstep(0.10, 0.0, melt) * 0.6;
	if (n * 0.9 + 0.05 > fade) discard;
}
