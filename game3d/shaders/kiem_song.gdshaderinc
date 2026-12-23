// Đường bay của từng thanh trong sông kiếm. INSTANCE_CUSTOM: x thứ tự trong dòng (1 = kiếm vương, đi cuối), y góc, z độ xa tim dòng, w ngẫu nhiên.
uniform vec3 path[64];
uniform float land[25];        // độ cao mặt đất quanh chỗ cắm, lưới 5x5
uniform float land_r = 9.0;    // bán kính rừng kiếm
uniform float split = 0.85;    // từ đây dòng kiếm xòe thành nón
uniform float secs = 3.0;      // cả đường bay mất bao nhiêu giây
uniform float head = 0.0;      // đầu dòng đã đi tới đâu, 0..1 của cả đường, đi quá 1 khi đuôi còn chảy
uniform float tail = 0.42;     // dòng dài bao nhiêu phần của đường
uniform float born = 0.0;      // 0..1 kiếm rời đất bay lên kết thành vòng
uniform float spin = 0.0;
uniform vec3 wheel;            // tâm vòng kiếm
uniform vec3 wx; uniform vec3 wy;
uniform vec3 home;
uniform vec3 fwd;              // hướng đánh, kiếm chỉ mọc phía trước và hai bên
uniform float size = 2.7;
const float LONG = 0.92;       // chiều dài từ chắn kiếm tới mũi

vec3 way(float s) {
	float f = clamp(s, 0.0, 1.0) * 62.999;
	int i = int(f);
	return mix(path[i], path[i + 1], fract(f));
}

float soil(vec2 p) {
	vec2 g = clamp(p / land_r * 2.0 + 2.0, 0.0, 3.999);
	ivec2 i = ivec2(g); vec2 f = fract(g);
	return mix(mix(land[i.x * 5 + i.y], land[i.x * 5 + i.y + 1], f.y), mix(land[i.x * 5 + i.y + 5], land[i.x * 5 + i.y + 6], f.y), f.x);
}

// trả về vị trí tim, hướng mũi kiếm, độ lớn, đang chảy hay chưa, đã cắm hay chưa
void fly(vec4 c, vec3 eye, out vec3 at, out vec3 dir, out float big, out float flow, out float stay) {
	float king = step(0.9985, c.x);
	float s = head - c.x * tail;
	float ring = floor(c.w * 3.999);
	float wa = c.y * TAU + spin * (mod(ring, 2.0) * 2.0 - 1.0) * (1.1 - ring * 0.17);
	vec3 out_ = wx * cos(wa) + wy * sin(wa);
	vec3 w = wheel + mix(out_ * (2.7 + ring * 1.45), vec3(0.0, size * 1.1, 0.0), king);
	// mọc lên từ mặt đất phía trước người ra chiêu
	float k = smoothstep(c.x * 0.45, c.x * 0.45 + 0.55, born);
	float turn = (c.y - 0.5) * 3.9;
	vec3 low = home + (fwd * cos(turn) + wx * sin(turn)) * (4.5 + 11.0 * c.z) - vec3(0.0, 1.5, 0.0);
	vec3 p0 = mix(low, w, k * k * (3.0 - 2.0 * k)) + vec3(0.0, sin(k * PI) * 2.0, 0.0);
	vec3 d0 = normalize(mix(vec3(0.0, 1.0, 0.0), mix(out_, vec3(0.0, -1.0, 0.0), king), smoothstep(0.55, 1.0, k)) + wx * king * sin(k * PI) + vec3(0.0, 0.0001, 0.0));
	vec3 a = way(s - 0.006), b = way(s + 0.006);
	vec3 d1 = normalize(b - a + vec3(0.0001));
	vec3 r = normalize(cross(d1, vec3(0.02, 1.0, 0.03))), u = cross(r, d1);
	float x = c.y * TAU + s * 34.0 * (0.6 + 0.4 * c.w);
	float wide = (0.35 + 2.5 * sqrt(c.z)) * mix(0.55, 1.0, smoothstep(0.0, 0.22, head - s)) * (1.0 - king);
	vec3 off = (r * cos(x) + u * sin(x) * 0.62) * wide;
	vec3 p1 = way(s) + off;
	flow = smoothstep(0.0, 0.05, s);
	float q = clamp((s - split) / (1.0 - split), 0.0, 1.0);
	stay = step(1.0, s);
	// thanh nào cũng có cỡ riêng; kiếm vương thu nhỏ lúc bơi trong dòng rồi lớn vọt khi giáng xuống
	big = size * mix(0.62 + 0.75 * c.w * c.w + 0.25 * fract(c.y * 91.0), mix(mix(2.2, 1.2, flow), 5.4, smoothstep(0.0, 0.5, q)), king);
	// xòe nón: mỗi thanh một chỗ cắm, tâm trước rìa sau, mũi chúc ra ngoài
	float la = fract(c.y * 7.31 + c.w * 3.7) * TAU;
	vec2 spot = vec2(cos(la), sin(la)) * (0.9 + (land_r - 0.9) * sqrt(mix(c.x, c.z, 0.40))) * (1.0 - king);
	vec3 apex = way(split);
	vec3 tip = vec3(spot.x, soil(spot), spot.y);
	float since = max(s - 1.0, 0.0) * secs;
	vec3 lean = (vec3(c.z, 0.5, fract(c.w * 17.0)) - 0.5) * 0.34 * (1.0 - king);
	vec3 d2 = normalize(normalize(tip - apex) + lean + wx * sin(since * 55.0) * exp(-since * 8.0) * 0.07 * stay);
	vec3 p2 = mix(apex + off * 0.6, tip - d2 * LONG * big * (0.66 + 0.14 * c.z), q);
	float open = smoothstep(0.0, 0.30, q);
	at = mix(mix(p0, p1, flow), p2, open);
	dir = normalize(mix(mix(d0, d1, flow), d2, open) + vec3(0.00001));
	big *= smoothstep(0.0, 0.25, k);
	// lúc mọc và kết vầng thì không thanh nào được chắn ngay trước mắt
	big *= mix(smoothstep(5.0, 9.0, distance(at, eye)), 1.0, flow);
}
