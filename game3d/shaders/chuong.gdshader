shader_type spatial;
// Chuông đồng cổ: mép dày đặc, giữa trong để không che nhân vật; các đai phù văn sáng lên khi ngân.
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float thin = 0.0;
instance uniform float fade = 1.0;
instance uniform float ring = 0.0;
void fragment() {
	vec3 nn = FRONT_FACING ? NORMAL : -NORMAL;
	float f = 1.0 - clamp(dot(nn, VIEW), 0.0, 1.0);
	float n = texture(noise, UV * vec2(4.0, 2.0)).r;
	float v = UV.y;
	float band = smoothstep(0.012, 0.004, abs(v - 0.13)) + smoothstep(0.012, 0.004, abs(v - 0.30)) + smoothstep(0.012, 0.004, abs(v - 0.62)) + smoothstep(0.012, 0.004, abs(v - 0.80));
	float u = UV.x * 24.0 + TIME * 0.25 * thin;
	float id = floor(u);
	vec2 c = vec2(fract(u) - 0.5, (v - 0.215) / 0.13);
	float h = fract(sin(id * 31.7) * 517.3), h2 = fract(sin(id * 77.1) * 219.7);
	float rune = step(abs(c.y), 0.42) * step(abs(c.x), 0.30) * clamp(step(abs(c.x - 0.18 * (h - 0.5)), 0.05) + step(abs(c.y - (h2 - 0.5) * 0.6), 0.08) + step(abs(abs(c.y) - 0.34 * h), 0.06), 0.0, 1.0);
	float boss = 0.0;
	if (v > 0.64 && v < 0.79) { vec2 g = vec2(fract(UV.x * 20.0) - 0.5, fract((v - 0.64) / 0.075) - 0.5); boss = smoothstep(0.34, 0.22, length(g)); }
	ALBEDO = mix(vec3(0.36, 0.23, 0.10), vec3(0.20, 0.24, 0.17), smoothstep(0.52, 0.72, n)) * (0.75 + 0.7 * band + 0.6 * boss);
	METALLIC = 0.75 * (1.0 - thin);
	ROUGHNESS = 0.36 + 0.3 * n;
	NORMAL = nn;
	EMISSION = vec3(1.0, 0.62, 0.22) * ((rune * 1.3 + band * 0.35) * (0.35 + ring * 1.6) + ring * f * 0.25) * mix(1.0, 0.75, thin);
	float solid = mix(0.14, 0.92, smoothstep(0.25, 0.90, f)) + 0.35 * max(band, max(rune, boss));
	float shell = 0.02 + 0.34 * pow(f, 2.6) + 0.42 * rune + 0.18 * band;
	ALPHA = clamp(mix(solid, shell, thin), 0.0, 1.0) * fade;
}
