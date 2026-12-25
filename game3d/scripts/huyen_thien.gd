class_name HuyenThien
extends Node3D
## Cảnh Huyền Thiên Động Phủ, tiểu thế giới mùa xuân vĩnh cửu: hồ ngũ sắc bậc thang phủ sen, thác bảy màu, đào nở quanh năm,
## cuối đường là lầu các bỏ hoang của một vị Nguyên Anh tán tu. Nằm tách hẳn ngoài bí cảnh, chỉ hiện khi có người chơi ở trong.

const C := Vector2(0, 900)
const R := 41.0
const TIERS := 5
const FROM := 23.0                         # bậc hồ đầu tiên, tính từ tâm về phía nam
const DEEP := 5.6                          # mỗi bậc sâu bấy nhiêu mét
const LOW := 0.6
const STEP := 0.85                         # bậc sau cao hơn bậc trước
const YARD := Vector2(0, -14)              # sân đá thử luyện
const WIDE := 9.5
const TOP := 5.6                           # mặt sân
const HOUSE := Vector2(0, -30)
const IN := Vector2(0, 30.5)               # chỗ hiện ra
const POND := Rect2(-22.0, -6.6, 44.0, 31.6)
const FINE := 0.4
const KIOSK := Vector3(13.5, 3.35, 9.5)     # mặt sàn lương đình trên hồ sen
const OUT := Vector2(0, 36.0)              # khe về, sau rèm thác bảy màu

var ar: Arena
var t: TienCanh
var _g := RandomNumberGenerator.new()
var _wall: ShaderMaterial


func _init(a: Arena) -> void:
	ar = a
	_g.seed = 88


# ---------- mặt đất ----------

func edge(a: float) -> float:
	return R * (1.0 + 0.10 * ar.noise.get_noise_2d(sin(a) * 60.0 + 300.0, cos(a) * 60.0))


## Bậc hồ thứ mấy, có phần lẻ. Gờ hồ cong lồi về phía thấp như thạch nhũ thật.
func _rank(x: float, z: float) -> float:
	var lobe := 1.7 * absf(sin(x * 0.36 + z * 0.11)) * smoothstep(2.0, 5.0, absf(x))      # gờ uốn từng vòng như cánh sò
	return (FROM + lobe - 0.012 * x * x - z) / DEEP + ar.noise.get_noise_2d(x * 5.0 + 40.0, z * 5.0) * 0.40 * smoothstep(2.0, 7.0, absf(x))


func _half(z: float) -> float:
	return 16.5 + 5.0 * ar.noise.get_noise_2d(z * 4.0, 77.0)


func water(n: int) -> float:
	return LOW + 0.55 + STEP * n


## [cao độ nền, thạch nhũ, gờ, đá lát, mặt nước, bậc]
func _spot(x: float, z: float) -> Array:
	var v := _rank(x, z)
	var smooth_ := lerpf(LOW, TOP, smoothstep(-0.3, 5.3, v)) + ar.noise.get_noise_2d(x * 3.0, z * 3.0) * 0.5 * smoothstep(3.0, 9.0, absf(x))
	var h := smooth_
	var o := [h, 0.0, 0.0, 0.0, -INF, 0, 0.0]
	if v > -0.35 and v < TIERS:
		var n := clampi(floori(v), 0, TIERS - 1)
		var f := v - n
		var w := water(n)
		var pool := w + 0.07
		if v < 0.0:
			pool = lerpf(LOW, w + 0.07, smoothstep(-0.16, 0.0, v))
		elif f < 0.24:
			pool = lerpf(w + 0.07, w - 0.46, smoothstep(0.05, 0.24, f))
		elif f > 0.86:
			pool = lerpf(w - 0.46, (w + STEP + 0.07) if n < TIERS - 1 else TOP, smoothstep(0.86, 1.0, f))
		else:
			pool = w - 0.46
		var side := smoothstep(_half(z), _half(z) - 3.2, absf(x))
		h = lerpf(maxf(smooth_, w + 0.25), pool, side) if v >= 0.0 else lerpf(smooth_, pool, side)
		o[1] = side
		o[2] = side * (smoothstep(0.16, 0.03, f) if v >= 0.0 else smoothstep(-0.12, 0.0, v))
		if v >= 0.0:
			o[4] = w
			o[5] = n
			o[6] = side * maxf(smoothstep(0.83, 0.93, f) if n < TIERS - 1 else 0.0, smoothstep(0.07, 0.0, f))
		else:
			o[6] = side * smoothstep(-0.20, -0.08, v)
	var yard := Vector2(x, z).distance_to(YARD)
	if z < YARD.y + 12.0 and z > HOUSE.y - 9.0:
		var flat := maxf(smoothstep(WIDE + 2.5, WIDE, yard), smoothstep(11.5, 9.5, absf(x)) * smoothstep(YARD.y - 2.0, YARD.y - 6.0, z))
		h = lerpf(h, TOP, flat)
		o[3] = maxf(smoothstep(WIDE + 0.4, WIDE - 0.4, yard), smoothstep(2.6, 2.2, absf(x)) if z < YARD.y else 0.0)
	var p := Vector2(x, z)
	h += 3.2 * pow(smoothstep(0.80, 1.02, p.length() / edge(atan2(p.x, p.y))), 1.6)
	o[0] = h
	return o


