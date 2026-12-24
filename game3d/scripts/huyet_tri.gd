class_name HuyetTri
extends Node3D
## Huyết Trì ở phía đông: hồ máu giữa đá núi lửa, đê đá dẫn ra tế đàn, trụ gãy quấn xích, tượng Ma Tôn chìm nửa người bên kia hồ.
## Đứng trong máu thì tu vi tăng nhanh nhưng mất máu dần và nặng chân.

const C := Vector2(141, 0)
const R := 44.0
const DEEP := 40.0
const SHORE := 1.3
const SURF := 0.55                         # mặt hồ
const BED := -0.15                         # đáy hồ, lội được
const FROM := 76.0                         # cầu bắc từ đây
const HALF := 2.7
const ISLE := 7.5                          # đảo tế đàn
const DAM := 2.6                           # nửa bề rộng đê đá
const IDOL := Vector3(171.0, 18.5, 0.0)    # tâm khối tượng
const BIG := 9.4                           # tượng phóng bấy nhiêu lần

var ar: Arena
var t: TienCanh
var to := 100.0
var _y0 := 0.0
var _y1 := 0.0
var _g := RandomNumberGenerator.new()
var _rock: ShaderMaterial
var _stone: ShaderMaterial
var _iron: ShaderMaterial
var _near := 0.0
var idol: ShaderMaterial


func _init(a: Arena) -> void:
	ar = a
	_g.seed = 67


func plan() -> void:
	t = ar.tien
	to = C.x - edge(-PI / 2) + 1.2
	_y0 = ar.land(FROM - 1.0, 0.0) + 0.14
	_y1 = top(to + 0.5, 0.0) + 0.04


# ---------- mặt đứng được ----------

func edge(a: float) -> float:
	return R * (1.0 + 0.20 * ar.noise.get_noise_2d(sin(a) * 62.0 + 410.0, cos(a) * 62.0) + 0.07 * ar.noise.get_noise_2d(sin(a) * 210.0, cos(a) * 210.0 - 90.0))


## Bờ hồ: rộng hơn về phía tượng.
func lake(a: float) -> float:
	return 20.0 + 6.0 * maxf(sin(a), 0.0) + 3.4 * ar.noise.get_noise_2d(sin(a) * 90.0 + 40.0, cos(a) * 90.0 + 700.0)


func top(x: float, z: float) -> float:
	var d := Vector2(x, z) - C
	var l := d.length()
	var a := atan2(d.x, d.y)
	var k := l / edge(a)
	var west := x < C.x
	var road := smoothstep(3.5, 10.0, absf(z)) if west else 1.0
	var wall := smoothstep(0.66, 0.92, k) * smoothstep(8.0, 19.0, absf(z) if west else 99.0)
	var h := SHORE + ar.noise.get_noise_2d(x * 1.9 - 60.0, z * 1.9) * 2.2 * road * smoothstep(20.0, 30.0, l) + wall * 4.5 - smoothstep(0.90, 1.0, k) * 1.0 * (smoothstep(3.2, 8.0, absf(z)) if west else 1.0)
	var r := lake(a)
	h = lerpf(h, BED, smoothstep(r + 2.2, r - 2.6, l))
	h = maxf(h, lerpf(BED, SHORE, smoothstep(ISLE + 1.6, ISLE - 0.2, l)))
	if west:                               # đê đá từ bờ ra đảo
		h = maxf(h, lerpf(BED, SHORE, smoothstep(DAM + 1.3, DAM - 0.1, absf(z))) if l < r + 4.0 else -INF)
	return h


func over(x: float, z: float) -> float:
	if x < FROM:
		return -INF
	var d := Vector2(x, z) - C
	if d.length_squared() < 3600.0 and d.length() < edge(atan2(d.x, d.y)):
		return top(x, z) + _step(d.length())
	if x <= to + 1.0 and absf(z) < HALF:
		return deck(x)
	return -INF


func _step(d: float) -> float:
	return clampf((5.6 - d) / 2.6, 0.0, 1.0) * 1.35


