shader_type spatial;
// Cỏ từng ngọn, chân cỏ cùng màu với đất, ngọn sáng dần, từng đợt gió lướt qua cả đồng. COLOR: r độ cao trên ngọn cỏ, g ngẫu nhiên, b: 1 là hoa dại. UV.x: màu hoa.
render_mode cull_disabled, diffuse_lambert, specular_disabled, alpha_to_coverage;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
uniform float gust = 0.16;
uniform float reach = 44.0;            // xa hơn mức này thì cỏ lùn dần rồi lặn vào đất
uniform vec3 pusher = vec3(0.0, -100.0, 0.0);
uniform vec4 blast = vec4(0.0);
uniform vec4 eye = vec4(0.0);
uniform vec3 watch = vec3(0.0);
varying vec3 tone;
varying vec2 ground;
varying float wave;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, root = MODEL_MATRIX[3].xyz;
	float up = COLOR.r;
	wave = textureLod(noise, root.xz * 0.011 + vec2(TIME * 0.045, TIME * 0.021), 0.0).r;
	float s = (wave - 0.42) * 2.4 + 0.22 * sin(TIME * 3.4 + root.x * 1.9 + COLOR.g * 6.0);
	vec3 d = vec3(s, 0.0, s * 0.55) * gust * up * up * 1.7;
	d.y -= abs(s) * gust * up * up * 0.35;
	vec2 away = w.xz - pusher.xz;
	float k = smoothstep(1.0, 0.2, length(away)) * step(abs(w.y - pusher.y), 1.2);
	d.xz += normalize(away + vec2(0.001)) * k * 0.40 * up;
	d.y -= k * 0.18 * up;
	if (blast.z > 0.0) {
		vec2 o = w.xz - blast.xy;
		float l = length(o);
		d.xz += o / max(l, 1.0) * blast.z * up * (0.75 + 0.35 * sin(blast.w * 9.0 - l * 0.22));
		d.y -= blast.z * 0.25 * up;
	}
	float far = distance(root, INV_VIEW_MATRIX[3].xyz);
	float grow = smoothstep(reach, reach * 0.62, far) * smoothstep(1.3, 3.0, far);      // sát ống kính cũng lặn xuống, không che mặt người chơi
	d.y -= (w.y - root.y) * (1.0 - grow) + (1.0 - grow) * 0.06;
	VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ground = root.xz;
	tone = vec3(up, COLOR.g, COLOR.b);
}
void fragment() {
	float lit = 1.0, a = 1.0;
	if (tone.z < 0.5) {
		vec4 t = texture(tex, UV, -0.6);
		a = t.a;
		lit = 0.70 + 0.42 * t.r;
	}
	vec3 base = meadow(noise, ground);
	vec3 tip = mix(base * 1.14 + vec3(0.03), mix(vec3(0.66, 0.65, 0.38), vec3(0.70, 0.70, 0.62), smoothstep(-90.0, -104.0, ground.x)), 0.10 + 0.24 * smoothstep(0.45, 0.70, wave) + 0.18 * smoothstep(-90.0, -104.0, ground.x));
	vec3 c = mix(base * 0.92, tip, smoothstep(0.05, 1.0, tone.x)) * (0.93 + 0.14 * tone.y);
	if (tone.z > 0.5) c = UV.x < 0.3 ? vec3(1.0, 0.97, 0.90) : (UV.x < 0.6 ? vec3(0.98, 0.78, 0.26) : (UV.x < 1.2 ? vec3(0.80, 0.66, 0.98) : mix(vec3(0.42, 0.40, 0.30), vec3(0.70, 0.64, 0.46), tone.x)));      // trên 1.2: cọng lau khô
	if (tone.z > 0.5 && ground.x < -92.0) c *= mix(vec3(0.46, 0.50, 0.54), vec3(0.86, 0.85, 0.82), smoothstep(0.75, 1.2, tone.x));      // bông lau: gốc sẫm, chóp trắng ngà
	ALBEDO = c * lit;
	ALPHA = a;
	ALPHA_SCISSOR_THRESHOLD = 0.34;
	ALPHA_ANTIALIASING_EDGE = 0.36;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(tex, 0));
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
