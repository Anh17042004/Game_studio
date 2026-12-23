// Chất liệu kiếm: thép rèn, đồng cũ, chuôi quấn dây. Kim loại chỉ thật khi soi được cảnh có sáng có tối, nên ở đây dựng một "bầu trời" nhỏ để phản chiếu.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

// cảnh soi trên kim loại: đất tối, dãy núi, dải chân trời sáng gắt, mây loang
vec3 scene_at(vec3 d, float soft) {
	float a = atan(d.x, d.z) / TAU;
	float ridge = 0.04 + 0.22 * textureLod(noise, vec2(a * 2.0, 0.37), 2.0).r;
	float cloud = textureLod(noise, vec2(a * 2.0 + 0.2, d.y * 0.55), 1.0).r;
	vec3 sky = mix(vec3(0.88, 0.94, 1.02), vec3(0.26, 0.31, 0.40), smoothstep(ridge, ridge + 0.50, d.y)) + vec3(0.42, 0.47, 0.55) * smoothstep(0.50, 0.80, cloud) * smoothstep(0.25, 0.6, d.y);
	vec3 soil = mix(vec3(0.115, 0.130, 0.165), vec3(0.235, 0.250, 0.285), smoothstep(-0.9, 0.05, d.y));
	return mix(soil, sky, smoothstep(ridge - 0.05 - soft, ridge + 0.05 + soft * 0.5, d.y));
}
float sun_at(vec3 d, float k) { return pow(clamp(dot(d, normalize(vec3(-0.35, 0.65, 0.68))), 0.0, 1.0), k); }

// nửa bề rộng lưỡi tại độ cao y (khớp với khối trong _river_mesh)
float half_at(float y) {
	return mix(mix(0.0175, 0.0148, clamp((y - 0.098) / 0.662, 0.0, 1.0)), mix(0.0105, 0.0008, clamp((y - 0.86) / 0.06, 0.0, 1.0)), smoothstep(0.76, 0.87, y));
}

// p: tọa độ trên thanh kiếm; n: pháp tuyến; v: hướng về mắt; ax, ay: trục ngang và trục dọc kiếm (đều theo thế giới)
vec3 steel(vec3 p, vec3 n, vec3 v, vec3 ax, vec3 ay, float id, float near) {
	float x = p.x / half_at(p.y), e = abs(x), sx = sign(x);
	float grain = texture(noise, vec2(p.x * 9.0 + id, p.y * 0.55)).r - 0.5;           // vết mài chạy dọc
	float wave = texture(noise, vec2(id * 3.7, p.y * 0.42 + id)).r - 0.5;              // mặt thép không bao giờ phẳng tuyệt đối
	float line = 0.76 + 0.14 * (texture(noise, vec2(p.y * 2.2 + id, id * 5.0)).r - 0.5); // ranh nước tôi lượn sóng
	float edge = smoothstep(line, line + 0.05, e);
	float groove = smoothstep(0.30, 0.22, e) * smoothstep(0.80, 0.70, p.y);
	vec3 m = normalize(n + ax * (x * 0.42 * (1.0 - 2.4 * groove) + sx * edge * 0.55 + grain * 0.22) + ay * (wave * 0.42 + grain * 0.08));
	vec3 r = reflect(-v, m);
	// vân thép gấp: các lớp sáng tối uốn lượn
	float warp = texture(noise, vec2(p.x * 6.0 + id * 2.0, p.y * 0.9)).r;
	float fold = 0.5 + 0.5 * sin((p.x * 420.0 + warp * 26.0 + p.y * 9.0));
	float body = mix(0.80, mix(0.62, 0.98, fold), near);
	vec3 c = scene_at(r, 0.10 + 0.25 * (1.0 - near)) * mix(body, 1.12, edge) * vec3(0.90, 0.95, 1.0);
	c += vec3(1.0, 0.97, 0.90) * (sun_at(r, 90.0) * 1.6 + sun_at(r, 10.0) * 0.14);
	c = mix(c, c * 0.40, groove * 0.8);
	c += vec3(0.10, 0.12, 0.15) * smoothstep(0.05, 0.0, abs(e - line)) * near;          // sương trắng quanh ranh tôi
	c += vec3(0.55, 0.60, 0.68) * smoothstep(0.93, 1.0, e) * 0.45;                       // mép bén bắt sáng
	return c;
}

vec3 bronze(vec3 p, vec3 n, vec3 v, vec3 ax, vec3 ay, float id, vec3 tint) {
	float dent = texture(noise, p.xy * 7.0 + id).r - 0.5, d2 = texture(noise, p.yx * 11.0 + id * 3.0).r - 0.5;
	vec3 m = normalize(n + ax * (dent * 0.7 + p.x * 9.0) + ay * d2 * 0.8);
	vec3 r = reflect(-v, m);
	float old = smoothstep(0.50, 0.80, texture(noise, p.xy * 5.0 + id * 1.7 + p.z * 9.0).r);   // chỗ xỉn
	float shade = mix(0.55, 1.0, smoothstep(0.009, 0.020, abs(p.x)));                          // khuất sát chuôi
	vec3 c = tint * (scene_at(r, 0.25) * 1.05 + 0.14) + vec3(1.0, 0.85, 0.60) * sun_at(r, 40.0) * 0.8;
	return mix(c, c * vec3(0.42, 0.44, 0.40), old * 0.6) * shade;
}

vec3 cord(vec3 p, vec3 n, float id, float near) {
	float side = p.x / 0.0100 * sign(p.z + 0.00001);
	float a = fract(p.y * 62.0 + side * 0.55), b = fract(p.y * 62.0 - side * 0.55);
	float knot = max(1.0 - abs(a * 2.0 - 1.0), (1.0 - abs(b * 2.0 - 1.0)) * 0.9);
	vec3 dye = id < 0.55 ? vec3(0.085, 0.100, 0.150) : (id < 0.8 ? vec3(0.095, 0.090, 0.088) : vec3(0.135, 0.062, 0.055));
	float lit = 0.35 + 0.9 * clamp(dot(n, normalize(vec3(-0.35, 0.65, 0.68))), 0.0, 1.0) + 0.25 * clamp(n.y, 0.0, 1.0);
	return dye * lit * mix(0.8, 0.30 + 1.15 * knot, near) * 1.25;
}
