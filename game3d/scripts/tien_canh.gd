class_name TienCanh
extends Node3D
## Tiên cảnh quanh bí cảnh: mép vực, biển mây, Tiên Sơn Phù Đảo với cung điện, thác nước, cầu đá, bậc đá nổi, hạc bay.
## Mặt trên của đảo, cầu và bậc đá đều nằm trong height() nên chiêu thức dùng trên đảo như dưới đất.

const SEA := -17.0                         # mặt biển mây
const FALL := -13.0                        # rơi xuống dưới mức này là chìm vào mây
const RIM := 80.0                          # mép bí cảnh chính
## Các đảo đứng được: tâm, bán kính, độ cao, dày bao nhiêu mét.
const ISLES := [[Vector2(0, -147), 41.0, 20.0, 46.0], [Vector2(57, -114), 13.0, 14.5, 30.0], [Vector2(-54, -112), 14.0, 25.0, 34.0]]
## Đảo ở xa chỉ để ngắm: tâm, bán kính, độ cao, độ dày, có tháp hay không.
const FAR := [[Vector3(-118, 40, -205), 17.0, 40.0, true], [Vector3(112, 58, -215), 14.0, 38.0, false], [Vector3(150, 22, -95), 16.0, 34.0, true], [Vector3(-128, 34, -112), 15.0, 34.0, false], [Vector3(-104, 14, 158), 18.0, 36.0, true], [Vector3(128, 34, 128), 15.0, 34.0, false]]
const HALL := Vector2(0, -156)             # tâm nền cung điện
const DECK := Vector2(27, 13)              # nửa cạnh nền đá trắng
const UP := 2.4                            # nền cao hơn mặt đảo
const STAIR := 6.0                         # bậc thềm dài mấy mét
const WHITE := Color(0.50, 0.475, 0.44, 1.0)
const RED := Color(0.31, 0.165, 0.10, 0.75)
const DARK := Color(0.24, 0.10, 0.07, 0.75)
const GOLD := Color(0.85, 0.60, 0.24, 0.5)
const PANE := Color(1, 1, 1, 0.25)
const PAINT := Color(0.10, 0.22, 0.21, 0.0)
const TEAL := Color(0.085, 0.25, 0.23, 0.75)       # gỗ sơn xanh ngọc
const CARVE := Color(0.54, 0.51, 0.47, 0.92)       # đá trắng chạm mây
const RAFT := Color(1, 1, 1, 0.15)                 # hàng rui dưới mái
const SILK := Color(1, 1, 1, 0.31)                 # lụa đèn lồng đỏ
const EAVE := Color(1, 1, 1, 0.08)                 # hàng ngói đầu ở rìa mái

## Mỏm đá ngắm Tiên Sơn ở cuối con đường phía bắc: tâm, bề cao, bán kính mặt phẳng, bán kính chân.
const CRAG := Vector2(-1, -73)
const CRAG_UP := 7.5
const CRAG_TOP := 6.0
const CRAG_FOOT := 23.0

var ar: Arena
var steps: Array[Vector3] = []             # bậc đá nổi cho người chưa ngự kiếm được
var span: PackedVector3Array = []          # mặt cầu, từ đảo phải sang Tiên Sơn
var mats: Array[ShaderMaterial] = []       # những thứ phải tối đi khi trời nổi giông
var cliff: ShaderMaterial
var puffs: Array[MultiMeshInstance3D] = []
var birds: MultiMeshInstance3D
var _cell := FastNoiseLite.new()
var _gap := FastNoiseLite.new()
var _sun := Vector3.UP
var _g := RandomNumberGenerator.new()


func _init(a: Arena) -> void:
	ar = a
	_g.seed = 77
	for n: FastNoiseLite in [_cell, _gap]:
		n.noise_type = FastNoiseLite.TYPE_CELLULAR
		n.seed = 9
		n.fractal_type = FastNoiseLite.FRACTAL_NONE
		n.frequency = 0.13
	_cell.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	_gap.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	# bậc đá nổi: uốn chữ S từ mép quảng trường phía đông bắc lên đảo phải
	var from := Vector2(31, -72)
	var to: Vector2 = ISLES[1][0] + Vector2(-2.0, 12.6)
	var line := PackedVector2Array()
	for i in 101:
		line.append(from.lerp(to, i / 100.0) + Vector2(0.75, 0.66) * sin(i / 100.0 * TAU) * 9.0)
	var long := 0.0
	for i in 100:
		long += line[i].distance_to(line[i + 1])
	var gone := 0.0
	for i in 100:                          # cách đều nhau theo chiều dài đường cong
		gone += line[i].distance_to(line[i + 1])
		if gone >= long * (steps.size() + 0.7) / 13.6 and steps.size() < 13:
			steps.append(Vector3(line[i].x, lerpf(0.4, ISLES[1][2] - 0.6, (steps.size() + 0.7) / 13.4), line[i].y))
	var a0 := Vector2(ISLES[1][0].x - 9.5, ISLES[1][0].y - 5.0)
	var a1 := Vector2(35.0, -135.0)
	for i in 25:
		var t := i / 24.0
		var p := a0.lerp(a1, t)
		span.append(Vector3(p.x, lerpf(ISLES[1][2] - 0.25, ISLES[0][2] - 0.1, t) + sin(t * PI) * 2.3, p.y))


# ---------- mặt đứng được ----------

static func rim(a: float, n: FastNoiseLite) -> float:
	return RIM + clampf(n.get_noise_2d(sin(a) * 90.0 + 40.0, cos(a) * 90.0) * 9.0, -3.4, 4.0)


static func crag(x: float, z: float) -> float:
	var d := Vector2(x, z).distance_to(CRAG)
	return 0.0 if d > CRAG_FOOT else smoothstep(CRAG_FOOT, CRAG_TOP, d) * CRAG_UP


## Vách đảo thắt dần từ mặt xuống đáy: nửa trên gần như dựng đứng, dưới vuốt nhọn.
static func _taper(t: float) -> float:
	return lerpf(1.0, 0.84, smoothstep(0.0, 0.45, t)) * pow(maxf(1.0 - pow(t, 2.6), 0.0), 0.85)


func _edge(i: int, a: float) -> float:
	var r: float = ISLES[i][1]
	return r * (1.0 + 0.26 * ar.noise.get_noise_2d(sin(a) * r * 1.5 + i * 97.0, cos(a) * r * 1.5) + 0.10 * ar.noise.get_noise_2d(sin(a) * r * 5.0, cos(a) * r * 5.0 + i * 31.0))


func _top(i: int, x: float, z: float) -> float:
	var c: Vector2 = ISLES[i][0]
	var d := Vector2(x, z) - c
	var k := d.length() / _edge(i, atan2(d.x, d.y))
	var calm := 1.0
	if i == 0:
		calm = smoothstep(0.0, 7.0, maxf(absf(x - HALL.x) - DECK.x - 1.0, absf(z - HALL.y) - DECK.y - STAIR))
		calm = minf(calm, smoothstep(5.0, 11.0, absf(x)))
		calm = minf(calm, smoothstep(9.0, 15.0, Vector2(x, z + 122.0).length()))
	var low := smoothstep(-113.0, -104.0, z) * 2.6 if i == 0 else 0.0          # mép trước hạ thấp để từ dưới nhìn thấy trọn cung điện
	return ISLES[i][2] + ar.noise.get_noise_2d(x * 3.1, z * 3.1) * 2.2 * calm - smoothstep(0.86, 1.0, k) * 0.7 - low


## Độ cao mặt đảo, cầu hay bậc đá tại đây; -INF nếu bên dưới là vực mây.
func over(x: float, z: float) -> float:
	if z > -70.0:
		return -INF
	var p := Vector2(x, z)
	for i in ISLES.size():
		var d: Vector2 = p - ISLES[i][0]
		if d.length_squared() < pow(ISLES[i][1] * 1.4, 2.0) and d.length() < _edge(i, atan2(d.x, d.y)):
			if i == 0:
				var ax := absf(x - HALL.x)
				var out := z - HALL.y - DECK.y
				if ax < DECK.x and absf(z - HALL.y) < DECK.y:
					return ISLES[0][2] + UP
				if ax < 5.0 and out >= 0.0 and out < STAIR:
					return ISLES[0][2] + UP * (1.0 - out / STAIR)
			return _top(i, x, z)
	for s in steps:
		if Vector2(s.x, s.z).distance_squared_to(p) < 2.6:
			return s.y
	var a := Vector2(span[0].x, span[0].z)
	var b := Vector2(span[-1].x, span[-1].z)
	var t := (p - a).dot(b - a) / (b - a).length_squared()
	if t > 0.0 and t < 1.0 and p.distance_to(a.lerp(b, t)) < 1.9:
		return span[int(t * 24.0)].lerp(span[int(t * 24.0) + 1], fposmod(t * 24.0, 1.0)).y
	return -INF


