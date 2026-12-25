shader_type spatial;
// Nấm dạ quang Nam Cương: mũ thẫm ở đỉnh, sáng trong dần ra mép như có đèn bên trong, đốm sáng thưa, phiến dưới rực. COLOR.r: 0 thân, 0.5 phiến, 1 mũ; COLOR.g: 0 giữa mũ tới 1 mép; UV.x quanh thân.
render_mode specular_schlick_ggx, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
varying flat float own;
varying flat float big;
void vertex() { big = clamp(length(MODEL_MATRIX[1].xyz) / 4.0, 1.0, 3.2); own = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.98, 78.23))) * 437.5); }
void fragment() {
	vec3 hue = own < 0.42 ? vec3(0.06, 0.62, 0.72) : (own < 0.78 ? vec3(0.36, 0.17, 0.92) : vec3(0.80, 0.20, 0.78));
	float beat = 0.78 + 0.22 * sin(TIME * 0.8 + own * 30.0);
	float n = texture(noise, UV * vec2(0.8, 0.5) + own).r;
	vec3 c, e;
	if (COLOR.r > 0.75) {
		float an = UV.x * 1.5708, r = COLOR.g;
		vec2 q = vec2(cos(an), sin(an)) * r * 0.62 * big + own * 3.0;
		float d = texture(cells, q).r, spot = smoothstep(0.30, 0.42, d) * smoothstep(0.10, 0.35, r) * smoothstep(1.0, 0.86, r);
		float vein = pow(0.5 + 0.5 * sin(UV.x * 6.2832 * 9.0 + n * 5.0), 6.0) * smoothstep(0.45, 1.0, r);
		float lip = smoothstep(0.55, 1.0, r);
		c = mix(hue * 0.10 + vec3(0.025, 0.015, 0.045), hue * 0.55, lip * 0.8 + n * 0.18);
		e = hue * (lip * lip * 0.62 + vein * 0.22 + 0.05) * beat + mix(hue, vec3(1.0), 0.35) * spot * 0.55 * beat;
	} else if (COLOR.r > 0.25) {
		float gill = mix(0.5 + 0.5 * sin(UV.x * 6.2832 * 11.0), 0.5, smoothstep(0.02, 0.05, fwidth(UV.x)));
		c = hue * 0.3;
		e = mix(hue, vec3(1.0), 0.22) * mix(0.35, 1.05, gill) * mix(0.75, 1.0, COLOR.g) * beat;
	} else {
		c = mix(vec3(0.16, 0.17, 0.24), vec3(0.44, 0.46, 0.52), n) * (0.6 + 0.4 * COLOR.g);
		e = hue * smoothstep(0.1, 1.0, COLOR.g) * 0.42 * beat;
	}
	ALBEDO = c;
	EMISSION = e;
	ROUGHNESS = 0.6;
	SPECULAR = 0.2;
}
