shader_type spatial;
// Lá sen đứng cao: gân tỏa từ giữa, mép khum sáng, mặt dưới nhạt. COLOR.r: từ cuống ra mép; g: là cuống.
render_mode specular_disabled, cull_disabled;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	VERTEX.xz += vec2(sin(TIME * 1.1 + o.x * 1.7 + o.z), cos(TIME * 0.9 + o.z * 1.3)) * 0.05 * VERTEX.y;
}
void fragment() {
	float a = UV.x * 22.0, vein = smoothstep(0.42, 0.5, abs(fract(a) - 0.5)) * smoothstep(0.05, 0.3, COLOR.r);
	vec3 c = mix(vec3(0.10, 0.36, 0.24), vec3(0.20, 0.52, 0.30), COLOR.r);
	c = mix(c, vec3(0.46, 0.70, 0.40), max(vein * 0.55, smoothstep(0.86, 1.0, COLOR.r) * 0.7));
	c = mix(c, vec3(0.55, 0.72, 0.42), smoothstep(0.12, 0.0, COLOR.r) * (1.0 - COLOR.g));
	c = mix(c, vec3(0.18, 0.36, 0.17), COLOR.g);
	if (!FRONT_FACING && COLOR.g < 0.5) { c = c * 0.75 + vec3(0.06, 0.10, 0.06); NORMAL = -NORMAL; }
	ALBEDO = c;
	EMISSION = c * 0.10;
	ROUGHNESS = 0.8;
}