## Đường đá giữa hồ, dốc thoải từ chân thác lên sân.
func _road(z: float) -> float:
	var v := (FROM - z) / DEEP
	return lerpf(LOW + 0.05, 1.5, smoothstep(-0.85, 0.0, v)) if v < 0.0 else lerpf(1.5, TOP + 0.04, clampf(v / TIERS, 0.0, 1.0))


func on_road(x: float, z: float) -> bool:
	return absf(x) < 2.1 and z < FROM + 5.0 and z > FROM - DEEP * TIERS


func over(x: float, z: float) -> float:
	x -= C.x
	z -= C.y
	if on_road(x, z):
		return _road(z)
	var h: float = _spot(x, z)[0]
	if absf(x) < 8.6 and z < HOUSE.y + 6.6 and z > HOUSE.y - 6.6:
		return TOP + 1.0
	return h


## Mặt nước ở đây, -INF nếu trên cạn.
func surf(x: float, z: float) -> float:
	x -= C.x
	z -= C.y
	if on_road(x, z):
		return -INF
	var o := _spot(x, z)
	return o[4] if o[4] > o[0] else -INF


static func inside(p: Vector2) -> bool:
	return p.y > 500.0


static func hold(p: Vector2) -> Vector2:
	if p.y < 800.0:
		return ThuyLiem.hold(p)
	return C + (p - C).limit_length(R - 3.4)


