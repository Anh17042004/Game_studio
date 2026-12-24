shader_type spatial;
// Vòi rồng cao tới mây: cột nước xám xoắn, uốn lượn, chân tung bọt. UV.y: 0 mặt đất, 1 trong mây.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float layer = 0.0;
uniform vec3 tint = vec3(1.0);         // lốc sét nhuộm tím
uniform vec3 glow = vec3(0.0);         // ánh điện chạy theo sợi xoáy
instance uniform float fade = 1.0;
instance uniform float seed = 0.0;
instance uniform float flash = 0.0;
instance uniform float turn = 1.0;    // chiều và tốc độ xoáy
instance uniform float bend = 1.0;    // độ uốn
instance uniform float strands = 2.0; // số sợi quanh thân, số nguyên
varying vec3 vn;
void vertex() {
	float t = TIME + seed * 10.0;
	float n = textureLod(noise, vec2(UV.x * 2.0 + t * 0.9 * turn, UV.y * 1.4 - t * 0.5), 0.0).r - 0.5;
	VERTEX.xz *= 1.0 + n * (0.55 + 0.25 * layer);
	float ph = seed * 17.0;
	vec2 ess = vec2(sin(UV.y * 5.6 + t * 0.75 + ph), cos(UV.y * 4.7 - t * 0.6 + ph * 1.7)) - vec2(sin(t * 0.75 + ph), cos(-t * 0.6 + ph * 1.7));
	VERTEX.xz += ess * bend * 2.1 * smoothstep(0.0, 0.45, UV.y) + vec2(sin(t * 1.3 + UV.y * 3.6), cos(t * 1.1 + UV.y * 4.1)) * 0.25;
	vn = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(vec3(VERTEX.x, 0.0, VERTEX.z)), 0.0)).xyz);
}
void fragment() {
	float t = TIME + seed * 10.0;
	float y = UV.y;
	vec2 q = vec2(UV.x * strands + (y * (1.6 + strands * 0.5) + t * (1.5 + layer * 0.5)) * turn, y * (0.9 + strands * 0.3) + t * 0.35 + seed);
	float a = texture(noise, q).r * 0.62 + texture(noise, q * vec2(3.0, 2.2) + 0.4).r * 0.38;
	float strand = smoothstep(0.38, 0.68, a);
	vec3 nn = normalize(vn);
	float face = abs(dot(nn, VIEW));
	float side = 0.5 + 0.5 * dot(nn, normalize(vec3(-0.55, 0.35, 0.6)));
	float foam = smoothstep(0.60, 0.78, a) + smoothstep(0.16, 0.0, y) * 0.7;
	vec3 c = mix(vec3(0.050, 0.075, 0.105), vec3(0.34, 0.45, 0.54), strand * (0.35 + 0.65 * side));
	c = mix(c, vec3(0.80, 0.90, 0.96), clamp(foam, 0.0, 1.0) * (0.45 + 0.45 * side));
	c *= mix(1.0, 0.72, smoothstep(0.45, 1.0, y));
	c += vec3(0.55, 0.70, 1.0) * flash * (0.30 + strand * 0.75);
	c += vec3(0.25, 0.50, 0.75) * pow(1.0 - face, 3.0) * 0.45;
	c = c * tint + glow * (smoothstep(0.55, 0.80, a) * 0.55 + pow(1.0 - face, 2.0) * 0.20) * (0.6 + flash);
	ALBEDO = c;
	float edge = smoothstep(0.0, 0.05, y) * smoothstep(1.0, 0.72, y) * smoothstep(0.02, 0.30, face);
	ALPHA = clamp((layer > 0.5 ? 0.42 * strand : 0.50 + 0.45 * strand) * edge * fade, 0.0, 1.0);
}
