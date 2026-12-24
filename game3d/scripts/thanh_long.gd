class_name ThanhLong
extends Node3D
## Thanh long khổng lồ: thân uốn theo 32 điểm, đầu có hàm há, sừng nhánh, bờm và râu bay, bốn chân vuốt.
## Vẽ sau lớp phủ giông (đi hàng trong suốt nhưng vẫn ghi chiều sâu) nên vẫn rực giữa trời tối.

const LONG := 92.0
const GIRTH := 2.25
const HEAD := 4.1
const N := 32

static var _g := {}
var body := MeshInstance3D.new()
var head := MeshInstance3D.new()
var jaw := MeshInstance3D.new()
var legs: Array[MeshInstance3D] = []
var skin: ShaderMaterial
var mat: ShaderMaterial
var pts := PackedVector3Array()
var sides := PackedVector3Array()
var eyes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var maw := Vector3.ZERO
var size := 1.0                    # nhỏ lại khi người chơi tự hóa rồng


static func warm() -> void:
	if _g.is_empty():
		_body_mesh()
		_head_mesh()
		_leg_mesh()


func _init(noise: Texture2D) -> void:
	warm()
	pts.resize(N)
	sides.resize(N)
	skin = _mat("rong", noise)
	mat = _mat("rong_dau", noise)
	skin.set_shader_parameter("girth", GIRTH)
	_put(body, _g["than"], skin)
	body.custom_aabb = AABB(Vector3.ONE * -400.0, Vector3.ONE * 800.0)
	_put(head, _g["dau"], mat)
	_put(jaw, _g["ham"], mat)
	for i in 4:
		legs.append(MeshInstance3D.new())
		_put(legs[i], _g["chan"], mat)


func _mat(n: String, noise: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % n)
	m.set_shader_parameter("noise", noise)
	return m


func _put(m: MeshInstance3D, mesh: Mesh, a: Material) -> void:
	m.mesh = mesh
	m.material_override = a
	m.sorting_offset = -80.0
	add_child(m)


## Đổi cỡ cả con.
func resize(k: float) -> void:
	size = k
	skin.set_shader_parameter("girth", GIRTH * k)


## Thân ít khúc hơn, cho lúc cả đàn rồng cùng bay.
func light() -> void:
	if not _g.has("than_nhe"):
		_body_mesh("than_nhe", 130, 10, 110)
	body.mesh = _g["than_nhe"]
	if not _g.has("dau_nhe"):
		_g["dau_nhe"] = load("res://assets/skill/rong_dau_nhe.res")
		_g["ham_nhe"] = load("res://assets/skill/rong_ham_nhe.res")
	head.mesh = _g["dau_nhe"]
	jaw.mesh = _g["ham_nhe"]
	for n: MeshInstance3D in [body, head, jaw] + legs:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Khúc nào sát máy quay thì tan ra cho khỏi che mắt.
func near_cut(far: float) -> void:
	for a: ShaderMaterial in [skin, mat]:
		a.set_shader_parameter("cut", far)


## Bay giữa trời quang thì vảy sáng màu ngọc, không để tối như trong mây giông.
func day(k: float) -> void:
	for a: ShaderMaterial in [skin, mat]:
		a.set_shader_parameter("day", k)


## Nhuộm sang màu khác, dùng cho giao long vàng.
func dye(c: Color) -> void:
	for a: ShaderMaterial in [skin, mat]:
		a.set_shader_parameter("dye", Vector4(c.r, c.g, c.b, 1.0))


## Hướng ánh sáng ngược từ khe mây.
func moon(d: Vector3) -> void:
	for a: ShaderMaterial in [skin, mat]:
		a.set_shader_parameter("moon", d.normalized())


func fade(k: float, power: float) -> void:
	for a: ShaderMaterial in [skin, mat]:
		a.set_shader_parameter("fade", k)
		a.set_shader_parameter("power", power)


