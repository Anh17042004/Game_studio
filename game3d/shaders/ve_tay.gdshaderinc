// Màu vẽ tay dùng chung cho mặt đất, cỏ, vách đá. Cỏ và đất lấy cùng một công thức nên chân cỏ tan vào nền.
vec3 meadow(sampler2D n, vec2 g) {
	float a = texture(n, g * 0.0042).r, b = texture(n, g * 0.017 + 0.3).r;
	vec3 c = mix(vec3(0.225, 0.325, 0.180), vec3(0.385, 0.465, 0.225), smoothstep(0.34, 0.64, a * 0.55 + b * 0.45));
	c = mix(c, vec3(0.58, 0.545, 0.30), smoothstep(0.56, 0.76, b) * 0.38);
	c = mix(c, vec3(0.155, 0.275, 0.205), smoothstep(0.46, 0.26, b) * 0.5);
	// Kiếm Trủng: cỏ úa màu tro bạc, từng vạt ngả rơm, từng vạt lam sẫm
	vec3 ash = mix(vec3(0.200, 0.255, 0.250), vec3(0.385, 0.415, 0.360), smoothstep(0.32, 0.66, a * 0.45 + b * 0.55));
	ash = mix(ash, vec3(0.50, 0.455, 0.345), smoothstep(0.54, 0.74, b) * 0.55);
	return mix(c, ash, smoothstep(-90.0, -104.0, g.x));
}
// Đá mảng: mặt phẳng đẽo lớn, gờ sáng, khe sẫm lạnh. uv tính bằng mét.
vec2 bend(sampler2D n, vec2 uv) { return uv + (vec2(texture(n, uv * 0.031).r, texture(n, uv * 0.031 + 0.5).r) - 0.5) * 3.2; }
float chisel(sampler2D cl, vec2 q) {
	return min(textureLod(cl, q * vec2(0.0125, 0.0065), 1.0).r, 0.35) * 2.6 + min(textureLod(cl, q * vec2(0.036, 0.021) + 0.37, 1.0).r, 0.30) * 0.8;
}
vec3 stone(sampler2D n, sampler2D cl, vec2 uv, vec2 q) {
	float w = texture(n, uv * 0.013).r;
	float a = texture(cl, q * vec2(0.0125, 0.0065)).r, b = texture(cl, q * vec2(0.036, 0.021) + 0.37).r;
	float brush = texture(n, uv * vec2(0.23, 0.05)).r;
	vec3 c = mix(vec3(0.27, 0.245, 0.25), vec3(0.45, 0.355, 0.27), smoothstep(0.32, 0.70, w * 0.62 + brush * 0.38));
	c = mix(c, vec3(0.56, 0.455, 0.345), smoothstep(0.16, 0.05, abs(a - 0.20)) * 0.35);
	return c * mix(0.60, 1.0, smoothstep(0.02, 0.13, a)) * mix(0.80, 1.0, smoothstep(0.02, 0.12, b));
}
// Độ nghiêng mặt đẽo: x dọc mép, y theo chiều cao.
vec2 slope(sampler2D cl, vec2 q) {
	const float STEP = 0.45;
	float h = chisel(cl, q);
	return clamp(vec2(chisel(cl, q + vec2(STEP, 0.0)) - h, chisel(cl, q + vec2(0.0, STEP)) - h) / STEP * 1.5, -0.9, 0.9);
}