func at(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(C.x + p.x, over(C.x + p.x, C.y + p.y) + up, C.y + p.y)


# ---------- dựng ----------

func build() -> void:
	t = ar.tien
	position = Vector3(C.x, 0, C.y)
	_wall = t._mat("vach", {"sea": -90.0, "grain": 0.9, "tint": Color(0.84, 0.96, 1.20)})
	_floor()
	_pools()
	_cliffs()
	_causeway()
	_house()
	_kiosk()
	_gallery()
	_falls()
	_plants()
	_sen()
	_petals()
	visible = false


func _put(m: Mesh, mat: Material, at_ := Vector3.ZERO) -> MeshInstance3D:
	var x := MeshInstance3D.new()
	x.mesh = Nhe.lod(m, mat)
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	x.position = at_
	add_child(x)
	return x


func _solid(shape: Shape3D, tr := Transform3D.IDENTITY) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = shape
	c.transform = tr
	b.add_child(c)
	add_child(b)


func _crate(size: Vector3, mid: Vector3) -> void:
	var s := BoxShape3D.new()
	s.size = size
	_solid(s, Transform3D(Basis.IDENTITY, mid))


## Trồng nhiều bản của một khối, thuộc về cảnh này chứ không thuộc Tiên Sơn.
func _many(m: Mesh, list: Array, mat: Material = null, shadow := false) -> void:
	if list.is_empty():
		return
	var x := t._many(m, list, shadow)
	if mat != null:
		x.material_override = mat
	x.reparent(self, false)


func _floor() -> void:
	var mat := t._mat("dat_dong", {"yard": C + YARD})
	var far := _patch(Rect2(-R - 5.0, -R - 5.0, R * 2.0 + 10.0, R * 2.0 + 10.0), 0.72, POND.grow(-0.8))
	var near := _patch(POND, FINE, Rect2())      # vùng hồ lưới mịn để gờ đá tròn trịa
	for m: ArrayMesh in [far, near]:
		_put(m, mat)
		_solid(m.create_trimesh_shape())


## Một mảnh nền, chừa lại phần hole.
func _patch(area: Rect2, s: float, hole: Rect2) -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	var nx := ceili(area.size.x / s)
	var nz := ceili(area.size.y / s)
	for j in nz + 1:
		for i in nx + 1:
			var x := area.position.x + i * s
			var z := area.position.y + j * s
			var o := _spot(x, z)
			k.v.append(Vector3(x, o[0], z))
			k.n.append(Vector3(_spot(x - 0.3, z)[0] - _spot(x + 0.3, z)[0], 0.6, _spot(x, z - 0.3)[0] - _spot(x, z + 0.3)[0]).normalized())
			k.uv.append(Vector2(x, z))
			k.c.append(Color(o[1], o[2], o[3]))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			if hole.has_area() and hole.has_point(Vector2(k.v[a].x, k.v[a].z)) and hole.has_point(Vector2(k.v[a + nx + 2].x, k.v[a + nx + 2].z)):
				continue
			k.ix.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
	return k.mesh()


func _pools() -> void:
	var k := TienCanh.Khoi.new()           # mặt nước phẳng từng bậc, chỗ nào đất cao hơn thì tự che
	var fall := TienCanh.Khoi.new()        # rèm nước mỏng phủ lên sườn gờ
	var s := FINE
	var nx := ceili(POND.size.x / s)
	var nz := ceili(POND.size.y / s)
	var cell := []
	for j in nz + 1:
		var row := []
		for i in nx + 1:
			row.append(_spot(POND.position.x + i * s, POND.position.y + j * s))
		cell.append(row)
	for j in nz:
		for i in nx:
			var q := [cell[j][i], cell[j][i + 1], cell[j + 1][i + 1], cell[j + 1][i]]
			var wet := false
			var run := 0.0
			var level := INF               # ô vắt qua gờ thì lấy mực nước bậc dưới, phần cao hơn tự bị đất che
			for c: Array in q:
				wet = wet or c[4] > c[0] - 0.05
				run = maxf(run, c[6])
				if c[4] > -100.0:
					level = minf(level, c[4])
			if wet:
				var o := k.v.size()
				for c in 4:
					var e: Array = q[c]
					k.v.append(Vector3(POND.position.x + (i + [0, 1, 1, 0][c]) * s, level, POND.position.y + (j + [0, 0, 1, 1][c]) * s))
					k.n.append(Vector3.UP)
					k.uv.append(Vector2.ZERO)
					k.c.append(Color(clampf((level - e[0]) / 0.5, 0.0, 1.0), 0.0, e[5] / float(TIERS - 1)))
				k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
			if run > 0.02:
				var o := fall.v.size()
				for c in 4:
					var e: Array = q[c]
					fall.v.append(Vector3(POND.position.x + (i + [0, 1, 1, 0][c]) * s, maxf(e[0], e[4]) + 0.045, POND.position.y + (j + [0, 0, 1, 1][c]) * s))
					fall.n.append(Vector3.UP)
					fall.uv.append(Vector2.ZERO)
					fall.c.append(Color(e[6], 0.0, e[5] / float(TIERS - 1)))
				fall.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	_put(k.mesh(), t._mat("ho_ngu_sac"))
	_put(fall.mesh(), t._mat("nuoc_tran"))


## Vách quanh thung lũng, mặt quay vào trong, lên cao thì ngả ra.
func wall(a: float, h: float) -> float:
	var q := Vector3(sin(a), 0, cos(a))
	var big := ar.noise.get_noise_3d(q.x * 130.0, h * 2.6, q.z * 130.0)
	var cut := ar.noise.get_noise_3d(q.x * 420.0 + 50.0, h * 5.0, q.z * 420.0)
	return edge(a) + 0.4 + h * 0.10 + big * 5.0 * smoothstep(0.0, 6.0, h) + cut * 2.0


func tall(a: float) -> float:
	return 27.0 + 14.0 * ar.noise.get_noise_2d(sin(a) * 75.0, cos(a) * 75.0 + 500.0) + 5.0 * cos(a - PI)


func _cliffs() -> void:
	var k := TienCanh.Khoi.new()
	var seg := 120
	var rows := 16
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var U := PackedVector2Array()
	for j in rows + 1:
		for i in seg + 1:
			var a := TAU * (i % seg) / seg
			var H := tall(a)
			var h := H * (1.0 - j / float(rows)) - (3.0 if j == rows else 0.0)
			var r := wall(a, maxf(h, 0.0)) if j > 0 else wall(a, H) + 7.0      # hàng trên cùng gập ra sau thành mép cỏ
			P.append(Vector3(sin(a) * r, h + LOW + (1.6 if j == 0 else 0.0), cos(a) * r))
			K.append(Color(clampf(0.55 + 0.7 * ar.noise.get_noise_3d(sin(a) * 420.0 + 50.0, h * 5.0, cos(a) * 420.0), 0.0, 1.0), 0, 0))
			U.append(Vector2(TAU * R * i / seg, H - h))
	k.sheet(P, seg, rows, K, Vector2.ONE, true, true, U)
	var m := k.mesh()
	_put(m, _wall)
	_solid(m.create_trimesh_shape())
	# khối đá thật ghép chân vách cho gồ ghề
	var rock := {}
	for i in 30:
		var a := TAU * (i + _g.randf_range(-0.3, 0.3)) / 30.0
		if absf(angle_difference(a, 0.0)) < 0.22:
			continue
		var n: String = ["tang_1", "tang_2", "tang_4", "tang_5"][i % 4]
		var box: Vector3 = (ar.veg.stones[n][0] as Mesh).get_aabb().size
		var s := _g.randf_range(2.6, 5.4) / maxf(box.x, box.z)
		var r := edge(a) - _g.randf_range(0.2, 2.2)
		var y: float = _spot(sin(a) * r, cos(a) * r)[0]
		if not rock.has(n):
			rock[n] = []
		rock[n].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(s, s * _g.randf_range(0.9, 1.5), s)), Vector3(sin(a) * r, y - 0.4, cos(a) * r)))
	for n: String in rock:
		_many(ar.veg.stones[n][0], rock[n], ar.veg.stones[n][1])