## Đặt thân theo pts (0 là gáy). look: hướng mặt; open: độ há hàm 0..1.
func lay(first: Vector3, look: Vector3, open: float, now: float) -> void:
	var side := first
	for i in N:
		var tan := (pts[maxi(i - 1, 0)] - pts[mini(i + 1, N - 1)]).normalized()
		var want := tan.cross(Vector3.UP)
		if want.length() > 0.25:
			side = side.lerp(want.normalized(), 0.45)
		side = (side - tan * side.dot(tan)).normalized()
		sides[i] = side
	skin.set_shader_parameter("path", pts)
	skin.set_shader_parameter("side", sides)
	var x := look.cross(Vector3.UP)
	x = x.normalized() if x.length() > 0.2 else sides[0]
	x = (x + sides[0] * 0.25).normalized()
	x = (x - look * x.dot(look)).normalized()
	var b := Basis(x, x.cross(look), -look)
	var at := pts[0] + look * 0.72 * HEAD * size
	head.transform = Transform3D(b.scaled(Vector3.ONE * HEAD * size), at)
	# hàm trên hất lên một ít, hàm dưới mở nhiều
	jaw.transform = head.transform * Transform3D(Basis(Vector3.RIGHT, -open * 0.72), Vector3(0, -0.10, 0.12))
	head.transform = head.transform * Transform3D(Basis(Vector3.RIGHT, open * 0.16), Vector3.ZERO)
	eyes = [head.transform * Vector3(-0.36, 0.23, -0.46), head.transform * Vector3(0.36, 0.23, -0.46)]
	maw = head.transform * Vector3(0, -0.22, -1.0)
	for i in 4:
		var k := 7 if i < 2 else 17
		var f := (pts[k] - pts[k + 1]).normalized()
		var s := 1.0 if i % 2 == 0 else -1.0
		var y := sides[k].cross(f)
		var swing := sin(now * 4.0 + i * 1.9) * 0.30
		var bb := Basis(sides[k] * s, y, -f) * Basis(Vector3.RIGHT, swing - 0.15) * Basis(Vector3.BACK, sin(now * 3.1 + i) * 0.12)
		legs[i].transform = Transform3D(bb.scaled(Vector3.ONE * GIRTH * size * 1.75), pts[k] + sides[k] * s * GIRTH * size * 0.55 - y * GIRTH * size * 0.30)


# ---------- dựng khối ----------

static func _body_mesh(name_ := "than", RINGS := 480, K := 22, FIN := 420) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(0, 0, 0))
	for i in RINGS + 1:
		for k in K + 1:
			var a := TAU * k / K
			st.set_normal(Vector3(cos(a), sin(a), 0))
			st.add_vertex(Vector3(cos(a), sin(a), float(i) / RINGS))
	for i in RINGS:
		for k in K:
			var o := i * (K + 1) + k
			for j: int in [o, o + K + 1, o + K + 2, o, o + K + 2, o + 1]:
				st.add_index(j)
	var base := (RINGS + 1) * (K + 1)
	# bờm lưng: năm dải lông xòe nhẹ, mỗi dải bốn nấc cao. COLOR: r = 1, g = nấc, b = độ xòe
	for lane in 5:
		for i in FIN + 1:
			for y in 4:
				st.set_color(Color(1, y / 3.0, lane / 4.0))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(0, 0, 0.015 + 0.98 * i / FIN))
		for i in FIN:
			for y in 3:
				var o := base + i * 4 + y
				for j: int in [o, o + 1, o + 5, o, o + 5, o + 4]:
					st.add_index(j)
		base += (FIN + 1) * 4
	_g[name_] = st.commit()


# COLOR.a: 1 da vảy, 0.8 lông, 0.6 sừng răng, 0.4 trong miệng, 0 phát sáng
const SKIN := Color(0.060, 0.270, 0.240, 1.0)
const PALE := Color(0.42, 0.37, 0.20, 1.0)
const IVORY := Color(0.60, 0.50, 0.30, 0.6)
const HORN := Color(0.270, 0.215, 0.135, 0.6)
const HORN_TIP := Color(0.78, 0.68, 0.46, 0.6)
const TOOTH := Color(0.82, 0.78, 0.64, 0.6)
const MOUTH := Color(0.16, 0.030, 0.034, 0.4)
const EYE := Color(1.0, 0.74, 0.22, 0.0)


static func _row(h: BachHo.Khoi, rows: Array, n: int, paint: Callable, x := 0.0, slant := 0.0, sub := 3) -> void:
	var at := h.v.size()
	BachHo._long(h, rows, n, paint, x, 0, sub, slant)
	for i in range(at, h.v.size()):
		h.we[i * 4] = 0.0          # xương thịt thì gió không lay


