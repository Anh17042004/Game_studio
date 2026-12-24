shader_type spatial;
// Hạc trắng lượn vòng: bay, vỗ cánh, liệng đều tính ở đây nên không tốn mã chạy mỗi khung. COLOR.a: khoảng cách ra đầu cánh. INSTANCE_CUSTOM = (pha, bán kính vòng, tốc độ, nhấp nhô)
render_mode unshaded, cull_disabled, shadows_disabled;
varying vec3 tone;
void vertex() {
	vec4 k = INSTANCE_CUSTOM;
	float t = TIME + k.x * 40.0, wing = COLOR.a;
	float beat = smoothstep(-0.35, 0.35, sin(t * 0.55));            // lúc vỗ lúc liệng
	float flap = mix(0.22, sin(t * 5.2) * 0.75 + 0.12, beat);
	float span = abs(VERTEX.x);
	VERTEX.y += flap * pow(wing, 1.35) * 1.15;
	VERTEX.x *= 1.0 - 0.18 * abs(flap) * wing;
	float a = t * k.z + k.x * TAU, dir = sign(k.z), bank = 0.28;
	vec3 v = VERTEX;
	v.xy = vec2(v.x * cos(bank) + v.y * sin(bank) * dir, -v.x * sin(bank) * dir + v.y * cos(bank));
	vec3 fwd = vec3(-sin(a), 0.0, cos(a)) * dir, side = vec3(fwd.z, 0.0, -fwd.x);
	v = side * v.x + vec3(0.0, v.y, 0.0) + fwd * v.z;
	VERTEX = v + vec3(cos(a), 0.0, sin(a)) * k.y + vec3(0.0, sin(t * 0.31) * k.w, 0.0);
	tone = COLOR.rgb * (0.80 + 0.20 * flap * wing + 0.12 * step(0.0, NORMAL.y));
}
void fragment() { ALBEDO = tone * (FRONT_FACING ? 1.6 : 1.35); }
