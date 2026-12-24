shader_type spatial;
// Vòm trời lúc đấu chiêu: mây giông xoáy quanh điểm va chạm, mỗi bên nhuộm màu chiêu của mình, ranh giới bị đẩy qua lại.
render_mode unshaded, blend_mix, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 heart = vec3(0.0);        // tâm sân
uniform vec3 axis = vec3(1.0, 0.0, 0.0); // từ bên một sang bên hai
uniform vec3 one = vec3(1.0, 0.45, 0.12);
uniform vec3 two = vec3(0.8, 0.10, 0.25);
uniform vec3 deep_one = vec3(0.13, 0.042, 0.020);
uniform vec3 deep_two = vec3(0.020, 0.014, 0.055);
uniform float bal = 0.0;               // 1 là bên một ép hết sang bên hai
uniform float seam = 0.0;              // vết nứt sáng ở ranh giới
uniform float power = 0.0;
uniform float fade = 0.0;
varying vec3 ray;
void vertex() { ray = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz; }
void fragment() {
	vec3 w = normalize(ray), eye = INV_VIEW_MATRIX[3].xyz;
	const float H = 95.0;
	float up = max(w.y, 0.035);
	vec2 p = (eye.xz + w.xz / up * (heart.y + H - eye.y) - heart.xz) / H;
	float r = length(p);
	float a = 1.9 / (r + 0.45) + TIME * 0.05;
	vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
	float lod = smoothstep(2.0, 9.0, r) * 3.0;
	float n1 = textureLod(noise, q * 0.16 + TIME * 0.004, lod).r;
	float n2 = textureLod(noise, q * 0.44 + (n1 - 0.5) * 0.30 - TIME * 0.008, lod).r;
	float n3 = textureLod(noise, q * 1.25 + (n2 - 0.5) * 0.25 + TIME * 0.012, lod).r;
	float n = n1 * 0.48 + n2 * 0.33 + n3 * 0.19;
	float lit = textureLod(noise, q * 0.44 + (n1 - 0.5) * 0.30 - TIME * 0.008 + normalize(p + 0.001) * 0.030, lod).r - n2;    // sườn mây hướng về tâm sáng lên
	// ranh giới: gần thì theo chỗ đứng trên trời, xa thì theo hướng nhìn
	float side = dot(p, axis.xz) / (0.55 + 0.45 * r);
	float line = side - bal * 0.60 + (n1 - 0.5) * 0.55;
	float k = smoothstep(-0.22, 0.22, line);
	vec3 deep = mix(deep_one, deep_two, k), tint = mix(one, two, k);
	float thick = smoothstep(0.34, 0.68, n);
	float near = exp(-r * 0.75);
	vec3 c = deep * (0.35 + 1.4 * thick);
	c += tint * (0.10 + 0.55 * near) * smoothstep(0.42, 0.74, n);
	c += tint * clamp(lit * 5.0, 0.0, 1.0) * (0.16 + 0.75 * near) * thick;
	c += tint * exp(-r * 2.6) * 0.55 * (0.4 + power);
	// mắt bão: khoảng hở sáng ở chính giữa
	c += mix(tint, vec3(1.0, 0.95, 0.88), 0.5) * exp(-r * r * 26.0) * (0.35 + 1.1 * power);
	float crack = exp(-line * line * 190.0) * (0.35 + 0.9 * n3) * seam;
	c += vec3(1.0, 0.92, 0.86) * crack * (0.25 + 1.1 * near);
	c += mix(one, two, 0.5) * exp(-line * line * 22.0) * seam * 0.30;
	// sát chân trời: màn sương nhuộm màu
	float low = smoothstep(0.20, 0.0, w.y);
	float hs = smoothstep(-0.30, 0.30, dot(normalize(w.xz + 0.0001), axis.xz) - bal * 0.25);
	vec3 haze = mix(deep_one, deep_two, hs) * 1.5 + mix(one, two, hs) * 0.16;
	c = mix(c, haze, low * 0.85);
	ALBEDO = c;
	ALPHA = fade;
}
