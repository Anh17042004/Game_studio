extends SceneTree
## Vẽ bản đồ đại lục kiểu tranh thủy mặc trên lụa: ui/dai_luc.jpg. Vẽ hoàn toàn bằng mã, không lấy tranh ngoài.
## Chạy: xvfb-run -a -s "-screen 0 1920x1080x24" godot --path game3d -s tools/ve_dai_luc.gd [-- nơi ghi]
const W := 1920
const H := 1080
const GROUND := "
shader_type canvas_item;
uniform bool mask = false;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 6; i++) { s += a * n(p); p = p * 2.03 + 17.3; a *= 0.5; } return s; }
float land(vec2 p) {                       // dương là đất
	vec2 q = (p - vec2(950.0, 535.0)) / vec2(765.0, 455.0);
	float d = length(vec2(q.x, q.y));
	return 0.93 - d + 0.55 * smoothstep(210.0, 60.0, length((p - vec2(1440.0, 235.0)) * vec2(0.85, 1.1))) + 0.30 * smoothstep(260.0, 60.0, length(p - vec2(1540.0, 640.0))) + (fb(p * 0.0042) - 0.5) * 0.62 + (fb(p * 0.016 + 40.0) - 0.5) * 0.16;
}
float wash(vec2 p, vec2 c, vec2 r) { vec2 w = vec2(fb(p * 0.006), fb(p * 0.006 + 9.0)) - 0.5; return smoothstep(1.15, 0.25, length((p + w * 260.0 - c) / r)); }
void fragment() {
	vec2 p = (UV * vec2(1920.0, 1080.0) - vec2(125.0, 26.0)) / 0.87;      // chừa mép dưới cho cuộn giấy của màn chơi
	float fib = n(p * vec2(0.9, 0.05)) * 0.5 + n(p * vec2(0.05, 0.9)) * 0.5;
	vec3 silk = vec3(0.905, 0.855, 0.745) * (0.95 + 0.09 * fib) * (0.93 + 0.12 * fb(p * 0.003));
	float l = land(p);
	// biển: lam xám nhạt, vân sóng mảnh uốn theo bờ
	vec3 sea = mix(vec3(0.60, 0.70, 0.70), vec3(0.40, 0.545, 0.58), smoothstep(0.0, -0.55, l)) * (0.92 + 0.16 * fb(p * 0.007 + 3.0));
	float rip = l * 74.0 + (fb(p * 0.010) - 0.5) * 7.0 + sin(p.x * 0.022) * 0.6;
	float line = smoothstep(0.13, 0.02, abs(fract(rip) - 0.5)) * smoothstep(0.42, 0.62, fb(p * vec2(0.010, 0.030) + 5.0)) * smoothstep(-0.8, -0.02, l);
	sea = mix(sea, vec3(0.20, 0.32, 0.37), line * 0.42);
	float curl = 0.0;                       // vảy sóng ngoài khơi
	vec2 g = p / vec2(58.0, 26.0); g.x += 0.5 * mod(floor(g.y), 2.0);
	for (int i = 0; i < 3; i++) { float r = length((fract(g) - vec2(0.5, 1.0)) * vec2(1.0, 0.95)); curl += smoothstep(0.022, 0.0, abs(r - 0.48 + 0.13 * float(i))); }
	sea = mix(sea, vec3(0.88, 0.92, 0.88), curl * 0.30 * smoothstep(-0.14, -0.40, l) * smoothstep(0.46, 0.60, fb(p * 0.0045 + 21.0)));
	vec3 c = silk;
	c = mix(c, vec3(0.66, 0.775, 0.835), wash(p, vec2(930.0, 200.0), vec2(520.0, 190.0)) * 0.80);
	c = mix(c, vec3(0.835, 0.665, 0.395), wash(p, vec2(455.0, 545.0), vec2(330.0, 270.0)) * 0.82);
	c = mix(c, vec3(0.36, 0.475, 0.355), wash(p, vec2(935.0, 880.0), vec2(470.0, 190.0)) * 0.84);
	c = mix(c, vec3(0.56, 0.715, 0.625), wash(p, vec2(1420.0, 540.0), vec2(330.0, 300.0)) * 0.80);
	c = mix(c, vec3(0.955, 0.895, 0.735), wash(p, vec2(950.0, 520.0), vec2(270.0, 170.0)) * 0.75);
	c = mix(c, vec3(0.30, 0.29, 0.32), wash(p, vec2(1445.0, 215.0), vec2(150.0, 95.0)) * 0.55);
	c *= 0.90 + 0.18 * fb(p * 0.02 + 7.0);
	c = mix(c, c * 0.72, smoothstep(0.10, 0.0, l) * 0.55);      // mực loang sát bờ
	float on = smoothstep(-0.004, 0.004, l);
	vec3 o = mix(sea, c, on);
	o = mix(o, vec3(0.16, 0.16, 0.16), smoothstep(0.011, 0.002, abs(l)) * mix(0.35, 0.9, n(p * 0.05)));
	o = mix(o, vec3(0.95, 0.94, 0.88), smoothstep(0.020, 0.0, abs(l + 0.022)) * 0.45);
	if (mask) { o = vec3(clamp(0.5 + l, 0.0, 1.0)); }
	COLOR = vec4(o, 1.0);
}"
const GRADE := "
shader_type canvas_item;
uniform sampler2D pic : filter_linear;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = UV * vec2(1920.0, 1080.0);
	vec2 w = vec2(n(p * 0.09), n(p * 0.09 + 31.0)) - 0.5;      // nét mực lem nhẹ trên thớ lụa
	vec3 c = texture(pic, UV + w * 2.6 / vec2(1920.0, 1080.0)).rgb;
	float weave = (sin(p.x * 2.1) + sin(p.y * 2.1)) * 0.5;
	c *= 1.0 + weave * 0.018 + (n(p * 0.7) - 0.5) * 0.05;
	float old = n(p * 0.004) * 0.6 + n(p * 0.013) * 0.4;
	c = mix(c, c * vec3(0.93, 0.86, 0.72), 0.30 + 0.35 * old);
	vec2 e = abs(UV - 0.5) * 2.0;
	c *= mix(1.0, 0.62, smoothstep(0.80, 1.05, max(e.x, e.y) + (n(p * 0.012) - 0.5) * 0.12));
	COLOR = vec4(c, 1.0);
}"

