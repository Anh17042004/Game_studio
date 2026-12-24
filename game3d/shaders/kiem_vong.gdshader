shader_type spatial;
// Phi kiếm cổ bay vòng quanh Thiên Kiếm Phong, mũi kiếm hướng theo đường bay. INSTANCE_CUSTOM = (pha, bán kính, tốc độ, cỡ)
render_mode unshaded, cull_disabled, shadows_disabled;
varying float lit;
varying float high;
void vertex() {
	vec4 k = INSTANCE_CUSTOM;
	float a = k.x * TAU + TIME * k.z, dir = sign(k.z);
	vec3 fwd = vec3(-sin(a), 0.0, cos(a)) * dir, out_ = vec3(cos(a), 0.0, sin(a));
	vec3 v = VERTEX * k.w;
	high = VERTEX.y / 10.0;
	VERTEX = -fwd * (v.y - 5.0 * k.w) + vec3(0.0, 1.0, 0.0) * v.x + out_ * v.z + out_ * k.y + vec3(0.0, sin(TIME * 0.4 + k.x * 40.0) * 1.6, 0.0);
	lit = COLOR.r;
}
void fragment() { ALBEDO = mix(vec3(0.42, 0.50, 0.60), vec3(0.96, 0.95, 0.88), lit) * (high > 0.68 ? 0.62 : 1.0); }
