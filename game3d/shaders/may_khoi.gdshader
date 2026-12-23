shader_type spatial;
// Mây, sương, bụi thành khối (ảnh nướng sáu hướng sáng của tools/nan_may.js). Dùng cho mây quanh núi, vòng mây trên trời, bụi cuộn sau cú nện.
// INSTANCE_CUSTOM = (hạt giống, sức bật khi bung, độ đặc, 1: sương mỏng nối các cụm). Khi có reach thì cụm bung ra từ lamp.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D may_a : filter_linear_mipmap, repeat_disable;
uniform sampler2D may_b : filter_linear_mipmap, repeat_disable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D dep : hint_depth_texture, filter_nearest;
uniform vec3 sky = vec3(0.40, 0.46, 0.56);          // sáng từ trên trời
uniform vec3 low = vec3(0.05, 0.06, 0.08);          // sáng nền
uniform vec3 lamp = vec3(0.0);                      // một nguồn sáng trong cảnh
uniform vec3 lamp_c = vec3(0.0);
uniform float lamp_r = 20.0;
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float reach = 0.0;      // bung ra xa mấy mét
uniform float rise = 0.0;
uniform float grow = 0.0;
uniform float mist = 0.0;       // 0: cụm rõ múi, 1: nhòa như sương
varying flat vec4 k;
varying flat vec3 to_lamp;
varying flat vec3 to_sky;
varying flat float warm;
varying vec2 uv;
void vertex() {
	k = INSTANCE_CUSTOM;
	vec3 o = MODEL_MATRIX[3].xyz, out_ = o - lamp;
	out_.y = 0.0;
	float run = 1.0 - exp(-age * 2.6);
	o += normalize(out_ + vec3(0.0001)) * reach * k.g * run + vec3(0.0, rise * run * (0.4 + k.r) + age * 0.35 * step(0.01, reach), 0.0);
	float size = length(MODEL_MATRIX[0].xyz) * (1.0 + grow * run) * mix(1.0, 1.7, k.a);
	float a = (k.x - 0.5) * 0.8 + TIME * 0.05 * (fract(k.x * 7.0) - 0.5) + age * 0.35 * (fract(k.x * 11.0) - 0.5);
	float flip = fract(k.x * 13.0) < 0.5 ? -1.0 : 1.0, ca = cos(a), sa = sin(a);
	vec2 v = VERTEX.xy * size;
	v = vec2(v.x * ca - v.y * sa, v.x * sa + v.y * ca);
	vec4 c = VIEW_MATRIX * vec4(o, 1.0);
	vec3 d = (VIEW_MATRIX * vec4(lamp - o, 0.0)).xyz, s = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	warm = exp(-length(d) / lamp_r);
	d = normalize(d + vec3(0.0001));
	to_lamp = vec3((d.x * ca + d.y * sa) * flip, -d.x * sa + d.y * ca, d.z);
	to_sky = vec3((s.x * ca + s.y * sa) * flip, -s.x * sa + s.y * ca, s.z);
	float id = floor(fract(k.x * 5.0) * 7.999);
	uv = (vec2(mod(id, 4.0), floor(id / 4.0)) + clamp(vec2(flip > 0.0 ? UV.x : 1.0 - UV.x, UV.y), 0.004, 0.996)) / vec2(4.0, 2.0);
	c.xy += v;
	VERTEX = (inverse(MODELVIEW_MATRIX) * c).xyz;
	POSITION = PROJECTION_MATRIX * c;
}
float six(vec3 l, vec3 a, vec3 b) {
	vec3 p = max(vec3(l.x, l.y, -l.z), 0.0), n = max(vec3(-l.x, -l.y, l.z), 0.0);
	return dot(p * p, a) + dot(n * n, b);
}
void fragment() {
	vec2 w = (vec2(texture(noise, uv * 3.0 + TIME * 0.02).r, texture(noise, uv * 3.0 + 0.4 - TIME * 0.017).r) - 0.5) * 0.012;
	vec4 ta = textureLod(may_a, uv + w, 0.0), tb = textureLod(may_b, uv + w, 0.0), sa = textureLod(may_a, uv + w * 2.0, 4.0), sb = textureLod(may_b, uv + w * 2.0, 4.0);
	float so = max(mist, k.a);
	ta = mix(ta, sa, so); tb = mix(tb, sb, so);
	float rag = texture(noise, uv * vec2(6.0, 3.0) + k.x * 5.0).r;
	vec3 c = low + sky * six(to_sky, ta.rgb, tb.rgb) + lamp_c * warm * (six(to_lamp, ta.rgb, tb.rgb) + 0.10);
	float al = ta.a * smoothstep(0.10, 0.85, sa.a + (rag - 0.5) * 0.5) * mix(1.0, smoothstep(0.22, 0.72, rag) * 0.8, k.a);
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, textureLod(dep, SCREEN_UV, 0.0).r * 2.0 - 1.0, 1.0);
	float soft = clamp((-q.z / q.w + VERTEX.z) / 1.6, 0.0, 1.0);          // tan dần khi chạm đất đá, không cắt thành đường
	ALBEDO = c;
	ALPHA = al * k.b * soft * smoothstep(1.0, 4.0, -VERTEX.z) * smoothstep(0.0, 0.6, fade * 1.6 - rag * 0.6 * (1.0 - fade) - 0.0) * min(fade * 1.5, 1.0);
}
