shader_type spatial;
// Thân cung điện, cổng, cầu, lan can trong một lần vẽ. COLOR.a chọn chất: 1 đá trắng, 0.75 gỗ sơn, 0.5 vàng, 0.25 cửa sổ sáng đèn, 0 dải hoa văn vẽ trên xà. UV tính bằng mét.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D stone : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D wood : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 wash = vec3(1.0);
#include "res://shaders/cung_net.gdshaderinc"
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float k = COLOR.a;
	float px = max(fwidth(UV.x), fwidth(UV.y));
	vec3 c = COLOR.rgb * wash;
	float dirt = texture(noise, vec2(wp.x + wp.z, wp.y * 0.6) * 0.045).r;
	ROUGHNESS = 0.8;
	SPECULAR = 0.3;
	if (k > 0.87) {
		float t = texture(stone, UV * 0.30).g;
		c *= (0.62 + 0.75 * t) * (0.72 + 0.50 * dirt);
		if (k < 0.96) c *= mix(mix(0.66, 1.12, cham_may(UV)), 0.90, smoothstep(0.05, 0.16, px));      // 0.92: đá chạm mây
	} else if (k > 0.62) {
		c *= (0.60 + 0.95 * texture(wood, UV.yx * 0.45).g) * (0.80 + 0.35 * dirt);
		ROUGHNESS = 0.48;
	} else if (k > 0.37) {
		METALLIC = 0.75;
		ROUGHNESS = 0.36;
		c *= 0.80 + 0.40 * dirt;
	} else if (k > 0.28 && k < 0.37) {      // 0.31: lụa đèn lồng đỏ, sáng từ trong
		float rib = smoothstep(0.30, 0.48, abs(fract(UV.x * 6.0) - 0.5));
		ALBEDO = vec3(0.50, 0.050, 0.030) * (1.0 - 0.20 * rib);
		EMISSION = vec3(1.0, 0.22, 0.07) * (0.60 - 0.16 * rib);
		ROUGHNESS = 0.7;
	} else if (k > 0.2) {
		vec2 g = abs(fract(UV * vec2(2.4, 2.4)) - 0.5);
		vec2 g2 = abs(fract(UV * 0.6) - 0.5);
		float bar = max(smoothstep(0.38, 0.43, max(g.x, g.y)), smoothstep(0.44, 0.46, max(g2.x, g2.y)));
		bar = mix(bar, 0.40, smoothstep(0.10, 0.30, px));
		vec3 glow = vec3(1.0, 0.66, 0.30) * (0.55 + 0.45 * dirt);
		ALBEDO = mix(glow * 0.35, vec3(0.30, 0.11, 0.07), bar);
		EMISSION = glow * 0.62 * (1.0 - bar);
	} else if (k > 0.12) {                 // 0.15: rui dưới mái
		c = rui(UV, px) * (0.80 + 0.35 * dirt);
		ROUGHNESS = 0.7;
	} else if (k > 0.045) {                // 0.08: hàng ngói đầu
		c = nep_mai(UV, px, METALLIC);
		ROUGHNESS = 0.42;
	} else {
		vec2 q = vec2(fract(UV.x * 0.55) - 0.5, UV.y - 0.35);
		float cloud_ = smoothstep(0.05, 0.02, abs(length(q * vec2(1.0, 1.3)) - 0.22)) + smoothstep(0.04, 0.015, abs(abs(q.x) - 0.42));
		c = mix(c, vec3(0.86, 0.62, 0.24), clamp(cloud_, 0.0, 1.0) * (1.0 - smoothstep(0.05, 0.2, px)));
		ROUGHNESS = 0.55;
	}
	if (k > 0.37 || k <= 0.2) ALBEDO = c;
}
