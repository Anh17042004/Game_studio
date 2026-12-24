shader_type spatial;
// Nấm phát sáng: mũ sẫm có đốm, phiến dưới mũ rực, thân trắng ngà. COLOR.r: 0 thân, 0.5 phiến, 1 mũ; COLOR.g: 0 giữa mũ tới 1 mép; UV.x quanh thân.
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
varying flat float own;
void vertex() { own = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.98, 78.23))) * 437.5); }
void fragment() {
	vec3 hue = own < 0.45 ? vec3(0.10, 0.62, 0.66) : (own < 0.75 ? vec3(0.40, 0.30, 0.88) : vec3(0.95, 0.52, 0.20));
	float beat = 0.75 + 0.25 * sin(TIME * 0.9 + own * 30.0);
	float n = texture(noise, UV * vec2(1.0, 0.7) + own).r;
	vec3 c, e = vec3(0.0);
	if (COLOR.r > 0.75) {
		vec2 q = vec2(UV.x * 0.9, COLOR.g * 0.42 + own);
		float spot = smoothstep(0.17, 0.11, texture(cells, q * 0.55).r) * smoothstep(0.05, 0.25, COLOR.g);
		c = mix(hue * 0.20 + vec3(0.03, 0.02, 0.05), hue * 0.62, smoothstep(0.25, 1.0, COLOR.g) * 0.7 + n * 0.3);
		c = mix(c, hue * 0.5 + 0.5, spot * 0.85);
		e = hue * (spot * 0.35 + smoothstep(0.80, 1.0, COLOR.g) * 0.55) * beat;
	} else if (COLOR.r > 0.25) {
		float gill = 0.5 + 0.5 * sin(UV.x * 6.2832 * 11.0);
		c = hue * 0.4;
		e = mix(hue, vec3(1.0), 0.35) * mix(0.35, 0.95, gill) * mix(1.0, 0.55, COLOR.g) * beat;
	} else {
		c = mix(vec3(0.42, 0.40, 0.36), vec3(0.72, 0.70, 0.62), n) * (0.75 + 0.25 * COLOR.g);
		e = hue * smoothstep(0.35, 1.0, COLOR.g) * 0.30 * beat;
	}
	ALBEDO = c;
	EMISSION = e;
	ROUGHNESS = 0.55;
	SPECULAR = 0.25;
}