var g := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var soft := GradientTexture2D.new()
var shore: Image


class Pen:
	extends Node2D
	var f: Callable
	func _draw() -> void:
		f.call(self)


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	g.seed = 88
	noise.seed = 4
	noise.frequency = 0.02
	noise.fractal_octaves = 4
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	soft.gradient = gr
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.width = 256
	soft.height = 256
	var vp := SubViewport.new()
	vp.size = Vector2i(W, H) * 2           # vẽ gấp đôi rồi thu lại cho nét mịn
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var base := _page(GROUND)
	base.scale = Vector2(2, 2)
	vp.add_child(base)
	(base.material as ShaderMaterial).set_shader_parameter("mask", true)      # lượt đầu: chỗ nào là đất
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	shore = vp.get_texture().get_image()
	shore.resize(W, H)
	(base.material as ShaderMaterial).set_shader_parameter("mask", false)
	var pen := Pen.new()
	pen.f = _paint
	pen.scale = Vector2(2, 2) * 0.87
	pen.position = Vector2(125, 26) * 2.0
	vp.add_child(pen)
	var vp2 := SubViewport.new()
	vp2.size = Vector2i(W, H)
	vp2.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp2)
	var last := _page(GRADE)
	(last.material as ShaderMaterial).set_shader_parameter("pic", vp.get_texture())
	vp2.add_child(last)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var a := OS.get_cmdline_user_args()
	var to: String = a[0] if not a.is_empty() else ProjectSettings.globalize_path("res://ui/dai_luc.jpg")
	vp2.get_texture().get_image().save_jpg(to, 0.93)
	print("ĐO đã vẽ ", to)
	quit()


func _page(code: String) -> ColorRect:
	var r := ColorRect.new()
	r.size = Vector2(W, H)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	r.material = m
	return r


## Dương là trên đất, càng lớn càng xa bờ.
func _land(at: Vector2) -> float:
	var q := at * 0.87 + Vector2(125, 26)
	return shore.get_pixel(clampi(int(q.x), 0, W - 1), clampi(int(q.y), 0, H - 1)).r - 0.5


# ---------- bút pháp ----------

const INK := Color(0.10, 0.11, 0.13)
const SILK := Color(0.90, 0.86, 0.76)


## Một nét bút: đậm giữa, thanh hai đầu.
func _stroke(p: Pen, pts: PackedVector2Array, w: float, c: Color) -> void:
	var n := pts.size()
	for i in n - 1:
		var t := (i + 0.5) / (n - 1.0)
		p.draw_line(pts[i], pts[i + 1], c, maxf(w * sin(PI * clampf(t * 0.9 + 0.08, 0.0, 1.0)), 0.6), true)


