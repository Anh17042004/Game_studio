shader_type canvas_item;
// Nền đất kiểu loang mực và màn sương ngoài kết giới.
uniform vec2 zone_c = vec2(1600.0);
uniform float zone_r = 2300.0;
uniform float map_size = 3200.0;
varying vec2 wp;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
// Ảnh nhiễu tạo sẵn một lần, rẻ hơn nhiều so với tính lại từng điểm ảnh trên điện thoại.
float noise(vec2 p) { return texture(noise_tex, p / 16.0).r; }
void vertex() { wp = VERTEX; }
void fragment() {
	float n = noise(wp / 340.0) * 0.6 + noise(wp / 110.0) * 0.28 + noise(wp / 28.0) * 0.12;
	vec3 c = mix(vec3(0.150, 0.215, 0.200), vec3(0.285, 0.360, 0.300), smoothstep(0.25, 0.75, n));
	c = mix(c, vec3(0.40, 0.385, 0.30), smoothstep(0.62, 0.70, noise(wp / 260.0 + 40.0)) * 0.45);
	vec2 e = min(wp, vec2(map_size) - wp);
	c *= smoothstep(-60.0, 40.0, min(e.x, e.y)) * 0.8 + 0.2;
	float d = distance(wp, zone_c) - zone_r;
	float mist = noise(wp / 90.0 + vec2(TIME * 0.35, -TIME * 0.2)) * 0.5 + noise(wp / 35.0 - TIME * 0.3) * 0.25;
	c = mix(c, vec3(0.36, 0.13, 0.36) + mist * 0.22, smoothstep(0.0, 30.0, d) * 0.72);
	c += vec3(0.95, 0.55, 1.0) * (1.0 - smoothstep(0.0, 9.0, abs(d))) * 0.8;
	COLOR = vec4(c, 1.0);
}