func deck(x: float) -> float:
	var k := clampf((x - FROM) / (to - FROM), 0.0, 1.0)
	return lerpf(_y0, _y1, k) + sin(k * PI) * 1.5


## Đang lội trong hồ máu.
func wade(p: Vector3) -> bool:
	return p.x > to and p.y < SURF - 0.12 and Vector2(p.x, p.z).distance_to(C) < 32.0


static func inside(p: Vector2) -> bool:
	return p.x > 52.0 and p.x < 196.0 and absf(p.y) < 58.0


static func hold(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, 52.1, 195.9), clampf(p.y, -57.9, 57.9))


func lane(x: float, z: float) -> bool:
	return x > 62.0 and absf(z) < 9.0


## Rừng phong đỏ và bỉ ngạn hoa hai bên đường sang phía đông.
func grove(x: float, z: float) -> bool:
	return x > 36.0 and x < 76.0 and absf(z) > 4.6 and absf(z) < 19.0


## Hai bên cầu khác nhau thì trả về chỗ cần tới trước, không thì INF.
func via(a: Vector3, b: Vector3) -> Vector3:
	var there := b.x > to
	if a.x > FROM - 1.0 and a.x < to + 1.0:
		return Vector3(to + 6.0, 0, 0) if there else Vector3(FROM - 7.0, 0, 0)
	if (a.x > to) == there:
		return Vector3.INF
	if there:
		return Vector3(to + 6.0, 0, 0) if absf(a.z) < 1.9 and a.x > FROM - 12.0 else Vector3(FROM - 6.0, 0, 0)
	if absf(a.z) < 1.9 and a.x < to + 12.0:
		return Vector3(FROM - 7.0, 0, 0)
	return Vector3(to + 6.0, 0, 0)


# ---------- dựng ----------

func build() -> void:
	_rock = t._mat("vach", {"sea": TienCanh.SEA, "ash": 1.0})
	_stone = _skin(Color(0.070, 0.062, 0.070), Color(0.235, 0.205, 0.215), 0.75, 0.3)
	_iron = _skin(Color(0.060, 0.035, 0.035), Color(0.27, 0.135, 0.095), 0.0, 0.2)
	t.mats.append(_rock)
	_ground()
	ar.trung.span(FROM, to, deck, _iron, Color(0.62, 0.56, 0.58))
	_pool()
	_altar()
	_pillars()
	_idol()
	_crags()
	_flora()
	_air()


func _skin(a: Color, b: Color, runes: float, shine: float) -> ShaderMaterial:
	var m := t._mat("kiem_co", {"dark": a, "light": b, "runes": runes, "moss": 0.0, "shine": shine, "floor_y": -30.0, "rune": Color(1.0, 0.16, 0.06)})
	t.mats.append(m)
	return m


func _ground() -> void:
	var rock := TienCanh.Khoi.new()
	var turf := TienCanh.Khoi.new()
	var rad := func(a: float) -> float: return edge(a)
	var lip := func(a: float) -> float:
		var r := edge(a) - 1.0
		return top(C.x + sin(a) * r, C.y + cos(a) * r)
	t._cliff(rock, Vector3(C.x, 0, C.y), 120, 10, DEEP, rad, lip, true, 460.0)
	var P := PackedVector3Array()
	var n := 180
	for j in 45:
		for s in n + 1:
			var a := TAU * (s % n) / n
			var r := edge(a) * j / 44.0
			P.append(Vector3(C.x + sin(a) * r, top(C.x + sin(a) * r, C.y + cos(a) * r), C.y + cos(a) * r))
	turf.sheet(P, n, 44, Color.WHITE, Vector2.ONE, false, true)
	var m := rock.mesh()
	t._show(m, _rock)
	t._solid(m.create_trimesh_shape())
	m = turf.mesh()
	t._show(m, ar._ground_mat)
	t._solid(m.create_trimesh_shape())