## Một ngọn núi: thân loang màu từ đỉnh xuống sương, sườn khuất đậm mực, nét mác theo thớ đá.
func _peak(p: Pen, at: Vector2, w: float, h: float, tint: Color, kind: int) -> void:
	var L := PackedVector2Array()
	var n := 26
	var top := g.randf_range(-0.12, 0.12)
	var sd := g.randf() * 900.0
	for i in n + 1:
		var u := i / float(n) * 2.0 - 1.0
		var y := 0.0
		match kind:
			0: y = pow(maxf(1.0 - absf(u - top) / (1.0 + absf(top)), 0.0), 1.25)                         # nhọn, băng tuyết
			1: y = pow(maxf(1.0 - pow(absf(u), 3.2), 0.0), 0.55)                                          # cột đá vôi tròn đầu
			_: y = pow(cos(clampf(u, -1.0, 1.0) * PI * 0.5), 1.1)                                         # núi thoải
		y += noise.get_noise_2d(sd + u * 60.0, h) * (0.30 if kind != 1 else 0.14) * sin((u + 1.0) * PI * 0.5)
		L.append(at + Vector2(u * w * 0.5, -maxf(y, 0.0) * h))
	var peak := 0
	for i in L.size():
		if L[i].y < L[peak].y:
			peak = i
	var P := PackedVector2Array(L)
	var K := PackedColorArray()
	for q in L:
		var k := clampf((at.y - q.y) / h, 0.0, 1.0)
		K.append(Color(SILK.lerp(tint, 0.35 + 0.60 * k), clampf(0.25 + k * 1.5, 0.0, 1.0)))
	P.append(at + Vector2(w * 0.38, h * 0.10))
	K.append(Color(SILK.lerp(tint, 0.2), 0.0))
	P.append(at + Vector2(-w * 0.38, h * 0.10))
	K.append(Color(SILK.lerp(tint, 0.2), 0.0))
	# thân đục để che núi phía sau
	for i in L.size() - 1:
		var foot := at.y + h * 0.10
		var a := L[i]
		var b := L[i + 1]
		p.draw_polygon(PackedVector2Array([a, b, Vector2(b.x, foot), Vector2(a.x, foot)]), PackedColorArray([K[i], K[i + 1], Color(SILK, 0.0), Color(SILK, 0.0)]))
	# sườn khuất nắng bên phải đậm mực
	for i in range(peak, L.size() - 1):
		var a := L[i]
		var b := L[i + 1]
		var d := (i - peak) / float(maxi(L.size() - 1 - peak, 1))
		var dark := Color(tint.darkened(0.55), 0.62 * (1.0 - 0.6 * d))
		p.draw_polygon(PackedVector2Array([a, b, Vector2(lerpf(b.x, L[peak].x, 0.35), lerpf(b.y, at.y, 0.72)), Vector2(lerpf(a.x, L[peak].x, 0.35), lerpf(a.y, at.y, 0.72))]), PackedColorArray([dark, dark, Color(dark, 0.0), Color(dark, 0.0)]))
	for i in int(w * 0.16):                # thớ đá
		var j := g.randi_range(2, L.size() - 3)
		var a := L[j] + Vector2(0, g.randf_range(1, h * 0.25))
		var long := g.randf_range(0.10, 0.34) * h
		var side := signf(L[j].x - L[peak].x) * (0.55 if kind != 1 else 0.12)
		var S := PackedVector2Array()
		for q in 5:
			var t := q / 4.0
			S.append(a + Vector2(side * long * t + sin(t * 5.0 + sd) * 1.5, long * t))
		if a.y + long < at.y - h * 0.08:
			_stroke(p, S, g.randf_range(0.8, 1.9), Color(INK, g.randf_range(0.14, 0.42) * (1.4 if j > peak else 0.8)))
	for i in L.size() - 1:                 # đường sống núi
		var k := clampf((at.y - L[i].y) / h, 0.0, 1.0)
		p.draw_line(L[i], L[i + 1], Color(INK, 0.85 * smoothstep(0.12 if kind != 1 else 0.38, 0.62 if kind != 1 else 0.85, k)), 1.0 + 1.7 * k, true)
	if kind == 0:                          # tuyết phủ đỉnh
		for i in range(maxi(peak - 5, 0), mini(peak + 4, L.size() - 1)):
			var a := L[i]
			var b := L[i + 1]
			var deep := h * (0.24 + 0.08 * (i % 2)) * (1.0 - absf(i - peak) / 7.0)
			p.draw_polygon(PackedVector2Array([a + Vector2(0, 1.5), b + Vector2(0, 1.5), b + Vector2(0, deep), a + Vector2(0, deep * 0.8)]), PackedColorArray([Color(0.97, 0.98, 1.0, 0.95), Color(0.97, 0.98, 1.0, 0.95), Color(0.97, 0.98, 1.0, 0.0), Color(0.97, 0.98, 1.0, 0.0)]))
	if kind == 1 or kind == 2:             # cây lấm tấm trên đỉnh
		for i in int(w * 0.10):
			var j := clampi(peak + g.randi_range(-8, 8), 1, L.size() - 2)
			_dab(p, L[j] + Vector2(0, -1), g.randf_range(2.0, 4.6), tint.darkened(0.45))