## Sợi dẹt thuôn nhọn, càng ra ngọn càng bay mạnh.
static func _strand(h: BachHo.Khoi, line: Array, wide: float, flat: float, a: Color, b: Color, loose := 1.0, M := 9) -> void:
	var c := Curve3D.new()
	c.bake_interval = 0.05
	for i in line.size():
		var a0: Vector3 = line[maxi(i - 1, 0)]
		var b0: Vector3 = line[mini(i + 1, line.size() - 1)]
		var d := (b0 - a0).normalized() / 3.0
		c.add_point(line[i], -d * a0.distance_to(line[i]), d * b0.distance_to(line[i]))
	var rows := []
	for i in M + 1:
		var k := i / float(M)
		var p := c.sample_baked(c.get_baked_length() * k, true)
		var q := c.sample_baked(c.get_baked_length() * minf(k + 0.05, 1.0), true)
		var d := (q - p).normalized() if k < 0.95 else (p - (rows[-1][0] as Vector3)).normalized()
		var out := Vector3(p.x, p.y, 0).normalized()
		var x := d.cross(out).normalized()
		var r := maxf(sin(PI * clampf(0.18 + k * 0.82, 0.0, 1.0)), 0.015)
		rows.append([p, x * wide * r, d.cross(x) * flat * r, [0, k * k * loose]])
	var at := h.v.size()
	h.skin(rows, 5, func(_p: Vector3, _a: float) -> Color: return a)
	for i in range(at, h.v.size()):
		var k := float((i - at) / 5) / M
		h.c[i] = Color(a.lerp(b, smoothstep(0.35, 1.0, k)), 0.8)


## Nanh vuốt cong trơn, không có đốt.
static func _horn_free(h: BachHo.Khoi, line: Array, rad: Array, steps: int) -> void:
	var at := h.v.size()
	var rows := []
	for i in steps + 1:
		var f := i / float(steps) * (line.size() - 1)
		var j := mini(int(f), line.size() - 2)
		var a: Vector3 = line[j]
		var b: Vector3 = line[j + 1]
		var p := a.cubic_interpolate(b, line[maxi(j - 1, 0)], line[mini(j + 2, line.size() - 1)], f - j)
		var d := (b - a).lerp((line[mini(j + 2, line.size() - 1)] as Vector3) - b, (f - j) * 0.5).normalized()
		var x := d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.BACK).normalized()
		var r := lerpf(rad[j], rad[j + 1], f - j)
		rows.append([p, x * r, d.cross(x) * r, [0, 0.0]])
	h.skin(rows, 9, func(_p: Vector3, _a: float) -> Color: return TOOTH)
	for i in range(at, h.v.size()):
		h.c[i] = Color(Color(0.36, 0.26, 0.14).lerp(TOOTH, smoothstep(0.05, 0.45, float((i - at) / 9) / steps)), 0.6)


static func _near(p: Vector3, a: Vector3, b: Vector3) -> float:
	var d := b - a
	return p.distance_to(a + d * clampf((p - a).dot(d) / d.length_squared(), 0.0, 1.0))


static func _bump(d: float, r: float) -> float:
	return exp(-d * d / (r * r))


## Nặn đầu từ khối trơn: sống mũi nhọn, gò mày gồ, hốc mắt lõm, gò má, cánh mũi, môi nhếch, nếp nhăn gầm gừ.
static func _sculpt(p: Vector3) -> Vector3:
	var s := signf(p.x)
	var q := Vector3(absf(p.x), p.y, p.z)
	var up := smoothstep(-0.02, 0.22, q.y - lerpf(0.0, 0.14, smoothstep(-1.0, 0.0, q.z)))
	q.x *= 1.0 - 0.40 * up * smoothstep(0.35, -0.5, q.z)
	q.y += 0.055 * _bump(q.x, 0.06) * smoothstep(-1.95, -1.6, q.z) * smoothstep(0.1, -0.4, q.z)
	var o := Vector3(q.x, (q.y - 0.05) * 1.1, 0).normalized()
	q += (o * 0.5 + Vector3(0.35, 0.75, 0)) * 0.13 * _bump(_near(q, Vector3(0.17, 0.27, -0.92), Vector3(0.40, 0.42, -0.05)), 0.11)
	q -= Vector3(0.85, 0.25, 0) * 0.10 * _bump(q.distance_to(Vector3(0.31, 0.23, -0.44)), 0.13)
	q += Vector3(0.9, 0.05, 0) * 0.10 * _bump(_near(q, Vector3(0.25, 0.04, -0.90), Vector3(0.50, 0.06, 0.15)), 0.085)
	q -= Vector3(0.9, 0, 0) * 0.045 * _bump(_near(q, Vector3(0.24, 0.13, -1.45), Vector3(0.26, 0.15, -0.80)), 0.07)
	q += Vector3(0.55, 0.65, -0.1) * 0.085 * _bump(q.distance_to(Vector3(0.13, 0.07, -1.80)), 0.09)
	q -= Vector3(0.3, 0.6, -0.5) * 0.06 * _bump(q.distance_to(Vector3(0.135, 0.075, -1.90)), 0.045)
	q.y -= 0.030 * _bump(q.x, 0.025) * smoothstep(-1.75, -1.95, q.z)
	q += Vector3(0.9, -0.1, 0) * 0.05 * _bump(_near(q, Vector3(0.16, -0.11, -1.80), Vector3(0.40, -0.13, -0.10)), 0.05)
	q += o * 0.016 * sin(q.z * 46.0 + q.y * 14.0) * smoothstep(-1.62, -1.45, q.z) * smoothstep(-0.55, -0.85, q.z) * smoothstep(0.0, 0.08, q.y)
	return Vector3(q.x * s, q.y, q.z)