func _pool() -> void:
	var k := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	for j in 21:
		for s in 97:
			var a := TAU * (s % 96) / 96.0
			var r := (lake(a) + 1.6) * j / 20.0
			var x := C.x + sin(a) * r
			var z := C.y + cos(a) * r
			P.append(Vector3(x, SURF, z))
			K.append(Color(clampf((SURF - top(x, z)) / (SURF - BED), 0.0, 1.0), 0, 0))      # sâu tới đâu, để vẽ viền bờ
	k.sheet(P, 96, 20, K, Vector2.ONE, false, true)
	var m := t._mat("huyet_tri")
	t.mats.append(m)
	t._show(k.mesh(), m)


func _altar() -> void:
	var k := TienCanh.Khoi.new()
	var W := Color(0.7, 0.0, 0.5, 1.0)
	var y := top(C.x, C.y)
	for i in 3:
		k.cyl(Transform3D(Basis.IDENTITY, Vector3(C.x, y - 0.6 + 0.45 * i, C.y)), 5.0 - 1.1 * i, 4.9 - 1.1 * i, 1.05, 8, W)
		k.cyl(Transform3D(Basis.IDENTITY, Vector3(C.x, y + 0.45 * (i + 1) - 0.005, C.y)), 4.9 - 1.1 * i, 0.01, 0.01, 8, W)
	for i in 6:                            # sáu nanh đá cong vào ôm lấy huyết châu
		var a := TAU * (i + 0.5) / 6.0
		var o := Vector3(sin(a), 0, cos(a))
		var at := Vector3(C.x, y + 1.0, C.y)
		k.tube([at + o * 2.5, at + o * 3.1 + Vector3(0, 1.1, 0), at + o * 2.7 + Vector3(0, 2.3, 0), at + o * 1.6 + Vector3(0, 3.3, 0)], 0.34, 0.03, 6, Color(0.75, 0.0, 0.5, 1.0))
	t._show(k.mesh(), _stone, true)
	var cone := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector3(C.x + sin(a) * 5.6, y - 0.02, C.y + cos(a) * 5.6))
		pts.append(Vector3(C.x + sin(a) * 3.0, y + 1.35, C.y + cos(a) * 3.0))
	cone.points = pts
	t._solid(cone)


## Trụ đá vuông gãy đứng giữa hồ, khắc chữ đỏ, xích sắt nối trụ với nhau và kéo lên cổ tượng.
func _pillars() -> void:
	var k := TienCanh.Khoi.new()
	var iron := TienCanh.Khoi.new()
	var heads := []
	for i in 9:
		var a := -PI / 2 + 0.42 + (TAU - 0.84) * i / 8.0
		var r := 14.5 + 1.6 * sin(i * 2.3)
		var h: float = [9.5, 6.0, 11.5, 4.2, 8.0, 5.0, 12.0, 6.8, 10.0][i]
		var p := Vector3(C.x + sin(a) * r, BED - 1.0, C.y + cos(a) * r)
		var b := Basis(Vector3(cos(a), 0, -sin(a)), [0.05, -0.10, 0.03, 0.16, -0.05, 0.12, -0.03, 0.10, -0.06][i]) * Basis(Vector3.UP, a)
		var w: float = [0.95, 0.8, 1.05, 0.9, 0.85, 0.95, 1.05, 0.8, 0.95][i]
		var rows := []
		for e: Array in [[h, 0.86], [h * 0.93, 0.98], [h * 0.55, 0.92], [2.4, 1.0], [2.2, 1.35], [0.9, 1.45], [0.0, 1.6]]:
			var q: float = w * e[1]
			var c := q * 0.72
			var tip := 0.55 * w if e[0] == h else 0.0      # đầu trụ gãy xiên
			rows.append(PackedVector3Array([Vector3(-c, e[0] + tip, q), Vector3(c, e[0], q), Vector3(q, e[0] - tip, c), Vector3(q, e[0] - tip, -c), Vector3(c, e[0], -q), Vector3(-c, e[0] + tip, -q), Vector3(-q, e[0] + tip * 1.6, -c), Vector3(-q, e[0] + tip * 1.6, c)]))
		var one := TienCanh.Khoi.new()
		KiemTrung._loft(one, rows, [0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8], [1, 0, 1, 0, 1, 0, 1, 0], h)
		var cap := one.v.size()            # mặt gãy trên đỉnh
		one.v.append(Vector3(0, h + 0.1, 0))
		one.n.append(Vector3.UP)
		one.uv.append(Vector2.ZERO)
		one.c.append(Color(0.9, 0, 1, 1))
		for s in 8:
			one.v.append(rows[0][s])
			one.n.append(Vector3.UP)
			one.uv.append(Vector2(rows[0][s].x, rows[0][s].z))
			one.c.append(Color(0.75, 0, 1, 1))
		for s in 8:
			one.ix.append_array([cap, cap + 1 + (s + 1) % 8, cap + 1 + s])
		var at := Transform3D(b, p)
		var off := k.v.size()
		for s in one.v.size():
			k.v.append(at * one.v[s])
			k.n.append(b * one.n[s])
			k.uv.append(one.uv[s])
			k.c.append(one.c[s])
		for s in one.ix:
			k.ix.append(off + s)
		heads.append(at * Vector3(0, h * 0.86, 0))
		var box := BoxShape3D.new()
		box.size = Vector3(w * 2.0, h, w * 2.0)
		t._solid(box, Transform3D(b, p + b * Vector3(0, h * 0.5, 0)))
	for i in 8:
		KiemTrung.chain(iron, heads[i], heads[i + 1], 1.5 + 0.8 * (i % 3), 0.26)
	for i: int in [2, 6]:                  # hai dây xích lớn trói tượng
		KiemTrung.chain(iron, heads[i], Vector3(IDOL.x - 6.5, IDOL.y - 7.0, IDOL.z + (11.0 if heads[i].z > 0.0 else -11.0)), 2.6, 0.46)
	t._show(k.mesh(), _stone, true)
	t._show(iron.mesh(), _iron)


