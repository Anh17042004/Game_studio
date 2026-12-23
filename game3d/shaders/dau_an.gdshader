shader_type spatial;
// Bóng mặt ấn chiếu xuống đất khi đang treo; sau cú nện là dấu ấn lún sâu, nét chữ nung đỏ rồi nguội, mạch đá của sân vẫn hiện xuyên qua.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D face : repeat_disable, filter_linear_mipmap_anisotropic;    // đỏ: nét, lục: độ sâu, lam: quầng
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap;
instance uniform float age = 0.0;
instance uniform float warn = 0.0;
instance uniform vec3 hue = vec3(1.0, 0.72, 0.32);
instance uniform float turn = 0.0;
varying vec3 wv;
void vertex() { wv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD; }
vec2 spin(vec2 p) { return mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p; }
void fragment() {
	vec2 p = spin(UV * 2.0 - 1.0) * 1.42;
	vec2 u = clamp(p * 0.5 + 0.5, 0.0, 1.0);
	float sq = max(abs(p.x), abs(p.y)), inn = step(sq, 1.0);
	float n = texture(noise, UV * 2.0).r;
	vec3 f = texture(face, u).rgb * inn;
	if (warn > 0.0) {
		float sweep = smoothstep(0.10, 0.0, abs(sq - warn)) * 0.6;
		ALBEDO = hue * (f.r * (0.35 + 0.65 * warn) + sweep * inn + 0.10 * inn + smoothstep(0.03, 0.0, abs(sq - 1.0)) * 0.9) * smoothstep(0.0, 0.15, warn);
		ALPHA = 0.0;
	} else {
		// mạch đá: chỗ sáng hơn xung quanh trên nền sân thật
		vec3 g0 = textureLod(scr, SCREEN_UV, 0.0).rgb, g1 = textureLod(scr, SCREEN_UV, 5.0).rgb;
		float stone = clamp(dot(g0, vec3(0.33)) / max(dot(g1, vec3(0.33)), 0.02), 0.35, 1.9);
		// nhìn xiên thì thấy vách của nét lún
		vec3 v = normalize(wv);
		vec2 sh = spin(v.xz / max(-v.y, 0.30)) * 0.0085;
		float low = texture(face, clamp(u + sh, 0.0, 1.0)).r * inn;
		float bed = f.r * low, wall = f.r * (1.0 - low);
		float cool = exp(-age * 0.42), gone = 1.0 - smoothstep(5.0, 6.5, age);
		float ash = smoothstep(0.40, 0.75, texture(noise, UV * 6.0 + 0.3).r) * (1.0 - cool);
		vec3 lava = mix(vec3(0.62, 0.055, 0.01), vec3(1.0, 0.56, 0.17), clamp(cool * (0.45 + 0.75 * f.g) * (0.70 + 0.5 * n), 0.0, 1.0));
		vec3 c = lava * bed * (0.25 + 1.35 * cool) * mix(1.0, stone, 0.62) * (1.0 - 0.6 * ash);
		c += vec3(1.0, 0.66, 0.28) * wall * cool * 0.95;
		c += vec3(1.0, 0.27, 0.06) * f.b * (1.0 - f.r) * cool * 0.34 * stone;
		float edge = smoothstep(0.05, 0.0, abs(sq - 1.0));
		c += vec3(1.0, 0.42, 0.13) * edge * cool * 0.35;
		c += vec3(1.0, 0.26, 0.06) * exp(-max(sq - 1.0, 0.0) * 7.0) * (1.0 - inn) * cool * 0.20 * stone;      // ánh hắt ra ngoài khung
		float scorch = smoothstep(1.35, 0.90, sq + (n - 0.5) * 0.5);
		ALBEDO = c * gone;
		ALPHA = clamp(scorch * 0.34 + bed * 0.42 + wall * 0.3 + (f.r > 0.5 ? 0.0 : inn * 0.12), 0.0, 0.90) * gone;
	}
}