func _causeway() -> void:
	var k := TienCanh.Khoi.new()
	var W := TienCanh.WHITE
	var n := 34
	var z0 := FROM + 5.0
	var z1 := FROM - DEEP * TIERS
	for i in n:
		var a := lerpf(z0, z1, i / float(n))
		var b := lerpf(z0, z1, (i + 1) / float(n))
		var y := maxf(_road(a), _road(b))
		k.box(Transform3D(Basis(Vector3.UP, _g.randf_range(-0.02, 0.02)), Vector3(_g.randf_range(-0.06, 0.06), y - 0.45, (a + b) / 2.0)), Vector3(4.2 + _g.randf_range(-0.2, 0.2), 0.9, absf(a - b) - 0.03), W * Color(_g.randf_range(0.86, 1.04), _g.randf_range(0.90, 1.02), 0.92, 1.0))
	var ramp := ConvexPolygonShape3D.new()
	for part: Array in [[z0, FROM], [FROM, z1]]:
		ramp = ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for z: float in part:
			for x: float in [-2.1, 2.1]:
				pts.append(Vector3(x, _road(z), z))
				pts.append(Vector3(x, _road(z) - 1.2, z))
		ramp.points = pts
		_solid(ramp)
	# đèn đá hai bên
	var posts := []
	for i in 5:
		for s: float in [-1.0, 1.0]:
			var z := lerpf(FROM - 1.0, z1 + 1.5, i / 4.0)
			posts.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.80), Vector3(s * 2.62, _road(z) - 0.35, z)))
	posts[5].origin = Vector3(2.62, _road(12.6) - 0.35, 12.6)      # nhường lối vào hành lang
	for x: Node3D in t.stone_lamps(posts):
		x.reparent(self, false)
	# sân tròn: vành đá trắng hai lớp
	for e: Array in [[WIDE, 0.34], [WIDE - 2.6, 0.18]]:
		for i in 48:
			var a := TAU * i / 48.0
			k.box(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * e[0], TOP - 0.10, YARD.y + cos(a) * e[0])), Vector3(TAU * e[0] / 48.0 + 0.02, 0.24, e[1]), W)
	_put(k.mesh(), t._cung)


## Lầu các ba tầng bỏ hoang, dây leo rủ khắp mái, bụi cây mọc trên thềm.
func _house() -> void:
	var k := TienCanh.Khoi.new()
	var r := TienCanh.Khoi.new()
	var W := TienCanh.WHITE
	var o := Transform3D(Basis.IDENTITY, Vector3(HOUSE.x, TOP, HOUSE.y))
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)), Vector3(17.2, 2.0, 13.2), W)
	for i in 5:
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 0.40 - i * 0.2, 6.6 + 0.35 * (i + 0.5))), Vector3(6.0, 1.0, 0.36), W)
	var ramp := ConvexPolygonShape3D.new()
	ramp.points = [o * Vector3(-3, 1, 6.6), o * Vector3(3, 1, 6.6), o * Vector3(-3, 0, 8.5), o * Vector3(3, 0, 8.5), o * Vector3(-3, -1, 6.6), o * Vector3(3, -1, 6.6)]
	_solid(ramp)
	_crate(Vector3(17.2, 2.0, 13.2), o.origin)
	for s: float in [-1.0, 1.0]:
		t._rail(k, o * Vector3(s * 3.3, 1.0, 6.4), o * Vector3(s * 8.4, 1.0, 6.4))
		t._rail(k, o * Vector3(s * 8.4, 1.0, 6.4), o * Vector3(s * 8.4, 1.0, -6.0))
	var b := o * Transform3D(Basis.IDENTITY, Vector3(0, 1.0, -0.6))
	t._storey(k, b, 6.6, 4.8, 4.6, 5, 1.2)
	t._roof(r, k, b * Transform3D(Basis.IDENTITY, Vector3(0, 5.6, 0)), 4.7, 3.1, 8.9, 7.0, 2.1, 1.5)
	t._storey(k, b * Transform3D(Basis.IDENTITY, Vector3(0, 7.2, 0)), 4.8, 3.3, 3.2, 3, 0.7)
	t._roof(r, k, b * Transform3D(Basis.IDENTITY, Vector3(0, 11.2, 0)), 3.2, 1.9, 6.7, 5.2, 1.8, 1.4)
	t._storey(k, b * Transform3D(Basis.IDENTITY, Vector3(0, 12.6, 0)), 3.1, 2.1, 2.6, 3, 0.4)
	t._roof(r, k, b * Transform3D(Basis.IDENTITY, Vector3(0, 15.7, 0)), 1.6, 0.0, 4.6, 3.7, 3.0, 1.3)
	_put(k.mesh(), t._cung)
	_put(r.mesh(), t._ngoi)
	_crate(Vector3(10.8, 5.0, 7.2), b * Vector3(0, 2.5, 0))
	var moss := []
	for i in 16:                           # dây leo buông từ mép mái tầng dưới và tầng giữa
		var low := i < 10
		var x := lerpf(-7.6, 7.6, (i + _g.randf() * 0.6) / 10.0) if low else lerpf(-5.4, 5.4, (i - 10 + _g.randf() * 0.5) / 6.0)
		moss.append(Transform3D(Basis.from_scale(Vector3.ONE * _g.randf_range(0.8, 1.4)), b * Vector3(x, 5.7 + 0.2 * absf(x) / 8.0 if low else 11.3, 6.9 if low else 5.1)))
	_many(ar.veg.vine(), moss)


