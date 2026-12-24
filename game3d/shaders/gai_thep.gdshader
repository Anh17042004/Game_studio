shader_type spatial;
// Gai thép mọc từ đất: thép xanh lạnh, cạnh mài sáng, chân còn đỏ như mới rèn. UV.y từ gốc tới mũi.
render_mode cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 q;
void vertex() { q = VERTEX; }
void fragment() {
	float n = texture(noise, vec2(q.x * 1.3 + q.z, q.y * 0.35)).r, h = texture(noise, vec2(q.x * 9.0, q.y * 0.8 + q.z * 9.0)).r;
	float edge = smoothstep(0.06, 0.0, min(UV.x, 1.0 - UV.x));
	ALBEDO = mix(vec3(0.20, 0.26, 0.34), vec3(0.62, 0.70, 0.80), n * 0.55 + h * 0.45);
	METALLIC = 0.35;
	ROUGHNESS = 0.30 + 0.25 * h;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = vec3(0.65, 0.82, 1.0) * (f * 0.35 + smoothstep(0.75, 1.0, q.y) * 0.35 + edge * 0.10) + vec3(1.0, 0.36, 0.08) * smoothstep(0.42, 0.0, q.y) * (0.5 + 0.8 * h);
}
