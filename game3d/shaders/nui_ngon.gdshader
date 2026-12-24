shader_type spatial;
// Ngũ Chỉ Sơn: ngọn núi hình ngón tay, vách đá thớ dọc, rêu trên đỉnh, chữ kinh vàng cháy trong khe. curl: gập ngón về phía -Z.
render_mode cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float curl = 0.0;
instance uniform float hot = 0.0;
instance uniform float fade = 1.0;
varying vec3 q;
varying vec3 qn;
void vertex() {
	q = VERTEX; qn = NORMAL;
	float y = max(VERTEX.y, 0.0), a = curl * smoothstep(0.15, 1.0, y) * y;
	// uốn cong dần từ gốc tới ngọn
	float c = cos(a), sn = sin(a);
	vec3 p = VERTEX;
	p.y = VERTEX.y * mix(1.0, c, 0.45) + VERTEX.z * sn * 0.6;
	p.z = VERTEX.z * c - y * sn * 0.62;
	VERTEX = p;
	NORMAL = normalize(vec3(NORMAL.x, NORMAL.y * c + NORMAL.z * sn, NORMAL.z * c - NORMAL.y * sn));
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float a = atan(q.x, q.z);
	float n = texture(noise, vec2(a * 0.50, q.y * 0.7)).r, st = texture(noise, vec2(a * 0.32 + 0.1, q.y * 2.4 + 0.2)).r, fine = texture(noise, vec2(a * 2.4, q.y * 3.0)).r;
	float rock = st * 0.55 + n * 0.25 + fine * 0.20;
	vec3 c = mix(vec3(0.26, 0.29, 0.36), vec3(0.80, 0.77, 0.72), smoothstep(0.28, 0.72, rock));
	c = mix(c, vec3(0.86, 0.72, 0.50), 0.35 * smoothstep(0.55, 0.8, st));
	float moss = smoothstep(0.35, 0.75, qn.y + (n - 0.5) * 0.8) * smoothstep(0.35, 0.8, q.y);
	c = mix(c, mix(vec3(0.16, 0.34, 0.15), vec3(0.44, 0.60, 0.22), fine), moss);
	c *= 0.55 + 0.45 * smoothstep(0.0, 0.5, q.y);
	// khe sáng và hàng chữ kinh
	float seam = smoothstep(0.014, 0.0, abs(n - 0.5)) * smoothstep(0.45, 0.62, st);
	vec2 cell = vec2(a * 5.0, q.y * 26.0), id = floor(cell), f = fract(cell) - 0.5;
	float word = (step(abs(f.x - (hash(id) - 0.5) * 0.5), 0.07) + step(abs(f.y - (hash(id + 3.1) - 0.5) * 0.5), 0.09) + step(abs(f.y + (hash(id + 7.7) - 0.5) * 0.6), 0.08)) * step(abs(f.x), 0.30) * step(abs(f.y), 0.38) * step(0.62, hash(vec2(id.x, 2.0)));
	float run = pow(0.5 + 0.5 * sin(q.y * 7.0 - TIME * 4.0 + a), 2.0);
	ALBEDO = c;
	ROUGHNESS = 0.9;
	SPECULAR = 0.15;
	EMISSION = vec3(1.0, 0.70, 0.24) * (seam * (0.25 + 1.3 * hot) + min(word, 1.0) * hot * (0.35 + 1.1 * run) * smoothstep(0.05, 0.2, q.y)) + c * 0.20;
	if (hash(floor(FRAGCOORD.xy)) > fade) { discard; }
}