## Sừng có đốt, nâu đỏ ở gốc, ngọn trong màu lục.
static func _horn(h: BachHo.Khoi, line: Array, rad: Array, steps: int, tipped := 1.0, n := 10) -> void:
	var c := Curve3D.new()
	c.bake_interval = 0.03
	for i in line.size():
		var a0: Vector3 = line[maxi(i - 1, 0)]
		var b0: Vector3 = line[mini(i + 1, line.size() - 1)]
		var d := (b0 - a0).normalized() / 3.0
		c.add_point(line[i], -d * a0.distance_to(line[i]), d * b0.distance_to(line[i]))
	var full := c.get_baked_length()
	var rows := []
	for i in steps + 1:
		var k := i / float(steps)
		var p := c.sample_baked(full * k, true)
		var d := (c.sample_baked(minf(full * k + 0.04, full), true) - c.sample_baked(maxf(full * k - 0.04, 0.0), true)).normalized()
		var f := k * (rad.size() - 1)
		var j := mini(int(f), rad.size() - 2)
		var r: float = lerpf(rad[j], rad[j + 1], f - j) * (1.0 + 0.16 * (1.0 - fmod(i, 3) / 2.0) * (1.0 - k * 0.8))
		var x := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.BACK).normalized()
		rows.append([p, x * r, d.cross(x) * r, [0, 0.0]])
	var at := h.v.size()
	h.skin(rows, n, func(_p: Vector3, _a: float) -> Color: return HORN)
	for i in range(at, h.v.size()):
		var k := float((i - at) / n) / steps
		h.c[i] = Color(HORN.lerp(HORN_TIP, smoothstep(0.20, 0.95, k) * tipped), 0.6)


## Ép tỉ lệ cả đầu: mõm ngắn lại, dày và rộng hơn, gò má bè ra.
static func _squash(h: BachHo.Khoi, dz: float) -> void:
	for i in h.v.size():
		var p := h.v[i]
		var z := p.z + dz
		var k := smoothstep(-0.35, -1.15, z) * smoothstep(1.4, 0.7, absf(p.x))
		p.y *= 1.0 + 0.48 * k
		p.x *= 1.0 + 0.10 * k + 0.12 * _bump(z, 0.55) * smoothstep(0.9, 0.5, absf(p.x))
		if z < -0.35:
			p.z = -0.35 + (z + 0.35) * 0.64 - dz
		h.v[i] = p


static func _lip(z: float) -> float:
	return lerpf(0.165, 0.36, smoothstep(-1.90, -0.1, z))