## Lương đình sáu cột đỏ bên hồ.
func _kiosk() -> void:
	var k := TienCanh.Khoi.new()
	var r := TienCanh.Khoi.new()
	var o := Transform3D(Basis.IDENTITY, KIOSK)
	k.cyl(o * Transform3D(Basis.IDENTITY, Vector3(0, -2.2, 0)), 3.0, 3.0, 2.2, 6, TienCanh.WHITE)
	k.cyl(o * Transform3D(Basis.IDENTITY, Vector3(0, -0.24, 0)), 3.14, 3.14, 0.24, 6, TienCanh.WHITE)
	k.cyl(o, 3.0, 0.02, 0.01, 6, TienCanh.WHITE)
	for i in 6:
		var a := TAU * i / 6.0
		var p := Vector3(sin(a), 0, cos(a)) * 2.35
		k.cyl(o * Transform3D(Basis.IDENTITY, p), 0.16, 0.14, 2.9, 10, TienCanh.RED)
		k.lathe(o * Transform3D(Basis.IDENTITY, p), [[0.0, 0.26], [0.07, 0.29], [0.18, 0.20], [0.22, 0.16]], 10, TienCanh.WHITE)
		k.bracket(o * Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.62), p + Vector3(0, 2.88, 0)), false, 2)
		if i % 2 == 0:
			k.lantern(o * Transform3D(Basis.IDENTITY, p * 0.86 + Vector3(0, 2.66, 0)), 0.62)
		var c := Vector3(sin(a + TAU / 12.0), 0, cos(a + TAU / 12.0)) * 2.05
		k.box(o * Transform3D(Basis(Vector3.UP, a + TAU / 12.0), c + Vector3(0, 2.75, 0)), Vector3(2.4, 0.34, 0.16), TienCanh.PAINT)
		if i != 4:
			_bench(k, o * Transform3D(Basis(Vector3.UP, a + TAU / 12.0), c), 2.3)
	t._roof(r, k, o * Transform3D(Basis.IDENTITY, Vector3(0, 3.0, 0)), 0.02, 0.0, 3.4, 3.4, 2.1, 1.0)
	_put(k.mesh(), t._cung)
	_put(r.mesh(), t._ngoi)
	var c := CylinderShape3D.new()
	c.radius = 2.9
	c.height = 2.2
	_solid(c, Transform3D(Basis.IDENTITY, o.origin - Vector3(0, 1.1, 0)))


## Ghế tựa lan can (mỹ nhân kháo), lưng quay ra +z, dài wide mét.
func _bench(k: TienCanh.Khoi, bar: Transform3D, wide: float) -> void:
	k.box(bar * Transform3D(Basis.IDENTITY, Vector3(0, 0.50, -0.08)), Vector3(wide, 0.08, 0.40), TienCanh.RED)
	k.box(bar * Transform3D(Basis(Vector3.RIGHT, 0.22), Vector3(0, 0.98, 0.20)), Vector3(wide, 0.08, 0.08), TienCanh.RED)
	var n := int(wide / 0.26)
	for e in n:
		k.box(bar * Transform3D(Basis(Vector3.RIGHT, 0.22), Vector3((e - (n - 1) / 2.0) * 0.26, 0.74, 0.15)), Vector3(0.045, 0.46, 0.045), TienCanh.TEAL)
	k.box(bar * Transform3D(Basis.IDENTITY, Vector3(0, 0.24, 0.02)), Vector3(wide - 0.1, 0.44, 0.07), TienCanh.DARK)


