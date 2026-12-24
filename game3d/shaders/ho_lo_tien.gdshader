shader_type spatial;
// Hồ lô tiên: vỏ sơn hổ phách bóng, vân mây vàng chạm nổi, đai vàng ở eo, cổ và đáy, ruột rượu hắt sáng qua vỏ.
render_mode fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float hot = 0.0;
varying vec3 q;
void vertex() { q = VERTEX; }
void fragment() {
	vec3 o = normalize(vec3(q.x, 0.0, q.z) + vec3(0.0001));
	float n = texture(noise, vec2(o.x * 0.35 + o.z * 0.21, q.y * 0.9)).r, fine = texture(noise, vec2(o.x * 1.3 + o.z * 0.9, q.y * 5.0)).r;
	vec3 c = mix(vec3(0.44, 0.13, 0.035), vec3(0.70, 0.27, 0.070), smoothstep(0.30, 0.68, n * 0.7 + fine * 0.3));
	// mây cuộn: các vòng lồng nhau đặt so le quanh thân
	float a = atan(q.x, q.z) * 0.159 * 8.0;
	vec2 u = vec2(a, q.y * 5.2);
	u.x += 0.5 * mod(floor(u.y), 2.0);
	vec2 p = fract(u) - vec2(0.5, 0.28);
	float r = length(p * vec2(1.0, 1.15)), w = atan(p.y, p.x) * 0.159;
	float curl = smoothstep(0.10, 0.05, abs(fract(r * 5.2 - w) - 0.5) - 0.02) * smoothstep(0.44, 0.38, r) * step(0.0, p.y + 0.16);
	float belt = smoothstep(0.012, 0.008, abs(q.y - 0.595)) + smoothstep(0.010, 0.006, abs(q.y - 0.565)) + smoothstep(0.010, 0.006, abs(q.y - 0.625)) + step(0.905, q.y) + step(q.y, 0.035);
	float gold = clamp(curl * smoothstep(0.06, 0.10, q.y) * smoothstep(0.88, 0.84, q.y) * step(0.045, abs(q.y - 0.595)) + belt, 0.0, 1.0);
	vec3 g = mix(vec3(0.42, 0.21, 0.05), vec3(1.0, 0.72, 0.30), smoothstep(0.3, 0.7, fine));
	vec3 nn = normalize(NORMAL);
	float env = smoothstep(0.46, 0.66, texture(noise, reflect(-VIEW, nn).xy * 0.38 + 0.15).r), rim = pow(1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(c, g, gold);
	METALLIC = 0.5 * gold;
	ROUGHNESS = mix(0.20, 0.32, gold);
	SPECULAR = 0.75;
	EMISSION = mix(c, g, gold) * (0.16 + 0.65 * env * mix(0.6, 1.0, gold)) + vec3(1.0, 0.52, 0.18) * rim * (0.45 + 0.6 * hot) + vec3(1.0, 0.50, 0.14) * smoothstep(0.50, 0.70, n) * hot * 0.3;
}
