shader_type spatial;
// Linh châu và kim đan: viên ngọc sáng luôn quay mặt về máy quay, ruột cuộn khí, có quầng. INSTANCE_CUSTOM: x pha, y cỡ (0 là ẩn).
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 deep = vec3(0.02, 0.30, 0.42);
uniform vec3 lit = vec3(0.35, 1.0, 0.92);
uniform float bob = 1.0;
uniform float veins = 0.75;          // vân khí cuộn trong ruột nhiều hay ít
varying float ph;
void vertex() {
	ph = INSTANCE_CUSTOM.x;
	float size = INSTANCE_CUSTOM.y;
	vec3 at = MODEL_MATRIX[3].xyz + vec3(0.0, sin(TIME * 1.7 + ph * 40.0) * 0.12 * bob, 0.0);
	vec3 rx = INV_VIEW_MATRIX[0].xyz, ry = INV_VIEW_MATRIX[1].xyz;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at + (rx * VERTEX.x + ry * VERTEX.y) * size, 1.0);
}
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * 2.4;
	float r = length(p);
	float n = texture(noise, p * 0.16 + vec2(TIME * 0.05 + ph, -TIME * 0.09)).r;
	float ball = smoothstep(1.0, 0.94, r), z = sqrt(max(1.0 - r * r, 0.0));
	float rim = pow(1.0 - z, 2.2);
	vec3 c = mix(deep, lit, smoothstep(0.30, 0.80, n) * veins + (1.0 - veins) * (0.35 + 0.65 * z) * 0.8 + rim * 0.7);
	c += (lit * 0.5 + vec3(0.55, 0.50, 0.38) * pow(z, 4.0)) * step(veins, 0.5) * z * (0.8 + 0.5 * n);
	c += vec3(1.0) * pow(clamp(dot(vec3(p.x, -p.y, z), normalize(vec3(-0.45, 0.65, 0.6))), 0.0, 1.0), 26.0) * 0.9;
	float halo = exp(-max(r - 0.9, 0.0) * 3.2) * (1.0 - ball) * smoothstep(2.4, 1.5, r);
	float beat = 0.8 + 0.2 * sin(TIME * 2.6 + ph * 30.0);
	ALBEDO = c * ball + lit * halo * (0.55 + 0.5 * (0.75 - veins)) * beat;
	ALPHA = ball * 0.95;
}
