shader_type spatial;
// Khói lửa vụ nổ: mỗi cụm nhiều cuộn, mỗi cuộn là tấm ảnh luôn quay về máy quay, tự tính khối nổi như bông cải.
// Lửa vàng trắng nguội dần qua cam, đỏ rồi thành khói nâu; khe và phía trong nguội sau cùng. Cả cụm cuộn từ trong ra ngoài như vành nấm.
// INSTANCE_CUSTOM: hạt giống, trễ, nóng thêm, góc xoay. COLOR: bán kính vành cuộn / 64, số vòng cuộn, độ nở.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 one = vec3(1.0, 0.45, 0.12);
uniform vec3 two = vec3(0.9, 0.12, 0.28);
uniform vec3 axis = vec3(1.0, 0.0, 0.0);
instance uniform float age = 0.0;
instance uniform float floor_y = -1000.0;      // độ cao mặt đất, lửa tan dần khi chạm đất
varying vec2 q;
varying vec2 p;
varying flat vec4 own;       // hạt giống, tuổi riêng, nóng thêm, nghiêng về bên nào
varying flat vec3 inner;     // hướng về tâm nổ
varying flat vec3 sky;       // hướng lên trời, nhìn từ máy quay
varying flat vec2 turn;
void vertex() {
	vec3 mid = NODE_POSITION_WORLD;
	vec3 c = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz - mid;
	float size = length(MODEL_MATRIX[0].xyz);
	float a = clamp((age - INSTANCE_CUSTOM.y) / (1.0 - INSTANCE_CUSTOM.y), 0.0, 1.0);
	float grow = 1.0 - pow(1.0 - a, 6.0);
	float ring = COLOR.r * 64.0, flat_ = max(length(c.xz), 0.01);
	vec2 side = c.xz / flat_;
	float w = COLOR.g * TAU * (1.0 - pow(1.0 - a, 1.8));
	vec2 v = vec2(flat_ - ring, c.y);
	v = vec2(cos(w) * v.x + sin(w) * v.y, -sin(w) * v.x + cos(w) * v.y);
	vec3 o = vec3(side.x * (ring + v.x), v.y, side.y * (ring + v.x));
	vec3 at = mid + o * (0.10 + 0.78 * grow + 0.24 * a) + vec3(0.0, size * 0.30 * a, 0.0);
	float r = INSTANCE_CUSTOM.w + (INSTANCE_CUSTOM.x - 0.5) * 1.6 * grow;
	turn = vec2(cos(r), sin(r));
	q = VERTEX.xy;
	p = vec2(turn.x * q.x - turn.y * q.y, turn.y * q.x + turn.x * q.y);
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz + vec3(p * size * (0.28 + 0.72 * grow) * (1.0 + COLOR.b * a) * step(0.001, a), 0.0);
	own = vec4(INSTANCE_CUSTOM.x, a, INSTANCE_CUSTOM.z, dot(c, axis) / max(length(c), 0.01));
	inner = normalize((VIEW_MATRIX * vec4(-o - vec3(0.0, 0.3, 0.0), 0.0)).xyz + vec3(0.0, 0.0, 0.01));
	sky = normalize((VIEW_MATRIX * vec4(0.25, 1.0, 0.1, 0.0)).xyz + vec3(0.0, 0.0, 0.45));
}
float bump(vec2 u) {
	// vân sôi từ tâm cuộn ra ngoài nên nhìn như khói đang phồng
	vec2 s = u * (1.0 - 0.38 * own.y);
	float b = texture(noise, s * 0.115 + own.x * 7.3 + own.y * 0.03).r, c = texture(noise, s * 0.30 + own.x * 3.1 - own.y * 0.07).r;
	return min(abs(b * 2.0 - 1.0) * 2.0, 1.0) * 0.68 + min(abs(c * 2.0 - 1.0) * 2.0, 1.0) * 0.32;
}
void fragment() {
	float r = length(q);
	float h = bump(q);
	float edge = 0.62 + 0.38 * h;
	if (r > edge) discard;
	vec2 g = vec2(bump(q + vec2(0.07, 0.0)) - h, bump(q + vec2(0.0, 0.07)) - h);
	g = vec2(turn.x * g.x - turn.y * g.y, turn.y * g.x + turn.x * g.y);
	float z = sqrt(max(1.0 - r * r / (edge * edge), 0.0));
	vec3 n = normalize(vec3(p / edge * 0.9 - g * 3.0, z + 0.22));
	float a = own.y;
	float fine = texture(noise, q * 0.75 + own.x * 5.0 - a * 0.12).r;
	float lit = max(dot(n, inner), 0.0);
	float up = dot(n, sky) * 0.5 + 0.5;
	float ao = 0.42 + 0.58 * smoothstep(0.0, 0.55, h);
	float heat = 1.24 - 2.05 * pow(a, 0.80) + own.z * 0.22 + (0.40 - h) * 0.42 + (fine - 0.5) * 0.34 + 0.50 * lit - 0.16 * (1.0 - z);
	float moon = smoothstep(-0.30, 0.30, own.w + (h - 0.5) * 0.4);
	vec3 tint = mix(one, two, moon);
	vec3 k = mix(vec3(0.060, 0.044, 0.040), vec3(0.235, 0.190, 0.175), up * up) * ao + tint * lit * 0.55 * exp(-a * 2.6);
	k = mix(k, mix(vec3(0.40, 0.062, 0.004), vec3(0.40, 0.022, 0.012), moon) * (0.5 + 0.7 * up), smoothstep(0.06, 0.30, heat));
	k = mix(k, mix(vec3(1.05, 0.36, 0.012), vec3(1.05, 0.210, 0.020), moon) * (0.55 + 0.6 * up), smoothstep(0.26, 0.55, heat));
	k = mix(k, mix(vec3(1.35, 0.86, 0.080), vec3(1.40, 0.66, 0.070), moon) * (0.70 + 0.4 * up), smoothstep(0.52, 0.86, heat));
	k = mix(k, vec3(1.90, 1.62, 0.62), smoothstep(0.86, 1.30, heat));
	ALBEDO = k;
	float low = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y - floor_y;
	float eat = smoothstep(0.50, 1.0, a) * 1.05;
	ALPHA = smoothstep(0.0, 0.42, 1.0 - r / edge) * smoothstep(eat - 0.55, eat + 0.02, h * 0.55 + fine * 0.45) * (1.0 - smoothstep(0.74, 1.0, a)) * smoothstep(0.0, 3.0, low + (h - 0.5) * 2.0);
}