## Lối phải để trống cây đá: quanh bậc đá nổi và hai đầu cầu.
func lane(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for q: Vector3 in [steps[0], steps[-1], span[0], span[-1]]:
		if p.distance_to(Vector2(q.x, q.z)) < 6.5:
			return true
	return p.distance_to(CRAG) < 19.0


## Vùng trời bay được: trên bí cảnh chính và khoảng không quanh Tiên Sơn.
static func inside(p: Vector2) -> bool:
	if HuyenThien.inside(p):
		if p.y < 800.0:
			return p.is_equal_approx(ThuyLiem.hold(p))
		return (p - HuyenThien.C).length() < HuyenThien.R - 3.4
	return p.length() <= Arena.LIMIT or KiemTrung.inside(p) or HuyetTri.inside(p) or DuocVien.inside(p) or (p.y < -52.0 and p.y > -192.0 and absf(p.x) < 76.0)


static func clamp_in(p: Vector2) -> Vector2:
	if inside(p):
		return p
	if HuyenThien.inside(p):
		return HuyenThien.hold(p)
	var a := p.limit_length(Arena.LIMIT)
	var b := Vector2(clampf(p.x, -75.9, 75.9), clampf(p.y, -191.9, -52.1))
	var c := KiemTrung.hold(p) if p.x < 0.0 else HuyetTri.hold(p)
	var best := a if a.distance_squared_to(p) < b.distance_squared_to(p) else b
	best = best if best.distance_squared_to(p) < c.distance_squared_to(p) else c
	c = DuocVien.hold(p)
	return best if best.distance_squared_to(p) < c.distance_squared_to(p) else c


# ---------- dựng ----------

func build() -> void:
	_sun = ar.sun.global_basis.z.normalized()
	cliff = _mat("vach", {"sea": SEA, "calm": 0.8})
	mats.append(cliff)
	mats.append(ar.veg.rock)
	_sea()
	_shore()
	_peaks()
	_isles()
	var wet: Array = [[Vector2(0, 6.5), Vector2(-0.52, 4.0), Vector2(0.66, 4.3)] as Array[Vector2], [Vector2(-0.55, 2.6)] as Array[Vector2], [Vector2(0.75, 2.8)] as Array[Vector2]]      # chỗ có thác: hướng, nửa bề rộng
	for i in ISLES.size():
		_dress(Vector3(ISLES[i][0].x, 0, ISLES[i][0].y), ISLES[i][3], func(a: float) -> float: return _edge(i, a), func(a: float) -> float: return _top(i, ISLES[i][0].x + sin(a) * (_edge(i, a) - 1.0), ISLES[i][0].y + cos(a) * (_edge(i, a) - 1.0)), wet[i])
	_dress(Vector3.ZERO, 26.0, func(a: float) -> float: return rim(a, ar.noise), func(a: float) -> float: return ar.land(sin(a) * (rim(a, ar.noise) - 1.0), cos(a) * (rim(a, ar.noise) - 1.0)), [Vector2(-PI / 2, 5.0), Vector2(PI / 2, 5.0), Vector2(0.0, 5.0)] as Array[Vector2])
	_outcrop()
	ar.trung.build()
	ar.chi.build()
	ar.duoc.build()
	_lay()
	_bridge()
	_palace()
	for z: float in [-28.0, 28.0]:
		gate(Vector3(0, ar.height(0, z) - 0.15, z))
		_sign(Vector3(0, ar.height(0, z) - 0.15, z))
	_far_isles()
	_falls()
	_clouds()
	_cranes()


func _mat(shader: String, set_up := {}) -> ShaderMaterial:
	var x := ShaderMaterial.new()
	x.shader = load("res://shaders/%s.gdshader" % shader)
	x.set_shader_parameter("noise", ar.spells._noise)
	x.set_shader_parameter("cells", ar.spells._cells)
	for p: String in set_up:
		x.set_shader_parameter(p, set_up[p])
	return x


func _show(mesh: Mesh, mat: Material, shadow := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Nhe.lod(mesh, mat)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _solid(shape: Shape3D, at := Transform3D.IDENTITY) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = shape
	c.transform = at
	b.add_child(c)
	add_child(b)


func _box(size: Vector3, at: Vector3) -> void:
	var s := BoxShape3D.new()
	s.size = size
	_solid(s, Transform3D(Basis.IDENTITY, at))


## Bom khối: gom nhiều hình vào một lần vẽ.
class Khoi:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()

	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, nor: Vector3, col: Color, w: float, h: float, u0 := Vector2.ZERO) -> void:
		var o := v.size()
		v.append_array([a, b, d, e])
		uv.append_array([u0, u0 + Vector2(w, 0), u0 + Vector2(w, h), u0 + Vector2(0, h)])
		for i in 4:
			n.append(nor)
			c.append(col)
		if (b - a).cross(d - a).dot(nor) < 0.0:
			ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
		else:
			ix.append_array([o, o + 2, o + 1, o, o + 3, o + 2])

	func box(t: Transform3D, s: Vector3, col: Color) -> void:
		var h := s * 0.5
		for k: Array in [[Vector3.RIGHT, Vector3.BACK, Vector3.UP], [Vector3.LEFT, Vector3.BACK, Vector3.UP], [Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.DOWN, Vector3.RIGHT, Vector3.BACK]]:
			var o: Vector3 = k[0] * h
			var a: Vector3 = k[1] * h
			var b: Vector3 = k[2] * h
			quad(t * (o - a - b), t * (o + a - b), t * (o + a + b), t * (o - a + b), (t.basis * (k[0] as Vector3)).normalized(), col, a.length() * 2.0, b.length() * 2.0, Vector2(t.origin.x + t.origin.z, 0))

	func cyl(t: Transform3D, r0: float, r1: float, h: float, seg: int, col: Color) -> void:
		var P := PackedVector3Array()
		for j in 2:
			for i in seg + 1:
				var a := TAU * i / seg
				P.append(t * Vector3(sin(a) * (r1 if j == 0 else r0), h if j == 0 else 0.0, cos(a) * (r1 if j == 0 else r0)))
		sheet(P, seg, 1, col, Vector2(TAU * r0 / seg, h))

	## Khối tiện tròn: [[cao, bán kính], ...] từ dưới lên.
	func lathe(t: Transform3D, rings: Array, seg: int, col: Color) -> void:
		for i in rings.size() - 1:
			cyl(t * Transform3D(Basis.IDENTITY, Vector3(0, rings[i][0], 0)), rings[i][1], rings[i + 1][1], maxf(rings[i + 1][0] - rings[i][0], 0.005), seg, col)

	## Bệ đá thắt eo (tu di tọa): đế, eo chạm mây, mặt bệ.
	func plinth(t: Transform3D, w: float, d: float, h: float) -> void:
		for e: Array in [[0.0, 0.17, 1.0], [0.17, 0.10, 0.92], [0.27, 0.42, 0.82], [0.69, 0.11, 0.92], [0.80, 0.20, 1.0]]:
			box(t * Transform3D(Basis.IDENTITY, Vector3(0, (e[0] + e[1] * 0.5) * h, 0)), Vector3(w * e[2], h * e[1], d * e[2]), CARVE if e[2] < 0.9 else WHITE * Color(1.06, 1.06, 1.06, 1.0))

	## Tay củng: thanh gỗ dọc trục x, hai đầu dưới vát cong lên.
	func arm(t: Transform3D, long: float, h: float, wide: float, col: Color) -> void:
		var o := [Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.5, 0.0), Vector2(0.40, -0.34), Vector2(0.26, -0.5), Vector2(-0.26, -0.5), Vector2(-0.40, -0.34), Vector2(-0.5, 0.0)]
		var P := []
		for q: Vector2 in o:
			P.append(Vector3(q.x * long, q.y * h, wide * 0.5))
		for s: float in [1.0, -1.0]:
			var b := Vector3(1, 1, s)
			var n0 := (t.basis * Vector3(0, 0, s)).normalized()
			for e: Array in [[7, 2, 1, 0], [6, 3, 2, 7], [5, 4, 3, 6]]:
				quad(t * (P[e[0]] * b), t * (P[e[1]] * b), t * (P[e[2]] * b), t * (P[e[3]] * b), n0, col, long, h * 0.4)
		for i in range(1, 8):                  # mặt trên áp vào gỗ nên bỏ
			var a: Vector3 = P[i]
			var c0: Vector3 = P[(i + 1) % 8]
			var m := (a + c0) * Vector3(0.5, 0.5, 0.0)
			quad(t * a, t * c0, t * (c0 * Vector3(1, 1, -1)), t * (a * Vector3(1, 1, -1)), (t.basis * Vector3(m.x / long, m.y / h, 0)).normalized(), col, 0.2, wide)

	## Một cụm đấu củng chìa ra phía +z (both: cả hai phía), cao chừng 0.66.
	func bracket(t: Transform3D, both: bool, tiers := 3) -> void:
		box(t * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 0)), Vector3(0.34, 0.14, 0.34), GOLD)
		var turn := Basis(Vector3.UP, PI / 2)
		for s in tiers:
			var y := 0.20 + s * 0.20
			var out := 0.34 + s * 0.27
			arm(t * Transform3D(turn, Vector3(0, y, 0.0 if both else out * 0.5)), out * (2.0 if both else 1.0) + 0.16, 0.17, 0.15, TEAL)
			for e: float in ([1.0, -1.0] if both else [1.0]):
				arm(t * Transform3D(Basis.IDENTITY, Vector3(0, y + 0.02, e * out)), 0.62 + 0.16 * s, 0.17, 0.13, RED if s % 2 == 0 else TEAL)
				if tiers > 2:
					for x: float in [-1.0, 1.0]:
						box(t * Transform3D(Basis.IDENTITY, Vector3(x * (0.25 + 0.08 * s), y + 0.13, e * out)), Vector3(0.16, 0.07, 0.19), GOLD)

	## Đèn lồng treo: at là chỗ móc dây.
	func lantern(t: Transform3D, k := 1.0) -> void:
		var o := t * Transform3D(Basis.from_scale(Vector3.ONE * k), Vector3.ZERO)
		cyl(o * Transform3D(Basis.IDENTITY, Vector3(0, -0.45, 0)), 0.015, 0.015, 0.45, 4, DARK)
		lathe(o * Transform3D(Basis.IDENTITY, Vector3(0, -0.58, 0)), [[0.0, 0.19], [0.05, 0.21], [0.10, 0.10], [0.14, 0.03]], 8, GOLD)
		lathe(o * Transform3D(Basis.IDENTITY, Vector3(0, -1.10, 0)), [[0.0, 0.17], [0.06, 0.24], [0.16, 0.30], [0.27, 0.32], [0.38, 0.30], [0.47, 0.24], [0.52, 0.18]], 12, SILK)
		lathe(o * Transform3D(Basis.IDENTITY, Vector3(0, -1.17, 0)), [[0.0, 0.08], [0.03, 0.18], [0.07, 0.18]], 8, GOLD)
		cyl(o * Transform3D(Basis.IDENTITY, Vector3(0, -1.52, 0)), 0.055, 0.022, 0.36, 5, Color(0.55, 0.06, 0.04, 0.75))

	## Ống uốn theo một đường.
	func tube(pts: PackedVector3Array, r0: float, r1: float, seg: int, col: Color) -> void:
		var P := PackedVector3Array()
		for i in pts.size():
			var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var a := d.cross(Vector3(0.21, 0.1, 0.97)).normalized()
			var b := d.cross(a)
			var r := lerpf(r0, r1, i / float(pts.size() - 1))
			for s in seg + 1:
				P.append(pts[i] + (a * cos(TAU * s / seg) + b * sin(TAU * s / seg)) * r)
		sheet(P, seg, pts.size() - 1, col, Vector2(0.3, 0.4), true, true)

	## Tấm lưới cong: nu ô ngang, nv ô dọc. Nhìn từ mặt ngoài: ngang sang phải, dọc xuống dưới.
	func sheet(P: PackedVector3Array, nu: int, nv: int, col: Variant, scale: Vector2, flip := false, ring := false, U := PackedVector2Array()) -> void:
		var o := v.size()
		var w := nu + 1
		v.append_array(P)
		for j in nv + 1:
			for i in w:
				var l := P[j * w + ((i - 1) if i > 0 else (nu - 1 if ring else 0))]
				var r := P[j * w + ((i + 1) if i < nu else (1 if ring else nu))]
				var t := P[maxi(j - 1, 0) * w + i]
				var b := P[mini(j + 1, nv) * w + i]
				var q := (b - t).cross(r - l)
				if q.length_squared() < 1e-9:
					q = Vector3.UP
				n.append(-q.normalized() if flip else q.normalized())
				uv.append(U[j * w + i] if not U.is_empty() else Vector2(i * scale.x, j * scale.y))
				c.append(col[j * w + i] if col is PackedColorArray else col)
		for j in nv:
			for i in nu:
				var a := o + j * w + i
				if flip:
					ix.append_array([a, a + w, a + 1, a + 1, a + w, a + w + 1])
				else:
					ix.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])

	func mesh() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_TEX_UV] = uv
		if not uv2.is_empty():
			a[Mesh.ARRAY_TEX_UV2] = uv2
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m


# ---------- biển mây, mây khối ----------

func _sea() -> void:
	var k := Khoi.new()
	var P := PackedVector3Array()
	for j in 41:
		var r := 640.0 * pow(1.0 - j / 40.0, 2.0) + 52.0
		for i in 73:
			var a := TAU * i / 72.0
			P.append(Vector3(sin(a) * r, SEA - 14.0 * smoothstep(300.0, 690.0, r), cos(a) * r))
	k.sheet(P, 72, 40, Color.WHITE, Vector2.ONE, true, true)
	var m := _mat("bien_may", {"sun": _sun})
	mats.append(m)
	var x := _show(k.mesh(), m)
	x.position = Vector3(0, 0, -20)
	x.extra_cull_margin = 20.0


func _cloud_mesh(list: Array, big: AABB) -> void:
	list.sort_custom(func(a: Array, b: Array) -> bool: return Vector2(a[0].x, a[0].z).length() > Vector2(b[0].x, b[0].z).length())
	var q := QuadMesh.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * list[i][1]), list[i][0]))
		mm.set_instance_custom_data(i, Color(_g.randf(), list[i][2], list[i][3], 0))
	var x := MultiMeshInstance3D.new()
	x.multimesh = mm
	x.material_override = _puff_mat()
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.custom_aabb = big
	add_child(x)
	puffs.append(x)


var _pm: ShaderMaterial
var _fall: ShaderMaterial
func _puff_mat() -> ShaderMaterial:
	if _pm == null:
		_pm = _mat("may_troi", {"may_a": load("res://assets/env/may/may_a.png"), "may_b": load("res://assets/env/may/may_b.png"), "sun": _sun})
		mats.append(_pm)
	return _pm