static func _head_mesh() -> void:
	var h := BachHo.Khoi.new()
	_row(h, [[1.15, 0.02, 0.30, 0.30], [0.85, 0.05, 0.40, 0.38], [0.50, 0.12, 0.49, 0.43], [0.20, 0.17, 0.52, 0.41], [-0.12, 0.15, 0.46, 0.35], [-0.42, 0.10, 0.37, 0.28], [-0.82, 0.05, 0.285, 0.205], [-1.20, 0.01, 0.230, 0.165], [-1.50, 0.00, 0.205, 0.155], [-1.72, -0.015, 0.205, 0.140], [-1.90, -0.050, 0.185, 0.100], [-2.04, -0.085, 0.140, 0.060], [-2.12, -0.105, 0.070, 0.030], [-2.14, -0.110, 0.004, 0.004]], 52, func(p: Vector3, a: float) -> Color:
		return MOUTH if p.z < 0.05 and p.z > -1.90 and cos(a) < -0.76 else SKIN, 0.0, 0.0, 9)
	for i in h.v.size():
		var p := _sculpt(h.v[i])
		h.v[i] = p
		if h.c[i].a > 0.9:
			var c := SKIN.lerp(PALE, 0.75 * smoothstep(0.02, -0.14, p.y - 0.06 * smoothstep(-0.9, 0.0, p.z)))
			c = c.lerp(HORN, 0.55 * smoothstep(0.12, 0.02, absf(p.x)) * smoothstep(0.08, 0.16, p.y) * smoothstep(0.0, -0.5, p.z))
			c = c.lerp(Color(0.46, 0.36, 0.13), 0.75 * _bump(p.x, 0.10) * smoothstep(0.02, -0.25, p.z) * smoothstep(-1.0, -0.5, p.z))
			c = c.lerp(Color(0.13, 0.22, 0.17), 0.6 * smoothstep(-1.78, -1.95, p.z))
			c = c.darkened(0.75 * _bump(Vector3(absf(p.x), p.y, p.z).distance_to(Vector3(0.142, 0.06, -1.91)), 0.06) + 0.6 * _bump(Vector3(absf(p.x), p.y, p.z).distance_to(Vector3(0.28, 0.23, -0.46)), 0.13))
			h.c[i] = Color(c, 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for sx: float in [-1.0, 1.0]:
		var m := Vector3(sx, 1, 1)
		# mắt xếch
		_row(h, [[-0.25, 0.305, 0.004, 0.004], [-0.33, 0.288, 0.080, 0.054], [-0.47, 0.242, 0.116, 0.074], [-0.62, 0.186, 0.092, 0.050], [-0.74, 0.145, 0.004, 0.004]], 14, func(_p: Vector3, _a: float) -> Color: return EYE, sx * 0.268, sx * 0.25, 5)
		_row(h, [[-1.80, 0.105, 0.003, 0.003], [-1.85, 0.085, 0.022, 0.014], [-1.91, 0.052, 0.034, 0.020], [-1.97, 0.018, 0.022, 0.014], [-2.01, -0.005, 0.003, 0.003]], 12, func(_p: Vector3, _a: float) -> Color: return Color(0.012, 0.012, 0.012, 0.4), sx * 0.142, sx * -0.55, 4)
		# mí trên cụp xuống phía mũi cho mắt dữ
		_row(h, [[-0.15, 0.415, 0.004, 0.004], [-0.30, 0.398, 0.090, 0.045], [-0.45, 0.345, 0.116, 0.046], [-0.60, 0.268, 0.090, 0.036], [-0.76, 0.190, 0.004, 0.004]], 16, func(_p: Vector3, _a: float) -> Color: return SKIN.darkened(0.35), sx * 0.262, sx * 0.05, 5)
		# răng trên: nanh cong, chiếc dài chiếc ngắn
		for i in 10:
			var z := -1.86 + i * 0.165 + 0.02 * sin(i * 5.1)
			var big: float = [0.075, 0.40, 0.060, 0.085, 0.21, 0.055, 0.10, 0.050, 0.075, 0.045][i]
			var x := sx * _lip(z)
			var r := 0.017 + big * 0.105
			var lean := 0.03 * sin(i * 3.7)
			_horn_free(h, [Vector3(x * 0.98, -0.07, z), Vector3(x * 1.08, -0.11 - big * 0.38, z - 0.10 * big), Vector3(x * 1.09, -0.11 - big * 0.74, z - 0.02 * big + lean), Vector3(x * 1.02, -0.11 - big, z + 0.20 * big + lean)], [r, r * 0.86, r * 0.52, 0.002], 12 if big > 0.15 else 5)
		# sừng mọc liền từ gò mày, vươn cao ra sau, có nhánh
		_horn(h, [Vector3(0.25, 0.34, -0.12) * m, Vector3(0.33, 0.62, 0.14) * m, Vector3(0.50, 1.02, 0.62) * m, Vector3(0.76, 1.58, 1.04) * m, Vector3(1.08, 2.28, 1.26) * m, Vector3(1.34, 3.08, 1.14) * m, Vector3(1.36, 3.90, 0.74) * m], [0.150, 0.172, 0.156, 0.126, 0.094, 0.058, 0.004], 60, 1.0, 14)
		_horn(h, [Vector3(0.52, 1.06, 0.66) * m, Vector3(0.62, 1.24, 1.30) * m, Vector3(0.88, 1.58, 1.98) * m, Vector3(1.16, 2.16, 2.44) * m, Vector3(1.30, 2.70, 2.56) * m], [0.125, 0.100, 0.074, 0.042, 0.004], 36, 1.0, 10)
		_horn(h, [Vector3(0.80, 1.68, 1.08) * m, Vector3(1.26, 1.90, 1.12) * m, Vector3(1.74, 2.36, 0.98) * m, Vector3(1.98, 2.96, 0.72) * m], [0.100, 0.076, 0.044, 0.004], 27, 1.0, 9)
		_horn(h, [Vector3(1.12, 2.40, 1.26) * m, Vector3(1.24, 2.72, 1.70) * m, Vector3(1.54, 3.24, 1.98) * m, Vector3(1.62, 3.64, 1.98) * m], [0.076, 0.056, 0.032, 0.004], 21, 1.0, 8)
		_horn(h, [Vector3(1.32, 3.02, 1.16) * m, Vector3(1.70, 3.36, 1.10) * m, Vector3(1.94, 3.90, 0.86) * m], [0.056, 0.036, 0.004], 15, 1.0, 8)
		# hàng gai trên gò mày và gai má vuốt ra sau
		for i in 5:
			var o := Vector3(0.27 + 0.055 * i, 0.40 + 0.055 * i, -0.66 + i * 0.17)
			_horn(h, [o * m, (o + Vector3(0.06, 0.10, 0.08)) * m, (o + Vector3(0.10, 0.15 + 0.02 * i, 0.24 + 0.03 * i)) * m], [0.045, 0.030, 0.003], 6, 0.5, 6)
		# tai lá và diềm má tua ra như lửa
		_strand(h, [Vector3(0.44, 0.34, 0.05) * m, Vector3(0.78, 0.50, 0.10) * m, Vector3(1.12, 0.74, 0.34) * m, Vector3(1.38, 1.10, 0.66) * m], 0.110, 0.045, Color(0.10, 0.12, 0.08), Color(0.40, 0.38, 0.24), 0.15, 14)
		for i in 40:
			var a := lerpf(1.05, 2.75, fmod(i * 0.618, 1.0))
			var z := lerpf(-0.30, 0.55, fmod(i * 0.382, 1.0))
			var o := Vector3(sin(a) * 0.47, 0.08 + cos(a) * 0.36, z)
			var l := 0.75 + 0.55 * fmod(i * 0.27, 1.0)
			_strand(h, [o * m, (o + Vector3(sin(a) * 0.20, cos(a) * 0.14, 0.10) * l) * m, (o + Vector3(sin(a) * 0.46, cos(a) * 0.30 + 0.03, 0.34) * l) * m, (o + Vector3(sin(a) * 0.62, cos(a) * 0.32 + 0.20, 0.72) * l) * m], 0.055, 0.020, Color(0.035, 0.14, 0.14), Color(0.26, 0.48, 0.42) if i % 4 else Color(0.46, 0.42, 0.24), 0.35, 10)
		# râu dài mảnh, uốn lượn, cuộn ở ngọn
		var w := [Vector3(0.20, 0.03, -1.70), Vector3(0.62, -0.12, -1.98), Vector3(1.16, -0.16, -1.86), Vector3(1.66, 0.06, -1.36), Vector3(2.02, 0.44, -0.72), Vector3(2.38, 0.72, 0.02), Vector3(2.86, 0.72, 0.74), Vector3(3.42, 0.48, 1.32), Vector3(4.02, 0.52, 1.86), Vector3(4.46, 0.94, 2.20), Vector3(4.60, 1.44, 2.18)]
		var ww := []
		for p: Vector3 in w:
			ww.append(p * m)
		_strand(h, ww, 0.026, 0.024, Color(0.09, 0.27, 0.25), Color(0.34, 0.62, 0.54), 0.7, 90)
	# bờm lụa: lọn dẹt bản rộng chải xuôi ra sau, giữa hai sừng thì dựng cao
	for i in 420:
		var a := rng.randf_range(-2.3, 2.3)
		var z := rng.randf_range(0.02, 1.15)
		var r := 0.46 if z < 0.7 else 0.40
		var out := Vector3(sin(a), cos(a), 0)
		var o := Vector3(0, 0.10, z) + out * r * Vector3(1.05, 0.90, 1.0)
		var top := smoothstep(0.9, 0.2, absf(a))
		var l := rng.randf_range(0.85, 1.35) * (1.0 + 0.35 * top)
		var bend := sin(a * 3.0 + z * 2.0) * 0.16 + rng.randf_range(-0.05, 0.05)
		var turn := out.cross(Vector3.BACK) * bend
		var rise := 0.34 + 0.40 * top
		var root := Color(0.022, 0.090, 0.095).lerp(Color(0.045, 0.165, 0.165), rng.randf())
		var tip := Color(0.13, 0.34, 0.33).lerp(Color(0.36, 0.60, 0.53), rng.randf())
		if rng.randf() < 0.10:
			tip = Color(0.52, 0.48, 0.24)
		_strand(h, [o - out * 0.08, o + (out * rise * 0.75 + Vector3(0, 0, 0.22)) * l, o + (out * rise * 1.25 + turn + Vector3(0, 0, 0.75)) * l, o + (out * rise * 1.15 - turn * 0.6 + Vector3(0, 0, 1.40)) * l, o + (out * rise * 1.55 + turn * 1.2 + Vector3(0, 0.05, 2.05)) * l, o + (out * rise * 2.1 + turn * 0.4 + Vector3(0, 0.16, 2.55)) * l], rng.randf_range(0.050, 0.085), 0.024, root, tip, 0.8, 14)
	_squash(h, 0.0)
	_g["dau"] = h.plain()

	# hàm dưới: gốc toạ độ ở khớp hàm
	h = BachHo.Khoi.new()
	_row(h, [[0.32, -0.16, 0.10, 0.08], [0.12, -0.20, 0.38, 0.17], [-0.22, -0.22, 0.33, 0.135], [-0.72, -0.23, 0.245, 0.105], [-1.18, -0.21, 0.190, 0.090], [-1.55, -0.18, 0.155, 0.090], [-1.80, -0.15, 0.095, 0.070], [-1.88, -0.14, 0.004, 0.004]], 32, func(_p: Vector3, a: float) -> Color:
		return MOUTH if cos(a) > 0.66 else SKIN, 0.0, 0.0, 6)
	for i in h.v.size():
		var p := h.v[i]
		var q := Vector3(absf(p.x), p.y, p.z)
		q += Vector3(0.8, 0.2, 0) * 0.045 * _bump(_near(q, Vector3(0.14, -0.13, -1.70), Vector3(0.36, -0.13, 0.0)), 0.05)
		q += Vector3(0.6, -0.6, 0) * 0.06 * _bump(_near(q, Vector3(0.12, -0.28, -1.2), Vector3(0.34, -0.33, 0.10)), 0.07)
		h.v[i] = Vector3(q.x * signf(p.x), q.y, q.z)
		if h.c[i].a > 0.9:
			h.c[i] = Color(SKIN.lerp(PALE, smoothstep(-0.18, -0.30, p.y)), 1.0)
	_row(h, [[0.0, -0.13, 0.05, 0.03], [-0.40, -0.09, 0.11, 0.045], [-0.90, -0.07, 0.095, 0.035], [-1.30, -0.01, 0.065, 0.025], [-1.55, 0.09, 0.010, 0.008]], 10, func(_p: Vector3, _a: float) -> Color: return Color(0.34, 0.075, 0.075, 0.4))
	for sx: float in [-1.0, 1.0]:
		for i in 9:
			var z := -1.80 + i * 0.165 + 0.02 * sin(i * 4.3)
			var big: float = [0.31, 0.055, 0.075, 0.15, 0.050, 0.080, 0.045, 0.065, 0.040][i]
			var x := sx * (_lip(z) - 0.040)
			var r := 0.016 + big * 0.105
			_horn_free(h, [Vector3(x * 0.98, -0.18, z), Vector3(x * 1.10, -0.13 + big * 0.38, z - 0.08 * big), Vector3(x * 1.10, -0.13 + big * 0.74, z), Vector3(x * 1.00, -0.13 + big, z + 0.18 * big)], [r, r * 0.86, r * 0.52, 0.002], 12 if big > 0.12 else 5)
		# gai viền hàm
		for i in 5:
			var o := Vector3(0.24 + 0.035 * i, -0.30, -0.95 + i * 0.24)
			var m := Vector3(sx, 1, 1)
			_horn(h, [o * m, (o + Vector3(0.05, -0.08, 0.10)) * m, (o + Vector3(0.09, -0.13, 0.34 + 0.05 * i)) * m], [0.045, 0.030, 0.003], 6, 0.5, 6)
	# chòm cằm: sợi mảnh rủ xuống rồi lượn ra sau
	for i in 110:
		var chin := i < 70
		var x := rng.randf_range(-0.12, 0.12) if chin else rng.randf_range(0.14, 0.30) * (1.0 if i % 2 else -1.0)
		var z := rng.randf_range(-1.72, -1.20) if chin else rng.randf_range(-1.15, -0.10)
		var l := rng.randf_range(0.45, 1.0) if chin else rng.randf_range(0.25, 0.60)
		var j := rng.randf_range(-0.10, 0.10)
		_strand(h, [Vector3(x, -0.24, z), Vector3(x * 1.15, -0.27 - 0.26 * l, z + 0.05 * l), Vector3(x * 1.25 + j, -0.27 - 0.54 * l, z + 0.20 * l), Vector3(x * 1.10 + j * 1.6, -0.27 - 0.80 * l, z + 0.48 * l), Vector3(x * 0.8 + j, -0.27 - 0.94 * l, z + 0.86 * l)], rng.randf_range(0.014, 0.028), 0.010, Color(0.030, 0.12, 0.12), Color(0.26, 0.50, 0.43), 0.8, 10)
	_squash(h, 0.12)
	_g["ham"] = h.plain()


static func _leg_mesh() -> void:
	var h := BachHo.Khoi.new()
	BachHo._cone(h, [Vector3(-0.30, 0.18, 0.0), Vector3(-0.05, 0.12, 0.04), Vector3(0.20, -0.02, 0.14), Vector3(0.44, -0.20, 0.28), Vector3(0.60, -0.38, 0.34), Vector3(0.68, -0.56, 0.22), Vector3(0.73, -0.78, 0.02), Vector3(0.75, -0.96, -0.14), Vector3(0.75, -1.06, -0.24)], [0.24, 0.42, 0.44, 0.34, 0.255, 0.265, 0.225, 0.175, 0.16], SKIN, [0, 0.0], 18)
	for i in 5:
		var a: float = [-1.05, -0.38, 0.22, 0.85, 2.95][i]
		var d := Vector3(sin(a), 0, -cos(a))
		var o := Vector3(0.75, -1.03, -0.22)
		var l := 1.0 if i < 4 else 0.78
		BachHo._cone(h, [o, o + d * 0.16 * l + Vector3(0, 0.07, 0), o + d * 0.32 * l + Vector3(0, 0.05, 0), o + d * 0.46 * l + Vector3(0, -0.03, 0), o + d * 0.54 * l + Vector3(0, -0.10, 0)], [0.13, 0.125, 0.098, 0.100, 0.050], SKIN.darkened(0.12), [0, 0.0], 11)
		_horn_free(h, [o + d * 0.43 * l + Vector3(0, 0.0, 0), o + d * 0.66 * l + Vector3(0, 0.03, 0), o + d * 0.84 * l + Vector3(0, -0.12, 0), o + d * 0.88 * l + Vector3(0, -0.36, 0)], [0.080, 0.074, 0.046, 0.002], 12)
	# túm lông khuỷu
	for i in 16:
		var o := Vector3(0.55 + 0.03 * (i % 4), -0.40 - 0.02 * i, 0.30 - 0.012 * i)
		var l := 0.7 + 0.5 * fmod(i * 0.618, 1.0)
		_strand(h, [o, o + Vector3(0.05, 0.10, 0.28) * l, o + Vector3(0.10 - 0.02 * (i % 5), 0.10, 0.62) * l, o + Vector3(0.12 - 0.03 * (i % 5), 0.28, 0.95) * l], 0.070, 0.016, Color(0.030, 0.15, 0.14), Color(0.42, 0.42, 0.22), 0.8)
	_g["chan"] = h.plain()
