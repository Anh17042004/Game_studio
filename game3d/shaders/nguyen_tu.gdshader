shader_type spatial;
// Nguyên Từ Sơn: quặng từ đen tím, mặt vỡ góc cạnh ánh kim, ngũ sắc quang chạy trong khe.
render_mode cull_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 q;
varying vec3 qn;
void vertex() { q = VERTEX; qn = NORMAL; }
vec3 five(float t) {
	t = fract(t) * 5.0;
	vec3 c[5] = { vec3(1.0, 0.80, 0.34), vec3(0.25, 1.0, 0.48), vec3(0.28, 0.62, 1.0), vec3(1.0, 0.26, 0.16), vec3(0.84, 0.42, 1.0) };
	int i = int(floor(t));
	return mix(c[i % 5], c[(i + 1) % 5], smoothstep(0.35, 0.65, fract(t)));
}
void fragment() {
	float a = atan(q.x, q.z);
	float n = texture(noise, vec2(a * 0.48, q.y * 0.55)).r, st = texture(noise, vec2(a * 0.32 + 0.2, q.y * 2.1)).r, fine = texture(noise, vec2(a * 2.2, q.y * 2.6 + 0.4)).r;
	float rock = n * 0.35 + st * 0.40 + fine * 0.25;
	vec3 c = mix(vec3(0.085, 0.078, 0.125), vec3(0.50, 0.46, 0.62), smoothstep(0.32, 0.68, rock));
	c = mix(c, vec3(0.50, 0.40, 0.34), 0.35 * smoothstep(0.56, 0.72, st));
	float seam = smoothstep(0.018, 0.0, abs(n - 0.5)) + 0.8 * smoothstep(0.012, 0.0, abs(st - 0.47)) * smoothstep(0.45, 0.6, n);
	float run = pow(0.5 + 0.5 * sin(q.y * 6.0 + a * 2.0 - TIME * 3.5), 2.0);
	vec3 g = five(q.y * 0.5 + a * 0.159 * 2.0 + TIME * 0.12);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c * (0.75 + 0.35 * wn.y);
	METALLIC = 0.35;
	ROUGHNESS = 0.42 + 0.35 * fine;
	SPECULAR = 0.6;
	EMISSION = g * seam * (0.45 + 1.7 * hot) * (0.35 + 0.65 * run) + g * rim * (0.16 + 0.35 * hot) + c * 0.22;
	if (fine * 0.9 + 0.05 > fade) discard;
}