func _clouds() -> void:
	var far := []
	for i in 34:                       # dãy mây tích ở chân trời
		var a := TAU * (i + _g.randf_range(-0.3, 0.3)) / 34.0
		var d := _g.randf_range(300.0, 480.0)
		var s := _g.randf_range(90.0, 190.0)
		far.append([Vector3(sin(a) * d, SEA + s * 0.20, cos(a) * d), s, 0.95, 0.12])
	for i in 84:                       # mây cuộn trên mặt biển
		var a := TAU * _g.randf()
		var d := _g.randf_range(118.0, 270.0)
		var s := _g.randf_range(36.0, 84.0)
		if minf(Vector2(sin(a) * d, cos(a) * d).distance_to(KiemTrung.C), Vector2(sin(a) * d, cos(a) * d).distance_to(HuyetTri.C)) < KiemTrung.R + 6.0 + s * 0.5:      # đừng trùm lên Kiếm Trủng, Huyết Trì
			continue
		if Vector2(sin(a) * d, cos(a) * d).distance_to(DuocVien.C) < DuocVien.R + 6.0 + s * 0.5:
			continue
		far.append([Vector3(sin(a) * d, SEA + s * 0.16, cos(a) * d), s, 0.92, 0.10])
	for k: Array in [[2.55, 300.0, 430.0], [2.72, 240.0, 470.0], [2.38, 250.0, 480.0], [-1.95, 320.0, 460.0], [-2.12, 250.0, 490.0], [-1.78, 240.0, 450.0], [-1.62, 260.0, 500.0]]:      # hai khối mây tích thật lớn, lệch hai bên Tiên Sơn
		far.append([Vector3(sin(k[0]) * k[2], SEA + k[1] * 0.28, cos(k[0]) * k[2]), k[1], 0.97, 0.10])
	_cloud_mesh(far, AABB(Vector3(-560, -60, -560), Vector3(1120, 420, 1120)))
	var close := []
	for i in 40:                       # mây ôm chân vách bí cảnh
		var a := TAU * (i + _g.randf()) / 40.0
		var s := _g.randf_range(16.0, 30.0)
		var d := RIM + 7.0 + s * 0.3 + _g.randf_range(0.0, 12.0)
		close.append([Vector3(sin(a) * d, SEA + 2.0 + s * 0.12, cos(a) * d), s, 0.88, 0.18])
	for i in 16:                       # mây quanh chân Kiếm Trủng
		var a := TAU * (i + _g.randf()) / 16.0
		var s := _g.randf_range(18.0, 30.0)
		var d := KiemTrung.R * 0.86 + s * 0.4
		close.append([Vector3(KiemTrung.C.x + sin(a) * d, SEA + 1.0 + s * 0.12, KiemTrung.C.y + cos(a) * d), s, 0.88, 0.18])
	for i in 16:                       # mây quanh chân Huyết Trì
		var a := TAU * (i + 0.5 * (i % 3)) / 16.0
		var s := 18.0 + 3.0 * (i * 7 % 5)
		var d := HuyetTri.R * 0.86 + s * 0.4
		close.append([Vector3(HuyetTri.C.x + sin(a) * d, SEA + 1.0 + s * 0.12, HuyetTri.C.y + cos(a) * d), s, 0.88, 0.18])
	for i in 16:                       # mây quanh chân Cổ Dược Viên
		var a := TAU * (i + 0.5 * (i % 3)) / 16.0
		var s := 18.0 + 3.0 * (i * 7 % 5)
		var d := DuocVien.R * 0.86 + s * 0.4
		close.append([Vector3(DuocVien.C.x + sin(a) * d, SEA + 1.0 + s * 0.12, DuocVien.C.y + cos(a) * d), s, 0.88, 0.18])
	for i in ISLES.size():             # sương quanh đáy đảo
		for j in 5 if i > 0 else 9:
			var a := TAU * _g.randf()
			var d: float = ISLES[i][1] * _g.randf_range(0.2, 0.9)
			var s := _g.randf_range(20.0, 34.0)
			close.append([Vector3(ISLES[i][0].x + sin(a) * d, SEA + 3.0 + s * 0.14, ISLES[i][0].y + cos(a) * d), s, 0.85, 0.2])
	_cloud_mesh(close, AABB(Vector3(-210, -50, -230), Vector3(430, 100, 450)))


# ---------- đá ----------

## Vách đá quanh một mép: at(góc, 0..1) trả về bán kính, dày deep mét, thu nhỏ dần nếu float.
func _cliff(k: Khoi, c: Vector3, seg: int, rows: int, deep: float, radius: Callable, lip: Callable, hang: bool, sd: float) -> void:
	var P := PackedVector3Array()
	var C := PackedColorArray()
	var U := PackedVector2Array()
	var side := Vector3(_g.randf_range(-0.2, 0.2), 0, _g.randf_range(-0.2, 0.2))
	for j in rows + 1:
		var t := maxf(j - 2.0, 0.0) / (rows - 2.0)
		for i in seg + 1:
			var a := TAU * (i % seg) / seg
			var q := Vector3(sin(a), 0, cos(a))
			var r: float = radius.call(a)
			var y0: float = lip.call(a)
			var far := deep
			var f := 1.0
			if hang:                       # đáy đảo nhọn, lởm chởm như bị nhổ khỏi núi
				far *= 0.80 + 0.55 * ar.noise.get_noise_2d(q.x * 60.0 + sd, q.z * 60.0)
				f = _taper(t)
			var y := -far * t
			var at := q * r * f + side * r * t * t * (1.0 if hang else 0.0)
			var sz := clampf(r * 0.06, 0.5, 3.4)
			var fq := clampf(22.0 / maxf(r, 6.0), 0.55, 2.2)
			var w := Vector3(at.x * fq + sd, y * 0.40 * fq, at.z * fq)
			var big := _cell.get_noise_3dv(w)
			var small := _cell.get_noise_3dv(w * 2.7 + Vector3(5, 9, 3))
			var gap := clampf((_gap.get_noise_3dv(w) + 1.0) * 1.6, 0.0, 1.0)
			var k_ := smoothstep(0.0, 0.10, t)
			at += q * (big * sz + small * sz * 0.42 - (1.0 - gap) * sz * 0.35) * k_ * maxf(f, 0.25)
			y += small * 0.8 * k_
			var p := c + at
			if j == 0:
				p = c + q * (r - 1.6)
				p.y = y0 + 0.02
			elif j == 1:
				p = c + q * (r + 0.15)
				p.y = y0 - 0.28
			else:
				p.y = y0 - 0.9 + y
			P.append(p)
			C.append(Color(clampf(0.40 + 0.42 * gap + small * 0.12, 0.0, 1.0) if j > 1 else 0.9, 0.0, 0.0))
			U.append(Vector2(a * r, maxf(y0 - p.y, 0.0)))
	k.sheet(P, seg, rows, C, Vector2.ONE, false, true, U)


## Ghép đá quét thật quanh vách một hòn đảo, từng hàng từ mép xuống đáy. Hàng trên không cao quá mép cỏ.
var _kit := {}
var _side := {}                            # vách từng phía của đảo: phía khuất máy quay thì không vẽ
var _backs := []
func _piece(n: String, t: Transform3D, side := "") -> void:
	var box: Dictionary = _kit if side == "" else _side.get_or_add(side, {})
	if not box.has(n):
		box[n] = []
	box[n].append(t)


static func _facing(q: Vector3) -> Basis:
	return Basis(Vector3(q.z, 0, -q.x), Vector3.UP, q)


func _dress(c: Vector3, deep: float, rad: Callable, lip: Callable, wet: Array[Vector2]) -> void:
	var r0: float = rad.call(0.0)
	var wide := clampf(r0 * 0.42, 11.5, 17.5)
	var rows := maxi(3, roundi(deep / (wide * 0.50)))
	for row in rows:
		var t := (row + 0.32) / rows * 0.94
		var w := wide * (1.0 - 0.45 * t)
		var n := maxi(3, ceili(TAU * r0 * _taper(t) / (w * 0.80)))
		for j in n:
			var a := TAU * (j + 0.5 * (row % 2) + _g.randf_range(-0.18, 0.18)) / n
			var kind: String = ("vach_lop" if _g.randi() % 6 == 0 else "vach_khoi")
			var box: Vector3 = (ar.veg.stones[kind][0] as Mesh).get_aabb().size
			var s := w / box.x * _g.randf_range(0.95, 1.25)
			var tall := s * _g.randf_range(1.0, 1.35) * (1.25 if kind != "vach_lop" else 0.85)
			if kind == "vach_khoi":
				_g.randf()                         # giữ nguyên dãy số ngẫu nhiên của cảnh
			var q := Vector3(sin(a), 0, cos(a))
			var top: float = lip.call(a)
			var y := top - deep * t
			var half := box.y * tall * 0.5
			if row == 0:
				y = top - half - 0.35
			elif y + half < SEA + 4.0:         # đã chìm trong mây, không ai thấy
				continue
			y = minf(y, top - half * 1.08 - 0.35)      # tấm nào cũng nằm dưới mép, không chọc lên mặt đất
			var front := 0.7 if row == 0 else _g.randf_range(-0.3, 0.09 * w)
			for f: Vector2 in wet:
				if absf(angle_difference(a, f.x)) < f.y / r0 * (0.6 if row == 0 else 1.0):
					front = -1.8
			var at := c + q * (float(rad.call(a)) * _taper(t if row == 0 else minf(t + half * 0.35 / deep, 0.93)) + front - box.z * s * 0.5) + Vector3(0, y, 0)
			var b := _facing(q) * Basis(Vector3.RIGHT, 0.04 + 0.62 * t + _g.randf_range(-0.10, 0.10)) * Basis(Vector3.BACK, _g.randf_range(-0.16, 0.16) + _g.randf() * 0.06 + (PI if row == 0 else 0.0))
			_piece(kind, Transform3D(b * Basis.from_scale(Vector3(s, tall, s)), at), "%d_%d_%d" % [c.x, c.z, int(a / TAU * 7.999)])


## Mỏm đá đứng ngắm Tiên Sơn: phiến đá nứt lát mặt, đá tảng hai bên, vách dựng phía vực.
func _outcrop() -> void:
	var plug: Vector3 = (ar.veg.stones["vach_khoi"][0] as Mesh).get_aabb().size      # bịt khe hở lộ trời ở vách tây Tiên Sơn
	_piece("vach_khoi", Transform3D(_facing(Vector3(0.40, 0, 0.917)) * Basis.from_scale(Vector3.ONE * 14.0 / plug.x), Vector3(-34.5, 8.0, -143.5)), "0_-147_6")
	var flat := func(n: String, x: float, z: float, s: Vector3, turn: float, up: float) -> void:
		var h: float = (ar.veg.stones[n][0] as Mesh).get_aabb().size.y * s.y * 0.5
		_piece(n, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(s), Vector3(x, ar.height(x, z) + up - h, z)))
	var o := CRAG
	for p: Array in [["tang_1", 0.2, 0.4, 1.7, 0.4], ["tang_5", -3.1, 0.9, 1.6, 1.9], ["tang_2", 3.0, -0.6, 1.45, 2.7], ["tang_6", -1.4, -3.2, 1.6, 1.2], ["tang_4", 1.9, -3.8, 1.7, 0.2], ["tang_5", 2.2, 3.4, 1.5, 0.9], ["tang_6", -2.0, 4.4, 1.5, 2.5], ["tang_2", -4.9, -2.4, 1.3, 0.3], ["tang_1", 5.0, 2.2, 1.2, 2.2]]:
		flat.call(p[0], o.x + p[1], o.y + p[2], Vector3(p[3], 0.30, p[3]), p[4], 0.07)
	for p: Array in [["tang_4", 8.6, -2.6, 2.1, 0.7, 1.5], ["tang_1", 11.4, 0.4, 2.0, 2.4, 1.8], ["tang_6", 7.4, 2.6, 1.1, 1.2, 0.6], ["tang_5", 13.6, -2.8, 1.9, 0.5, 1.3], ["tang_2", -8.4, -2.0, 1.5, 0.9, 0.8], ["tang_4", -11.6, -1.6, 2.0, 2.0, 1.5], ["tang_6", -9.8, 1.2, 1.0, 0.2, 0.5], ["tang_1", -14.8, -0.4, 1.6, 1.4, 1.2], ["tang_5", -5.9, 1.8, 0.7, 2.0, 0.3], ["tang_2", 5.8, -4.6, 0.8, 2.6, 0.4]]:
		flat.call(p[0], o.x + p[1], o.y + p[2], Vector3.ONE * p[3], p[4], p[5])
		if p[3] >= 1.0:                    # tảng to thì phải đi vòng
			var t: Transform3D = _kit[p[0]][-1]
			var hull := (ar.veg.stones[p[0]][0] as Mesh).create_convex_shape() as ConvexPolygonShape3D
			var pts := hull.points
			for v in pts.size():
				pts[v] = t * pts[v]
			hull.points = pts
			_solid(hull)
	for j in 9:                            # vách dưới mỏm
		var a := PI + (j - 4) * 0.105
		var q := Vector3(sin(a), 0, cos(a))
		var r := rim(a, ar.noise)
		var kind: String = ["vach_khoi", "vach_lop"][j % 2]
		var box: Vector3 = (ar.veg.stones[kind][0] as Mesh).get_aabb().size
		var s := 9.0 / box.x
		_piece(kind, Transform3D(_facing(q) * Basis(Vector3.BACK, PI if j % 3 == 0 else 0.0) * Basis.from_scale(Vector3(s, s * 1.3, s)), q * (r + 0.6 - box.z * s * 0.5) + Vector3(0, ar.height(q.x * r, q.z * r) - 0.6 - box.y * s * 0.65, 0)))


