shader_type spatial;
// Tay áo mở giữa trời. Mặt ngoài là lụa có nếp và hoa văn, miệng viền vàng; mặt trong là cả một tinh không đang xoáy vào.
// UV: x quanh ống, y từ cổ tay (0) ra miệng (1). UV2: trục ống (y, z). COLOR.r: độ khuất của nếp gấp.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, depth_draw_always, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D weave : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D weave_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
instance uniform float open = 1.0;
instance uniform float fade = 1.0;
instance uniform float pull = 0.0;
instance uniform float sink = 0.0;   // phần ống còn chìm trong mây, tính bằng mét
varying vec3 lp;
void vertex() {
	vec3 mid = vec3(0.0, UV2.x, UV2.y);
	vec3 o = VERTEX - mid;
	float a = UV.x * TAU;
	// sóng vải chạy ngược từ miệng vào trong theo sức hút
	float w = sin(UV.y * 17.0 + TIME * 9.0 + sin(a * 2.0) * 1.7) * 0.5 + sin(UV.y * 31.0 + TIME * 14.0 + a * 3.0) * 0.25;
	float g = 1.0 + w * (0.035 + 0.075 * pull) * smoothstep(0.1, 1.0, UV.y);
	// mép vải lật phật mềm, miệng thắt lại như rút dây túi
	float hem = smoothstep(0.62, 1.0, UV.y);
	g += hem * (0.050 * sin(a * 3.0 + TIME * 3.7) + 0.030 * sin(a * 5.0 - TIME * 5.3 + 1.0)) * (0.7 + 0.6 * pull);
	float tie = mix(1.0, mix(0.05, 1.0, open), smoothstep(0.30, 0.97, UV.y));
	VERTEX = mid + o * tie * g;
	VERTEX.x += (sin(TIME * 1.7 + UV.y * 3.0) * 0.55 + sin(TIME * 2.9 - UV.y * 7.0) * 0.30) * UV.y;
	VERTEX.y += sin(TIME * 2.2 - UV.y * 5.0) * 0.45 * UV.y * (0.6 + pull * 0.6);
	lp = VERTEX;
}
float star(vec2 q, float cut) {
	vec2 id = floor(q), f = fract(q) - 0.5;
	float h = fract(sin(dot(id, vec2(127.1, 311.7))) * 43758.5);
	return step(cut, h) * smoothstep(0.34, 0.0, length(f + (vec2(fract(h * 71.0), fract(h * 39.0)) - 0.5) * 0.4)) * (0.55 + 0.45 * sin(TIME * 5.0 + h * 90.0));
}
void fragment() {
	float ang = UV.x, u = UV.y;
	float n = texture(noise, vec2(ang * 3.0, u * 1.2)).r;
	if (fade < 0.999) {
		float k = n - 1.15 * (1.0 - fade) + 0.12;
		if (k < 0.0) discard;
	}
	if (UV2.y - sink < 2.0 + n * 6.0) discard;   // đầu ống tan vào mây
	if (FRONT_FACING) {
		vec2 q = vec2(ang * 9.0, u * 8.0);
		float w = texture(weave, q).r;
		float fold = COLOR.r;
		vec3 silk = mix(vec3(0.36, 0.41, 0.50), vec3(0.80, 0.84, 0.90), smoothstep(0.15, 0.75, w)) * mix(0.34, 1.0, fold);
		float band = smoothstep(0.900, 0.906, u) * smoothstep(0.985, 0.979, u);
		float line = smoothstep(0.004, 0.001, abs(u - 0.890)) + smoothstep(0.004, 0.001, abs(u - 0.875)) + smoothstep(0.978, 0.984, u);
		float key = step(0.5, fract(ang * 26.0)) * step(abs(u - 0.943), 0.020) + step(abs(fract(ang * 26.0 + 0.25) - 0.5), 0.12) * step(abs(u - 0.943), 0.028);
		vec3 dye = mix(vec3(0.035, 0.055, 0.13), vec3(0.72, 0.50, 0.19), clamp(key, 0.0, 1.0));
		silk = mix(silk, dye * mix(0.45, 1.0, fold), band);
		silk = mix(silk, vec3(0.78, 0.55, 0.22) * mix(0.5, 1.0, fold), clamp(line, 0.0, 1.0));
		ALBEDO = silk * 0.9;
		NORMAL_MAP = texture(weave_n, q).rgb;
		NORMAL_MAP_DEPTH = 0.7;
		ROUGHNESS = mix(0.72, 0.42, clamp(line + key * band, 0.0, 1.0));
		SPECULAR = 0.25;
		float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
		EMISSION = silk * 0.07 + vec3(0.30, 0.42, 0.75) * f * 0.45 + vec3(1.0, 0.70, 0.28) * clamp(line + key * band, 0.0, 1.0) * 0.16;
	} else {
		// càng sâu càng tối, chính giữa là một lõi sáng nhỏ
		float deep = 1.0 - u;
		float sw = ang + deep * 1.3 + TIME * 0.05;
		vec2 q = vec2(sw * 2.0, u * 1.1 + TIME * 0.22 * (0.4 + pull));
		float c1 = texture(noise, q).r, c2 = texture(noise, q * vec2(2.0, 2.3) + 0.31).r;
		float neb = smoothstep(0.42, 0.80, c1 * 0.62 + c2 * 0.38);
		float arm = pow(0.5 + 0.5 * sin((sw * 3.0 + u * 1.6) * TAU + c1 * 4.0), 3.0);
		vec3 col = vec3(0.016, 0.022, 0.075);
		col += mix(vec3(0.10, 0.12, 0.52), vec3(0.62, 0.22, 0.72), c2) * neb * (0.9 + 1.9 * arm);
		col += vec3(0.95, 0.70, 0.42) * pow(neb * arm, 2.0) * 1.5;
		col += vec3(0.80, 0.90, 1.0) * (star(vec2(sw * 90.0, u * 34.0 + TIME * 2.2), 0.90) + 0.7 * star(vec2(sw * 160.0, u * 70.0 + TIME * 3.5), 0.93));
		col *= smoothstep(1.02, 0.88, deep) * 0.75 + 0.25;
		col += vec3(0.75, 0.86, 1.0) * smoothstep(0.42, 0.95, deep) * 1.5;
		col += vec3(1.0, 0.76, 0.40) * smoothstep(0.955, 1.0, u) * 0.9;
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
		ROUGHNESS = 1.0;
		EMISSION = col;
	}
}
