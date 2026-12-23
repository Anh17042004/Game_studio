shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled, depth_draw_always, fog_disabled;
#include "kiem_song.gdshaderinc"
#include "thep.gdshaderinc"
uniform float fade = 1.0;
uniform float ping = 0.0;      // kiếm khí bừng sáng lúc kết liễu
varying vec3 lp;
varying flat float kind;
varying flat float qi;          // kiếm khí bọc thân lúc đang bay
varying flat vec3 ax;
varying flat vec3 ay;
void vertex() {
	vec3 at, dir; float big, flow, stay;
	fly(INSTANCE_CUSTOM, CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz, at, dir, big, flow, stay);
	vec3 r = normalize(cross(dir, vec3(0.31, 0.12, 0.94))), u = cross(r, dir);
	float roll = INSTANCE_CUSTOM.w * 30.0 + TIME * 5.0 * flow * (1.0 - stay) * step(INSTANCE_CUSTOM.x, 0.9985);
	vec3 x = r * cos(roll) + u * sin(roll), z = cross(x, dir);
	mat3 m = mat3(x, dir, z);
	lp = VERTEX;
	ax = x; ay = dir;
	qi = (0.35 + 0.65 * flow) * (1.0 - stay);
	kind = INSTANCE_CUSTOM.x > 0.9985 ? 0.5 : fract(INSTANCE_CUSTOM.w * 13.7);
	float fat = INSTANCE_CUSTOM.x > 0.9985 ? 2.3 : 1.45 + 0.65 * fract(INSTANCE_CUSTOM.y * 37.0);
	VERTEX = at + m * (VERTEX * vec3(fat, 1.0, fat) * big);
	NORMAL = normalize(m * (NORMAL / vec3(fat, 1.0, fat)));
}
// một hàng chữ khắc: mỗi ô vài nét ngang dọc ngẫu nhiên
float glyph(vec2 p) {
	float id = floor(p.y), y = fract(p.y);
	vec3 h = fract(sin(id * vec3(12.98, 78.23, 37.71)) * 43758.5);
	float in_ = step(0.10, y) * step(y, 0.86);
	float v = step(abs(p.x - (h.x - 0.5) * 0.9), 0.15);
	v = max(v, step(abs(y - 0.22 - 0.1 * h.y), 0.055) * step(abs(p.x), 0.8));
	v = max(v, step(abs(y - 0.50), 0.05) * step(abs(p.x - 0.2 * (h.z - 0.5)), 0.35 + 0.45 * h.z));
	v = max(v, step(abs(y - 0.76), 0.055) * step(abs(p.x), 0.3 + 0.5 * h.x) * step(0.3, h.y));
	return v * in_;
}
void fragment() {
	float blade = smoothstep(0.62, 0.75, COLOR.r) * step(COLOR.r, COLOR.b);
	float metal = step(0.5, COLOR.r) * (1.0 - blade);
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float near = 1.0 - smoothstep(0.004, 0.014, fwidth(lp.y));   // nét nhỏ nhòa dần khi ở xa, để không lấm tấm
	vec3 c;
	if (blade > 0.5) {
		c = steel(lp, n, v, ax, ay, kind, near);
		// kiếm văn khắc trong rãnh: bình thường chỉ ánh mờ, sáng bừng lúc kết liễu
		float mid = smoothstep(0.0042, 0.0034, abs(lp.x)) * smoothstep(0.78, 0.70, lp.y);
		float rune = mid * mix(0.30, glyph(vec2(lp.x / 0.0034, lp.y * 26.0 + kind * 9.0)), near);
		c += vec3(0.16, 0.52, 0.95) * rune * (0.20 + 1.5 * ping) + vec3(0.10, 0.26, 0.50) * ping;
	} else if (metal > 0.5) {
		c = bronze(lp, n, v, ax, ay, kind, kind < 0.55 ? vec3(0.95, 0.62, 0.26) : (kind < 0.8 ? vec3(0.74, 0.78, 0.84) : vec3(0.46, 0.50, 0.38)));
	} else {
		c = cord(lp, n, kind, near);
	}
	c *= mix(1.55, 1.0, near);
	c += blade * vec3(0.035, 0.120, 0.250) * qi;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = vec3(0.0);
	SPECULAR = 0.0;
	ROUGHNESS = 1.0;
	ALPHA = 1.0;                 // vẽ sau màn giông để kiếm không bị chìm tối
	EMISSION = c + vec3(0.20, 0.46, 0.80) * f * (0.16 + 0.35 * qi + 0.5 * ping);
	if (fade < 0.99 && fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.9898, 78.233))) * 43758.5) > fade) discard;
}
