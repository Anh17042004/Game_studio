shader_type spatial;
// Biển mây trên đầu, hai nửa rời nhau: bị chém thì rẽ sang hai bên, mép cuộn lên và ngời sáng.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float open = 0.0;
uniform float fade = 0.0;
uniform float glow = 0.0;      // ánh cổng trời hắt lên mép mây
uniform float slit = 0.0;      // đường rạch đang sáng
uniform vec3 gold : source_color = vec3(1.0, 0.72, 0.34);
varying float seam;
varying float part;
varying vec2 q;
varying float hill;
void vertex() {
	float d = abs(VERTEX.x), sg = sign(VERTEX.x);
	q = VERTEX.xz * 0.010 + vec2(TIME * 0.006, 0.0);
	float n = textureLod(noise, q * 0.9, 0.0).r, n2 = textureLod(noise, q * 2.7 + 0.3, 0.0).r;
	hill = n * 0.65 + n2 * 0.35;
	part = smoothstep(0.55 - 0.55 * UV.y, 1.05 - 0.55 * UV.y, open * 1.10 + (hill - 0.5) * 0.35 * step(0.001, open) * (1.0 - open));   // phía xa rẽ trước, bờ mây lồi lõm
	VERTEX.x += sg * part * 25.0 * exp(-d / 55.0) ;
	VERTEX.y += (0.5 - n) * 10.0 + part * 9.0 * exp(-d / 14.0) + 5.0;
	seam = d;
}
void fragment() {
	float a = texture(noise, q * 0.8 + 0.17).r, b = texture(noise, q * 2.1 - vec2(TIME * 0.01, 0.0)).r, c = texture(noise, q * 5.0).r;
	float n = a * 0.50 + b * 0.32 + c * 0.18;
	float puff = smoothstep(0.34, 0.68, n);
	vec3 col = mix(vec3(0.030, 0.038, 0.057), vec3(0.075, 0.094, 0.132), smoothstep(0.25, 0.75, a * 0.7 + b * 0.3));
	float rim = part * exp(-seam / 15.0);
	col += gold * rim * (0.06 + 0.42 * glow) * (0.35 + 0.65 * puff) + gold * slit * exp(-seam / 7.0) * (0.35 + 0.8 * puff);
	float edge = mix(1.0, smoothstep(2.0, 27.0, seam - (n - 0.3) * 26.0), smoothstep(0.0, 0.22, part));
	float al = edge * smoothstep(1.0, 0.72, UV.x) * smoothstep(0.06, 0.26, UV.y) * smoothstep(1.0, 0.80, UV.y);
	ALBEDO = col;
	ALPHA = al * fade * mix(0.80, 1.0, puff);
}