func _lay() -> void:
	for n: String in _kit:
		var far := _kit[n].filter(func(t: Transform3D) -> bool: return t.origin.z < -96.0 or absf(t.origin.x) > 30.0) as Array
		var near := _kit[n].filter(func(t: Transform3D) -> bool: return not (t.origin.z < -96.0 or absf(t.origin.x) > 30.0)) as Array
		var low := near.filter(func(t: Transform3D) -> bool: return t.basis.y.length() < t.basis.x.length() * 0.5) as Array      # phiến lát nằm bẹt: không đổ bóng, kẻo bóng in sọc lên chính nó
		near = near.filter(func(t: Transform3D) -> bool: return t.basis.y.length() >= t.basis.x.length() * 0.5)
		for list: Array in [far, near, low]:
			if not list.is_empty():
				_many(ar.veg.stones[n][0], list, list == near).material_override = ar.veg.stones[n][1]
		var m: ShaderMaterial = ar.veg.stones[n][1]
		if not mats.has(m):
			mats.append(m)
	_kit.clear()
	for side: String in _side:
		var q := side.split("_")
		var a := (int(q[2]) + 0.5) / 8.0 * TAU
		for n: String in _side[side]:
			var x := _many(ar.veg.stones[n][0], _side[side][n])
			x.material_override = ar.veg.stones[n][1]
			var thin: MultiMeshInstance3D = null
			if ar.veg.far.has(n):
				thin = _many(ar.veg.far[n][0], _side[side][n])
				thin.material_override = ar.veg.far[n][1]
				if not mats.has(thin.material_override):
					mats.append(thin.material_override)
			_backs.append([x, Vector2(float(q[0]), float(q[1])), Vector2(sin(a), cos(a)), thin])
	_side.clear()


## Tám phía vách quanh đảo: phía nào quay lưng lại máy quay thì tắt.
var _tick := 0
func _turn() -> void:
	_tick += 1
	if _tick % 6 != 0:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var eye := Vector2(cam.global_position.x, cam.global_position.z)
	for b: Array in _backs:
		var way: Vector2 = eye - b[1]
		var seen := way.length() < 16.0 or way.normalized().dot(b[2]) > -0.30
		if b[1] == Vector2.ZERO:           # vách bí cảnh chính: đứng trên mặt đất phía ấy thì không thấy
			seen = way.dot(b[2]) > 56.0
		var thin: MultiMeshInstance3D = b[3]
		var off: bool = thin != null and way.length() > [0.0, 62.0, 90.0][ar.fine]        # xa quá mức này thì dùng khối nhẹ
		(b[0] as Node3D).visible = seen and not off
		if thin != null:
			thin.visible = seen and off


func _shore() -> void:
	var k := Khoi.new()
	_cliff(k, Vector3.ZERO, 260, 12, 34.0, func(a: float) -> float: return rim(a, ar.noise), func(a: float) -> float:
		var r := rim(a, ar.noise) - 1.0
		return ar.land(sin(a) * r, cos(a) * r), false, 0.0)
	_show(k.mesh(), cliff)


## Núi đá dựng đứng nhô khỏi biển mây, dáng cột đá vôi, cây mọc trên đỉnh và gờ.
var _peak_bush := []
func _peaks() -> void:
	var k := Khoi.new()
	for n in 19:
		if n % 3 == 0 and n > 0 and n < 18:                # mỗi cụm vài ngọn một khối, để phía sau lưng khỏi phải vẽ
			_show(k.mesh(), cliff)
			k = Khoi.new()
		var a := TAU * n / 19.0 + _g.randf_range(-0.13, 0.13)
		var d := _g.randf_range(140.0, 300.0)
		if sin(a) < -0.72:                 # phía tây để trống cho Kiếm Trủng và Thiên Kiếm Phong
			d = _g.randf_range(330.0, 380.0)
		if sin(a) > 0.80:                  # phía đông là Huyết Trì
			d = 300.0 + d * 0.2
		if cos(a) < -0.70:                 # phía bắc để trống cho Tiên Sơn
			d = _g.randf_range(275.0, 350.0)
		for twin in _g.randi_range(1, 3):
			var c := Vector3(sin(a) * d, SEA - 12.0, cos(a) * d) + (Vector3(_g.randf_range(-34, 34), 0, _g.randf_range(-34, 34)) if twin > 0 else Vector3.ZERO)
			var h := _g.randf_range(48.0, 92.0) * (0.55 + d / 420.0) * (1.0 if twin == 0 else 0.62)
			var w := _g.randf_range(12.0, 20.0) * (0.6 + d / 380.0) * (1.0 if twin == 0 else 0.70)
			if Vector2(c.x, c.z).length() < 112.0:
				continue
			if cos(a) > 0.78:              # phía nam là Cổ Dược Viên
				c += Vector3(sin(a), 0, cos(a)) * (300.0 - d * 0.8)
			var lean := Vector3(_g.randf_range(-0.10, 0.10), 0, _g.randf_range(-0.10, 0.10))
			var P := PackedVector3Array()
			var C := PackedColorArray()
			for r in 13:
				var t := 1.0 - r / 12.0          # hàng đầu ở đỉnh
				for i in 23:
					var b := TAU * (i % 22) / 22.0
					var q := Vector3(sin(b), 0, cos(b))
					var f := (1.12 - 0.34 * t) * pow(maxf(1.0 - pow(t, 7.0), 0.0), 0.5)
					var u := Vector3(q.x * w, h * t * 0.42, q.z * w) * 0.62 + Vector3(n * 61.0, twin * 17.0, 0)
					var big := _cell.get_noise_3dv(u)
					var gap := clampf((_gap.get_noise_3dv(u) + 1.0) * 1.6, 0.0, 1.0)
					var small := _cell.get_noise_3dv(u * 2.6)
					P.append(c + lean * h * t + q * w * f * (1.0 + 0.22 * big + 0.09 * small - 0.10 * (1.0 - gap)) + Vector3(0, h * t + (big * 5.0 + small * 2.0) * smoothstep(0.2, 0.9, t) , 0))
					C.append(Color(clampf(0.42 + 0.45 * gap + 0.12 * small, 0.0, 1.0), 1.0, 0.0))
			k.sheet(P, 22, 12, C, Vector2.ONE, false, true)
			for j in 9:
				_peak_bush.append(_put(P[_g.randi_range(1, 3) * 23 + _g.randi_range(0, 21)], _g.randf_range(2.6, 5.2)))
			for j in 5:
				_peak_bush.append(_put(P[_g.randi_range(4, 7) * 23 + _g.randi_range(0, 21)], _g.randf_range(1.8, 3.4)))
	_show(k.mesh(), cliff)


func _isles() -> void:
	var rock := Khoi.new()
	var turf := Khoi.new()
	for i in ISLES.size():
		var c: Vector2 = ISLES[i][0]
		var seg: int = [150, 64, 66][i]
		var rad := func(a: float) -> float: return _edge(i, a)
		_cliff(rock, Vector3(c.x, 0, c.y), seg, 14 if i == 0 else 10, ISLES[i][3], rad, func(a: float) -> float:
			var r := _edge(i, a) - 1.0
			return _top(i, c.x + sin(a) * r, c.y + cos(a) * r), true, i * 40.0)
		# vài mũi đá treo lệch bên dưới
		for h in 4 if i == 0 else 2:
			var a := TAU * (h + _g.randf()) / 4.0
			var o: Vector2 = c + Vector2(sin(a), cos(a)) * ISLES[i][1] * 0.42
			var sz: float = ISLES[i][1] * _g.randf_range(0.20, 0.30)
			var y: float = ISLES[i][2] - ISLES[i][3] * 0.20
			_cliff(rock, Vector3(o.x, 0, o.y), 26, 12, ISLES[i][3] * _g.randf_range(0.35, 0.55), func(_a: float) -> float: return sz, func(_a: float) -> float: return y, true, h * 13.0)
		var P := PackedVector3Array()
		var rings: int = [24, 9, 9][i]
		for j in rings + 1:
			for s in seg + 1:
				var a := TAU * (s % seg) / seg
				var r := _edge(i, a) * j / rings
				var x := c.x + sin(a) * r
				var z := c.y + cos(a) * r
				P.append(Vector3(x, _top(i, x, z), z))
		turf.sheet(P, seg, rings, Color.WHITE, Vector2.ONE, false, true)
	var stones := Khoi.new()
	for s in steps:
		_cliff(stones, Vector3(s.x, 0, s.z), 14, 7, 4.2, func(a: float) -> float: return 1.6 + 0.2 * sin(a * 3.0 + s.x), func(_a: float) -> float: return s.y, true, s.x * 3.0)
		var P := PackedVector3Array()
		for j in 2:
			for i in 15:
				var a := TAU * (i % 14) / 14.0
				P.append(s + Vector3(sin(a), 0, cos(a)) * (1.6 + 0.2 * sin(a * 3.0 + s.x)) * j)
		stones.sheet(P, 14, 1, Color(0.95, 1.0, 0.0), Vector2.ONE, false, true)
	for k: Khoi in [rock, stones]:
		var m := k.mesh()
		_show(m, cliff)
		_solid(m.create_trimesh_shape())
	var top := turf.mesh()
	_show(top, ar._ground_mat)
	_solid(top.create_trimesh_shape())
	_green()


# ---------- cây trên đảo ----------

func _put(at: Vector3, s: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(s * 1.15, s, s * 1.15)), at)


func _many(mesh: Mesh, list: Array, shadow := false) -> MultiMeshInstance3D:
	if not ar.veg.light.has(mesh):         # cây có lá đã tạo bản xa ngay lúc dựng
		mesh = Nhe.lod(mesh)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
	var x := MultiMeshInstance3D.new()
	x.multimesh = mm
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(x)
	if ar.veg.light.has(mesh):
		ar.leafy.append([x, mesh])
	return x


## Vài gốc liễu rủ bên bờ nước.
func willows(at: Array[Vector3]) -> void:
	var list := [[], []]
	for i in at.size():
		list[i % 2].append(Transform3D(Basis(Vector3.UP, i * 2.1 + 0.6).scaled(Vector3.ONE * (0.92 + 0.13 * (i % 3))), at[i] - Vector3(0, 0.1, 0)))
		var c := CylinderShape3D.new()
		c.radius = 0.42
		c.height = 4.0
		_solid(c, Transform3D(Basis.IDENTITY, at[i] + Vector3(0, 1.8, 0)))
	for i in 2:
		if not list[i].is_empty():
			_many(ar.veg.willow(i + 1), list[i], true)


