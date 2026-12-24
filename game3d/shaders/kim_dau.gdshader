shader_type spatial;
// Hỗn Nguyên Kim Đấu: chậu vàng đúc chạm vân mây và sao, vành dày, lòng chậu tối xoáy tinh vân. UV.y: 0 ngoài đáy lên miệng, rồi vào lòng tới 1. COLOR.r = 1 là lòng chậu.
render_mode cull_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 q;
varying float inner;
void vertex() { q = VERTEX; inner = COLOR.r; }
void fragment() {
	float a = atan(q.x, q.z), r = length(q.xz);
	float n = texture(noise, vec2(a * 0.32, q.y * 1.6)).r, fine = texture(noise, vec2(a * 1.6, q.y * 6.0)).r;
	// hồi văn cuộn quanh thân, hai hàng đinh nổi
	vec2 u = vec2(a * 0.159 * 18.0, q.y * 7.0);
	vec2 p = fract(u) * 2.0 - 1.0;
	if (mod(floor(u.x) + floor(u.y), 2.0) > 0.5) p.x = -p.x;
	float sq = max(abs(p.x), abs(p.y)), sw = abs(fract(sq * 2.2 - atan(p.y, p.x) * 0.159) - 0.5) * 2.0;
	float carve = smoothstep(0.55, 0.75, sw) * smoothstep(0.98, 0.90, sq) * smoothstep(0.12, 0.2, q.y) * smoothstep(0.80, 0.74, q.y) * (1.0 - inner);
	vec3 c = mix(vec3(0.30, 0.145, 0.030), vec3(0.95, 0.62, 0.20), smoothstep(0.25, 0.75, n * 0.6 + fine * 0.4));
	c = mix(c, vec3(0.16, 0.06, 0.015), carve * 0.8);
	vec3 nn = FRONT_FACING ? normalize(NORMAL) : -normalize(NORMAL);
	float env = smoothstep(0.42, 0.68, texture(noise, reflect(-VIEW, nn).xy * 0.42 + 0.3).r);
	float rim = pow(1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), 3.0);
	// lòng chậu: xoáy sao vàng tím
	float sp = a * 0.159 * 3.0 + log(max(r, 0.02)) * 1.1 + TIME * 0.7;
	float arm = texture(noise, vec2(sp, r * 0.9 - TIME * 0.25)).r, star = smoothstep(0.72, 0.80, texture(noise, vec2(a * 2.6 + TIME * 0.3, r * 5.0)).r);
	vec3 deep = mix(vec3(0.030, 0.012, 0.060), vec3(0.62, 0.30, 0.95), smoothstep(0.42, 0.68, arm)) + vec3(1.0, 0.72, 0.32) * smoothstep(0.55, 0.75, arm) * (0.5 + hot) + vec3(1.0, 0.95, 0.8) * star;
	deep += vec3(1.0, 0.86, 0.55) * smoothstep(0.30, 0.02, r) * (0.8 + hot);
	ALBEDO = mix(c, vec3(0.0), inner);
	METALLIC = 0.5 * (1.0 - inner);
	ROUGHNESS = 0.30;
	SPECULAR = 0.7;
	EMISSION = mix(c * (0.18 + 0.85 * env) + vec3(1.0, 0.68, 0.26) * (rim * 0.6 + carve * (0.18 + 1.3 * hot)), deep * (0.8 + 0.8 * hot), inner);
	if (n * 0.9 + 0.05 > fade) discard;
}
