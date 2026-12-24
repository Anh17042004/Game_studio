shader_type spatial;
// Tường Kiếp Khí: mây kiếp đen tím cuộn dựng đứng quanh vòng an toàn, chớp lóe bên trong, đỉnh tơi ra trời. Ở sát thì loãng bớt để còn thấy đường.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float wide = 100.0;
uniform float fade = 1.0;
varying float gone;
void vertex() { gone = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment() {
	float around = floor(max(wide * 0.075, 2.0));                 // số lần lặp quanh vòng, luôn chẵn để không lộ mối nối
	vec2 uv = vec2(UV.x * around, (1.0 - UV.y) * 9.0);
	float up = 1.0 - UV.y;
	float a = texture(noise, uv * vec2(1.0, 0.24) + vec2(TIME * 0.030, -TIME * 0.018)).r;
	float b = texture(noise, uv * vec2(2.0, 0.56) + vec2(-TIME * 0.050, -TIME * 0.055) + a * 0.35).r;
	float k = a * 0.58 + b * 0.42;
	float body = smoothstep(0.34, 0.62, k + 0.20 * (1.0 - up));
	vec3 c = mix(vec3(0.030, 0.028, 0.055), vec3(0.17, 0.15, 0.27), smoothstep(0.40, 0.70, b));
	c = mix(c, vec3(0.40, 0.36, 0.56), smoothstep(0.58, 0.76, k) * 0.60);
	float id = floor(UV.x * around * 1.5), beat = floor(TIME * 2.6);
	float hit = step(0.90, fract(sin(id * 91.7 + beat * 13.3) * 43758.5)) * (1.0 - fract(TIME * 2.6));
	float line = abs(fract(UV.x * around * 1.5) - 0.5 + (texture(noise, vec2(up * 1.3 + id * 0.37, beat * 0.17)).r - 0.5) * 0.9);
	c += vec3(0.62, 0.56, 1.0) * hit * (smoothstep(0.030, 0.0, line) * 2.2 + smoothstep(0.5, 0.0, line) * 0.30);
	float rim = smoothstep(1.0, 0.55, up + (a - 0.5) * 0.9);
	ALBEDO = c;
	ALPHA = fade * rim * mix(0.62, 0.97, body) * mix(0.42, 1.0, smoothstep(3.0, 26.0, length(VERTEX)));
}