func _green() -> void:
	var list := [[], [], []]
	var bush := []
	var trunks := StaticBody3D.new()
	add_child(trunks)
	var plant := func(kind: int, x: float, y: float, z: float, s: float) -> void:
		list[kind].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, y, z)))
		var c := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = 0.45 * s
		cy.height = 4.0
		c.shape = cy
		c.position = Vector3(x, y + 1.8, z)
		trunks.add_child(c)
	for i in ISLES.size():
		var c: Vector2 = ISLES[i][0]
		for j in [15, 4, 6][i]:
			var a: float = TAU * (j + _g.randf_range(-0.25, 0.25)) / [15.0, 4.0, 6.0][i] + 0.2
			var r := _edge(i, a) * _g.randf_range(0.68, 0.90)
			var x := c.x + sin(a) * r
			var z := c.y + cos(a) * r
			if i == 0 and (absf(x) < 9.0 and z > HALL.y or Vector2(x, z + 122.0).length() < 14.0 or absf(x - HALL.x) < DECK.x + 2.0 and absf(z - HALL.y) < DECK.y + 3.0):
				continue
			if lane(x, z):
				continue
			plant.call([0, 0, 1, 0, 0, 2][j % 6], x, _top(i, x, z), z, _g.randf_range(0.95, 1.5))
	plant.call(0, ISLES[2][0].x + 1.0, _top(2, ISLES[2][0].x + 1.0, ISLES[2][0].y - 1.0), ISLES[2][0].y - 1.0, 2.1)
	# mép bí cảnh phía bắc: vài gốc tùng già nghiêng ra vực
	for a: float in [2.52, 2.95, 3.62, 3.86, 2.30, 4.15]:
		var r := rim(a, ar.noise) - 4.0
		plant.call(0, sin(a) * r, ar.height(sin(a) * r, cos(a) * r), cos(a) * r, _g.randf_range(1.1, 1.6))
	for f in FAR.size():
		for j in 4:
			var a := TAU * (j + _g.randf()) / 4.0
			var r: float = FAR[f][1] * 0.62
			var c: Vector3 = FAR[f][0]
			list[[0, 2, 1, 0][j]].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(1.0, 1.7)), c + Vector3(sin(a) * r, -0.2, cos(a) * r)))
	for i in ISLES.size():                 # bụi cây bồng quanh mép cho đảo mềm viền
		for j in [46, 14, 16][i]:
			var a := _g.randf() * TAU
			var r := _edge(i, a) * _g.randf_range(0.86, 0.985)
			var x: float = ISLES[i][0].x + sin(a) * r
			var z: float = ISLES[i][0].y + cos(a) * r
			if (i == 0 and (absf(x) < 7.0 and z > HALL.y or Vector2(x, z + 122.0).length() < 13.0)) or over(x, z) < -100.0 or lane(x, z):
				continue
			bush.append(_put(Vector3(x, _top(i, x, z) - 0.1, z), _g.randf_range(0.5, 1.15)))
	for j in 70:
		var a := _g.randf() * TAU
		var r := rim(a, ar.noise) - _g.randf_range(0.5, 5.0)
		var x := sin(a) * r
		var z := cos(a) * r
		if minf(absf(x), absf(z)) > 5.0 and absf(angle_difference(a, atan2(steps[0].x, steps[0].z))) > 0.14:
			bush.append(_put(Vector3(x, ar.height(x, z) - 0.1, z), _g.randf_range(0.5, 1.2)))
	for f: Array in FAR:
		for j in 12:
			var a := _g.randf() * TAU
			_peak_bush.append(_put(f[0] + Vector3(sin(a), 0, cos(a)) * f[1] * _g.randf_range(0.75, 0.98), _g.randf_range(1.0, 2.2)))
	_many(ar.veg.bush(4, true), _peak_bush)
	var old := [ar.veg.pine(5, 6.4), ar.veg.pine(12, 5.6), ar.veg.pine(23, 6.2), ar.veg.pine(12, 6.6, 2.1)]
	for q in 3:
		_many(old[q], list[0].filter(func(t: Transform3D) -> bool: return posmod(int(t.origin.x * 7.0), 3) == q))
	# trên mỏm đá: một gốc tùng cổ thụ nghiêng ra vực, hai gốc nhỏ phía đối diện
	for p: Array in [[3, 11.6, 0.4, 1.0, Vector2(-0.5, -0.9)], [0, 22.0, -1.0, 1.2, Vector2(0.4, -1.0)], [2, -14.5, -0.6, 1.0, Vector2(-0.6, -1.0)], [1, -19.0, 2.2, 1.25, Vector2(0.7, -0.8)]]:
		var x: float = CRAG.x + p[1]
		var z: float = CRAG.y + p[2]
		var way: Vector2 = p[4]
		var spin: float = (old[p[0]].get_meta("lean") as float) - way.angle()
		_many(old[p[0]], [Transform3D(Basis(Vector3.UP, spin).scaled(Vector3.ONE * p[3]), Vector3(x, ar.height(x, z) - 0.1, z))], true)
		var c := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = 0.6 * p[3] if p[0] < 3 else 1.1
		cy.height = 4.0
		c.shape = cy
		c.position = Vector3(x, ar.height(x, z) + 1.8, z)
		trunks.add_child(c)
	_trim()
	_many(ar.veg.tree(33, "hoa"), list[1])
	_many(ar.veg.tree(35, "la"), list[2])
	_many(ar.veg.bush(4), bush)
	# cỏ trên đảo và cỏ rủ quanh mép vực
	var blade: Mesh = ar.grass[0].multimesh.mesh
	for i in ISLES.size():
		var tufts := []
		for j in [9500, 1300, 1500][i]:
			var a := _g.randf() * TAU
			var r := _edge(i, a) * (sqrt(_g.randf()) * 0.99 if j % 3 > 0 else _g.randf_range(0.93, 0.995))
			var x: float = ISLES[i][0].x + sin(a) * r
			var z: float = ISLES[i][0].y + cos(a) * r
			if i == 0 and (absf(x) < 3.5 and z > HALL.y or Vector2(x, z + 122.0).length() < 9.3 or absf(x - HALL.x) < DECK.x + 1.0 and absf(z - HALL.y) < DECK.y + 1.0):
				continue
			tufts.append(_tuft(x, _top(i, x, z), z, a, r / _edge(i, a)))
		_grass(blade, tufts)
	var edge := []
	for j in 3200:
		var a := _g.randf() * TAU
		var r := rim(a, ar.noise) - pow(_g.randf(), 1.6) * 12.0
		if absf(cos(a) * r) < 4.0:         # chừa chỗ đầu cầu sang Kiếm Trủng, Huyết Trì
			continue
		edge.append(_tuft(sin(a) * r, ar.height(sin(a) * r, cos(a) * r), cos(a) * r, a, 1.0 - (rim(a, ar.noise) - r) / 30.0))
	edge = edge.filter(func(t: Transform3D) -> bool: return absf(t.origin.x) > 4.0 or t.origin.z < 0.0)      # đầu cầu sang Cổ Dược Viên
	for q in 6:
		_grass(blade, edge.filter(func(t: Transform3D) -> bool: return int(fposmod(atan2(t.origin.x, t.origin.z), TAU) / TAU * 5.999) == q))


## Chi tiết nhỏ: dây leo rủ mép đảo, xích sắt treo, cột đá nhỏ nhô khỏi mây.
func _trim() -> void:
	var hang := []
	for i in ISLES.size():
		for j in [54, 18, 18][i]:
			var a := _g.randf() * TAU
			var r := _edge(i, a) + 0.75
			var q := Vector3(sin(a), 0, cos(a))
			if i == 0 and absf(a if a < PI else a - TAU) < 0.17:
				continue
			hang.append(Transform3D(_facing(q).scaled(Vector3.ONE * _g.randf_range(0.8, 1.9)), Vector3(ISLES[i][0].x, _top(i, ISLES[i][0].x + q.x * (r - 1.8), ISLES[i][0].y + q.z * (r - 1.8)) - 0.25, ISLES[i][0].y) + q * r))
	_many(ar.veg.vine(), hang)
	var iron := Khoi.new()
	var chain := func(from: Vector3, to: Vector3, sag: float, big: float) -> void:
		var n := int(from.distance_to(to) * (1.0 + sag * 0.02) / (big * 1.5))
		for k in n:
			var u := (k + 0.5) / n
			var p := from.lerp(to, u) - Vector3(0, sin(u * PI) * sag, 0)
			var p2 := from.lerp(to, u + 0.5 / n) - Vector3(0, sin((u + 0.5 / n) * PI) * sag, 0)
			var d := (p2 - p).normalized()
			var side := d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized().rotated(d, PI / 2 * (k % 2))
			for e: float in [-1.0, 1.0]:
				iron.tube([p - d * big - side * 0.0 + side * e * big * 0.12, p + side * e * big * 0.42, p + d * big + side * e * big * 0.12], big * 0.15, big * 0.15, 3, Color(0.13, 0.115, 0.105, 0.75))
	for p: Array in [[0, 0.95, 0.80, 13.0], [0, 1.18, 0.72, 9.0], [0, -0.85, 0.80, 10.0], [2, 0.35, 0.72, 12.0], [2, -0.2, 0.62, 8.0], [1, 0.2, 0.7, 9.0]]:
		var c: Vector2 = ISLES[p[0]][0]
		var a: float = p[1]
		var at := Vector3(c.x, ISLES[p[0]][2] - ISLES[p[0]][3] * 0.42, c.y) + Vector3(sin(a), 0, cos(a)) * _edge(p[0], a) * float(p[2])
		chain.call(at, at - Vector3(0, p[3], 0), 0.0, 0.42)
	chain.call(Vector3(ISLES[1][0].x - 9.0, 6.0, ISLES[1][0].y + 8.0), Vector3(CRAG.x + 15.5, ar.height(CRAG.x + 15.5, -75.0) + 0.8, -76.5), 5.5, 0.5)
	_show(iron.mesh(), _mat("cung", {"stone": ar._tex("rock_face_03"), "wood": ar._tex("oak_wood_planks")}))
	var tops := []
	for p: Array in [["tang_5", -21.0, -8.5, -103.0, 5.2, 0.4], ["tang_1", 27.0, -9.0, -97.0, 4.6, 1.2], ["tang_5", -38.0, -10.0, -92.0, 4.4, 2.4], ["tang_1", 16.0, -13.0, -101.0, 3.4, 2.0]]:
		var box: Vector3 = (ar.veg.stones["tru"][0] as Mesh).get_aabb().size
		var at := Vector3(p[1], p[2], p[3])
		_piece("tru", Transform3D(Basis(Vector3.UP, p[5]) * Basis.from_scale(Vector3(p[4] * 2.1 / box.x, p[4] * 3.9 / box.y, p[4] * 1.9 / box.z)), at))
		tops.append(_put(at + Vector3(0, 1.55 * p[4] * 1.25 - 0.9, 0), 0.9))
	_many(ar.veg.bush(4), tops)


func _tuft(x: float, y: float, z: float, a: float, k: float) -> Transform3D:
	var s := _g.randf_range(0.75, 1.35)
	var b := Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(s, s, s))
	if k > 0.97:
		b = Basis(Vector3(cos(a), 0, -sin(a)), 0.9) * b
	return Transform3D(b, Vector3(x, y - 0.05, z))


func _grass(blade: Mesh, list: Array) -> void:
	if list.size() > 700:                  # chia ô 16 mét để chỉ vẽ ô ở gần
		var cells := {}
		for t: Transform3D in list:
			var k := Vector2i(floori(t.origin.x / 16.0), floori(t.origin.z / 16.0))
			if not cells.has(k):
				cells[k] = []
			cells[k].append(t)
		for k: Vector2i in cells:
			if cells[k].size() <= 700:
				_grass(blade, cells[k])
			else:
				_grass(blade, cells[k].slice(0, 700))
		return
	if list.is_empty():
		return
	var mid := Vector3.ZERO
	for t: Transform3D in list:
		mid += t.origin / list.size()
	var own := []
	for t: Transform3D in list:
		own.append(Transform3D(t.basis, t.origin - mid))
	var x := _many(blade, own)
	x.position = mid
	x.visibility_range_end_margin = 4.0
	ar.grass.append(x)


