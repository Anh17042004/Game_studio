shader_type spatial;
// Lưu ý: bộ vẽ Compatibility trộn màu ngay trên thang màu của ảnh (không quy về tuyến tính), các hệ số dưới đây tính theo thang đó.
// Mặt đất và vách đá: trộn ảnh chụp cỏ, đá, gạch lát theo độ dốc và khoảng cách tới sân.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grass : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D slab : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D slab_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float plaza = 15.0;
uniform bool nhe = false;    // đồ họa thấp: bỏ lớp vân phụ và độ lồi lõm
uniform float wet = 0.0;     // 0 khô, 1 ướt sũng dưới mưa lớn
uniform vec4 cols[4];         // cột lốc và tia sét soi bóng: x, z, bề rộng, độ sáng
uniform float flash = 0.0;   // chớp hắt lên mặt nước
varying vec3 wp;
varying vec3 wn;
// vòng gợn của từng giọt mưa trong một ô, trả về độ nghiêng
vec2 drop(vec2 p, float t) {
	vec2 id = floor(p), f = fract(p) - 0.5;
	float h = fract(sin(dot(id, vec2(127.1, 311.7))) * 43758.5);
	float k = fract(t + h);
	vec2 o = f - (vec2(fract(h * 71.0), fract(h * 39.0)) - 0.5) * 0.4;
	float r = length(o), x = (r - k * 0.42) * 26.0;
	return o / max(r, 0.01) * x * exp(-x * x) * (1.0 - k);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec2 g = wp.xz;
	float macro = texture(dirt, g * 0.013).g;
	float macro2 = texture(grass, g * 0.031).g;
	vec3 cg = texture(grass, g * 0.33).rgb * vec3(0.66, 0.76, 0.56);
	vec3 cd = texture(dirt, g * 0.12).rgb;
	vec3 c = mix(cg, cd, smoothstep(0.37, 0.43, macro));
	c *= 0.45 + macro2 * 0.9;
	// vách đá: chiếu theo hai mặt đứng
	float side = step(abs(wn.x), abs(wn.z));
	vec2 ruv = mix(wp.zy, wp.xy, side) * 0.10;
	vec3 cr = texture(rock, ruv).rgb * (0.65 + 0.9 * (nhe ? macro : texture(rock, ruv * 0.23).g));
	cr = mix(vec3(dot(cr, vec3(0.35, 0.45, 0.2))), cr, 0.35) * vec3(0.98, 1.0, 1.02);
	float steep = 1.0 - smoothstep(0.66, 0.84, wn.y + (macro2 - 0.50) * 0.35);
	c = mix(c, cr, steep);
	float r = length(g);
	float edge = r + (macro2 - 0.50) * 7.0;
	float pl = (1.0 - smoothstep(plaza - 0.6, plaza + 0.5, edge)) * (1.0 - steep);
	vec3 cs = texture(slab, g * 0.22).rgb;
	cs *= 0.9 + 1.7 * (nhe ? macro : texture(dirt, g * 0.05).g);
	cs = mix(vec3(dot(cs, vec3(0.2, 0.4, 0.4))), cs, 0.25);
	cs = mix(cs, cg * 0.8, smoothstep(0.55, 0.62, macro2) * 0.6);
	c = mix(c, cs, pl);
	ALBEDO = c;
	if (nhe) {
		NORMAL_MAP = vec3(0.5, 0.5, 1.0);
	} else {
		vec3 n1 = texture(rock_n, mix(g * 0.12, ruv, steep)).rgb;
		vec3 n2 = texture(slab_n, g * 0.22).rgb;
		NORMAL_MAP = mix(n1, n2, pl);
	}
	NORMAL_MAP_DEPTH = mix(0.6, 1.0, max(steep, pl));
	ROUGHNESS = mix(0.95, 0.78, pl);
	SPECULAR = 0.25;
	if (wet > 0.0) {
		float pool = smoothstep(0.54, 0.44, texture(grass, g * 0.047 + 0.3).g + (texture(slab, g * 0.22).g - 0.4) * 0.35) * (1.0 - steep);
		float soak = wet * mix(0.45, 1.0, pl) * (1.0 - steep * 0.5);
		vec3 cam = INV_VIEW_MATRIX[3].xyz;
		float far = distance(cam, wp);
		float calm = 1.0 / (1.0 + far * far * 0.006);   // ở xa thì gợn nhỏ hơn điểm ảnh, phải lặng dần để khỏi lấm tấm
		vec2 rp = calm * (drop(g * 1.7, TIME * 1.5) + drop(g * 2.6 + 5.3, TIME * 1.9 + 0.4)) * soak;
		ALBEDO = c * mix(1.0, mix(0.58, 0.34, pool), soak);
		ROUGHNESS = mix(ROUGHNESS, mix(0.34, 0.10, pool), soak);
		SPECULAR = mix(0.25, 0.75, soak);
		NORMAL_MAP_DEPTH *= mix(1.0, mix(0.75, 0.15, pool), soak);
		NORMAL_MAP.xy += rp * 0.35;
		// trời giông soi xuống mặt nước, nhìn càng xiên càng sáng
		vec3 up = normalize((VIEW_MATRIX * vec4(rp.x * 0.5, 1.0, rp.y * 0.5, 0.0)).xyz);
		float fr = pow(1.0 - clamp(dot(up, VIEW), 0.0, 1.0), 3.0);
		// bóng mây trôi trong vũng nước làm mặt sân lấp loáng
		float glint = smoothstep(0.45, 0.75, texture(dirt, g * 0.06 + rp * 0.10 + vec2(TIME * 0.03, 0.0)).g);
		float grain = mix(0.35 + 0.8 * texture(slab, g * 0.22).g, 0.55 + 0.9 * glint, pool);
		// bóng soi: tia nhìn bật khỏi mặt nước đi về phía sau, trúng cột nào thì vệt sáng cột đó kéo dài về phía mắt
		vec2 d = normalize(wp.xz - cam.xz);
		float wob = (texture(dirt, g * 0.21 + vec2(TIME * 0.05, -TIME * 0.04)).g - 0.45) * 2.6 + (rp.x + rp.y) * 2.0;
		vec3 refl = vec3(0.0);
		for (int i = 0; i < 4; i++) {
			vec2 q = cols[i].xy - wp.xz;
			float along = dot(q, d), off = q.x * d.y - q.y * d.x + wob * clamp(along * 0.10, 0.1, 1.0);
			refl += mix(vec3(0.45, 0.66, 0.82), vec3(0.66, 0.82, 1.0), float(i == 0)) * cols[i].w * exp(-off * off / (cols[i].z * cols[i].z)) * smoothstep(-0.5, 1.0, along) / (1.0 + along * 0.05);
		}
		EMISSION = (vec3(0.30, 0.37, 0.48) * fr * grain * mix(0.22, 1.15, pool) + vec3(0.55, 0.68, 1.0) * (0.05 + fr * 0.40) * flash * grain + refl * (0.25 + 0.75 * sqrt(fr)) * mix(0.42, 1.0, pool)) * soak;
	}
}
