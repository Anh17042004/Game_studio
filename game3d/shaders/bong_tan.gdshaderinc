// Nắng lọt qua tán rừng: đốm sáng loang trên đất, thân cây, tượng đá. slant: nắng chếch bao nhiêu mét ngang trên một mét cao.
uniform vec2 slant = vec2(-0.55, -0.70);
varying float lit;
float dapple(sampler2D n, vec3 p) {
	vec2 g = p.xz - slant * p.y;
	float a = texture(n, g * 0.0085 + TIME * 0.0006).r, b = texture(n, g * 0.034 + 0.4 - TIME * 0.0012).r, c = texture(n, g * 0.13).r;
	return mix(0.10, 1.0, smoothstep(0.47, 0.60, a * 0.55 + b * 0.32 + c * 0.13));
}
