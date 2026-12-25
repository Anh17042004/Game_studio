shader_type spatial;
// Vách đá vẽ tay của đảo nổi, núi xa và đá tảng: mặt đẽo lớn, gờ sáng ấm, khe lạnh, cỏ tràn mép, dây leo rủ, chân chìm vào mây.
// COLOR.r: độ sáng khe đá; COLOR.g: 1 là không có dây leo. UV: mét dọc mép, mét tính từ mép xuống.
render_mode specular_disabled;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec3 cloud : source_color = vec3(0.70, 0.76, 0.83);
uniform float sea = -17.0;
uniform float grain = 1.0;             // đá tảng nhỏ thì vân dày hơn
uniform float dim = 1.0;
uniform float ash = 0.0;               // đá núi lửa đen của Huyết Trì: không cỏ, khe âm ỉ đỏ
uniform vec3 tint = vec3(1.0);         // đá ngả màu khác cho từng vùng
uniform float calm = 0.0;              // dịu mảng loang cho hợp với các tấm vách quét thật ghép ngoài
uniform bool nhe = false;
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 n = normalize(wn);
	float side = step(abs(n.x), abs(n.z));
	vec2 uv = mix(wp.zy, wp.xy, side) * grain;
	vec2 q = bend(noise, uv);
	vec3 c = stone(noise, cells, uv, q) * mix(0.66, 1.06, COLOR.r) * tint;
	float big = texture(noise, uv * 0.017 + 0.2).r;
	c = mix(c, mix(vec3(0.255, 0.230, 0.236), vec3(0.500, 0.415, 0.355), smoothstep(0.30, 0.68, texture(noise, uv / max(grain, 0.01) * vec2(0.16, 0.030)).r)) * mix(0.70, 1.02, COLOR.r) * tint, calm);
	c = mix(c, c * vec3(0.74, 0.80, 0.98), smoothstep(6.0, 34.0, UV.y) * 0.55 * step(COLOR.g, 0.5));
	c = mix(c, vec3(dot(c, vec3(0.34, 0.5, 0.16))) * vec3(0.94, 0.99, 1.06), 0.72 * smoothstep(-90.0, -104.0, wp.x) * smoothstep(70.0, 60.0, abs(wp.z)));      // Kiếm Trủng: đá xám lạnh
	c *= mix(1.0, mix(0.58, 1.22, COLOR.r), smoothstep(-90.0, -104.0, wp.x) * smoothstep(70.0, 60.0, abs(wp.z)));
	vec3 g = meadow(noise, wp.xz);
	float moss = smoothstep(0.46, 0.60, n.y + (big - 0.5) * 0.75);
	float hang = texture(noise, vec2(UV.x * 0.041, 0.37)).r * 0.65 + texture(noise, vec2(UV.x * 0.21, 0.71)).r * 0.45;
	float len = max((hang - 0.47) * 22.0, 0.35);
	float vine = smoothstep(len, len * 0.72, UV.y) * step(COLOR.g, 0.5);
	float cover = max(moss, vine);
	c = mix(c, g * mix(0.72, 1.06, mix(1.0, smoothstep(len, 0.0, UV.y), vine)) , cover);
	float hot = 0.0;
	if (ash > 0.0) {
		cover = 0.0;
		vec3 s_ = stone(noise, cells, uv, q) * mix(0.45, 1.10, COLOR.r);
		c = mix(vec3(0.045, 0.036, 0.045), vec3(0.30, 0.235, 0.235), smoothstep(0.10, 0.52, dot(s_, vec3(0.4, 0.4, 0.2)))) ;
		c = mix(c, vec3(0.15, 0.050, 0.055), smoothstep(0.50, 0.66, big) * 0.45);
		hot = smoothstep(0.030, 0.0, texture(cells, q * vec2(0.0125, 0.0065)).r) * smoothstep(0.46, 0.60, big);
	}
	if (!nhe) {
		vec2 k = slope(cells, q) * (1.0 - cover) * (1.0 - calm * 0.5);
		n = normalize(n - mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), side) * k.x - vec3(0.0, k.y, 0.0));
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float m = smoothstep(sea + 12.0, sea + 1.0, wp.y + (big - 0.5) * 9.0);
	ALBEDO = c * (1.0 - m);
	EMISSION = cloud * m * dim * 1.1 + vec3(1.0, 0.16, 0.04) * hot * (1.0 - m) * 0.9;
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(clamp(l, 0.0, 1.0), smoothstep(0.02, 0.34, l), 0.55) * ATTENUATION;
}