## Chấm lá.
func _dab(p: Pen, at: Vector2, r: float, c: Color) -> void:
	p.draw_set_transform(at, g.randf_range(-0.3, 0.3), Vector2(1.5, 0.8))
	p.draw_circle(Vector2.ZERO, r, Color(c, 0.78), true, -1.0, true)
	p.draw_set_transform(Vector2.ZERO)


func _tree(p: Pen, at: Vector2, s: float, c: Color) -> void:
	_stroke(p, [at, at + Vector2(1, -s * 0.5), at + Vector2(-1, -s)], s * 0.14 + 1.0, Color(INK, 0.8))
	for i in 7:
		_dab(p, at + Vector2(g.randf_range(-0.5, 0.5) * s, -s * g.randf_range(0.65, 1.35)), s * g.randf_range(0.16, 0.28), c.lerp(INK, g.randf_range(0.0, 0.4)))


func _mist(p: Pen, at: Vector2, r: Vector2, a: float) -> void:
	p.draw_texture_rect(soft, Rect2(at - r, r * 2.0), false, Color(0.96, 0.94, 0.87, a))


## Mây tường: các vòng cuộn viền mực nhạt.
func _cloud(p: Pen, at: Vector2, s: float) -> void:
	_mist(p, at, Vector2(3.4, 1.0) * s, 0.75)
	for i in 5:
		var c := at + Vector2((i - 2) * s * 0.62, -absf(sin(i * 1.9)) * s * 0.34)
		var r := s * (0.42 - 0.06 * absf(i - 2))
		p.draw_circle(c, r, Color(0.965, 0.95, 0.89, 0.92), true, -1.0, true)
		var S := PackedVector2Array()
		for q in 22:
			var t := q / 21.0
			var a := -PI * 1.02 + t * TAU * 0.86
			S.append(c + Vector2(cos(a), sin(a)) * r * (1.0 - 0.62 * maxf(t - 0.45, 0.0) / 0.55))
		_stroke(p, S, 1.7, Color(0.28, 0.33, 0.36, 0.55))
	_stroke(p, [at + Vector2(-2.6, 0.32) * s, at + Vector2(-1.0, 0.40) * s, at + Vector2(1.0, 0.36) * s, at + Vector2(2.8, 0.26) * s], 1.6, Color(0.28, 0.33, 0.36, 0.45))


## Một tầng mái cong.
func _roof(p: Pen, at: Vector2, w: float, h: float, c: Color) -> void:
	var up := h * 0.42
	var P := PackedVector2Array([at + Vector2(-w * 0.62, -up * 0.55), at + Vector2(-w * 0.40, 0), at + Vector2(w * 0.40, 0), at + Vector2(w * 0.62, -up * 0.55), at + Vector2(w * 0.24, -h * 0.72), at + Vector2(w * 0.17, -h), at + Vector2(-w * 0.17, -h), at + Vector2(-w * 0.24, -h * 0.72)])
	p.draw_colored_polygon(P, c)
	P.append(P[0])
	p.draw_polyline(P, Color(INK, 0.85), 1.5, true)
	for i in 5:
		var x := (i - 2) * 0.13 * w
		p.draw_line(at + Vector2(x * 0.7, -h * 0.9), at + Vector2(x * 1.5, -h * 0.08), Color(INK, 0.32), 1.0, true)