func _idol() -> void:
	var m := t._mat("tuong_da", {"floor_y": SURF})
	idol = m
	t.mats.append(m)
	var b := Basis(Vector3.UP, -PI / 2) * Basis(Vector3.RIGHT, 0.10) * Basis(Vector3.BACK, 0.05)
	var at := Transform3D(b.scaled(Vector3.ONE * BIG), IDOL)
	var body: ArrayMesh = load("res://assets/env/tuong_ma.res")
	t._show(body, m).transform = at
	var f := body.get_faces()
	for i in f.size():
		f[i] = at * f[i]
	var c := ConcavePolygonShape3D.new()
	c.set_faces(f)
	t._solid(c)


## Mũi đá núi lửa nhọn hoắt dựng quanh bờ, chừa phía cầu và phía tượng.
func _crags() -> void:
	var k := TienCanh.Khoi.new()
	for j in 17:
		var a := -PI / 2 + 0.62 + (TAU - 1.24) * j / 16.0
		var back := smoothstep(1.5, 0.3, absf(angle_difference(a, PI / 2)))
		var r := edge(a) * lerpf(0.86, 0.94, back)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		var h := _g.randf_range(9.0, 17.0) + 17.0 * back
		_fang(k, Vector3(x, top(x, z) - 3.0, z), h, _g.randf_range(3.6, 5.6) + 2.4 * back, a, j * 37.0)
		_fang(k, Vector3(x + cos(a) * 4.8 - sin(a) * 2.4, top(x, z) - 3.0, z - sin(a) * 4.8 - cos(a) * 2.4), h * _g.randf_range(0.35, 0.6), 2.6, a, j * 37.0 + 11.0)
	for j in 12:                           # vài mũi nhỏ mọc trong lòng thung lũng
		var a := -PI / 2 + 0.55 + (TAU - 1.1) * (j + _g.randf_range(0.2, 0.8)) / 12.0
		var r := _g.randf_range(lake(a) + 3.5, edge(a) * 0.80)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		_fang(k, Vector3(x, top(x, z) - 0.8, z), _g.randf_range(2.2, 5.0), _g.randf_range(0.8, 1.5), a, j * 53.0 + 5.0)
	var m := k.mesh()
	t._show(m, _rock, true)
	t._solid(m.create_trimesh_shape())