# ---------- kiến trúc ----------

## Mái cong lợp ngói. ix, iz: nửa cạnh trên; hx, hz: nửa cạnh dưới; rise: mái cao; lift: góc mái hếch lên.
func _roof(tile: Khoi, body: Khoi, t: Transform3D, ix: float, iz: float, hx: float, hz: float, rise: float, lift: float, near := true) -> void:
	var NU := 22 if near else 10
	var NV := 9 if near else 5
	for f in 4:
		var turn := Transform3D(Basis(Vector3.UP, f * PI / 2.0))
		var a := ix if f % 2 == 0 else iz
		var b := iz if f % 2 == 0 else ix
		var c := hx if f % 2 == 0 else hz
		var d := hz if f % 2 == 0 else hx
		var P := PackedVector3Array()
		var U := PackedVector2Array()
		var C := PackedColorArray()
		var L := PackedVector3Array()
		for j in NV + 1:
			var v := j / float(NV)
			for i in NU + 1:
				var s := i / float(NU) * 2.0 - 1.0
				s = signf(s) * (1.0 - pow(1.0 - absf(s), 1.5))
				var up := lift * pow(absf(s), 6.0) * v * v
				var p := Vector3(s * lerpf(a, c, v) * (1.0 + 0.05 * pow(absf(s), 6.0) * v * v), rise * pow(1.0 - v, 1.55) + up, lerpf(b, d, v) * (1.0 + 0.05 * pow(absf(s), 6.0) * v * v))
				P.append(t * turn * p)
				U.append(Vector2(p.x, v * Vector2(d - b, rise).length()))
				C.append(Color(v, 0, 0))
				if j == NV:
					L.append(p)
		tile.sheet(P, NU, NV, C, Vector2.ONE, false, false, U)
		# diềm mái mạ vàng và mặt dưới mái
		for i in NU:
			var p0 := L[i]
			var p1 := L[i + 1]
			var dn := Vector3(0, -0.29, 0)
			body.quad(t * turn * p0, t * turn * p1, t * turn * (p1 + dn), t * turn * (p0 + dn), (t.basis * turn.basis * Vector3.BACK).normalized(), EAVE, p1.x - p0.x, 0.29, Vector2(p0.x, 0))
			var q0 := Vector3(p0.x / c * maxf(a, c * 0.45), 0.20 * rise, lerpf(maxf(b, d * 0.45), d, 0.0))
			var q1 := Vector3(p1.x / c * maxf(a, c * 0.45), q0.y, q0.z)
			body.quad(t * turn * (p0 + dn), t * turn * (p1 + dn), t * turn * q1, t * turn * q0, (t.basis * Vector3.DOWN).normalized(), RAFT, p1.x - p0.x, d - b, Vector2(p0.x, 0))
		# bờ chảy ở góc, đầu cong vút lên
		var H := PackedVector3Array()
		for j in 9:
			var v := j / 8.0
			H.append(t * turn * Vector3(lerpf(a, c, v) * (1.0 + 0.05 * v * v), rise * pow(1.0 - v, 1.55) + lift * v * v + 0.12, lerpf(b, d, v) * (1.0 + 0.05 * v * v)))
		for j in range(1, 7):                  # đầu đao cong vút rồi cuộn nhẹ vào trong
			var w := j / 6.0
			H.append(t * turn * (Vector3(c * 1.05, lift + 0.12, d * 1.05) + Vector3(0.58 * sin(w * 2.0), 0.30 * w + 0.95 * w * w, 0.58 * sin(w * 2.0))))
		body.tube(H, 0.17, 0.035, 6, GOLD)
	if iz < 0.05:                          # bờ nóc và hai đầu kìm
		body.box(t * Transform3D(Basis.IDENTITY, Vector3(0, rise + 0.16, 0)), Vector3(ix * 2.0 + 0.3, 0.52, 0.34), GOLD)
		for s: float in [-1.0, 1.0]:
			var K: PackedVector3Array = []
			for q in 9:                        # kìm nóc: đuôi cá uốn cong, chóp cuộn ra ngoài
				var w := q / 8.0
				K.append(t * Vector3(s * (ix + 0.12 + sin(w * 3.3) * 0.34 - w * 0.42 + 0.34 * w * w * w), rise + 0.25 + w * 1.25, 0))
			body.tube(K, 0.27, 0.05, 7, GOLD)
			body.lathe(t * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(s * (ix + 0.02), rise + 0.42, -0.22)), [[0.0, 0.10], [0.0, 0.27], [0.44, 0.27], [0.44, 0.10]], 10, GOLD)
		if ix > 2.0:
			body.cyl(t * Transform3D(Basis.IDENTITY, Vector3(0, rise + 0.4, 0)), 0.34, 0.16, 0.7, 8, GOLD)
			body.cyl(t * Transform3D(Basis.IDENTITY, Vector3(0, rise + 1.1, 0)), 0.30, 0.02, 0.75, 8, GOLD)


## Một tầng lầu: tường, cửa sổ sáng đèn, hàng cột, xà vẽ hoa văn, đấu củng đỡ mái.
func _storey(k: Khoi, t: Transform3D, hx: float, hz: float, h: float, bays: int, porch: float, near := true) -> void:
	var wx := hx - porch
	var wz := hz - porch
	k.box(t * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.5, 0)), Vector3(wx * 2.0, h, wz * 2.0), Color(0.50, 0.20, 0.13, 0.75))
	for f in 4:
		var turn := t * Transform3D(Basis(Vector3.UP, f * PI / 2.0))
		var w := wx if f % 2 == 0 else wz
		var d := wz if f % 2 == 0 else wx
		var W := hx if f % 2 == 0 else hz
		var D := hz if f % 2 == 0 else hx
		var n := bays if f % 2 == 0 else maxi(int(round(bays * hz / hx)), 2)
		var nor := (turn.basis * Vector3.BACK).normalized()
		for i in n:
			var x := (i + 0.5) / n * 2.0 - 1.0
			var half := w / n * 0.80
			var low := 0.35 if f == 0 and i == n / 2 else h * 0.22
			var z := d + 0.03
			k.quad(turn * Vector3(x * w - half, low, z), turn * Vector3(x * w + half, low, z), turn * Vector3(x * w + half, h * 0.74, z), turn * Vector3(x * w - half, h * 0.74, z), nor, PANE, half * 2.0, h * 0.74 - low)
		for i in n + 1:
			var x := (i / float(n) * 2.0 - 1.0) * (W - 0.3)
			if i < n:
				k.cyl(turn * Transform3D(Basis.IDENTITY, Vector3(x, 0.0, D - 0.3)), 0.34, 0.30, h, 10, RED)
				k.cyl(turn * Transform3D(Basis.IDENTITY, Vector3(x, 0.0, D - 0.3)), 0.55, 0.42, 0.35, 10, WHITE)
		k.box(turn * Transform3D(Basis.IDENTITY, Vector3(0, h - 0.40, D - 0.3)), Vector3(W * 2.0, 0.70, 0.34), PAINT)
		k.box(turn * Transform3D(Basis.IDENTITY, Vector3(0, h + 0.02, D - 0.25)), Vector3(W * 2.0 + 0.2, 0.14, 0.50), GOLD)
		if not near:
			continue
		var m := int(W * 2.0 / 1.5)
		for i in m:
			k.bracket(turn * Transform3D(Basis.IDENTITY, Vector3(((i + 0.5) / m * 2.0 - 1.0) * W, h + 0.10, D - 0.25)), false, 2)


## Lan can đá trắng dọc một đoạn thẳng.
func _rail(k: Khoi, a: Vector3, b: Vector3, gap := 1.9) -> void:
	var d := b - a
	var n := maxi(int(round(d.length() / gap)), 1)
	var flat := Vector3(d.x, 0, d.z).normalized()
	var side := Basis(Vector3(-flat.z, 0, flat.x), Vector3.UP, flat)
	for i in n + 1:
		var p := a + d * i / n
		k.box(Transform3D(side, p + Vector3(0, 0.52, 0)), Vector3(0.24, 1.04, 0.24), WHITE)
		k.lathe(Transform3D(side, p + Vector3(0, 1.04, 0)), [[0.0, 0.11], [0.05, 0.17], [0.15, 0.16], [0.30, 0.015]], 6, WHITE * Color(1.08, 1.08, 1.08, 1.0))      # búp sen đầu trụ
	var along := d.normalized()
	var tilt := Basis(side.x, along.cross(side.x).normalized(), along)
	k.box(Transform3D(tilt, a + d * 0.5 + Vector3(0, 0.88, 0)), Vector3(0.17, 0.12, d.length()), WHITE)
	k.box(Transform3D(tilt, a + d * 0.5 + Vector3(0, 0.34, 0)), Vector3(0.10, 0.44, d.length()), CARVE)      # tấm đá chạm mây
	k.box(Transform3D(tilt, a + d * 0.5 + Vector3(0, 0.06, 0)), Vector3(0.20, 0.12, d.length()), WHITE)
	for i in n:
		for e: float in [0.30, 0.70]:          # con tiện đỡ tay vịn
			k.lathe(Transform3D(side, a + d * (i + e) / n + Vector3(0, 0.55, 0)), [[0.0, 0.045], [0.09, 0.085], [0.20, 0.04], [0.28, 0.08]], 5, WHITE)


func _finish(body: Khoi, tile: Khoi, shadow: bool, solid := true) -> void:
	if _cung == null:
		_cung = _mat("cung", {"stone": ar._tex("rock_face_03"), "wood": ar._tex("oak_wood_planks")})
		_ngoi = _mat("ngoi")
	_show(body.mesh(), _cung, shadow)
	var r := tile.mesh()
	_show(r, _ngoi, shadow)
	if solid:
		_solid(r.create_trimesh_shape())


var _cung: ShaderMaterial
var _ngoi: ShaderMaterial


