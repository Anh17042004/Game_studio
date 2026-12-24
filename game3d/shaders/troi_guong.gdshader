shader_type spatial;
// Thương Khung Toái Kính: bầu trời là một tấm gương nứt, rồi từng mảnh tự rơi. UV: tâm mảnh; UV2: số ngẫu nhiên, gần mép mảnh.
render_mode cull_disabled, fog_disabled, shadows_disabled, depth_draw_always, specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float age = -1.0;        // giây kể từ lúc vỡ; âm là còn nguyên
instance uniform float crack = 0.0;       // bán kính vết nứt đã lan
instance uniform float high = 18.0;
instance uniform float solid = 0.0;
instance uniform float fade = 1.0;
varying vec3 wn;
varying vec3 q;
varying float loose;
varying float left_;
mat3 turn(vec3 a, float r) {
	float s = sin(r), c = cos(r), k = 1.0 - c;
	return mat3(vec3(c + a.x * a.x * k, a.y * a.x * k + a.z * s, a.z * a.x * k - a.y * s), vec3(a.x * a.y * k - a.z * s, c + a.y * a.y * k, a.z * a.y * k + a.x * s), vec3(a.x * a.z * k + a.y * s, a.y * a.z * k - a.x * s, c + a.z * a.z * k));
}
void vertex() {
	q = VERTEX;
	loose = 0.0;
	left_ = 1.0;
	vec3 n = NORMAL;
	if (solid < 0.5) {
		float land = sqrt(2.0 * high / 34.0);
		float t = clamp(age - UV2.x * 1.30, 0.0, land);
		loose = smoothstep(0.0, 0.10, age);
		left_ = 1.0 - smoothstep(0.05, 0.6, age - UV2.x * 1.30 - land) * step(12.5, length(UV));      // mảnh rơi xa vòng thì tan ngay cho thoáng
		vec3 mid = vec3(UV.x, 0.0, UV.y);
		vec3 ax = normalize(vec3(sin(UV2.x * 91.0), 0.35 * cos(UV2.x * 53.0), cos(UV2.x * 71.0)));
		mat3 m = turn(ax, t * (1.6 + 3.4 * fract(UV2.x * 37.0)));
		VERTEX = mid + m * ((VERTEX - mid) * (1.0 - 0.12 * loose)) - vec3(0.0, 17.0 * t * t, 0.0);
		n = m * n;
		NORMAL = n;
	}
	wn = normalize((MODEL_MATRIX * vec4(n, 0.0)).xyz);
}
void fragment() {
	vec3 N = normalize(wn), V = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	if (dot(N, V) < 0.0) N = -N;
	vec3 r = reflect(-V, N);
	float cl = texture(noise, r.xz / (abs(r.y) + 0.35) * 0.30 + UV * 0.07).r;
	vec3 sky = mix(vec3(0.05, 0.09, 0.24), vec3(0.34, 0.60, 0.92), smoothstep(-0.5, 0.9, r.y));
	sky = mix(sky, vec3(0.95, 0.97, 1.0), smoothstep(0.52, 0.78, cl) * 0.75);
	sky += vec3(0.42, 0.20, 0.62) * smoothstep(0.45, 0.20, cl) * 0.5;
	float glint = pow(max(dot(r, normalize(vec3(0.4, 0.75, 0.3))), 0.0), 40.0);
	float fres = pow(1.0 - clamp(dot(N, V), 0.0, 1.0), 3.0);
	float e = UV2.y;
	float vary = texture(noise, q.xz * 0.21).r;
	float thin = mix(0.955 + 0.05 * (vary - 0.5) * 2.0, 0.93, max(loose, solid));       // lúc còn nguyên thì nét nứt mảnh, chỗ đậm chỗ nhạt
	float line = smoothstep(thin, min(thin + 0.05, 1.0), e) * mix(0.35 + 1.1 * smoothstep(0.35, 0.65, vary), 1.0, max(loose, solid)), halo = smoothstep(0.55, 1.0, e);
	float far = length(UV);
	float open = max(smoothstep(crack, crack - 2.5, far), loose);
	float hot = smoothstep(crack - 6.0, crack - 1.0, far) * (1.0 - loose);
	vec3 edge = vec3(0.62, 0.88, 1.0);
	vec3 c = sky * 0.85 + glint * vec3(1.6, 1.5, 1.3) + fres * vec3(0.45, 0.65, 0.95);
	float a = mix(0.16 * open, 0.90, max(loose, solid));
	if (solid > 0.5) {
		line = smoothstep(0.88, 0.97, e);
		c += vec3(0.20, 0.40, 0.75) * 0.4;
	}
	ALBEDO = vec3(0.0);
	ROUGHNESS = 1.0;
	EMISSION = c + edge * (line * open * (1.3 + 2.2 * hot) + halo * open * 0.22);
	ALPHA = clamp(a + line * open + halo * open * 0.12, 0.0, 1.0) * fade * left_;
}
