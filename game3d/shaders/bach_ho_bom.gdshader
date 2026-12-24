shader_type spatial;
// Bờm, lông má, chùm khuỷu của Bạch hổ: sợi dẹt bay theo gió, viền bạc ngược sáng. COLOR.a = độ gần ngọn.
render_mode cull_disabled, blend_mix, depth_draw_always, diffuse_burley, specular_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
uniform float night = 0.0;
instance uniform float fade = 1.0;
instance uniform float power = 0.0;
varying vec3 q;
varying float tip;
void vertex() {
	q = vec3(UV2.x, UV.y, UV.x);
	tip = COLOR.a;
	float w = tip * tip;
	VERTEX += vec3(sin(TIME * 4.2 - q.z * 7.0 + q.y * 5.0), sin(TIME * 5.1 - q.z * 6.0 + q.x * 8.0) + 0.3, 0.3 * sin(TIME * 3.7 + q.x * 9.0)) * 0.070 * w * (1.0 + power);
}
void fragment() {
	float n = texture(noise, q.zy * 0.9 + q.x * 0.5).r;
	if (n * 0.9 + 0.05 > fade) discard;
	float thread = texture(noise, vec2((q.x - q.y) * 14.0 + q.z * 0.8, q.z * 1.1 + q.y)).r;
	float small = smoothstep(0.004, 0.016, length(fwidth(q)));
	if (thread < (0.20 + 0.34 * tip * tip) * (1.0 - small)) discard;
	vec3 nn = FRONT_FACING ? normalize(NORMAL) : -normalize(NORMAL);
	vec3 wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), lum = dot(COLOR.rgb, vec3(0.33));
	float hair = texture(noise, vec2((q.x + q.y) * 9.0, q.z * 1.2)).r;
	float back = pow(1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), 2.0) * smoothstep(-0.3, 0.7, dot(wn, moon));
	vec3 c = COLOR.rgb * (0.45 + 0.8 * hair) * mix(0.38, 1.0, up) * mix(0.62, 1.0, smoothstep(0.0, 0.35, tip));
	NORMAL = nn;
	ALBEDO = c;
	ROUGHNESS = 1.0;
	EMISSION = c * 0.26 + vec3(0.72, 0.86, 1.0) * back * (0.15 + 0.35 * tip) + vec3(0.35, 0.72, 1.0) * tip * tip * power * (0.10 + 0.35 * lum);
	if (night > 0.5) {
		ALBEDO = c * vec3(0.075, 0.062, 0.075);
		EMISSION = vec3(1.0, 0.34, 0.06) * tip * tip * (0.10 + 0.75 * power) * (0.4 + hair) + vec3(0.40, 0.34, 0.40) * back * 0.18;
	}
	ALPHA = 1.0;
}