func _palace() -> void:
	var k := Khoi.new()
	var r := Khoi.new()
	var y0: float = ISLES[0][2]
	var o := Transform3D(Basis.IDENTITY, Vector3(HALL.x, y0, HALL.y))
	# nền hai cấp, bậc thềm, lan can
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, UP * 0.5 - 1.5, 0)), Vector3(DECK.x * 2.0, UP + 3.0, DECK.y * 2.0), WHITE)
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, UP - 0.16, 0)), Vector3(DECK.x * 2.0 + 0.5, 0.32, DECK.y * 2.0 + 0.5), WHITE * Color(1.06, 1.06, 1.06, 1.0))
	_box(Vector3(DECK.x * 2.0, UP + 3.0, DECK.y * 2.0), o * Vector3(0, UP * 0.5 - 1.5, 0))
	var n := 12
	for i in n:
		var h := UP * (1.0 - i / float(n))
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.5 - 0.5, DECK.y + STAIR * (i + 0.5) / n)), Vector3(10.0, h + 1.0, STAIR / n + 0.02), WHITE)
	var ramp := ConvexPolygonShape3D.new()
	ramp.points = [Vector3(-5, UP, DECK.y), Vector3(5, UP, DECK.y), Vector3(-5, 0, DECK.y + STAIR), Vector3(5, 0, DECK.y + STAIR), Vector3(-5, -1, DECK.y), Vector3(5, -1, DECK.y)]
	_solid(ramp, o)
	for s: float in [-1.0, 1.0]:
		_rail(k, o * Vector3(s * 5.3, UP, DECK.y - 0.2), o * Vector3(s * 5.3, 0.0, DECK.y + STAIR))
		_rail(k, o * Vector3(s * 5.3, UP, DECK.y - 0.3), o * Vector3(s * (DECK.x - 0.3), UP, DECK.y - 0.3))
		_rail(k, o * Vector3(s * (DECK.x - 0.3), UP, DECK.y - 0.3), o * Vector3(s * (DECK.x - 0.3), UP, -DECK.y + 0.3))
	# chính điện ba tầng mái
	var b := o * Transform3D(Basis.IDENTITY, Vector3(0, UP, -2.0))
	k.box(b * Transform3D(Basis.IDENTITY, Vector3(0, 0.3, 0)), Vector3(28.6, 0.6, 16.6), WHITE)
	_storey(k, b * Transform3D(Basis.IDENTITY, Vector3(0, 0.6, 0)), 13.5, 7.6, 6.2, 9, 2.0)
	_roof(r, k, b * Transform3D(Basis.IDENTITY, Vector3(0, 7.45, 0)), 10.0, 5.2, 17.0, 11.0, 2.7, 1.5)
	_storey(k, b * Transform3D(Basis.IDENTITY, Vector3(0, 9.7, 0)), 10.2, 5.3, 3.4, 7, 0.9)
	_roof(r, k, b * Transform3D(Basis.IDENTITY, Vector3(0, 13.75, 0)), 7.2, 3.6, 13.0, 8.2, 2.1, 1.3)
	_storey(k, b * Transform3D(Basis.IDENTITY, Vector3(0, 15.5, 0)), 7.4, 3.7, 3.0, 5, 0.7)
	_roof(r, k, b * Transform3D(Basis.IDENTITY, Vector3(0, 19.1, 0)), 5.6, 0.0, 10.2, 6.6, 4.0, 1.4)
	k.box(b * Transform3D(Basis.IDENTITY, Vector3(0, 6.1, 7.75)), Vector3(3.6, 1.2, 0.16), DARK)
	for s: float in [-1.0, 1.0]:
		k.box(b * Transform3D(Basis.IDENTITY, Vector3(0, 6.1 + s * 0.62, 7.78)), Vector3(3.8, 0.10, 0.2), GOLD)
	_box(Vector3(23.0, 8.0, 11.4), b * Vector3(0, 4.6, 0))
	_box(Vector3(19.0, 12.0, 9.0), b * Vector3(0, 13.0, 0))
	var ding := []
	# hai lầu phụ nối bằng hành lang
	for s: float in [-1.0, 1.0]:
		var p := o * Transform3D(Basis.IDENTITY, Vector3(s * 21.5, UP, 2.5))
		k.box(p * Transform3D(Basis.IDENTITY, Vector3(0, 0.25, 0)), Vector3(8.4, 0.5, 8.4), WHITE)
		_storey(k, p * Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 0)), 3.6, 3.6, 4.0, 3, 0.9)
		_roof(r, k, p * Transform3D(Basis.IDENTITY, Vector3(0, 5.15, 0)), 2.4, 2.4, 5.6, 5.6, 1.7, 1.1)
		_storey(k, p * Transform3D(Basis.IDENTITY, Vector3(0, 6.6, 0)), 2.5, 2.5, 2.4, 3, 0.5)
		_roof(r, k, p * Transform3D(Basis.IDENTITY, Vector3(0, 9.6, 0)), 0.02, 0.0, 4.3, 4.3, 3.2, 1.1)
		k.cyl(p * Transform3D(Basis.IDENTITY, Vector3(0, 12.8, 0)), 0.30, 0.04, 1.6, 8, GOLD)
		_box(Vector3(5.6, 9.0, 5.6), p * Vector3(0, 4.5, 0))
		var w := o * Transform3D(Basis.IDENTITY, Vector3(s * 15.9, UP, -1.0))
		_storey(k, w, 2.4, 2.2, 3.2, 2, 0.5)
		_roof(r, k, w * Transform3D(Basis.IDENTITY, Vector3(0, 3.8, 0)), 2.4, 0.0, 3.0, 3.6, 1.5, 0.2)
		_box(Vector3(4.8, 4.0, 4.0), w * Vector3(0, 2.0, 0))
		# đỉnh hương và trụ đèn đá trước thềm
		var c := Transform3D(Basis.IDENTITY, Vector3(s * 7.4, y0, HALL.y + DECK.y + STAIR + 1.5))
		k.cyl(c, 1.0, 0.8, 0.5, 8, WHITE)
		k.cyl(c * Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 0)), 0.8, 0.02, 0.02, 8, WHITE)
		ding.append(c * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, 0.5, 0)))
		_box(Vector3(1.8, 2.4, 1.8), c * Vector3(0, 1.2, 0))
	_finish(k, r, false)
	sculpt("dinh", ding)


## Đồ điêu khắc nướng sẵn (tools/tac_da.gd): den_da, su_tu, dinh.
var _tac := {}
func sculpt(name: String, list: Array, shadow := true) -> MultiMeshInstance3D:
	if not _tac.has(name):
		var up := {"anh": load("res://assets/env/tac/%s.jpg" % name)}
		if name == "dinh":
			up.merge({"dark": Color(0.16, 0.10, 0.045), "light": Color(0.80, 0.56, 0.23), "moss": 0.0, "metal": 0.72})
		elif name == "su_tu":
			up.merge({"moss": 0.35, "deep": 0.02})
		_tac[name] = _mat("tac", up)
	var x := _many(load("res://assets/env/tac/%s.res" % name), list, shadow)
	x.material_override = _tac[name]
	return x


## Đèn đá cao k × 2,9 mét, trong lòng có lửa.
func stone_lamps(list: Array) -> Array:
	var x := sculpt("den_da", list)
	var k := Khoi.new()
	for t: Transform3D in list:
		k.box(t * Transform3D(Basis.IDENTITY, Vector3(0, 1.93, 0)), Vector3(0.30, 0.34, 0.30), PANE)
	return [x, _show(k.mesh(), _mat("cung", {"stone": ar._tex("rock_face_03"), "wood": ar._tex("oak_wood_planks")}))]


## Cổng bài phương: bốn trụ, ba mái ngói lưu ly. Trả về vị trí để đặt tên.
func gate(at: Vector3) -> void:
	var k := Khoi.new()
	var r := Khoi.new()
	var o := Transform3D(Basis.IDENTITY, at)
	for x: float in [-7.2, -3.6, 3.6, 7.2]:
		var tall := 7.4 if absf(x) < 5.0 else 5.4
		k.plinth(o * Transform3D(Basis.IDENTITY, Vector3(x, -0.25, 0)), 1.42, 2.3, 1.65)
		k.cyl(o * Transform3D(Basis.IDENTITY, Vector3(x, 1.4, 0)), 0.38, 0.34, tall - 1.4, 14, RED)
		k.lathe(o * Transform3D(Basis.IDENTITY, Vector3(x, 1.40, 0)), [[0.0, 0.56], [0.10, 0.60], [0.22, 0.50], [0.28, 0.40]], 14, WHITE)
		k.lathe(o * Transform3D(Basis.IDENTITY, Vector3(x, tall - 0.95, 0)), [[0.0, 0.36], [0.04, 0.40], [0.22, 0.40], [0.26, 0.36]], 14, GOLD)
		for s: float in [-1.0, 1.0]:
			# trống đá ôm chân cột
			var drum := o * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x + 0.19, 1.95, s * 0.74))
			k.lathe(drum, [[0.0, 0.02], [0.0, 0.30], [0.03, 0.33], [0.03, 0.44], [0.06, 0.47], [0.32, 0.47], [0.35, 0.44], [0.35, 0.33], [0.38, 0.30], [0.38, 0.02]], 18, WHITE)
			k.box(o * Transform3D(Basis.IDENTITY, Vector3(x, 1.47, s * 0.78)), Vector3(0.52, 0.16, 0.66), CARVE)
		_box(Vector3(0.95, tall, 0.95), o * Vector3(x, tall * 0.5, 0))
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 6.95, 0)), Vector3(8.6, 0.62, 0.52), PAINT)
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 5.35, 0)), Vector3(7.4, 0.46, 0.44), PAINT)
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 6.13, 0)), Vector3(3.5, 1.08, 0.30), DARK)
	for y: float in [5.62, 6.64]:
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, y, 0)), Vector3(3.7, 0.09, 0.38), GOLD)
	_brackets(k, o * Transform3D(Basis.IDENTITY, Vector3(0, 7.28, 0)), 4.1)
	_roof(r, k, o * Transform3D(Basis.IDENTITY, Vector3(0, 7.95, 0)), 3.6, 0.0, 5.5, 2.3, 1.75, 0.85)
	for s: float in [-1.0, 1.0]:
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(s * 5.4, 4.95, 0)), Vector3(4.6, 0.52, 0.48), PAINT)
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(s * 5.4, 4.05, 0)), Vector3(3.6, 0.36, 0.40), RED)
		_brackets(k, o * Transform3D(Basis.IDENTITY, Vector3(s * 5.5, 5.24, 0)), 2.1)
		_roof(r, k, o * Transform3D(Basis.IDENTITY, Vector3(s * 5.75, 5.90, 0)), 1.7, 0.0, 3.0, 2.0, 1.35, 0.75)
	for x: float in [-2.7, 2.7]:
		k.lantern(o * Transform3D(Basis.IDENTITY, Vector3(x, 5.12, 0)), 1.15)
	_finish(k, r, true, false)
	var out := signf(at.z)                 # hai sư tử đá canh phía ngoài cổng
	var base := Khoi.new()
	var pair := []
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 5.4, 0, at.z + out * 3.3)
		p.y = ar.height(p.x, p.z) - 0.15
		base.plinth(Transform3D(Basis.IDENTITY, p), 1.25, 1.7, 0.95)
		pair.append(Transform3D(Basis(Vector3.UP, 0.0 if out > 0.0 else PI), p + Vector3(0, 0.93, 0)))
		_box(Vector3(1.2, 2.6, 1.6), p + Vector3(0, 1.3, 0))
	_show(base.mesh(), _cung)
	sculpt("su_tu", pair)


func _sign(at: Vector3) -> void:
	for s: float in [-1.0, 1.0]:
		var l := Label3D.new()
		l.text = "BÍ CẢNH"
		l.font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
		l.font_size = 72
		l.pixel_size = 0.0085
		l.modulate = Color(0.92, 0.74, 0.38)
		l.outline_size = 0
		l.double_sided = false
		l.position = at + Vector3(0, 6.13, 0.17 * s)
		l.rotation.y = 0.0 if s > 0.0 else PI
		add_child(l)


func _brackets(k: Khoi, t: Transform3D, half: float) -> void:
	var m := int(half * 2.0 / 1.25)
	for i in m:
		k.bracket(t * Transform3D(Basis.IDENTITY, Vector3(((i + 0.5) / m * 2.0 - 1.0) * half, 0.0, 0)), true)
	k.box(t * Transform3D(Basis.IDENTITY, Vector3(0, 0.30, 0)), Vector3(half * 2.0, 0.60, 0.14), DARK)      # ván chắn giữa các cụm


func _bridge() -> void:
	var k := Khoi.new()
	var f := (span[-1] - span[0]) * Vector3(1, 0, 1)
	var side := Vector3(-f.z, 0, f.x).normalized()
	var col := PackedVector3Array()
	var foot := minf(span[0].y, span[-1].y)
	for i in 24:
		var a := span[i]
		var b := span[i + 1]
		var w := side * 1.95
		k.quad(a - w, a + w, b + w, b - w, Vector3.UP, WHITE, 3.9, a.distance_to(b), Vector2(0, i * 0.9))
		col.append_array([a - w, a + w, b + w, a - w, b + w, b - w])
		var ta := i / 24.0
		var tb := (i + 1) / 24.0
		# lòng vòm: dày ở hai chân, mỏng ở giữa
		var la := a - Vector3(0, 0.75 + 5.5 * pow(absf(ta * 2.0 - 1.0), 2.6), 0)
		var lb := b - Vector3(0, 0.75 + 5.5 * pow(absf(tb * 2.0 - 1.0), 2.6), 0)
		for s: float in [-1.0, 1.0]:
			k.quad(a + w * s, b + w * s, lb + w * s, la + w * s, side * s, WHITE * Color(0.92, 0.90, 0.88, 1.0), a.distance_to(b), a.y - la.y, Vector2(i * 0.9, 0))
		k.quad(la - w, la + w, lb + w, lb - w, Vector3.DOWN, WHITE * Color(0.6, 0.6, 0.62, 1.0), 3.9, 1.0)
	for i in range(0, 24, 3):
		for s: float in [-1.0, 1.0]:
			_rail(k, span[i] + side * s * 1.8, span[i + 3] + side * s * 1.8, 1.5)
	if _cung == null:
		_cung = _mat("cung", {"stone": ar._tex("rock_face_03"), "wood": ar._tex("oak_wood_planks")})
		_ngoi = _mat("ngoi")
	_show(k.mesh(), _cung)
	var c := ConcavePolygonShape3D.new()
	c.backface_collision = true
	c.set_faces(col)
	_solid(c)
	assert(foot > 0.0)