func _hall(p: Pen, at: Vector2, w: float, n: int, wall: Color, roof: Color) -> void:
	var y := at.y
	for i in n:
		var k := 1.0 - 0.20 * i
		var hh := w * 0.20 * k
		p.draw_rect(Rect2(at.x - w * 0.36 * k, y - hh, w * 0.72 * k, hh), wall)
		for j in 5:
			p.draw_line(Vector2(at.x + (j - 2) * w * 0.16 * k, y), Vector2(at.x + (j - 2) * w * 0.16 * k, y - hh), Color(INK, 0.6), 1.2, true)
		_roof(p, Vector2(at.x, y - hh), w * k, w * 0.24 * k, roof)
		y -= hh + w * 0.17 * k


func _river(p: Pen, pts: PackedVector2Array, w: float) -> void:
	var c := Curve2D.new()
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]) * 0.18
		c.add_point(pts[i], -d, d)
	var B := PackedVector2Array()
	for q in c.tessellate(5, 3.0):
		if _land(q) < -0.03:                 # tới biển thì thôi
			break
		B.append(q)
	for pass_ in 2:
		for i in B.size() - 1:
			var t := i / float(B.size() - 1)
			var ww := w * (0.25 + 0.95 * t)
			p.draw_line(B[i], B[i + 1], Color(0.20, 0.32, 0.36, 0.55) if pass_ == 0 else Color(0.70, 0.80, 0.79), ww + (2.6 if pass_ == 0 else 0.0), true)


# ---------- bức tranh ----------

