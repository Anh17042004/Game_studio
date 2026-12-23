shader_type spatial;
// Mặt đất nung chảy rồi đông thành thủy tinh: trong, bóng, soi trời sao và soi cột sáng; mép còn đỏ rồi nguội.
render_mode blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D dep : hint_depth_texture, filter_nearest;
uniform int steps = 28;                 // máy yếu thì bỏ dò tia
uniform vec3 land = vec3(0.26, 0.32, 0.55);
instance uniform float now = 0.0;       // giây từ lúc cột sáng chạm đất
instance uniform float hold = 10.0;     // tồn tại bao lâu
instance uniform float beam = 0.0;      // cột sáng còn cháy
instance uniform float girth = 5.0;     // bán kính cột sáng
instance uniform float night = 0.0;     // trời còn đầy sao
varying vec3 wp;
varying flat vec3 mid;
varying flat float wide;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mid = MODEL_MATRIX[3].xyz; }
float h3(vec3 p) { return fract(sin(dot(p, vec3(12.98, 78.23, 37.71))) * 43758.5); }
vec3 night_sky(vec3 w) {
	vec3 q = w * 60.0, id = floor(q);
	float s = step(0.955, h3(id)) * smoothstep(0.46, 0.0, length(fract(q) - 0.5));
	float band = dot(w, normalize(vec3(0.62, 0.62, 0.48)));
	float n = texture(noise, w.xz / (abs(w.y) + 0.35) * 0.35).r;
	float milk = exp(-band * band * 14.0) * smoothstep(0.25, 0.75, n);
	return vec3(0.015, 0.025, 0.075) + vec3(0.30, 0.30, 0.70) * milk + vec3(0.8, 0.9, 1.0) * s;
}
vec2 h2(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5); }
// mảnh nứt: xy là hạt giống của mảnh, z là khoảng cách tới đường nứt gần nhất
vec3 plates(vec2 x) {
	vec2 n = floor(x), f = fract(x), mg = vec2(0.0), mr = vec2(0.0);
	float md = 8.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 g = vec2(float(i), float(j)), r = g + h2(n + g) - f;
		float d = dot(r, r);
		if (d < md) { md = d; mr = r; mg = g; }
	}
	md = 8.0;
	for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) {
		vec2 g = mg + vec2(float(i), float(j)), r = g + h2(n + g) - f, e = r - mr;
		if (dot(e, e) > 0.0001) md = min(md, dot(0.5 * (mr + r), normalize(e)));
	}
	return vec3(h2(n + mg + 7.0), md);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	vec2 dir = p / max(r, 0.001);
	// mép loang tròn trịa như thủy tinh chảy ra rồi đông
	float lobe = textureLod(noise, dir * 0.13 + 0.31, 2.0).r * 0.65 + textureLod(noise, dir * 0.34 + 0.77, 1.0).r * 0.35;
	float edge = (0.70 + 0.55 * (lobe - 0.35)) * mix(0.60, 1.0, 1.0 - exp(-now * 5.0));
	edge = min(edge, 0.98);
	float in_ = smoothstep(edge, edge - 0.018, r);
	if (in_ < 0.01) discard;
	float lip = smoothstep(edge - 0.075, edge - 0.02, r);
	// đông lại thì nứt thành từng mảnh lớn, mỗi mảnh nghiêng một chút nên soi một góc khác
	float set_ = smoothstep(0.5, 2.0, now - (1.0 - r / edge) * 0.8);
	vec2 warp = (vec2(texture(noise, wp.xz * 0.05).r, texture(noise, wp.xz * 0.05 + 0.5).r) - 0.5) * 0.12;
	vec3 pl = plates((wp.xz - mid.xz) * 0.36 + warp + mid.xz);
	float px = length(fwidth(wp.xz)) * 0.42;
	float crack = smoothstep(0.007 + px, 0.0, pl.z) * set_, bevel = smoothstep(0.11, 0.0, pl.z) * set_;
	vec2 g = vec2(textureLod(noise, wp.xz * 0.05 + vec2(0.03, 0.0), 3.0).r - textureLod(noise, wp.xz * 0.05 - vec2(0.03, 0.0), 3.0).r, textureLod(noise, wp.xz * 0.05 + vec2(0.0, 0.03), 3.0).r - textureLod(noise, wp.xz * 0.05 - vec2(0.0, 0.03), 3.0).r);
	vec2 tilt = (pl.xy - 0.5) * 0.13 * set_ - g * 0.35 + dir * lip * 0.9;
	vec3 nw = normalize(vec3(tilt.x, 1.0, tilt.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	vec3 look = normalize(wp - CAMERA_POSITION_WORLD), rf = reflect(look, nw);
	float fres = 0.16 + 0.84 * pow(1.0 - clamp(dot(-look, nw), 0.0, 1.0), 2.4);
	// dò tia phản chiếu trong khung hình: cổng, cột đèn, cây, núi và người đều soi bóng
	vec3 vr = normalize((VIEW_MATRIX * vec4(rf, 0.0)).xyz), at = VERTEX;
	float step_ = 0.30, seen = 0.0;
	vec3 day = mix(vec3(0.66, 0.70, 0.74), vec3(0.26, 0.40, 0.58), smoothstep(0.05, 0.85, rf.y)), mirror = day;
	for (int i = 0; i < steps; i++) {
		at += vr * step_;
		step_ *= 1.20;
		vec4 cp = PROJECTION_MATRIX * vec4(at, 1.0);
		vec2 su = cp.xy / cp.w * 0.5 + 0.5;
		if (cp.w < 0.1 || su.x < 0.0 || su.x > 1.0 || su.y < 0.0 || su.y > 1.0) break;
		vec4 q = INV_PROJECTION_MATRIX * vec4(vec3(su, textureLod(dep, su, 0.0).r) * 2.0 - 1.0, 1.0);
		float z = q.z / q.w, gap = z - at.z;
		if (gap > 0.0 && gap < max(step_ * 5.0, 5.0)) {
			vec2 b = smoothstep(vec2(0.0), vec2(0.10), su) * smoothstep(vec2(1.0), vec2(0.90), su);
			seen = b.x * b.y;
			mirror = mix(day, textureLod(scr, su, 2.6).rgb, seen);
			break;
		}
	}
	vec3 under = textureLod(scr, SCREEN_UV + nw.xz * 0.06, 1.0).rgb * vec3(0.12, 0.26, 0.33);
	// cột sáng soi xuống mặt gương
	vec2 ro = wp.xz - mid.xz, rd = normalize(rf.xz + vec2(0.0001));
	float d = abs(ro.x * rd.y - ro.y * rd.x), ahead = smoothstep(-0.2, 1.0, dot(-ro, rd));
	float col = smoothstep(girth, girth * 0.25, d) * ahead * beam;
	float hot = clamp(exp(-now * 0.55) * 1.1 + beam * 0.4, 0.0, 1.0);
	vec3 lava = mix(vec3(0.55, 0.05, 0.01), vec3(1.5, 0.75, 0.25), hot) * hot * (lip * 1.0 + smoothstep(0.05, 0.0, pl.z) * smoothstep(0.35, 0.95, r / edge) * 0.8);
	vec3 rainbow = 0.5 + 0.5 * cos(TAU * (pl.x + dot(-look, nw) * 1.6 + vec3(0.0, 0.33, 0.67)));       // ánh ngũ sắc ở cạnh mảnh
	vec3 light = mix(vec3(1.0), land, night);
	float gone = 1.0 - smoothstep(hold - 1.4, hold, now);
	ALBEDO = vec3(0.012, 0.028, 0.038);
	ROUGHNESS = 0.07;
	SPECULAR = 0.5 * (1.0 - night);
	EMISSION = under * (1.0 - fres) * light + mirror * fres * light * mix(1.0, seen, night) + night_sky(vec3(rf.x, abs(rf.y), rf.z)) * night * (1.0 - seen) * (0.35 + 0.65 * fres) + vec3(0.30, 0.62, 1.3) * col * (0.20 + 0.7 * fres) + lava + (vec3(0.42, 0.62, 0.68) * crack * 0.80 + rainbow * bevel * 0.10 + vec3(0.30, 0.50, 0.58) * lip * 0.30) * light;
	ALPHA = in_ * 0.96 * gone;
}