func _far_isles() -> void:
	var rock := Khoi.new()
	var body := Khoi.new()
	var tile := Khoi.new()
	for f: Array in FAR:
		var c: Vector3 = f[0]
		var r: float = f[1]
		var sd := c.x
		var rad := func(a: float) -> float: return r * (1.0 + 0.30 * ar.noise.get_noise_2d(sin(a) * 40.0 + sd, cos(a) * 40.0))
		_cliff(rock, Vector3(c.x, 0, c.z), 44, 16, f[2], rad, func(_a: float) -> float: return c.y, true, sd)
		var P := PackedVector3Array()
		for j in 4:
			for i in 45:
				var a := TAU * (i % 44) / 44.0
				var q: float = rad.call(a) * j / 3.0
				P.append(c + Vector3(sin(a) * q, 1.4 * (1.0 - j / 3.0), cos(a) * q))
		rock.sheet(P, 44, 3, Color(0.8, 0.0, 0.0), Vector2.ONE, false, true)
		if f[3]:
			var t := Transform3D(Basis(Vector3.UP, sd), c + Vector3(0, 1.2, 0))
			var y := 0.0
			for s in 3:
				var w := 3.6 - s * 0.75
				_storey(body, t * Transform3D(Basis.IDENTITY, Vector3(0, y, 0)), w, w, 3.0, 3, 0.6, false)
				_roof(tile, body, t * Transform3D(Basis.IDENTITY, Vector3(0, y + 3.7, 0)), w * 0.62 if s < 2 else 0.02, w * 0.62 if s < 2 else 0.0, w * 1.65, w * 1.65, 1.5 if s < 2 else 3.0, 0.9, false)
				y += 4.9
	_show(rock.mesh(), cliff)
	_finish(body, tile, false, false)


# ---------- thác, hạc ----------

func _falls() -> void:
	var k := Khoi.new()
	var spray := []
	var mist := []
	for f: Array in [[0, 0.0, 9.0], [0, -0.52, 4.0], [0, 0.66, 4.6], [2, 0.75, 2.6], [1, -0.55, 2.2]]:
		var i: int = f[0]
		var a: float = f[1]
		var c: Vector2 = ISLES[i][0]
		var out := Vector3(sin(a), 0, cos(a))
		var side := Vector3(out.z, 0, -out.x)
		var r := _edge(i, a)
		var w: float = f[2]
		var top: float = _top(i, c.x + out.x * (r - 0.6), c.y + out.z * (r - 0.6)) + 0.06
		var P := PackedVector3Array()
		var U := PackedVector2Array()
		var rows := 22
		var high := top - (SEA + 1.0)
		var fall_from: Array[float] = []
		for j in rows + 1:
			var t := j / float(rows)
			for s in 13:
				var x := s / 12.0 * 2.0 - 1.0
				var push := 2.0 + 3.4 * pow(t, 0.55) + 0.5 * sin(x * 7.0 + i) - 0.7 * x * x
				var down := high * t
				var off := x * w * (0.5 + 0.10 * t)
				if j == 0:
					fall_from.append(top)
				var y: float = lerpf(fall_from[s], SEA + 1.0, t)
				if j < 3:                  # ba hàng đầu nằm ôm theo mặt đất và mép vực, không thành tấm phẳng
					var lip := _edge(i, atan2(out.x * r + side.x * off, out.z * r + side.z * off))
					lip = sqrt(maxf(lip * lip - off * off, 1.0))
					push = lip - r + [-1.5, -0.35, 0.75][j]
					var at := Vector2(c.x, c.y) + Vector2(out.x, out.z) * minf(r + push, lip - 0.15) + Vector2(side.x, side.z) * off
					y = _top(i, at.x, at.y) + [-0.25, 0.05, -0.20][j]
					fall_from[s] = y
				P.append(Vector3(c.x, y, c.y) + out * (r + push) + side * off)
				U.append(Vector2(s / 12.0, down))
				k.uv2.append(Vector2(w, clampf(down / high, 0.0, 1.0)))
		k.sheet(P, 12, rows, Color.WHITE, Vector2.ONE, false, false, U)
		for s in 3 if w > 6.0 else 2:          # tấm sương phẳng ở chân thác
			var foot: Vector3 = Vector3(c.x, SEA + 4.5 + s * 3.4, c.y) + out * (r + 6.6 + s * 0.6) + side * [0.0, -0.35, 0.40][s] * w
			mist.append([foot, Vector2(w * 1.05 + 3.5, 5.0 + w * 0.42) * (1.0 - s * 0.16)])
		for s in 5 if w > 6.0 else 3:
			spray.append([Vector3(c.x, SEA + 3.0, c.y) + out * (r + 5.0) + side * _g.randf_range(-0.8, 0.8) * w, _g.randf_range(9.0, 15.0) * (1.4 if w > 6.0 else 1.0), 0.8, 0.45])
	_fall = _mat("thac")
	mats.append(_fall)
	_show(k.mesh(), _fall)
	_haze = _mat("suong")
	mats.append(_haze)
	veils.append(_haze)
	_quads(mist, _haze).sorting_offset = 6.0
	_cloud_mesh(spray, AABB(Vector3(-80, -40, -200), Vector3(160, 80, 120)))


var _haze: ShaderMaterial
var veils: Array[ShaderMaterial] = []
## Tấm sương phẳng: [tâm, nửa bề ngang và nửa bề cao].
func _quads(list: Array, mat: ShaderMaterial) -> MeshInstance3D:
	var k := Khoi.new()
	for m: Array in list:
		var o := k.v.size()
		for e: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			k.v.append(m[0])
			k.n.append(Vector3.UP)
			k.uv.append(e)
			k.uv2.append(m[1])
			k.c.append(Color(fposmod(o * 0.137, 1.0), 0, 0))
		k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var x := _show(k.mesh(), mat)
	x.extra_cull_margin = 14.0
	return x


func _cranes() -> void:
	var k := Khoi.new()
	var white := Color(0.97, 0.97, 0.95, 0.0)
	var black := Color(0.10, 0.10, 0.12, 0.0)
	var body: PackedVector3Array = []
	var R := [0.03, 0.10, 0.17, 0.20, 0.17, 0.09, 0.05]
	var P := PackedVector3Array()
	var C := PackedColorArray()
	for j in 7:
		var z := lerpf(-0.75, 0.70, j / 6.0)
		for s in 7:
			var a := TAU * s / 6.0
			P.append(Vector3(cos(a) * R[j], sin(a) * R[j] * 0.9, z))
			C.append(white if j > 0 else black)
	k.sheet(P, 6, 6, C, Vector2.ONE)
	body = [Vector3(0, 0, 0.62), Vector3(0, 0.05, 1.0), Vector3(0, 0.10, 1.45), Vector3(0, 0.10, 1.72)]
	k.tube(body, 0.075, 0.045, 5, Color(0.88, 0.88, 0.86, 0.0))
	k.tube([Vector3(0, 0.12, 1.66), Vector3(0, 0.10, 1.80)], 0.07, 0.05, 5, Color(0.75, 0.10, 0.08, 0.0))
	k.tube([Vector3(0, 0.10, 1.78), Vector3(0, 0.06, 2.12)], 0.03, 0.006, 4, Color(0.42, 0.36, 0.22, 0.0))
	for s: float in [-1.0, 1.0]:
		k.tube([Vector3(s * 0.05, -0.05, -0.6), Vector3(s * 0.05, -0.08, -1.55)], 0.022, 0.012, 4, black)
		P = []
		C = []
		for j in 4:
			for i in 9:
				var t := i / 8.0
				var chord := lerpf(0.62, 0.30, t) * (1.0 - 0.55 * pow(t, 5.0))
				var lead := 0.42 - 0.10 * sin(t * PI) * -1.0 - 0.42 * t * t
				P.append(Vector3(s * (0.10 + t * 1.75), 0.10 + (0.05 if j == 1 else 0.0), lead - chord * j / 3.0 - (0.10 * (i % 2) if j == 3 else 0.0)))
				var ink := black if (j == 3 and t < 0.75) or t > 0.86 else white
				C.append(Color(ink.r, ink.g, ink.b, t))
		k.sheet(P, 8, 3, C, Vector2.ONE, s < 0.0)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true                   # thiếu dòng này thì bộ vẽ nhân màu hạc với dữ liệu bay
	mm.mesh = k.mesh()
	var list := [[Vector3(0, 30, -112), 34.0, 0.16], [Vector3(6, 33, -112), 37.0, 0.16], [Vector3(-8, 27, -110), 33.0, 0.16], [Vector3(20, 22, 10), 62.0, -0.10], [Vector3(16, 25, 12), 66.0, -0.10], [Vector3(-30, 45, -150), 58.0, 0.11], [Vector3(-34, 42, -146), 62.0, 0.11], [Vector3(60, 38, -70), 44.0, -0.13]]
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 1.0), list[i][0]))
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(0.13 * i + 0.012 * (i % 3), list[i][1], list[i][2], 2.5))
	birds = MultiMeshInstance3D.new()
	birds.multimesh = mm
	birds.material_override = _mat("hac")
	birds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	birds.custom_aabb = AABB(Vector3(-110, 0, -230), Vector3(230, 70, 320))
	add_child(birds)


# ---------- theo thời tiết và mức đồ họa ----------

## Chiêu đổi cả trời đất (đêm sao, giông, thủy mặc) chỉ nhuộm được vật đặc; mây khối và thác là vật trong nên phải tự ngả màu theo.
var screens := []
var _veil := Vector4.ZERO
func _process(_dt: float) -> void:
	_turn()
	if screens.is_empty() and _veil == base:
		return
	var to := base
	screens = screens.filter(func(s: Array) -> bool: return is_instance_valid(s[0]) and not (s[0] as Node).is_queued_for_deletion())
	for s: Array in screens:
		if not (s[0] as Node3D).visible:
			continue
		var m: ShaderMaterial = s[1]
		for k: String in ["storm", "stars", "night", "ink"]:
			var v: Variant = m.get_shader_parameter(k)
			if v == null or float(v) <= to.w:
				continue
			var c := Vector3(0.07, 0.09, 0.19)
			match k:
				"night": c = Vector3(0.10, 0.07, 0.16)
				"ink": c = Vector3(0.62, 0.60, 0.55)
				"storm":
					var cast: Variant = m.get_shader_parameter("cast")
					c = (cast if cast != null else Vector3(0.42, 0.50, 0.66)) * 0.42
			to = Vector4(c.x, c.y, c.z, minf(float(v), 1.0))
	_veil = to
	for m: ShaderMaterial in [_pm, _fall] + veils:
		m.set_shader_parameter("veil", to)


var base := Vector4(0, 0, 0, 0)            # màu mây của vùng đang đứng: Huyết Trì ngả đỏ tím

## Trời nổi giông thì biển mây, mây khối và thác cũng sầm lại.
func gloom(k: float) -> void:
	for m in mats:
		m.set_shader_parameter("dim", 1.0 - 0.52 * k)


func quality(q: int) -> void:
	cliff.set_shader_parameter("nhe", q == 0)
	_tick = 5
	for n: String in ar.veg.stones:
		ar.veg.stones[n][1].set_shader_parameter("nhe", q == 0)
	for p in puffs:
		p.multimesh.visible_instance_count = int(p.multimesh.instance_count * [0.6, 0.8, 1.0][q])