## Hành lang mái ngói bắc trên hồ sen, từ đường đá ra lương đình.
func _gallery() -> void:
	var k := TienCanh.Khoi.new()
	var r := TienCanh.Khoi.new()
	var W := TienCanh.WHITE
	var x0 := 1.9
	var x1 := KIOSK.x - 2.5
	var long := x1 - x0
	var o := Transform3D(Basis.IDENTITY, Vector3((x0 + x1) / 2.0, KIOSK.y, KIOSK.z))
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, -0.16, 0)), Vector3(long, 0.32, 2.9), W)
	_crate(Vector3(long, 0.5, 2.9), o * Vector3(0, -0.25, 0))
	var n := 4
	var bay := (long - 1.0) / n
	for i in n + 1:
		var x := -long / 2.0 + 0.5 + bay * i
		for s: float in [-1.0, 1.0]:
			var p := o * Transform3D(Basis.IDENTITY, Vector3(x, 0, s * 1.18))
			k.cyl(p * Transform3D(Basis.IDENTITY, Vector3(0, -2.3, 0)), 0.24, 0.20, 2.1, 6, W)      # trụ đá dưới nước
			k.lathe(p, [[0.0, 0.22], [0.06, 0.25], [0.15, 0.18], [0.19, 0.14]], 8, W)
			k.cyl(p, 0.13, 0.12, 2.6, 8, TienCanh.RED)
			k.bracket(p * Transform3D(Basis.from_scale(Vector3.ONE * 0.48) * Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 2.55, 0)), false, 2)
			if i == n:
				continue
			var mid := p * Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(bay / 2.0, 0, 0))
			_bench(k, mid, bay - 0.2)
			k.box(mid * Transform3D(Basis.IDENTITY, Vector3(0, 2.46, 0)), Vector3(bay, 0.26, 0.13), TienCanh.PAINT)
			# khung hoa treo dưới xà: hai thanh ngang, chấn song đứng, hai góc hạ thấp
			k.box(mid * Transform3D(Basis.IDENTITY, Vector3(0, 2.02, 0)), Vector3(bay - 0.24, 0.045, 0.05), TienCanh.TEAL)
			for e in 9:
				var u := (e / 8.0 - 0.5) * (bay - 0.3)
				var low := 0.20 if e in [0, 1, 7, 8] else 0.0
				k.box(mid * Transform3D(Basis.IDENTITY, Vector3(u, 2.18 - low / 2.0, 0)), Vector3(0.04, 0.32 + low, 0.045), TienCanh.TEAL)
			for c: float in [-1.0, 1.0]:
				k.box(mid * Transform3D(Basis.IDENTITY, Vector3(c * (bay * 0.5 - 0.28), 1.82, 0)), Vector3(0.34, 0.045, 0.05), TienCanh.TEAL)
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(x, 2.46, 0)), Vector3(0.13, 0.24, 2.4), TienCanh.RED)
		if i % 2 == 1:
			k.lantern(o * Transform3D(Basis.IDENTITY, Vector3(x, 2.36, 0)), 0.55)
	for s: float in [-1.0, 1.0]:
		_crate(Vector3(long - 1.0, 1.0, 0.24), o * Vector3(0, 0.5, s * 1.24))
	t._roof(r, k, o * Transform3D(Basis.IDENTITY, Vector3(0, 2.86, 0)), long / 2.0 - 0.7, 0.0, long / 2.0 + 0.25, 1.85, 1.15, 0.5)
	_put(k.mesh(), t._cung)
	_put(r.mesh(), t._ngoi)


## Một rèm nước dọc theo vách.
func _sheet_fall(k: TienCanh.Khoi, a: float, wide: float, foot: float) -> void:
	var q := Vector3(sin(a), 0, cos(a))
	var side := Vector3(q.z, 0, -q.x)
	var H := tall(a) + LOW + 0.6
	var P := PackedVector3Array()
	var U := PackedVector2Array()
	for j in 15:
		var v := j / 14.0
		var y := lerpf(H, foot, v)
		var r := INF                       # rèm nước treo trước chỗ vách nhô nhất
		for e: float in [-0.7, 0.0, 0.7]:
			r = minf(r, wall(a + e * wide / R, maxf(y - LOW, 0.0)))
		r = minf(r, wall(a, H - LOW) - 1.0) - 0.7 - 1.0 * sqrt(v)
		for i in 9:
			var x := i / 8.0 * 2.0 - 1.0
			P.append(q * r + side * x * wide * (0.85 + 0.15 * v) + Vector3(0, y, 0))
			U.append(Vector2(i / 8.0, (H - y)))
			k.uv2.append(Vector2(wide, v))
	k.sheet(P, 8, 14, Color.WHITE, Vector2.ONE, true, false, U)