func _paint(p: Pen) -> void:
	_river(p, [Vector2(1075, 300), Vector2(1060, 350), Vector2(1130, 400), Vector2(1200, 480), Vector2(1190, 600), Vector2(1270, 690), Vector2(1400, 740), Vector2(1530, 800), Vector2(1660, 830)], 11.0)
	_river(p, [Vector2(690, 285), Vector2(675, 400), Vector2(690, 480), Vector2(735, 580), Vector2(700, 690), Vector2(760, 780), Vector2(720, 900), Vector2(690, 1010)], 10.0)
	var list := []                         # [y, việc vẽ] rồi xếp từ xa tới gần
	var put := func(y: float, f: Callable) -> void: list.append([y, f])
	# Bắc Nguyên: rặng băng nhọn
	for i in 30:
		var x := g.randf_range(560, 1290)
		var y := g.randf_range(175, 335) + 30.0 * pow((x - 930) / 400.0, 2.0)
		var s := g.randf_range(0.7, 1.25) * lerpf(0.75, 1.15, (y - 175) / 160.0)
		if _land(Vector2(x, y)) < 0.06 or (absf(x - 805) < 78.0 and y > 230.0):
			continue
		put.call(y, func() -> void: _peak(p, Vector2(x, y), 118 * s, 118 * s, Color(0.42, 0.58, 0.70), 0))
	put.call(330.0, func() -> void: _spire(p, Vector2(805, 330)))
	# Tây Mạc: cồn cát, tháp chuông nghiêng
	for i in 22:
		var x := g.randf_range(270, 650)
		var y := g.randf_range(420, 720)
		if Vector2(x - 460, (y - 575) * 1.3).length() > 230.0 or _land(Vector2(x - 60, y)) < 0.03:
			continue
		var s := g.randf_range(0.8, 1.4)
		put.call(y, func() -> void: _dune(p, Vector2(x, y), 130 * s))
	put.call(590.0, func() -> void: _tower(p, Vector2(455, 590)))
	# Đông Thổ: cột đá vôi, thác, đảo bay
	for i in 34:
		var x := g.randf_range(1255, 1610)
		var y := g.randf_range(400, 720)
		if Vector2(x - 1430, (y - 560) * 1.05).length() > 205.0 or _land(Vector2(x, y)) < 0.05:
			continue
		var s := g.randf_range(0.75, 1.3)
		var fall := i % 6 == 0
		put.call(y, func() -> void:
			_peak(p, Vector2(x, y), 62 * s, 142 * s, Color(0.27, 0.50, 0.46), 1)
			if fall:
				for q in 3:
					_stroke(p, [Vector2(x - 6 + q * 3, y - 112 * s), Vector2(x - 6 + q * 3.4, y - 60 * s), Vector2(x - 7 + q * 4, y - 8)], 2.6, Color(0.97, 0.98, 0.96, 0.9))
				_mist(p, Vector2(x, y), Vector2(46, 18), 0.8))
	# Nam Cương: rừng già, cây thần chết khô
	for i in 150:
		var x := g.randf_range(560, 1290)
		var y := g.randf_range(770, 985)
		if Vector2((x - 925) / 365.0, (y - 880) / 108.0).length() > 1.0 or _land(Vector2(x, y)) < 0.02:
			continue
		put.call(y, func() -> void: _tree(p, Vector2(x, y), g.randf_range(18, 34), Color(0.10, 0.27, 0.19).lerp(Color(0.22, 0.38, 0.20), g.randf())))
	put.call(905.0, func() -> void: _world_tree(p, Vector2(935, 905)))
	# Trung Châu: núi thềm, cung điện, Thiên Đạo Tháp
	for e: Array in [[820, 545, 1.2], [1080, 550, 1.15], [885, 500, 1.0], [1022, 497, 1.0], [760, 600, 0.9], [1130, 606, 0.9]]:
		put.call(float(e[1]), func() -> void: _peak(p, Vector2(e[0], e[1]), 150 * float(e[2]), 80 * float(e[2]), Color(0.47, 0.55, 0.46), 2))
	put.call(552.0, func() -> void: _pagoda(p, Vector2(950, 552)))
	for e: Array in [[846, 604, 74, 2], [1058, 606, 74, 2], [950, 622, 96, 2]]:
		put.call(float(e[1]), func() -> void: _hall(p, Vector2(e[0], e[1]), float(e[2]), e[3], Color(0.93, 0.87, 0.74), Color(0.80, 0.57, 0.22)))
	# Bất Tử Sơn
	for e: Array in [[1400, 236, 0.9], [1498, 244, 0.85], [1448, 256, 1.35]]:
		put.call(float(e[1]), func() -> void: _peak(p, Vector2(e[0], e[1]), 120 * float(e[2]), 112 * float(e[2]), Color(0.13, 0.12, 0.15), 0 if e[2] > 1.0 else 2))
	list.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for e: Array in list:
		(e[1] as Callable).call()
	for e: Array in [[1330, 372, 0.95], [1545, 420, 0.75], [1605, 600, 0.6]]:      # đảo bay
		_isle(p, Vector2(e[0], e[1]), float(e[2]))
	for e: Array in [[700, 352, 24], [1165, 345, 26], [640, 430, 20], [1230, 520, 22], [1300, 742, 24], [812, 660, 24], [1092, 668, 26], [950, 672, 30], [640, 760, 22], [1250, 850, 22], [1545, 742, 20], [318, 655, 18], [1390, 292, 18], [1540, 290, 18], [955, 415, 20]]:
		_cloud(p, Vector2(e[0], e[1]), float(e[2]))
	for i in 26:
		_mist(p, Vector2(g.randf_range(300, 1600), g.randf_range(250, 900)), Vector2(g.randf_range(60, 130), g.randf_range(14, 30)), g.randf_range(0.15, 0.42))
	_whirl(p, Vector2(1735, 850))
	for e: Array in [[215, 300], [1700, 420], [330, 910], [1380, 985]]:
		_boat(p, Vector2(e[0], e[1]))
	for i in 7:                            # đàn hạc
		var c := Vector2(1200 + i * 21, 330 - absf(i - 3) * -9 - 20)
		_stroke(p, [c + Vector2(-9, -5), c + Vector2(-3, -1), c, c + Vector2(3, -1), c + Vector2(9, -5)], 1.8, Color(INK, 0.75))


func _dune(p: Pen, at: Vector2, w: float) -> void:
	var L := PackedVector2Array()
	for i in 21:
		var t := i / 20.0
		L.append(at + Vector2((t - 0.5) * w, -sin(pow(t, 1.35) * PI) * w * 0.20))
	for i in 20:
		var c := Color(0.86, 0.67, 0.37) if i < 12 else Color(0.62, 0.42, 0.22)
		p.draw_polygon(PackedVector2Array([L[i], L[i + 1], Vector2(L[i + 1].x, at.y + w * 0.05), Vector2(L[i].x, at.y + w * 0.05)]), PackedColorArray([Color(c, 0.95), Color(c, 0.95), Color(c, 0.0), Color(c, 0.0)]))
	_stroke(p, L, 2.0, Color(0.30, 0.19, 0.10, 0.75))
	for k in 3:
		var S := PackedVector2Array()
		for i in range(3, 13):
			S.append(L[i] + Vector2(k * 2.0, 5.0 + k * 5.0))
		_stroke(p, S, 1.0, Color(0.36, 0.23, 0.12, 0.32))


