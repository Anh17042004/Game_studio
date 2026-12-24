shader_type spatial;
// Băng: lòng trong sâu màu lam, đỉnh nhạt dần, sọt khí chạy dọc, cạnh bắt sáng.
render_mode cull_back, unshaded, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 lp;
varying vec3 vd;
varying flat float id;
void vertex() {
	lp = VERTEX; id = float(INSTANCE_ID);
	vd = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX;
}
float streak(vec3 p) { return texture(noise, vec2(atan(p.x, p.z) * 1.9 + id * 0.37, p.y * 0.55 + id * 0.21)).r; }
void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	n = dot(n, VIEW) < 0.0 ? -n : n;
	vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	float f = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.5);
	float h = clamp(lp.y / 1.15, 0.0, 1.0);
	// hai lớp vân lệch theo góc nhìn cho cảm giác nhìn xuyên vào trong
	vec3 in1 = lp - normalize(vd) * 0.10, in2 = lp - normalize(vd) * 0.24;
	float a = smoothstep(0.50, 0.95, streak(in1)), b = smoothstep(0.45, 0.90, streak(in2 * vec3(1.0, 0.6, 1.0)));
	vec3 c = mix(vec3(0.060, 0.205, 0.330), vec3(0.42, 0.70, 0.84), h * h * 0.75 + 0.18 * b);
	c *= 0.72 + 0.34 * wn.y + 0.22 * wn.x + 0.10 * wn.z;
	c += vec3(0.50, 0.74, 0.86) * (a * 0.22 + b * 0.10);
	c += vec3(0.55, 0.82, 0.95) * f * 0.60;
	float edge = 0.0;
	{ float s = abs(fract(atan(lp.x, lp.z) / TAU * 6.0) - 0.5) * 2.0; edge = smoothstep(0.93, 1.0, s); }
	c += vec3(0.80, 0.95, 1.0) * edge * 0.40 * (0.4 + 0.6 * h);
	c += vec3(0.90, 0.98, 1.0) * pow(clamp(dot(reflect(-VIEW, n), normalize((VIEW_MATRIX * vec4(0.4, 0.8, -0.3, 0.0)).xyz)), 0.0, 1.0), 10.0) * 0.7;
	c = mix(c, vec3(0.72, 0.86, 0.93), smoothstep(0.16, 0.0, h) * 0.55);   // chân phủ sương giá
	ALBEDO = max(c, vec3(0.03, 0.09, 0.14));
}
