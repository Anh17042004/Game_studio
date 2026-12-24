shader_type spatial;
// Thân rồng uốn theo đường bay: 32 điểm tâm và 32 hướng ngang do máy tính sẵn mỗi khung.
// Khối gốc: VERTEX = (cos, sin, dọc thân 0..1). COLOR.r = 1 là bờm lưng, g = nấc cao, b = dải.
render_mode cull_disabled, blend_mix, depth_draw_always, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform vec3 path[32];
uniform vec3 side[32];
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 1.0;
uniform vec4 dye = vec4(1.0, 0.72, 0.28, 0.0);      // nhuộm màu khác cho giao long, a là độ phủ
uniform float power = 0.0;
uniform float girth = 2.2;
uniform float cut = 0.0;
uniform float day = 0.0;
uniform vec3 moon = vec3(0.0, 0.78, 0.62);
const float PLATE = 80.0;
varying float along;
varying vec2 ring;
varying vec3 kindv;
varying vec3 tang;
vec3 cat(vec3 a, vec3 b, vec3 c, vec3 d, float t) {
	return 0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t);
}
float thick(float v) { return girth * mix(smoothstep(-0.12, 0.13, v), 1.0, 0.45 * day) * (0.86 + 0.30 * sin(clamp(v * 1.5, 0.0, 1.0) * 3.14)) * pow(1.0 - v, 0.55); }
float c0(vec3 c) { return max(c.r, max(c.g, c.b)); }
vec3 dyed(vec3 c) { float l = dot(c, vec3(0.30, 0.52, 0.18)); return mix(c, dye.rgb * l * 2.1 + dye.rgb * vec3(1.0, 0.92, 0.70) * l * l * 0.9, dye.a); }
void vertex() {
	float v = clamp(VERTEX.z, 0.0, 0.999);
	float f = v * 31.0;
	int i = int(floor(f));
	float t = f - float(i);
	int a = max(i - 1, 0), c = min(i + 1, 31), d = min(i + 2, 31);
	vec3 p = cat(path[a], path[i], path[c], path[d], t);
	vec3 q = cat(path[a], path[i], path[c], path[d], t + 0.05);
	vec3 T = normalize(p - q + vec3(0.0, 0.00001, 0.0));
	vec3 S = normalize(mix(side[i], side[c], t));
	S = normalize(S - T * dot(S, T));
	vec3 U = cross(S, T);
	float r = thick(v);
	along = v; ring = VERTEX.xy; kindv = COLOR.rgb;
	if (COLOR.r > 0.5) {
		float lane = COLOR.b * 2.0 - 1.0, y = COLOR.g;
		float tuft = 0.75 + 0.45 * sin(v * 190.0 + lane * 4.0) * sin(v * 83.0);
		float tall = (r * 0.95 + 0.35) * tuft * (1.0 + 2.2 * smoothstep(0.90, 0.985, v)) * (1.0 - 0.25 * abs(lane));
		float wave = sin(TIME * 8.0 - v * 120.0 + lane * 1.5) * 0.35 + sin(TIME * 13.0 - v * 210.0) * 0.15;
		vec3 o = normalize(U + S * lane * 0.42);
		VERTEX = p + o * r * 0.90 + (o * (y - 0.35 * y * y) + S * wave * y * y - T * y * y * 1.25) * tall;
		NORMAL = normalize(o * 0.8 + S * (lane * 0.6 + 0.2) - T * 0.2);
	} else {
		vec3 o = S * VERTEX.x + U * VERTEX.y;
		// lưng hơi gồ, bụng bè
		float shape = 1.0 + 0.10 * smoothstep(0.6, 1.0, VERTEX.y) - 0.10 * smoothstep(-0.5, -1.0, VERTEX.y);
		shape += 0.060 * (fract(v * PLATE) - 0.3) * smoothstep(-0.15, -0.45, VERTEX.y);   // phiến bụng chìa bậc
		VERTEX = p + o * r * shape;
		NORMAL = o;
	}
	tang = (VIEW_MATRIX * vec4(T, 0.0)).xyz;
}
// Vảy xếp lớp: hàng phía đầu đè lên hàng sau. Trả về (độ sâu trong vảy 0..1, số ngẫu nhiên, lệch ngang).
vec3 scale_at(vec2 g) {
	float row = floor(g.y);
	for (int k = -1; k < 2; k++) {
		float r = row + float(k);
		float x = g.x + 0.5 * mod(r, 2.0);
		vec2 q = vec2((fract(x) - 0.5) / 0.62, (g.y - r) / 1.35);
		float d = length(q);
		if (q.y >= 0.0 && d < 1.0) return vec3(d, fract(sin(floor(x) * 12.9 + r * 78.2) * 437.5), q.x);
	}
	return vec3(1.0, 0.5, 0.0);
}
void fragment() {
	float n = texture(noise, vec2(along * 22.0, ring.x * 0.4)).r;
	if (n * 0.9 + 0.05 > fade) discard;
	if (length(VERTEX) < cut * (0.55 + 0.9 * n)) discard;
	vec3 nn = FRONT_FACING ? normalize(NORMAL) : -normalize(NORMAL);
	vec3 aura = vec3(0.16, 0.78, 0.66);
	// tối ở mặt dưới, viền ngọc ngược sáng dọc lưng, ánh bóng lấp lánh từng vảy
	vec3 wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz, wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(nn, VIEW), 0.0, 1.0);
	float back = pow(1.0 - ndv, 2.6) * smoothstep(-0.25, 0.75, dot(wn, moon));
	vec3 shine = vec3(0.70, 1.0, 0.90) * (pow(max(dot(reflect(-wv, wn), moon), 0.0), 26.0) * 0.55 + pow(max(dot(reflect(-wv, wn), normalize(vec3(0.5, 0.75, 0.45))), 0.0), 40.0) * 0.30);
	vec3 rimc = vec3(0.30, 0.95, 0.78) * back;
	float melt = smoothstep(0.12, 0.0, fade - n * 0.9) * 1.6 * step(fade, 0.995);
	if (kindv.r > 0.5) {
		float y = kindv.g;
		float s1 = texture(noise, vec2(along * 95.0 + kindv.b * 3.1 + y * 0.10, y * 0.22)).r;
		float s2 = texture(noise, vec2(along * 260.0 - kindv.b * 5.7, y * 0.12 + 0.5)).r;
		float hair = s1 * 0.55 + s2 * 0.45;
		if (hair < 0.32 + y * 0.30) discard;
		vec3 c = mix(vec3(0.012, 0.085, 0.085), vec3(0.070, 0.300, 0.260), smoothstep(0.1, 0.8, y));
		c = mix(c, vec3(0.50, 0.44, 0.22), smoothstep(0.55, 1.0, y) * smoothstep(0.45, 0.62, s1));
		ALBEDO = (c * (0.55 + 0.9 * hair) * mix(0.5, 1.1, up)) * (1.0 + 1.5 * day * smoothstep(0.75, 0.15, max(c0(c * (0.55 + 0.9 * hair) * mix(0.5, 1.1, up)), 0.0)));
		ROUGHNESS = 0.8; SPECULAR = 0.2;
		NORMAL = nn;
		EMISSION = dyed(c * 0.14 + rimc * 0.55 * y + aura * (y * y * (0.02 + 0.14 * power) + melt));
		ALBEDO = dyed(ALBEDO);
		ALPHA = 1.0;
	} else {
		float a = atan(ring.y, ring.x) / TAU + 0.5;
		float foot = length(fwidth(vec2(a * 30.0, along * 235.0)));
		vec3 sc = scale_at(vec2(a * 30.0 + 0.8 * sin(a * TAU * 3.0 + along * 31.0), along * 235.0 + 1.3 * sin(along * 47.0) + 0.5 * sin(a * TAU * 2.0 + along * 90.0)));
		float d = sc.x, near = 1.0 - smoothstep(0.35, 1.0, foot);
		float seg = fract(along * PLATE);
		float belly = smoothstep(-0.02, 0.02, -ring.y - 0.52 + 0.20 * seg);
		float edge = smoothstep(0.78, 0.92, d) * smoothstep(1.0, 0.96, d) * near;
		float gap = smoothstep(0.955, 1.0, d) * near;
		float big = texture(noise, vec2(along * 34.0, a * 1.3)).r;                 // mảng màu lớn, chỗ già chỗ non
		vec3 s = mix(vec3(0.014, 0.110, 0.115), vec3(0.070, 0.335, 0.320), clamp(d * 0.9 + (big - 0.5) * 1.3, 0.0, 1.0));
		s *= 0.60 + 0.55 * sc.y + 0.5 * (big - 0.5);
		s = mix(s, vec3(0.38, 0.34, 0.15), smoothstep(0.70, 0.78, sc.y + (big - 0.5) * 0.5) * 0.55);   // vảy dát vàng xen kẽ
		s = mix(s, vec3(0.018, 0.105, 0.110), smoothstep(0.55, 1.0, ring.y) * 0.6);   // sống lưng sẫm
		s = mix(s, vec3(0.66, 0.54, 0.26), edge * (0.35 + 0.6 * big));
		s *= 1.0 - 0.80 * gap;
		// bụng: phiến ngang xếp lớp
		float vein = texture(noise, vec2(along * 420.0, ring.x * 0.7)).r;
		vec3 b = mix(vec3(0.085, 0.105, 0.065), vec3(0.38, 0.35, 0.21), smoothstep(0.0, 0.85, seg)) * (0.55 + 0.5 * big + 0.5 * vein);
		b = mix(b, vec3(0.10, 0.26, 0.21), smoothstep(0.50, 0.68, vein) * 0.45);
		b = mix(b, vec3(0.66, 0.60, 0.38), smoothstep(0.88, 0.96, seg) * 0.7);
		s = mix(s, b, belly);
		// vảy có gờ thật: nghiêng pháp tuyến theo độ dốc của vảy
		vec3 across = normalize(cross(nn, tang));
		vec3 tilt = tang * mix((0.55 - d) * 0.60, (vein - 0.5) * 0.5 - 0.15, belly) + across * (sc.z * 0.45 + (sc.y - 0.5) * 0.40) * (1.0 - belly);
		nn = normalize(nn + tilt * mix(0.25, 1.0, near));
		NORMAL = nn;
		float f = pow(1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), 3.5);
		wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz;
		shine = vec3(0.62, 1.0, 0.88) * (pow(max(dot(reflect(-wv, wn), moon), 0.0), 22.0) * 0.60 + pow(max(dot(reflect(-wv, wn), normalize(vec3(0.5, 0.75, 0.45))), 0.0), 34.0) * 0.32) * (0.4 + 0.9 * sc.y);
		s *= mix(0.38, 1.12, up);
		ALBEDO = (s) * (1.0 + 1.5 * day * smoothstep(0.75, 0.15, max(c0(s), 0.0)));
		METALLIC = 0.08;
		ROUGHNESS = clamp(0.50 + 0.45 * (big - 0.5) - 0.12 * edge, 0.35, 0.95);
		SPECULAR = 0.35;
		// linh lực chạy trong kẽ vảy từ đuôi lên đầu
		float run = pow(0.5 + 0.5 * sin(along * 60.0 + TIME * 11.0 + big * 3.0), 5.0);
		EMISSION = dyed(s * 0.14 + rimc * 0.60 + shine * (1.0 - 0.6 * belly) + aura * (f * (0.10 + 0.20 * power) + (gap + edge * 0.35) * run * (0.05 + 0.8 * power) * (1.0 - belly) + melt));
		ALBEDO = dyed(ALBEDO);
		ALPHA = 1.0;
	}
}