func _tower(p: Pen, at: Vector2) -> void:
	p.draw_set_transform(at, 0.13)
	for i in 6:
		var k := 1.0 - 0.10 * i
		p.draw_rect(Rect2(-21 * k, -24 - i * 24, 42 * k, 24), Color(0.42, 0.33, 0.22))
		p.draw_line(Vector2(-9, -4 - i * 24), Vector2(-9, -18 - i * 24), Color(INK, 0.8), 6.0 * k, true)
		_roof(p, Vector2(0, -22 - i * 24), 66 * k, 13, Color(0.31, 0.38, 0.30))
	p.draw_line(Vector2(0, -156), Vector2(0, -182), Color(INK, 0.9), 3.0, true)
	p.draw_set_transform(Vector2.ZERO)
	_dune(p, at + Vector2(-34, 9), 110)
	_dune(p, at + Vector2(44, 16), 120)


func _spire(p: Pen, at: Vector2) -> void:
	for e: Array in [[-24, 0.66], [25, 0.56], [0, 1.0]]:
		var h: float = 172 * e[1]
		var x := at.x + float(e[0])
		var w: float = 19 * e[1] + 5
		p.draw_polygon(PackedVector2Array([Vector2(x, at.y - h), Vector2(x - w, at.y - h * 0.62), Vector2(x - w * 0.8, at.y), Vector2(x, at.y + 5)]), PackedColorArray([Color(0.92, 0.98, 1.0), Color(0.72, 0.88, 0.95), Color(0.62, 0.80, 0.90, 0.6), Color(0.62, 0.80, 0.90, 0.6)]))
		p.draw_polygon(PackedVector2Array([Vector2(x, at.y - h), Vector2(x + w, at.y - h * 0.62), Vector2(x + w * 0.8, at.y), Vector2(x, at.y + 5)]), PackedColorArray([Color(0.55, 0.76, 0.88), Color(0.36, 0.58, 0.74), Color(0.30, 0.50, 0.66, 0.6), Color(0.30, 0.50, 0.66, 0.6)]))
		p.draw_polyline(PackedVector2Array([Vector2(x - w * 0.8, at.y), Vector2(x - w, at.y - h * 0.62), Vector2(x, at.y - h), Vector2(x + w, at.y - h * 0.62), Vector2(x + w * 0.8, at.y)]), Color(INK, 0.75), 1.7, true)
		p.draw_line(Vector2(x, at.y - h), Vector2(x, at.y), Color(INK, 0.35), 1.2, true)


func _pagoda(p: Pen, at: Vector2) -> void:
	_mist(p, at + Vector2(0, -120), Vector2(120, 190), 0.75)
	for i in 11:
		var k := 1.0 - 0.055 * i
		p.draw_rect(Rect2(at.x - 23 * k, at.y - 23 - i * 21, 46 * k, 22), Color(0.965, 0.95, 0.90))
		p.draw_rect(Rect2(at.x + 6 * k, at.y - 23 - i * 21, 17 * k, 22), Color(0.70, 0.72, 0.72, 0.7))
		p.draw_line(Vector2(at.x, at.y - 5 - i * 21), Vector2(at.x, at.y - 15 - i * 21), Color(INK, 0.75), 5.0 * k, true)
		_roof(p, Vector2(at.x, at.y - 21 - i * 21), 74 * k, 11, Color(0.84, 0.62, 0.26))
	p.draw_line(at + Vector2(0, -240), at + Vector2(0, -282), Color(0.70, 0.48, 0.16), 4.0, true)
	p.draw_circle(at + Vector2(0, -284), 6.0, Color(0.95, 0.78, 0.36), true, -1.0, true)
	_cloud(p, at + Vector2(-46, -128), 17)
	_cloud(p, at + Vector2(48, -182), 15)


