shader_type spatial;
// Lưu ý: bộ vẽ Compatibility trộn màu ngay trên thang màu của ảnh (không quy về tuyến tính), các hệ số dưới đây tính theo thang đó.
// Mặt đất và vách đá: trộn ảnh chụp cỏ, đá, gạch lát theo độ dốc và khoảng cách tới sân.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grass : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D slab : source_color, filter_linear_mipmap, repeat_enable;
uniform float plaza = 21.0;
uniform bool nhe = false;    // đồ họa thấp: bỏ lớp vân phụ và độ lồi lõm
uniform float wet = 0.0;     // 0 khô, 1 ướt sũng dưới mưa lớn
uniform vec4 cols[4];         // cột lốc và tia sét soi bóng: x, z, bề rộng, độ sáng
uniform float flash = 0.0;   // chớp hắt lên mặt nước
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
varying vec3 wn;
#include "res://shaders/ve_tay.gdshaderinc"
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
// vòng gợn của từng giọt mưa trong một ô, trả về độ nghiêng
vec2 drop(vec2 p, float t) {
	vec2 id = floor(p), f = fract(p) - 0.5;
	float h = fract(sin(dot(id, vec2(127.1, 311.7))) * 43758.5);
	float k = fract(t + h);
	vec2 o = f - (vec2(fract(h * 71.0), fract(h * 39.0)) - 0.5) * 0.4;
	float r = length(o), x = (r - k * 0.42) * 26.0;
	return o / max(r, 0.01) * x * exp(-x * x) * (1.0 - k);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec2 g = wp.xz;
	float macro2 = texture(noise, g * 0.045).r;
	// cỏ và lối đất mòn
	vec3 c = meadow(noise, g);
	float bare = smoothstep(0.60, 0.70, texture(noise, g * 0.013 + 0.61).r) * 0.75;
	c = mix(c, vec3(0.33, 0.275, 0.195) * (0.88 + 0.24 * macro2), bare);
	float steep = 1.0 - smoothstep(0.62, 0.74, wn.y + (macro2 - 0.50) * 0.20);
	float side = step(abs(wn.x), abs(wn.z));
	vec2 sq = bend(noise, mix(wp.zy, wp.xy, side));
	if (steep > 0.0) c = mix(c, stone(noise, cells, mix(wp.zy, wp.xy, side), sq), steep);
	// quảng trường lát vòng đồng tâm và bốn con đường
	// sân tròn quanh linh mạch trên Tiên Sơn dùng chung hoa văn, chỉ dời tâm
	bool high = g.y < -100.0;
	float yard_r = high ? 8.9 : plaza;
	vec2 px2 = fwidth(g);
	// mỏm đá ngắm Tiên Sơn: nền đá tự nhiên nứt nẻ, đất rêu len trong khe
	float ledge = smoothstep(8.2, 6.2, distance(wp.xz, vec2(-1.0, -73.0)) + (macro2 - 0.5) * 5.0);
	if (ledge > 0.0) {
		vec2 lq = bend(noise, g);
		float crack = min(texture(cells, lq * 0.058).r, 0.4), fine = min(texture(cells, lq * 0.17 + 0.3).r, 0.4);
		vec3 ls = mix(vec3(0.25, 0.24, 0.235), vec3(0.50, 0.455, 0.395), smoothstep(0.3, 0.72, texture(noise, g * 0.12).r * 0.6 + texture(noise, g * 0.53).r * 0.4));
		ls *= 0.82 + 0.18 * smoothstep(0.0, 0.10, fine);
		ls = mix(mix(vec3(0.085, 0.075, 0.07), c * 0.75, smoothstep(0.45, 0.6, macro2)), ls, smoothstep(0.015, 0.075, crack));
		c = mix(c, ls, ledge);
	}
	if (high) g -= vec2(0.0, -122.0);
	float r = length(g), px = length(px2) * 0.7 + 0.0001;
	float road = min(abs(g.x), abs(g.y));
	float lane = (1.0 - smoothstep(3.0, 3.25, road + (macro2 - 0.5) * 0.5)) * (1.0 - smoothstep(69.0, 73.0, r)) * (high ? step(abs(g.x), 3.3) * step(g.y, 13.0) * step(-15.6, g.y) : step(r, 90.0));
	float yard = 1.0 - smoothstep(yard_r - 0.05, yard_r + 0.10, r);
	float pl = max(yard, lane) * (1.0 - steep) * (1.0 - ledge);
	float tone = 0.5, gap = 1.0;
	vec3 cs = vec3(0.0);
	if (pl > 0.0) {
		if (r < yard_r) {
			float w = 1.75, ri = floor(r / w), rf = fract(r / w), an = atan(g.y, g.x) / TAU + 0.5;
			float n = max(floor(TAU * (ri + 0.5) * w / 2.5), 6.0), sa = an * n + fract(ri * 0.37);
			tone = hash(vec2(ri + 3.0, mod(floor(sa), n)));
			gap = min(min(rf, 1.0 - rf) * w, min(fract(sa), 1.0 - fract(sa)) * TAU * r / n);
		} else {
			vec2 q = abs(g.x) < abs(g.y) ? g : g.yx;
			float row = floor(q.y / 1.25), sx = q.x / 2.0 + 0.5 * mod(row, 2.0);
			tone = hash(vec2(floor(sx) + 7.0, row));
			gap = min(min(fract(q.y / 1.25), 1.0 - fract(q.y / 1.25)) * 1.25, min(fract(sx), 1.0 - fract(sx)) * 2.0);
			gap = min(gap, abs(abs(q.x) - 2.55));
			if (abs(q.x) > 2.55) tone = 0.9;
		}
		float brush = texture(noise, g * 0.09).r;
		cs = mix(vec3(0.27, 0.28, 0.31), vec3(0.43, 0.405, 0.355), clamp(tone * 0.95 + (brush - 0.55) * 1.1, 0.0, 1.0));
		float line = 1.0 - smoothstep(0.018, 0.018 + max(px * 1.5, 0.045), gap);
		vec3 seam = mix(vec3(0.15, 0.15, 0.17), meadow(noise, g) * 0.72, smoothstep(0.48, 0.60, macro2));
		cs = mix(cs, cs * 1.05, smoothstep(0.14, 0.05, gap));
		cs = mix(cs, seam, line * mix(1.0, 0.35, smoothstep(0.05, 0.35, px)));
		if (r < yard_r) {
			// hai vành khắc hoa văn mây và thái cực ở tâm
			float an = atan(g.y, g.x);
			for (int i = 0; i < 2; i++) {
				float r0 = i == 0 ? 7.9 : 18.4, k = i == 0 ? 14.0 : 30.0, x = r - r0;
				if (abs(x) < 1.0) {
					float u = fract(an / TAU * k) - 0.5, m_ = TAU * r0 / k;
					vec2 q = vec2(u * m_, x);
					float cur = min(abs(length(q - vec2(0.35, -0.05)) - 0.42), abs(length(q + vec2(0.45, 0.10)) - 0.28));
					float ink = 1.0 - smoothstep(0.045, 0.045 + max(px * 1.3, 0.04), min(cur, abs(abs(x) - 0.80)));
					cs = mix(cs * vec3(0.86, 0.80, 0.72), vec3(0.74, 0.57, 0.30), ink * mix(0.9, 0.3, smoothstep(0.05, 0.3, px)));
				}
			}
			if (r < 5.6) {
				vec2 q = g / 4.9;
				float up = length(q - vec2(0.0, 0.5)), dn = length(q + vec2(0.0, 0.5));
				float yin = q.x > 0.0 ? 1.0 : 0.0;
				yin = up < 0.5 ? 1.0 : (dn < 0.5 ? 0.0 : yin);
				yin = up < 0.15 ? 0.0 : (dn < 0.15 ? 1.0 : yin);
				vec3 tj = mix(vec3(0.66, 0.63, 0.57), vec3(0.20, 0.24, 0.30), yin) * (0.86 + 0.28 * brush);
				cs = mix(cs, tj, 1.0 - smoothstep(0.985, 1.0, length(q)));
				cs = mix(cs, vec3(0.74, 0.57, 0.30), smoothstep(0.11, 0.07, abs(r - 5.1)));
			}
		}
		c = mix(c, cs, pl);
	}
	ALBEDO = c;
	NORMAL_MAP = vec3(0.5, 0.5, 1.0);
	NORMAL_MAP_DEPTH = 0.8;
	if (!nhe && steep > 0.0) {
		vec2 k = slope(cells, sq) * steep;
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(wn - mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), side) * k.x - vec3(0.0, k.y, 0.0)), 0.0)).xyz);
	}
	ROUGHNESS = mix(1.0, 0.82, pl);
	SPECULAR = 0.12 * pl;
	if (wet > 0.0) {
		float pool = smoothstep(0.54, 0.44, texture(grass, g * 0.047 + 0.3).g + (texture(slab, g * 0.22).g - 0.4) * 0.35) * (1.0 - steep);
		float soak = wet * mix(0.45, 1.0, pl) * (1.0 - steep * 0.5);
		vec3 cam = INV_VIEW_MATRIX[3].xyz;
		float far = distance(cam, wp);
		float calm = 1.0 / (1.0 + far * far * 0.006);   // ở xa thì gợn nhỏ hơn điểm ảnh, phải lặng dần để khỏi lấm tấm
		vec2 rp = calm * (drop(g * 1.7, TIME * 1.5) + drop(g * 2.6 + 5.3, TIME * 1.9 + 0.4)) * soak;
		ALBEDO = c * mix(1.0, mix(0.58, 0.34, pool), soak);
		ROUGHNESS = mix(ROUGHNESS, mix(0.34, 0.10, pool), soak);
		SPECULAR = mix(0.25, 0.75, soak);
		NORMAL_MAP_DEPTH *= mix(1.0, mix(0.75, 0.15, pool), soak);
		NORMAL_MAP.xy += rp * 0.35;
		// trời giông soi xuống mặt nước, nhìn càng xiên càng sáng
		vec3 up = normalize((VIEW_MATRIX * vec4(rp.x * 0.5, 1.0, rp.y * 0.5, 0.0)).xyz);
		float fr = pow(1.0 - clamp(dot(up, VIEW), 0.0, 1.0), 3.0);
		// bóng mây trôi trong vũng nước làm mặt sân lấp loáng
		float glint = smoothstep(0.45, 0.75, texture(dirt, g * 0.06 + rp * 0.10 + vec2(TIME * 0.03, 0.0)).g);
		float grain = mix(0.35 + 0.8 * texture(slab, g * 0.22).g, 0.55 + 0.9 * glint, pool);
		// bóng soi: tia nhìn bật khỏi mặt nước đi về phía sau, trúng cột nào thì vệt sáng cột đó kéo dài về phía mắt
		vec2 d = normalize(wp.xz - cam.xz);
		float wob = (texture(dirt, g * 0.21 + vec2(TIME * 0.05, -TIME * 0.04)).g - 0.45) * 2.6 + (rp.x + rp.y) * 2.0;
		vec3 refl = vec3(0.0);
		for (int i = 0; i < 4; i++) {
			vec2 q = cols[i].xy - wp.xz;
			float along = dot(q, d), off = q.x * d.y - q.y * d.x + wob * clamp(along * 0.10, 0.1, 1.0);
			refl += mix(vec3(0.45, 0.66, 0.82), vec3(0.66, 0.82, 1.0), float(i == 0)) * cols[i].w * exp(-off * off / (cols[i].z * cols[i].z)) * smoothstep(-0.5, 1.0, along) / (1.0 + along * 0.05);
		}
		EMISSION = (vec3(0.30, 0.37, 0.48) * fr * grain * mix(0.22, 1.15, pool) + vec3(0.55, 0.68, 1.0) * (0.05 + fr * 0.40) * flash * grain + refl * (0.25 + 0.75 * sqrt(fr)) * mix(0.42, 1.0, pool)) * soak;
	}
}
