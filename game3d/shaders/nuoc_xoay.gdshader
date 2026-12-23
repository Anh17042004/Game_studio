shader_type spatial;
// Nước xoáy, dùng cho cả vòi nước (funnel = 1) và mặt nước trên đất (funnel = 0). Có bóng sáng mặt trời thật.
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float funnel = 0.0;
instance uniform float fade = 1.0;
varying vec3 lp;
float wave(vec2 q) { return texture(noise, q).r * 0.6 + texture(noise, q * vec2(2.0, 2.7) + 0.37).r * 0.4; }
void vertex() {
	lp = VERTEX;
	if (funnel > 0.5) {
		float a = UV.x * TAU;
		float n = textureLod(noise, vec2(UV.x * 2.0 + TIME * 1.1, UV.y * 0.8 - TIME * 0.5), 0.0).r - 0.5;
		VERTEX.xz *= 1.0 + n * 0.55;
		VERTEX.xz += vec2(sin(TIME * 5.0 + UV.y * 4.0), cos(TIME * 4.3 + UV.y * 4.0)) * 0.10 * UV.y;
	}
}
void fragment() {
	vec2 q; float edge; float r = 0.0;
	if (funnel > 0.5) {
		q = vec2(UV.x * 2.0 + UV.y * 0.9 + TIME * 1.35, UV.y * 0.9 + TIME * 0.55);
		edge = smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.90, UV.y);
	} else {
		vec2 p = UV * 2.0 - 1.0;
		r = length(p);
		float a = atan(p.y, p.x) / TAU;
		q = vec2(a * 3.0 + 0.55 / (r + 0.18) + TIME * 0.75, r * 1.1 + TIME * 0.42);
		edge = smoothstep(1.0, 0.72, r + (texture(noise, UV * 1.5).r - 0.5) * 0.35);
	}
	float n = wave(q), nx = wave(q + vec2(0.02, 0.0)), ny = wave(q + vec2(0.0, 0.02));
	vec3 nn = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = normalize(nn + (TANGENT * (n - nx) + BINORMAL * (n - ny)) * 5.0);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float foam = smoothstep(0.57, 0.80, n) * (funnel > 0.5 ? 0.85 : 0.55 + 0.6 * smoothstep(0.55, 0.95, r) + 0.6 * smoothstep(0.35, 0.0, r));
	foam = clamp(foam, 0.0, 1.0);
	ALBEDO = mix(vec3(0.015, 0.16, 0.24), vec3(0.80, 0.92, 0.96), foam);
	EMISSION = vec3(0.01, 0.10, 0.16) * (0.5 + f) * (1.0 - foam);
	ROUGHNESS = mix(0.06, 0.55, foam);
	SPECULAR = 0.6;
	ALPHA = clamp(mix(0.42 + 0.40 * f, 0.92, foam) * edge * fade, 0.0, 1.0);
}