func _world_tree(p: Pen, at: Vector2) -> void:
	_mist(p, at + Vector2(0, -90), Vector2(150, 130), 0.55)
	var grow: Array[Callable] = []
	var limb := func(a: Vector2, dir: float, long: float, w: float, deep: int) -> void:
		var S := PackedVector2Array()
		var q := a
		var d := dir
		for i in 9:
			S.append(q)
			q += Vector2(cos(d), sin(d)) * long / 8.0
			d += g.randf_range(-0.20, 0.20)
		for i in 8:
			p.draw_line(S[i], S[i + 1], Color(0.20, 0.155, 0.13), lerpf(w, w * 0.55, i / 7.0), true)
		for i in 8:
			p.draw_line(S[i] + Vector2(-w * 0.18, 0), S[i + 1] + Vector2(-w * 0.12, 0), Color(0.55, 0.47, 0.38, 0.55), lerpf(w, w * 0.5, i / 7.0) * 0.22, true)
		if deep > 0:
			for k in 3:
				grow[0].call(S[8 - k * 2], dir + [-0.55, 0.60, -0.10][k] + g.randf_range(-0.15, 0.15), long * g.randf_range(0.58, 0.74), w * 0.52, deep - 1)
	grow.append(limb)
	limb.call(at, -PI / 2, 92.0, 46.0, 4)
	for s: float in [-1.0, -0.45, 0.4, 1.0]:
		_stroke(p, [at + Vector2(s * 9, -16), at + Vector2(s * 26, 0), at + Vector2(s * 54, 11)], 15.0, Color(0.20, 0.155, 0.13))


func _isle(p: Pen, at: Vector2, s: float) -> void:
	_mist(p, at + Vector2(0, 26 * s), Vector2(80, 34) * s, 0.75)
	var P := PackedVector2Array([at + Vector2(-48, 0) * s, at + Vector2(-28, -7) * s, at + Vector2(10, -9) * s, at + Vector2(48, 0) * s, at + Vector2(26, 26) * s, at + Vector2(8, 58) * s, at + Vector2(-6, 40) * s, at + Vector2(-26, 24) * s])
	p.draw_polygon(P, PackedColorArray([Color(0.42, 0.60, 0.48), Color(0.45, 0.63, 0.50), Color(0.45, 0.63, 0.50), Color(0.36, 0.52, 0.44), Color(0.42, 0.42, 0.38), Color(0.30, 0.31, 0.31), Color(0.44, 0.44, 0.40), Color(0.56, 0.55, 0.48)]))
	P.append(P[0])
	p.draw_polyline(P, Color(INK, 0.85), 1.8, true)
	for i in 4:
		_stroke(p, [at + Vector2(-24 + i * 15, 4) * s, at + Vector2(-19 + i * 12, 16) * s, at + Vector2(-12 + i * 9, 28) * s], 1.6, Color(INK, 0.45))
	_hall(p, at + Vector2(4, -6) * s, 36 * s, 2, Color(0.90, 0.86, 0.76), Color(0.27, 0.48, 0.46))
	_tree(p, at + Vector2(-30, -5) * s, 17 * s, Color(0.14, 0.32, 0.24))
	_stroke(p, [at + Vector2(33, 1) * s, at + Vector2(35, 30) * s, at + Vector2(36, 66) * s], 3.4, Color(0.97, 0.98, 0.96, 0.9))


func _whirl(p: Pen, at: Vector2) -> void:
	for k in 4:
		var S := PackedVector2Array()
		for i in 46:
			var t := i / 45.0
			var a := t * TAU * 1.5 + k * TAU / 4.0
			S.append(at + Vector2(cos(a) * 92.0, sin(a) * 42.0) * pow(1.0 - t, 0.8))
		_stroke(p, S, 4.0, Color(0.12, 0.25, 0.32, 0.62))
		for i in S.size():
			S[i] += Vector2(0, -3)
		_stroke(p, S, 1.6, Color(0.93, 0.96, 0.92, 0.75))
	p.draw_texture_rect(soft, Rect2(at - Vector2(34, 16), Vector2(68, 32)), false, Color(0.04, 0.10, 0.15, 0.9))


func _boat(p: Pen, at: Vector2) -> void:
	_stroke(p, [at + Vector2(-20, -3), at + Vector2(-8, 4), at + Vector2(8, 4), at + Vector2(22, -5)], 6.0, Color(0.26, 0.19, 0.13, 0.9))
	p.draw_polygon(PackedVector2Array([at + Vector2(2, 0), at + Vector2(0, -36), at + Vector2(16, -28), at + Vector2(17, -5)]), PackedColorArray([Color(0.86, 0.76, 0.56), Color(0.92, 0.84, 0.66), Color(0.80, 0.66, 0.45), Color(0.78, 0.62, 0.42)]))
	for i in 3:
		p.draw_line(at + Vector2(1, -8 - i * 9), at + Vector2(16.5, -9 - i * 7), Color(INK, 0.5), 1.0, true)
	p.draw_line(at + Vector2(1, 2), at + Vector2(-1, -40), Color(INK, 0.85), 1.8, true)
