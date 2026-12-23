shader_type spatial;
// Nắm đấm luân hồi: vàng cổ đúc khối, sáng tối tách rõ từng đốt ngón; phá mỗi cõi lại nóng lên một phần.
// UV2 = (độ khuất sáng trong kẽ, độ lồi). Cẳng tay kéo dài rồi tan vào lõi sáng.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float power = 0.0;                    // 0..1: đã gom được bao nhiêu cõi
instance uniform vec3 aura = vec3(1.0, 0.80, 0.42);    // sắc cõi vừa phá
varying vec3 lp;
void vertex() {
	lp = VERTEX;
	VERTEX.z += pow(max(VERTEX.z + 0.02, 0.0), 1.15) * 1.9;
}
void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 back = normalize((MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
	float ao = UV2.x, cv = UV2.y;
	float grain = texture(noise, lp.xy * 1.7 + lp.z * 0.9).r, fine = texture(noise, lp.zy * 5.0 + lp.x * 3.0).r;
	vec3 sun = normalize(vec3(0.30, 0.90, 0.10) - back * 0.35);
	float d = clamp(dot(n, sun) * 0.62 + 0.38, 0.0, 1.0);
	// vàng cổ soi cảnh: trời sáng phía trên, dải chân trời tối, nền sân ấm phía dưới
	vec3 rr = reflect(-v, normalize(n + (vec3(grain, fine, texture(noise, lp.xz * 3.0).r) - 0.5) * 0.22));
	float sky = smoothstep(0.10, 0.75, rr.y), low = smoothstep(0.0, -0.7, rr.y);
	float env = 0.10 + sky * 1.05 + low * 0.34 + 0.55 * exp(-pow((rr.y - 0.22) * 7.0, 2.0)) * (0.5 + 0.5 * dot(rr, -back));
	float shade = pow(d, 1.7) * ao * ao;
	vec3 c = mix(vec3(0.050, 0.018, 0.008), vec3(0.62, 0.32, 0.085), smoothstep(0.02, 0.45, shade));
	c = mix(c, vec3(1.0, 0.72, 0.30), smoothstep(0.38, 0.95, shade));
	c = c * 0.50 + vec3(1.0, 0.66, 0.24) * env * (0.16 + 0.60 * shade) * smoothstep(0.15, 0.85, ao);
	c *= 0.72 + 0.38 * grain + 0.20 * fine;
	c *= mix(0.72, 1.12, smoothstep(0.35, 0.75, cv));                         // nếp trũng tối, gờ khớp sáng
	c += vec3(1.0, 0.86, 0.56) * pow(clamp(dot(n, normalize(sun + v)), 0.0, 1.0), 38.0) * 0.65 * ao;
	// khớp tay nóng dần theo số cõi đã phá
	float knuckle = smoothstep(0.62, 0.92, cv) * smoothstep(-0.38, -0.60, lp.z) * ao;
	c += vec3(1.0, 0.62, 0.22) * knuckle * power * 0.75;
	// ba bốn đường rạn lớn ở cổ tay, linh lực rỉ ra
	float ce = texture(cells, vec2(atan(lp.y + 0.05, lp.x) * 0.16, lp.z * 0.55)).r;
	c += mix(vec3(1.0, 0.78, 0.36), aura, 0.45) * smoothstep(0.045, 0.0, ce) * smoothstep(-0.34, 0.0, lp.z) * (0.35 + 0.9 * power);
	// viền sáng theo sắc cõi, giúp tách khối khỏi nền
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	c += mix(aura, vec3(1.0, 0.90, 0.66), 0.35) * f * (0.55 + 0.5 * power) * (0.35 + 0.65 * ao);
	// cẳng tay tan vào lõi sáng
	float z = lp.z + (grain - 0.5) * 0.22;
	float melt = smoothstep(-0.10, 0.22, z);
	c = mix(c, vec3(1.0, 0.80, 0.44) * (0.75 + 0.6 * fine), melt * 0.85);
	float a = fade * (1.0 - smoothstep(0.06, 0.32, z));
	if (a < fade * (0.10 + 0.55 * fine) * step(0.0, z)) discard;     // không ghi độ sâu ở chỗ đã tan, để trục sáng lộ ra
	ALBEDO = c * a; ALPHA = a * (1.0 - melt * 0.6);
}
