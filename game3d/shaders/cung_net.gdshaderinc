// Nét chạm khắc dùng chung cho cung.gdshader và cung_bay.gdshader. UV tính bằng mét.
float cham_may(vec2 uv) {                 // vân mây cuộn chạm nổi trên đá
	vec2 g = uv / 0.44;
	g.x += 0.5 * mod(floor(g.y), 2.0);
	vec2 q = fract(g) - 0.5;
	float l = length(q), a = atan(q.y, q.x * (mod(floor(g.x), 2.0) * 2.0 - 1.0));
	return smoothstep(-0.3, 0.5, sin(l * 24.0 - a)) * smoothstep(0.52, 0.42, l);
}
vec3 nep_mai(vec2 uv, float px, out float met) {      // hàng ngói đầu rìa mái: mặt tròn mạ vàng, giữa hai mặt là ngói rủ men xanh
	vec2 q = vec2(fract(uv.x / 0.42) - 0.5, uv.y);
	float l = length(vec2(q.x * 0.42, q.y - 0.135));
	float disc = smoothstep(0.128, 0.118, l), ring = smoothstep(0.012, 0.004, abs(l - 0.088)), boss = smoothstep(0.045, 0.035, l);
	float drip = smoothstep(0.02, 0.0, uv.y - 0.27 + 0.0) * smoothstep(0.10, 0.16, abs(q.x)) * smoothstep(0.0, 0.015, 0.27 - uv.y - (0.5 - abs(q.x)) * 0.30);
	vec3 c = mix(vec3(0.045, 0.040, 0.036), vec3(0.075, 0.24, 0.21), drip);
	c = mix(c, vec3(0.80, 0.56, 0.22) * (0.52 + 0.60 * ring + 0.50 * boss), disc);
	met = disc * 0.6;
	float far = smoothstep(0.08, 0.22, px);
	met = mix(met, 0.35, far);
	return mix(c, vec3(0.50, 0.37, 0.17), far);
}
vec3 rui(vec2 uv, float px) {             // hàng rui gỗ dưới mái, đầu rui sơn xanh chấm vàng
	float x = abs(fract(uv.x / 0.42) - 0.5) * 2.0;
	float wood_ = smoothstep(0.62, 0.50, x);
	float tip = smoothstep(0.34, 0.30, uv.y);
	vec3 c = mix(vec3(0.34, 0.155, 0.085), vec3(0.09, 0.27, 0.24), tip);
	c = mix(c, vec3(0.80, 0.58, 0.24), tip * smoothstep(0.06, 0.04, length(vec2(x * 0.21, uv.y - 0.16))));
	c *= 0.72 + 0.40 * sqrt(max(1.0 - x * x * 2.4, 0.0));
	c = mix(vec3(0.075, 0.045, 0.036), c, wood_);
	return mix(c, vec3(0.19, 0.095, 0.060), smoothstep(0.10, 0.28, px));
}
