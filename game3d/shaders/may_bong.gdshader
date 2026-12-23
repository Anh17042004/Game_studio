shader_type spatial;
// Từng cụm mây khối nướng sẵn (tools/nan_may.js), quay về camera và được chiếu từ sáu hướng, hai nửa biển mây rẽ ra khi bị chém.
// INSTANCE_CUSTOM = (hạt giống, độ xa 0..1, cỡ, khoảng cách có dấu tới đường chém)
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D may_a : filter_linear_mipmap, repeat_disable;      // sáng từ phải, trên, sau; độ đặc
uniform sampler2D may_b : filter_linear_mipmap, repeat_disable;      // sáng từ trái, dưới, trước
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float open = 0.0;
uniform float fade = 0.0;
uniform float glow = 0.0;
uniform float slit = 0.0;
uniform float big = 1.0;       // trần mây phóng to mấy lần
uniform float puff = 1.0;      // cụm mây phóng to mấy lần
uniform vec3 door = vec3(0.0, 120.0, -230.0);      // lòng cổng trời
uniform vec3 gold : source_color = vec3(1.0, 0.72, 0.36);
varying flat vec4 k;
varying flat float seam;
varying flat float part;
varying flat vec3 to_door;     // hướng tới cổng, theo trục của tấm mây
varying flat vec3 to_cut;      // hướng tới đường chém
varying flat vec3 to_sky;
varying flat float warm;
varying flat float veil;        // 1: tấm sương mỏng nối các cụm
varying vec2 uv;
void vertex() {
	k = INSTANCE_CUSTOM;
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 right = normalize(MODEL_MATRIX[0].xyz);
	seam = abs(k.w); float sd = sign(k.w);
	part = smoothstep(0.55 - 0.55 * k.y, 1.05 - 0.55 * k.y, open * 1.10 + (k.x - 0.5) * 0.25 * step(0.001, open) * (1.0 - open));
	o += right * sd * big * part * 27.0 * exp(-seam / 60.0) + vec3(0.0, big * part * 6.0 * exp(-seam / 14.0), 0.0);
	float a = (k.x - 0.5) * 0.7 + TIME * 0.02 * (fract(k.x * 7.0) - 0.5) - sd * part * 0.55 * exp(-seam / 30.0);   // bờ mây cuộn ra ngoài khi rẽ
	float flip = fract(k.x * 13.0) < 0.5 ? -1.0 : 1.0;
	float ca = cos(a), sa = sin(a);
	veil = step(0.58, fract(k.x * 23.0));
	vec2 v = VERTEX.xy * k.z * puff * mix(0.80 + 0.55 * fract(k.x * 37.0), 1.9, veil);
	v = vec2(v.x * ca - v.y * sa, v.x * sa + v.y * ca);
	vec4 c = VIEW_MATRIX * vec4(o, 1.0);
	// đưa các hướng sáng về trục của tấm mây (đã xoay, đã lật)
	vec3 d = (VIEW_MATRIX * vec4(door - o, 0.0)).xyz;
	warm = exp(-length(d) / 190.0);
	d = normalize(d);
	vec3 u = normalize((VIEW_MATRIX * vec4(-right * sd + vec3(0.0, 0.25, 0.0), 0.0)).xyz);
	vec3 s = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	to_door = vec3((d.x * ca + d.y * sa) * flip, -d.x * sa + d.y * ca, d.z);
	to_cut = vec3((u.x * ca + u.y * sa) * flip, -u.x * sa + u.y * ca, u.z);
	to_sky = vec3((s.x * ca + s.y * sa) * flip, -s.x * sa + s.y * ca, s.z);
	float id = floor(fract(k.x * 5.0) * 7.999);
	vec2 q = vec2(flip > 0.0 ? UV.x : 1.0 - UV.x, UV.y);
	uv = (vec2(mod(id, 4.0), floor(id / 4.0)) + clamp(q, 0.004, 0.996)) / vec2(4.0, 2.0);
	c.xy += v;
	VERTEX = (inverse(MODELVIEW_MATRIX) * c).xyz;
	POSITION = PROJECTION_MATRIX * c;
}
float six(vec3 l, vec3 a, vec3 b) {
	// trục z của mắt hướng về phía người xem: l.z < 0 là sáng từ sau tới
	vec3 p = max(vec3(l.x, l.y, -l.z), 0.0), n = max(vec3(-l.x, -l.y, l.z), 0.0);
	return dot(p * p, a) + dot(n * n, b);
}
void fragment() {
	vec2 w = (vec2(texture(noise, uv * 3.0 + TIME * 0.008).r, texture(noise, uv * 3.0 + 0.4 - TIME * 0.007).r) - 0.5) * 0.010;   // mép mây sôi nhẹ
	vec4 ta = textureLod(may_a, uv + w, 0.0), tb = textureLod(may_b, uv + w, 0.0);
	vec4 sa = textureLod(may_a, uv + w * 2.0, 4.2), sb = textureLod(may_b, uv + w * 2.0, 4.2);
	if (veil > 0.5) { ta = sa; tb = sb; }
	else { ta.rgb = mix(ta.rgb, sa.rgb, 0.22); tb.rgb = mix(tb.rgb, sb.rgb, 0.22); }
	float sky = six(to_sky, ta.rgb, tb.rgb), dr = six(to_door, ta.rgb, tb.rgb), ct = six(to_cut, ta.rgb, tb.rgb);
	vec3 c = vec3(0.022, 0.028, 0.042) + vec3(0.135, 0.170, 0.235) * sky + vec3(0.030, 0.036, 0.050) * tb.b;
	float near = exp(-seam / 26.0);
	c += vec3(1.0, 0.63, 0.29) * (dr * dr * (1.0 + 3.4 * near * part) + dr * 0.60 * (0.35 + near)) * warm * glow;
	c += vec3(1.0, 0.86, 0.62) * pow(dr, 4.0) * warm * glow * near * part * 1.3;
	c += gold * slit * exp(-seam / 13.0) * (ct * 1.15 + ta.b * 0.35);
	c = mix(c, vec3(0.075, 0.092, 0.125), smoothstep(0.45, 1.0, k.y) * 0.45 * (1.0 - near * glow));     // xa thì chìm vào sương
	ALBEDO = c;
	float rag = texture(noise, uv * vec2(6.0, 3.0) + k.x * 5.0).r;
	float al = veil > 0.5 ? smoothstep(0.05, 0.95, sa.a) * smoothstep(0.25, 0.70, rag) * 0.50 : ta.a * smoothstep(0.10, 0.80, sa.a + (rag - 0.5) * 0.45);
	ALPHA = al * fade * smoothstep(1.0, 0.94, k.y);
}
