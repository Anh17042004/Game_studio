shader_type spatial;
// Bóng tinh đồ rọi xuống đất: chiếu theo độ sâu nên ôm mọi địa hình và lướt theo tâm ngắm. Mép ngoài là ranh giới cột sáng.
render_mode blend_add, unshaded, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D chart : repeat_disable, filter_linear_mipmap;
uniform sampler2D dep : hint_depth_texture, filter_nearest;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float level = 0.0;
instance uniform float fade = 1.0;
instance uniform float blaze = 0.0;     // cột sáng đang cháy: vầng sáng tỏa trên mặt đất
instance uniform float count = 0.0;     // 0..1: còn bao lâu cột sáng giáng
instance uniform vec3 hue = vec3(0.46, 0.72, 1.0);
varying flat vec3 mid;
varying flat float wide;
void vertex() { mid = MODEL_MATRIX[3].xyz; wide = length(MODEL_MATRIX[0].xyz) * 0.5; }
vec2 spin(vec2 p, float a) { return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p * 0.5 + 0.5; }
void fragment() {
	vec4 v = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, textureLod(dep, SCREEN_UV, 0.0).r) * 2.0 - 1.0, 1.0);
	vec3 w = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	vec3 n = normalize(cross(dFdx(w), dFdy(w)));
	vec2 p = (w.xz - mid.xz) / wide * 1.80;
	float r = length(p);
	if (r > 1.80 || abs(w.y - mid.y) > 5.0) discard;
	vec2 sp = p / 0.97;
	float a = textureLod(chart, spin(sp, TIME * 0.40), 0.6).r * step(r, 0.32), b = textureLod(chart, spin(sp, -TIME * 0.22), 0.6).g * step(r, 0.62) * step(0.31, r), c = textureLod(chart, spin(sp, TIME * 0.12), 0.6).b * step(0.61, r) * step(r, 0.97);
	float ink = (a + b + c) * mix(0.75, 1.35, clamp(level / 3.0, 0.0, 1.0));
	float line = smoothstep(0.022, 0.0, abs(r - 1.0)) * 1.1 + exp(-abs(r - 1.0) * 26.0) * 0.35;
	float shut = smoothstep(0.03, 0.0, abs(r - (1.0 - count))) * step(0.001, count) * 1.1;       // vòng siết từ mép vào tâm báo giờ giáng
	float pool = (0.10 + 0.30 * count) * smoothstep(1.0, 0.0, r);
	float up = smoothstep(0.25, 0.7, abs(n.y));
	float fire = (exp(-max(r - 0.55, 0.0) * 3.6) * 1.1 + exp(-abs(r - 0.92) * 9.0) * 0.8) * smoothstep(1.8, 1.0, r) * (0.75 + 0.5 * texture(noise, w.xz * 0.06 - normalize(p + 0.001) * TIME * 0.25).r);
	ALBEDO = (hue * (ink + line + shut + pool) * fade + vec3(0.28, 0.62, 1.5) * fire * blaze) * up;
}