func _fang(k: TienCanh.Khoi, c: Vector3, h: float, w: float, a: float, sd: float) -> void:
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var lean := Vector3(-sin(a), 0, -cos(a)) * _g.randf_range(0.10, 0.34) + Vector3(cos(a), 0, -sin(a)) * _g.randf_range(-0.16, 0.16)
	var nu := 30 if h > 6.0 else 16
	var nv := 22 if h > 6.0 else 10
	# bó cột đá: mỗi cột một độ cao riêng, cột giữa vươn cao nhất, gãy thành bậc
	var ribs := []
	for i in 9:
		ribs.append([TAU * i / 9.0 + _g.randf_range(-0.25, 0.25), _g.randf_range(0.30, 0.95), _g.randf_range(0.75, 1.25)])
	for r in nv + 1:
		var u := 1.0 - r / float(nv)
		for i in nu + 1:
			var b := TAU * (i % nu) / nu
			var q := Vector3(sin(b), 0, cos(b))
			var best := 9.0
			var rib: Array = ribs[0]
			var second := 9.0
			for e: Array in ribs:
				var d := absf(angle_difference(b, e[0]))
				if d < best:
					second = best
					best = d
					rib = e
				elif d < second:
					second = d
			var groove := smoothstep(0.0, 0.22, second - best)          # khe giữa hai cột
			var tall: float = rib[1]
			var core := 0.62 * pow(maxf(1.0 - pow(u, 1.5), 0.0), 0.8)      # lõi nhọn
			var shell: float = (1.10 - 0.25 * u) * float(rib[2]) * smoothstep(tall + 0.05, tall - 0.07, u)      # cột ngoài gãy ngang
			var s := Vector3(q.x * w * 1.7, h * u * 0.5, q.z * w * 1.7) + Vector3(sd, sd * 0.41, 0)
			var big := t._cell.get_noise_3dv(s)
			var small := t._cell.get_noise_3dv(s * 2.7)
			var f := maxf(core, shell * (0.80 + 0.20 * groove))
			P.append(c + lean * h * u * u + q * w * f * (1.0 + 0.16 * big + 0.09 * small) + Vector3(0, h * u + small * 0.35, 0))
			K.append(Color(clampf(0.18 + 0.62 * groove + 0.22 * small + 0.15 * u, 0.0, 1.0), 1.0, 0.0))
	k.sheet(P, nu, nv, K, Vector2.ONE, false, true)


# ---------- phong đỏ, bỉ ngạn ----------

func _flora() -> void:
	var spots := [[], [], []]
	var trunks := StaticBody3D.new()
	ar.add_child(trunks)
	var put := []
	for i in 300:
		if put.size() >= 24:
			break
		var x := _g.randf_range(38.0, 74.0)
		var z := _g.randf_range(6.4, 18.0) * (1.0 if _g.randf() < 0.5 else -1.0)
		var p := Vector2(x, z)
		if p.length() > 74.0 or put.any(func(q: Vector2) -> bool: return q.distance_to(p) < 5.6):
			continue
		put.append(p)
		var s := _g.randf_range(0.95, 1.5)
		spots[put.size() % 2].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, ar.land(x, z) - 0.05, z)))
		var c := CollisionShape3D.new()
		var y := CylinderShape3D.new()
		y.radius = 0.36 * s
		y.height = 5.0
		c.shape = y
		c.position = Vector3(x, ar.land(x, z) + 2.3, z)
		trunks.add_child(c)
	for i in 7:                            # vài cây bám bờ thung lũng
		var a: float = -PI / 2 + [0.36, -0.36, 0.60, -0.62, 1.0, -1.05, 1.5][i]
		var r := edge(a) * 0.80
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		spots[2].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.8, 1.3)), Vector3(x, top(x, z) - 0.1, z)))
	var kinds: Array = [ar.veg.tree(71, "phong"), ar.veg.tree(74, "phong")]
	for i in 3:
		var x := t._many(kinds[i % 2], spots[i], i < 2)
		ar.leafy.append([x, kinds[i % 2]])
	var lily := _lily()
	var bed := []
	for i in 3600:
		var x := 0.0
		var z := 0.0
		var y := 0.0
		var k := 0.5
		var a := 0.0
		if i < 2100:                       # hai bên đường, dày thành luống
			x = _g.randf_range(37.0, 76.0)
			z = (3.5 + 11.0 * pow(_g.randf(), 1.7)) * (1.0 if _g.randf() < 0.5 else -1.0)
			if Vector2(x, z).length() > 75.0 or ar.noise.get_noise_2d(x * 5.0, z * 5.0 + 90.0) < -0.04 - 0.3 * smoothstep(7.0, 3.5, absf(z)):
				continue
			y = ar.land(x, z)
		else:                              # viền quanh hồ và chân vách
			a = _g.randf() * TAU
			var r := lerpf(lake(a) + 1.6, edge(a) * 0.96, pow(_g.randf(), 1.6))
			x = C.x + sin(a) * r
			z = C.y + cos(a) * r
			if (x < C.x and absf(z) < 3.4) or ar.noise.get_noise_2d(x * 5.0, z * 5.0) < 0.0:
				continue
			y = top(x, z)
		bed.append(t._tuft(x, y, z, a, k))
	t._grass(lily, bed)