func _falls() -> void:
	var k := TienCanh.Khoi.new()
	var mist := []
	for e: Array in [[2.50, 1.7], [2.72, 0.8], [-2.42, 1.4], [-2.72, 2.1], [1.62, 1.2], [-1.75, 1.0], [1.30, 0.7], [-1.10, 1.6]]:
		var a: float = e[0]
		var r := edge(a) - 2.0
		var y: float = _spot(sin(a) * r, cos(a) * r)[0]
		_sheet_fall(k, a, e[1], y)
		for i in 2:
			mist.append([Vector3(sin(a) * (r - 0.6 - i), y + 1.4 + i * 1.3, cos(a) * (r - 0.6 - i)), Vector2(e[1] * 1.4 + 2.6, 2.6)])
	_put(k.mesh(), t._mat("thac_bay_mau", {"hue": 0.0}))
	k = TienCanh.Khoi.new()
	_sheet_fall(k, 0.0, 6.2, LOW)
	_put(k.mesh(), t._mat("thac_bay_mau"))
	for i in 5:
		mist.append([Vector3((i - 2) * 2.8, 2.4 + 0.5 * (i % 2), wall(0.0, 0.0) - 4.4), Vector2(4.6, 3.0)])
	for i in 7:                            # sương nằm dưới chân vách
		var a := TAU * (i + 0.5) / 7.0
		mist.append([Vector3(sin(a) * (R - 5.0), _spot(sin(a) * (R - 5.0), cos(a) * (R - 5.0))[0] + 1.6, cos(a) * (R - 5.0)), Vector2(9.0, 2.6)])
	var x := t._quads(mist, t._mat("suong"))
	x.reparent(self, false)
	x.sorting_offset = 4.0


## Chỗ trồng được: không ở đường, sân, nhà, hồ.
func _free(p: Vector2, gap: float) -> bool:
	if absf(p.x) < 3.6 + gap or p.distance_to(YARD) < WIDE + gap or (absf(p.x) < 10.0 + gap and p.y < YARD.y):
		return false
	return _spot(p.x, p.y)[1] < 0.05 and p.length() < edge(atan2(p.x, p.y)) - 1.0


func _plants() -> void:
	var pink := [[], []]
	var spots: Array[Vector2] = [Vector2(-8.5, 27.5), Vector2(9.5, 28.5), Vector2(-14.5, -10.0), Vector2(15.0, -12.5), Vector2(-13.5, -24.0), Vector2(13.0, -26.0)]      # đóng khung lối vào, sân và lầu các
	for n in 400:
		if spots.size() >= 21:
			break
		var a := _g.randf() * TAU
		var p := Vector2(sin(a), cos(a)) * _g.randf_range(18.0, 38.0)
		if _free(p, 2.0) and spots.all(func(o: Vector2) -> bool: return o.distance_to(p) > 6.0) and p.distance_to(Vector2(13.5, 9.5)) > 6.0:
			spots.append(p)
	for i in spots.size():
		var p := spots[i]
		var s := _g.randf_range(0.95, 1.35) * (1.15 if i < 6 else 1.0)
		pink[i % 2].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(s, s * _g.randf_range(0.95, 1.15), s)), Vector3(p.x, _spot(p.x, p.y)[0] - 0.1, p.y)))
		var c := CylinderShape3D.new()
		c.radius = 0.45 * s
		c.height = 4.0
		_solid(c, Transform3D(Basis.IDENTITY, Vector3(p.x, _spot(p.x, p.y)[0] + 2.0, p.y)))
	_many(ar.veg.tree(81, "hoa"), pink[0], null, true)
	_many(ar.veg.tree(82, "hoa"), pink[1], null, true)
	var pines := []
	for i in 13:                           # tùng trên đỉnh vách
		var a := TAU * (i + _g.randf_range(-0.3, 0.3)) / 13.0
		var r := wall(a, tall(a)) + 2.0
		pines.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.8, 1.2)), Vector3(sin(a) * r, tall(a) + LOW + 0.2, cos(a) * r)))
	_many(ar.veg.pine(83, 8.5), pines)
	var bush := []
	for i in 60:
		var a := _g.randf() * TAU
		var r := edge(a) - _g.randf_range(1.0, 5.0)
		var p := Vector2(sin(a), cos(a)) * r
		if _free(p, 0.5):
			bush.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.7, 1.3)), Vector3(p.x, _spot(p.x, p.y)[0] - 0.1, p.y)))
	_many(ar.veg.bush(84), bush)
	var from := ar.grass.size()
	var blades := []
	var flowers := []
	for i in 5200:
		var p := Vector2(_g.randf_range(-R, R), _g.randf_range(-R, R))
		if absf(p.x) > 2.7 and p.distance_to(YARD) > WIDE + 0.3 and not (absf(p.x) < 8.9 and p.y < YARD.y - 5.0) and _spot(p.x, p.y)[1] < 0.05 and p.length() < edge(atan2(p.x, p.y)) - 0.5:
			(blades if i % 5 else flowers).append(t._tuft(p.x, _spot(p.x, p.y)[0], p.y, 0.0, 0.0))
	t._grass(ar.veg.tuft(), blades)
	t._grass(ar.veg.tuft(true), flowers)
	for g in ar.grass.slice(from):
		g.reparent(self, false)


