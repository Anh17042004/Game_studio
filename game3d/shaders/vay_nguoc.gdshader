shader_type spatial;
// Vảy ngược dưới cổ rồng: một phiến vàng có gân tỏa, viền dày, ánh sáng chạy từ gốc ra mép.
render_mode cull_back, specular_schlick_ggx;
uniform float beat = 0.0;
uniform float crack = 0.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 at;
void vertex() {
	at = VERTEX;
	VERTEX.x *= 1.0 - 0.45 * smoothstep(-0.2, 1.0, VERTEX.z);     // nhọn dần về phía đầu
}
void fragment() {
	vec2 q = vec2(at.x, at.z + 1.0);
	float d = length(q * vec2(1.0, 0.52));
	float rib = 0.5 + 0.5 * sin(atan(q.x, q.y) * 34.0);
	float ring = 0.5 + 0.5 * sin(d * 34.0);
	float rim = smoothstep(0.72, 0.98, length(at.xz));
	float n = texture(noise, at.xz * 0.6).r;
	vec3 c = mix(vec3(0.30, 0.13, 0.03), vec3(0.86, 0.56, 0.16), 0.35 + 0.40 * rib * (1.0 - rim) + 0.25 * ring);
	c = mix(c, vec3(1.0, 0.82, 0.42), rim * 0.8);
	float split = smoothstep(0.05, 0.0, abs(n - 0.5)) * crack;
	ALBEDO = c * (1.0 - 0.8 * split);
	METALLIC = 0.55;
	ROUGHNESS = 0.34;
	float run = smoothstep(0.16, 0.0, abs(fract(TIME * 0.7) * 1.3 - d));
	EMISSION = vec3(1.0, 0.62, 0.20) * (0.10 + 0.22 * rim + 0.55 * run + beat + split * 1.6);
}