func _lily() -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = 9
	var k := TienCanh.Khoi.new()
	for f in 3:
		var a := f * 2.2 + 0.4
		var at := Vector3(sin(a), 0, cos(a)) * 0.24
		var h: float = [0.92, 0.74, 0.82][f]
		for b in 2:
			var side := Vector3(cos(a + b * PI / 2), 0, -sin(a + b * PI / 2)) * h * 0.52
			var o := k.v.size()
			for e: Array in [[-1.0, 0.0], [1.0, 0.0], [1.0, 1.0], [-1.0, 1.0]]:
				k.v.append(at * (1.0 + 0.7 * e[1]) + side * e[0] + Vector3(0, h * e[1] - 0.04, 0))
				k.n.append(Vector3.UP)
				k.uv.append(Vector2((f + 0.5 + e[0] * 0.492) / 3.0, 0.996 - e[1] * 0.99))
				k.c.append(Color(e[1], g.randf(), 0.0))
			k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var m := k.mesh()
	m.surface_set_material(0, ar.veg._mat("bi_ngan", {"tex": load("res://assets/env/tex/bi_ngan.png")}))
	return m


# ---------- sương máu, tàn lửa ----------

func _air() -> void:
	var list := []
	for i in 15:
		var a := TAU * i / 15.0 + _g.randf() * 0.4
		var r := _g.randf_range(12.0, 34.0)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		list.append([Vector3(x, maxf(top(x, z), SURF) + 1.1, z), Vector2(_g.randf_range(8.0, 13.0), _g.randf_range(1.3, 2.4))])
	var mist := t._mat("suong", {"thick": 0.42, "tint": Color(0.40, 0.17, 0.20), "near": 9.0})
	t.mats.append(mist)
	t.veils.append(mist)
	t._quads(list, mist)
	var k := TienCanh.Khoi.new()           # tàn lửa bốc lên từ mặt hồ
	for i in 130:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf()) * 33.0
		var o := k.v.size()
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			k.v.append(Vector3(C.x + sin(a) * r, SURF, C.y + cos(a) * r))
			k.n.append(Vector3.UP)
			k.uv.append(e)
			k.uv2.append(Vector2(i * 0.6180, 0.0))
			k.c.append(Color(_g.randf() if e.x < -9.0 else fposmod(i * 0.377, 1.0), fposmod(i * 0.713, 1.0), 0.0))
		k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var x := t._show(k.mesh(), t._mat("tan_lua"))
	x.custom_aabb = AABB(Vector3(C.x - 38.0, 0, C.y - 38.0), Vector3(76, 22, 76))


func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var p := cam.global_position
	var want := smoothstep(R + 18.0, R - 8.0, Vector2(p.x, p.z).distance_to(C)) * smoothstep(46.0, 20.0, p.y)
	if absf(want - _near) < 0.002:
		return
	_near = move_toward(_near, want, dt * 0.7)
	ar.bleed(_near)