## Sen: lá đứng cao che kín mép hồ, hoa ngọc tự sáng xen giữa.
func _sen() -> void:
	var leaf := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var U := PackedVector2Array()
	for j in 5:
		var q := j / 4.0
		for i in 19:
			var a := TAU * (i % 18) / 18.0
			var r := q * (0.62 + 0.03 * sin(a * 5.0))
			P.append(Vector3(sin(a) * r, 1.0 + 0.16 * q * q + 0.035 * sin(a * 4.0) * q - 0.05 * (1.0 - q), cos(a) * r))
			K.append(Color(q, 0, 0))
			U.append(Vector2(i / 18.0, q))
	leaf.sheet(P, 18, 4, K, Vector2.ONE, true, true, U)
	leaf.tube([Vector3(0, -0.6, 0), Vector3(0.05, 0.3, 0.03), Vector3(0, 0.96, 0)], 0.022, 0.016, 4, Color(1, 1, 0))
	var pads := []
	var buds := []
	for n in 1500:
		var x := _g.randf_range(-19.0, 19.0)
		var z := _g.randf_range(-5.0, FROM)
		var o := _spot(x, z)
		if o[4] < o[0] + 0.22 or absf(x) < 3.1:
			continue
		var crowd := ar.noise.get_noise_2d(x * 9.0 + 200.0, z * 9.0)      # mọc thành đám, chừa mặt nước
		if crowd < 0.02 or Vector2(x, z).distance_to(Vector2(KIOSK.x, KIOSK.z)) < 3.4 or (x < KIOSK.x and absf(z - KIOSK.z) < 1.9):
			continue
		var s := _g.randf_range(0.7, 1.35)
		var tilt := Basis(Vector3(_g.randf_range(-1, 1), 0, _g.randf_range(-1, 1)).normalized(), _g.randf_range(0.0, 0.30))
		if n % 4 == 0:
			buds.append(Transform3D(tilt * Basis(Vector3.UP, _g.randf() * TAU) * Basis.from_scale(Vector3.ONE * _g.randf_range(1.0, 1.7)), Vector3(x, o[4] + _g.randf_range(0.35, 1.15), z)))
		else:
			pads.append(Transform3D(tilt * Basis(Vector3.UP, _g.randf() * TAU) * Basis.from_scale(Vector3(s, _g.randf_range(0.30, 1.0), s)), Vector3(x, o[4], z)))
	_many(leaf.mesh(), pads.slice(0, 210), t._mat("la_sen"))
	_many(_bloom(), buds.slice(0, 60), t._mat("sen_ngoc"))
	var stem := TienCanh.Khoi.new()
	stem.tube([Vector3(0, -0.9, 0), Vector3(0.02, -0.4, 0), Vector3.ZERO], 0.014, 0.014, 4, Color(1, 1, 0))
	_many(stem.mesh(), buds.slice(0, 60), t._mat("la_sen"))


## Đóa sen ba lớp cánh khum tròn quanh đài vàng.
func _bloom() -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	for l in 3:
		var n: int = [9, 8, 6][l]
		var lean: float = [1.18, 0.74, 0.34][l]
		var big: float = [0.44, 0.42, 0.34][l]
		for i in n:
			var b := Basis(Vector3.UP, TAU * (i + 0.5 * l) / n)
			var P := PackedVector3Array()
			var K := PackedColorArray()
			var U := PackedVector2Array()
			for j in 7:
				var u := 1.0 - j / 6.0
				var w := 0.155 * pow(sin(PI * clampf(pow(u, 0.72) * 0.97 + 0.03, 0.0, 1.0)), 0.75) * big / 0.42 + 0.004
				var bend := lean * (0.95 - 0.55 * u)
				var mid := Vector3(0, cos(bend) * big * u, 0.05 + sin(bend) * big * u)
				var up := Vector3(0, sin(bend), -cos(bend))
				for e: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
					P.append(b * (mid + Vector3(e * w, 0, 0) + up * (e * e * w * 0.55)))
					K.append(Color(u, l / 2.0, 0))
					U.append(Vector2(e * 0.5 + 0.5, u))
			k.sheet(P, 4, 6, K, Vector2.ONE, false, false, U)
	k.cyl(Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0)), 0.05, 0.09, 0.13, 8, Color(0, 1, 0))
	return k.mesh()


func _petals() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.17, 0.22)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 380
	for i in 380:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf()) * 34.0
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(sin(a) * r, 1.0 + 4.0 * smoothstep(20.0, -5.0, cos(a) * r), cos(a) * r)))
		mm.set_instance_custom_data(i, Color(_g.randf(), _g.randf(), _g.randf(), _g.randf()))
	var x := MultiMeshInstance3D.new()
	x.multimesh = mm
	x.material_override = t._mat("canh_dao")
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	x.custom_aabb = AABB(Vector3(-R, -2, -R), Vector3(R * 2.0, 30, R * 2.0))
	add_child(x)
