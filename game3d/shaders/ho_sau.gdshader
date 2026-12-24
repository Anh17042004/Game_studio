shader_type spatial;
// Hố nổ: mặt đất vẫn phẳng, chiều sâu tính bằng cách lần theo tia nhìn xuống lòng hố. Đáy còn đỏ rực rồi nguội dần.
render_mode blend_mix, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 one = vec3(1.0, 0.45, 0.12);
uniform vec3 two = vec3(0.9, 0.12, 0.28);
uniform vec2 axis = vec2(1.0, 0.0);
instance uniform float age = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float bowl(vec2 p) {
	float n = textureLod(noise, p * 0.55, 1.0).r, m = textureLod(noise, p * 1.7 + 0.3, 1.0).r;
	float r = length(p) + (n - 0.5) * 0.26;
	float step_ = smoothstep(0.74, 0.52, r) * 0.45 + smoothstep(0.50, 0.12, r) * 0.55;       // hai bậc
	return -0.36 * step_ + (m - 0.5) * 0.050 * smoothstep(0.95, 0.6, r);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec3 d = normalize(wp - INV_VIEW_MATRIX[3].xyz);
	d /= max(-d.y, 0.16);
	vec3 q = vec3(p.x, 0.0, p.y);
	float ds = 0.40 / 18.0;
	for (int i = 0; i < 18; i++) {
		if (q.y < bowl(q.xz)) break;
		q += d * ds;
	}
	vec2 g = q.xz;
	float h = bowl(g);
	vec2 e = vec2(0.012, 0.0);
	vec3 n = normalize(vec3(bowl(g - e.xy) - bowl(g + e.xy), 0.024, bowl(g - e.yx) - bowl(g + e.yx)));
	float grit = texture(noise, g * 3.7).r, crack = texture(noise, g * 1.15 + 0.6).r, r = length(g);
	float light = 0.22 + 0.95 * max(dot(n, normalize(vec3(-0.45, 0.75, 0.35))), 0.0);
	vec3 soil = mix(vec3(0.165, 0.130, 0.105), vec3(0.052, 0.042, 0.040), smoothstep(0.95, 0.35, r)) * (0.55 + 0.95 * grit);
	vec3 c = soil * light * mix(1.0, 0.50, clamp(-h / 0.36, 0.0, 1.0));
	float hot = pow(1.0 - age, 1.6);
	vec3 side = mix(one, two, smoothstep(-0.25, 0.25, dot(g, axis)));
	float vein = smoothstep(0.034, 0.0, abs(crack - 0.5)) * smoothstep(0.92, 0.30, r);
	c += side * vein * 1.25 * hot + mix(side, vec3(1.0, 0.85, 0.6), 0.4) * smoothstep(0.26, 0.0, r) * (0.35 + 0.8 * grit) * hot;
	float rim = length(p) + (texture(noise, p * 0.9 + 0.2).r - 0.5) * 0.42;
	ALBEDO = c;
	ALPHA = smoothstep(0.98, 0.66, rim) * smoothstep(0.0, 0.02, age + 0.02) * (1.0 - smoothstep(0.75, 1.0, age));
}
