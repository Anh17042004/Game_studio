shader_type spatial;
// Đất rừng Vạn Yêu: rêu nhung lục lam, lá mục, bờ hồ đen nhánh ngấm nước độc, chỗ dốc lộ đá.
render_mode diffuse_burley, specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float pool = -22.0;
#include "res://shaders/bong_tan.gdshaderinc"
varying vec3 wp;
varying vec3 wn;
#include "res://shaders/ve_tay.gdshaderinc"
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	vec2 g = wp.xz;
	float a = texture(noise, g * 0.065).r, b = texture(noise, g * 0.31).r, w = texture(noise, g * 0.015).r;
	vec3 c = mix(vec3(0.04, 0.115, 0.085), vec3(0.19, 0.30, 0.115), smoothstep(0.34, 0.66, a * 0.6 + b * 0.4));
	c = mix(c, vec3(0.09, 0.26, 0.25), smoothstep(0.54, 0.70, w) * 0.6);
	c = mix(c, vec3(0.19, 0.115, 0.075) * (0.7 + 0.6 * b), smoothstep(0.55, 0.68, texture(noise, g * 0.028 + 0.6).r) * 0.75);
	float side = step(abs(wn.x), abs(wn.z));
	vec2 uv = mix(wp.zy, wp.xy, side);
	float steep = 1.0 - smoothstep(0.55, 0.76, wn.y + (a - 0.5) * 0.35);
	if (steep > 0.0) c = mix(c, stone(noise, cells, uv, bend(noise, uv)) * vec3(0.62, 0.70, 0.72), steep * 0.9);
	float shore = smoothstep(pool + 2.6, pool + 0.2, wp.y + (a - 0.5) * 2.0);
	c = mix(c, vec3(0.035, 0.050, 0.045), shore * 0.85);
	ALBEDO = c;
	EMISSION = vec3(0.07, 0.55, 0.32) * shore * 0.16;
	ROUGHNESS = 1.0;
	lit = dapple(noise, wp);
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(smoothstep(-0.35, 0.95, l), smoothstep(-0.02, 0.24, l), 0.45) * ATTENUATION * lit * 1.35;
}
