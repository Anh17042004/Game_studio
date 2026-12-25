class_name DuocVien
extends Node3D
## Cổ Dược Viên ở phía nam: khu vườn thuốc bỏ hoang dưới tán cổ thụ. Giữa vườn là đan lô, sau lưng nó là Thần Thụ cao ngút,
## bên trái linh tuyền thả sen, bên phải những luống linh thảo phát sáng quanh dược lư.

const C := Vector2(0, 141)
const R := 44.0
const DEEP := 40.0
const BASE := 1.3
const FROM := 76.0                         # cầu bắc từ đây, dọc trục z
const HALF := 2.7
const TREE := Vector2(0, 169)              # gốc Thần Thụ
const POOL := Vector2(-20, 146)            # linh tuyền
const WIDE := 8.5
const SURF := 0.95                         # mặt nước
const HUT := Vector2(25, 156)              # dược lư
const YARD := 8.0                          # sân đá quanh đan lô

var ar: Arena
var t: TienCanh
var to := 100.0
var _y0 := 0.0
var _y1 := 0.0
var _g := RandomNumberGenerator.new()
var _near := 0.0
var herbs: Array[MultiMeshInstance3D] = [] # các luống linh thảo, mức đồ họa chỉnh riêng
var _rays: ShaderMaterial
var _bronze: ShaderMaterial


func _init(a: Arena) -> void:
	ar = a
	_g.seed = 63


func plan() -> void:
	t = ar.tien
	to = C.y - edge(PI) + 1.2
	_y0 = ar.land(0.0, FROM - 1.0) + 0.14
	_y1 = top(0.0, to + 0.5) + 0.04


# ---------- mặt đứng được ----------

func edge(a: float) -> float:
	return R * (1.0 + 0.18 * ar.noise.get_noise_2d(sin(a) * 62.0 + 710.0, cos(a) * 62.0) + 0.07 * ar.noise.get_noise_2d(sin(a) * 210.0 - 90.0, cos(a) * 210.0))


func top(x: float, z: float) -> float:
	var d := Vector2(x, z) - C
	var k := d.length() / edge(atan2(d.x, d.y))
	var gate := smoothstep(8.0, 19.0, absf(x) if z < C.y else 99.0)
	var road := smoothstep(3.5, 12.0, absf(x)) if z < C.y else 1.0
	road = minf(road, smoothstep(YARD, YARD + 8.0, d.length()))
	road = minf(road, smoothstep(3.6, 9.0, Vector2(x, z).distance_to(HUT)))
	var p := Vector2(x, z).distance_to(POOL)
	var h := BASE + ar.noise.get_noise_2d(x * 1.9 + 20.0, z * 1.9) * 2.4 * road * smoothstep(WIDE, WIDE + 6.0, p)
	h += smoothstep(0.62, 0.90, k) * gate * 3.6 - smoothstep(0.90, 1.0, k) * 1.1 * (smoothstep(3.2, 8.0, absf(x)) if z < C.y else 1.0)
	h += smoothstep(18.0, 7.0, Vector2(x, z).distance_to(TREE)) * 1.6           # gò đất quanh gốc Thần Thụ
	return lerpf(0.35, h, smoothstep(WIDE - 3.0, WIDE + 1.0, p + ar.noise.get_noise_2d(x * 9.0, z * 9.0) * 1.6))


func over(x: float, z: float) -> float:
	if z < FROM:
		return -INF
	var d := Vector2(x, z) - C
	if d.length_squared() < 3600.0 and d.length() < edge(atan2(d.x, d.y)):
		return top(x, z) + clampf((4.2 - d.length()) / 1.4, 0.0, 1.0) * 0.55
	if z <= to + 1.0 and absf(x) < HALF:
		return deck(z)
	return -INF


func deck(z: float) -> float:
	var k := clampf((z - FROM) / (to - FROM), 0.0, 1.0)
	return lerpf(_y0, _y1, k) + sin(k * PI) * 1.5


## Đang đứng trong linh tuyền.
func wade(p: Vector3) -> bool:
	return p.y < SURF + 0.1 and p.y > -1.0 and Vector2(p.x, p.z).distance_to(POOL) < WIDE + 1.0


static func inside(p: Vector2) -> bool:
	return p.y > 52.0 and p.y < 196.0 and absf(p.x) < 58.0


static func hold(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, -57.9, 57.9), clampf(p.y, 52.1, 195.9))


## Lối đi để trống cây đá.
func lane(x: float, z: float) -> bool:
	return z > 62.0 and absf(x) < 9.0


## Hai bên đường sang phía nam: cây lớn và linh thảo.
func grove(x: float, z: float) -> bool:
	return z > 38.0 and z < 76.0 and absf(x) > 4.6 and absf(x) < 18.0


## Hai bên cầu khác nhau thì trả về chỗ cần tới trước, không thì INF.
func via(a: Vector3, b: Vector3) -> Vector3:
	var there := b.z > to
	if a.z > FROM - 1.0 and a.z < to + 1.0:
		return Vector3(0, 0, to + 6.0) if there else Vector3(0, 0, FROM - 7.0)
	if (a.z > to) == there:
		return Vector3.INF
	if there:
		return Vector3(0, 0, to + 6.0) if absf(a.x) < 1.9 and a.z > FROM - 12.0 else Vector3(0, 0, FROM - 6.0)
	return Vector3(0, 0, FROM - 7.0) if absf(a.x) < 1.9 and a.z < to + 12.0 else Vector3(0, 0, to + 6.0)


# ---------- dựng ----------

func build() -> void:
	var stone: ShaderMaterial = _skin(Color(0.21, 0.235, 0.225), Color(0.47, 0.49, 0.43), 0.35, 0.9, 0.0)
	_bronze = _skin(Color(0.17, 0.145, 0.075), Color(0.62, 0.45, 0.19), 1.6, 0.08, 0.8)
	_bronze.set_shader_parameter("rune", Color(1.0, 0.66, 0.20))
	_ground()
	ar.trung.span(FROM, to, deck, stone, Color(0.80, 0.86, 0.80), Basis(Vector3.UP, -PI / 2))
	_water()
	_cauldron(stone)
	_elder()
	_giants()
	_shrooms()
	_beds(stone)
	_hut()
	_air()


func _skin(a: Color, b: Color, runes: float, moss: float, shine: float) -> ShaderMaterial:
	var m := t._mat("kiem_co", {"dark": a, "light": b, "runes": runes, "moss": moss, "shine": shine, "floor_y": -30.0, "rune": Color(0.25, 0.95, 0.55)})
	t.mats.append(m)
	return m


func _ground() -> void:
	var rock := TienCanh.Khoi.new()
	var turf := TienCanh.Khoi.new()
	var rad := func(a: float) -> float: return edge(a)
	var lip := func(a: float) -> float:
		var r := edge(a) - 1.0
		return top(C.x + sin(a) * r, C.y + cos(a) * r)
	t._cliff(rock, Vector3(C.x, 0, C.y), 120, 10, DEEP, rad, lip, true, 730.0)
	var P := PackedVector3Array()
	var n := 150
	for j in 37:
		for s in n + 1:
			var a := TAU * (s % n) / n
			var r := edge(a) * j / 36.0
			P.append(Vector3(C.x + sin(a) * r, top(C.x + sin(a) * r, C.y + cos(a) * r), C.y + cos(a) * r))
	turf.sheet(P, n, 36, Color.WHITE, Vector2.ONE, false, true)
	var m := rock.mesh()
	t._show(m, t.cliff)
	t._solid(m.create_trimesh_shape())
	m = turf.mesh()
	t._show(m, ar._ground_mat)
	t._solid(m.create_trimesh_shape())
	var low := func(a: float) -> float: return float(lip.call(a)) - 1.5 - 2.0 * smoothstep(0.34, 0.16, absf(angle_difference(a, PI)))      # đá vách đừng nhô lên giữa lối vào
	t._dress(Vector3(C.x, 0, C.y), DEEP, rad, low, [Vector2(PI, 5.0)] as Array[Vector2])


## Linh tuyền: mặt nước, lá sen và mấy đóa sen ngọc.
func _water() -> void:
	var k := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	for j in 13:
		for s in 65:
			var a := TAU * (s % 64) / 64.0
			var r := (WIDE + 2.0) * j / 12.0
			var x := POOL.x + sin(a) * r
			var z := POOL.y + cos(a) * r
			P.append(Vector3(x, SURF, z))
			K.append(Color(clampf((SURF - top(x, z)) / 0.6, 0.0, 1.0), 0, 0))
	k.sheet(P, 64, 12, K, Vector2.ONE, false, true)
	var m := t._mat("linh_tuyen")
	t.mats.append(m)
	t._show(k.mesh(), m)
	var pad := TienCanh.Khoi.new()
	var o := 0
	pad.v.append(Vector3.ZERO)
	for i in 19:
		var a := 0.22 + (TAU - 0.44) * i / 18.0
		pad.v.append(Vector3(sin(a), 0.05 + 0.04 * sin(a * 3.0), cos(a)) * (1.0 + 0.05 * sin(a * 5.0)))
	for i in 20:
		pad.n.append(Vector3.UP)
		pad.uv.append(Vector2(0.5, 0.5))
		pad.c.append(Color(0.55 if i > 0 else 0.25, 0, 0))
	for i in 18:
		pad.ix.append_array([o, i + 2, i + 1])
	var green := StandardMaterial3D.new()
	green.albedo_color = Color(0.085, 0.24, 0.13)
	green.vertex_color_use_as_albedo = false
	green.roughness = 0.5
	green.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pads := []
	var buds := []
	for i in 26:
		var a := _g.randf() * TAU
		var r := (WIDE - 2.2) * sqrt(_g.randf())
		var at := Vector3(POOL.x + sin(a) * r, SURF + 0.02, POOL.y + cos(a) * r)
		pads.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.45, 1.0)), at))
		if i % 3 == 0:
			buds.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.8, 1.4)), at + Vector3(0.4, 0.05, 0.2)))
	var x := t._many(pad.mesh(), pads)
	x.material_override = green
	x = t._many(_lotus(), buds)
	var pink := t._mat("sen")
	x.material_override = pink
	var wet: Array[Vector3] = []
	for a: float in [0.1, 2.5, 4.6]:
		var p := POOL + Vector2(sin(a), cos(a)) * (WIDE + 2.3)
		if p.distance_to(HUT) > 7.0 and p.distance_to(TREE) > 9.0:
			wet.append(Vector3(p.x, top(p.x, p.y), p.y))
	t.willows(wet)
	for i in 15:                           # đá cuội quanh bờ
		var a := TAU * (i + _g.randf() * 0.5) / 15.0
		if i % 5 == 1:
			continue
		var r := WIDE + _g.randf_range(-0.2, 0.9)
		var p := Vector3(POOL.x + sin(a) * r, 0, POOL.y + cos(a) * r)
		p.y = top(p.x, p.z) - 0.2
		var mi := t._show(ar.veg.stones[["tang_1", "tang_2", "tang_4", "tang_5"][i % 4]][0], ar.veg.stones["tang_1"][1])
		mi.transform = Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.30, 0.62)), p)


## Đóa sen: ba lớp cánh nhọn khum lên. COLOR.r: gốc tới ngọn cánh.
func _lotus() -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	for l in 3:
		var n: int = [8, 7, 5][l]
		var open: float = [1.15, 0.72, 0.30][l]
		var big: float = [0.42, 0.38, 0.30][l]
		for i in n:
			var a := TAU * (i + 0.5 * l) / n
			var b := Basis(Vector3.UP, a)
			var P := PackedVector3Array()
			var K := PackedColorArray()
			for j in 5:
				var u := 1.0 - j / 4.0
				var w := 0.13 * sin(pow(u, 0.75) * PI * 0.94 + 0.10) * big / 0.38
				var bend := open * (0.55 + 0.45 * (1.0 - u))
				var mid := Vector3(0, cos(bend) * big * u, 0.05 + sin(bend) * big * u)
				for e: float in [-1.0, 0.0, 1.0]:
					P.append(b * (mid + Vector3(e * w, absf(e) * 0.03, -absf(e) * 0.02)))
					K.append(Color(u, l / 2.0, 0))
			k.sheet(P, 2, 4, K, Vector2.ONE)
	return k.mesh()


## Đan lô: lô đồng ba chân trên bệ đá tròn, bụng khắc phù, hai tai uốn, nắp có núm ngọc.
func _cauldron(stone: ShaderMaterial) -> void:
	var k := TienCanh.Khoi.new()
	var y := top(C.x, C.y)
	var W := Color(0.72, 0.0, 0.5, 1.0)
	for i in 2:
		k.cyl(Transform3D(Basis.IDENTITY, Vector3(C.x, y - 0.3 + 0.27 * i, C.y)), 4.1 - 0.9 * i, 4.0 - 0.9 * i, 0.58, 32, W)
		k.cyl(Transform3D(Basis.IDENTITY, Vector3(C.x, y + 0.27 * (i + 1) + 0.005, C.y)), 4.0 - 0.9 * i, 0.01, 0.005, 32, W)
	t._show(k.mesh(), stone)
	var cone := CylinderShape3D.new()
	cone.radius = 3.15
	cone.height = 0.5
	t._solid(cone, Transform3D(Basis.IDENTITY, Vector3(C.x, y + 0.29, C.y)))
	var o := Vector3(0, 0, 0)
	var place := Transform3D(Basis.from_scale(Vector3.ONE * 1.3), Vector3(C.x, y + 0.55, C.y))
	var b := TienCanh.Khoi.new()
	var turn := func(rows: Array, seg: int) -> void:
		var P := PackedVector3Array()
		var K := PackedColorArray()
		var U := PackedVector2Array()
		var run := 0.0
		for j in rows.size():
			var q: Array = rows[j]
			if j > 0:
				run -= Vector2(q[0], q[1]).distance_to(Vector2(rows[j - 1][0], rows[j - 1][1]))
			for s in seg + 1:
				var a := TAU * s / seg
				P.append(o + Vector3(sin(a) * q[0], q[1], cos(a) * q[0]))
				K.append(Color(q[2], q[3], 0.6, 1.0))
				U.append(Vector2(fposmod(float(s) / seg * 8.0, 1.0) - 0.5 if q[3] > 0.0 else float(s) / seg * 6.0, run))
		b.sheet(P, seg, rows.size() - 1, K, Vector2.ONE, false, true, U)
	turn.call([[0.0, 3.62, 1.0, 0], [0.16, 3.58, 1.0, 0], [0.20, 3.42, 0.8, 0], [0.12, 3.30, 0.5, 0], [0.34, 3.18, 0.9, 0], [0.80, 2.98, 0.6, 0], [1.16, 2.70, 0.7, 0], [1.30, 2.62, 1.0, 0], [1.30, 2.52, 0.5, 0]], 28)
	turn.call([[1.10, 2.56, 0.6, 0], [1.42, 2.56, 1.0, 0], [1.42, 2.42, 0.9, 0], [1.18, 2.30, 0.4, 0], [1.24, 2.14, 0.6, 0], [1.52, 1.86, 0.7, 0], [1.66, 1.50, 0.7, 0], [1.62, 1.14, 0.7, 0], [1.34, 0.82, 0.5, 0], [0.70, 0.64, 0.3, 0], [0.0, 0.60, 0.2, 0]], 32)
	for i in 3:                            # chân thú cong
		var a := TAU * i / 3.0 + PI
		var d := Vector3(sin(a), 0, cos(a))
		b.tube([o + d * 1.15 + Vector3(0, 1.0, 0), o + d * 1.55 + Vector3(0, 0.72, 0), o + d * 1.50 + Vector3(0, 0.38, 0), o + d * 1.62 + Vector3(0, 0.08, 0), o + d * 1.78, o + d * 1.70 - Vector3(0, 0.12, 0)], 0.30, 0.17, 8, Color(0.75, 0.0, 0.5, 1.0))
	for s: float in [-1.0, 1.0]:           # hai tai
		var P := PackedVector3Array()
		for j in 9:
			var a := PI * j / 8.0
			P.append(o + Vector3(s * (1.34 + 0.22 * sin(a)), 2.44 + 1.05 * pow(sin(a), 0.7), cos(a) * 0.46))
		b.tube(P, 0.11, 0.11, 6, Color(0.95, 0.0, 0.5, 1.0))
	for i in 8:                            # tám ô khắc phù quanh bụng
		var a := TAU * i / 8.0
		var d := Vector3(sin(a), 0, cos(a))
		var side := Vector3(d.z, 0, -d.x)
		b.quad(o + d * 1.60 - side * 0.24 + Vector3(0, 1.80, 0), o + d * 1.60 + side * 0.24 + Vector3(0, 1.80, 0), o + d * 1.67 + side * 0.24 + Vector3(0, 1.22, 0), o + d * 1.67 - side * 0.24 + Vector3(0, 1.22, 0), d, Color(0.45, 1.0, 0.6, 1.0), 0.48, 1.6, Vector2(-0.24, i * 2.0))
	t._show(b.mesh(), _bronze, true).transform = place
	var body := CylinderShape3D.new()
	body.radius = 2.1
	body.height = 4.4
	t._solid(body, Transform3D(Basis.IDENTITY, place.origin + Vector3(0, 2.2, 0)))


# ---------- Thần Thụ và cổ thụ ----------

## Thần Thụ: thân vặn nhiều múi, rễ lớn trườn khắp sườn, bảy cành vươn thành tán che nửa khu vườn.
func _elder() -> void:
	var wood := TienCanh.Khoi.new()
	var leaf := TienCanh.Khoi.new()
	var y0 := top(TREE.x, TREE.y)
	var o := Vector3(TREE.x, y0, TREE.y)
	var axis := func(h: float) -> Vector3: return o + Vector3(sin(h * 0.10) * 2.0, h, cos(h * 0.08) * 1.6 - 1.6)
	var girth := func(a: float, h: float) -> float:      # bán kính thân theo góc và độ cao
		var w := a + h * 0.045
		var y := maxf(h, 0.0)
		var lobe := (0.36 * exp(-y / 7.0) + 0.10) * pow(0.5 + 0.5 * cos(w * 7.0), 1.6) + 0.045 * cos(w * 17.0 + h * 0.3)
		return (2.9 + 2.0 * exp(-y / 11.0) + 3.0 * exp(-y / 3.2)) * (0.86 + lobe)
	var P := PackedVector3Array()
	var seg := 48
	var rows := 20
	for j in rows + 1:
		var h := 31.0 * pow(1.0 - j / float(rows), 1.25) - (1.2 if j == rows else 0.0)
		var c: Vector3 = axis.call(h)
		for s in seg + 1:
			var a := TAU * (s % seg) / seg
			P.append(c + Vector3(sin(a), 0, cos(a)) * float(girth.call(a, h)))
	wood.sheet(P, seg, rows, Color.WHITE, Vector2(0.34, 0.9), false, true)
	for i in 11:                           # rễ
		var a := PI + 0.52 + (TAU - 1.04) * i / 10.0
		var l := _g.randf_range(13.0, 20.0)
		var bend := _g.randf_range(-0.5, 0.5)
		var pts := PackedVector3Array()
		for j in 9:
			var u := j / 8.0
			var d := Vector2(sin(a + bend * u * u), cos(a + bend * u * u)) * (4.4 + l * u)
			var x := TREE.x + d.x
			var z := TREE.y + d.y
			pts.append(Vector3(x, top(x, z) + 2.4 * pow(1.0 - u, 3.0) + 0.55 * absf(sin(u * 9.0 + i)) * (1.0 - u) - 0.35 * u, z))
		CayCo.limb(wood, pts, _g.randf_range(1.25, 1.7), 0.24, 14, Color.WHITE)
	var hull := wood.mesh()
	t._solid(hull.create_trimesh_shape())
	var balls := []
	for i in 9:                            # cành cái
		var a := TAU * (i + _g.randf_range(-0.2, 0.2)) / 9.0
		var d := Vector3(sin(a), 0, cos(a))
		var h0 := 17.0 + 13.0 * (i * 4 % 9) / 9.0
		var l := _g.randf_range(20.0, 27.0)
		var lift := _g.randf_range(6.0, 13.0)
		var bow := Vector3(d.z, 0, -d.x) * _g.randf_range(-4.5, 4.5)
		var from: Vector3 = axis.call(h0)
		var pts := PackedVector3Array()
		for j in 7:
			var u := j / 6.0
			pts.append(from + d * l * u + bow * sin(u * PI) + Vector3(0, lift * (0.35 * u + 0.65 * u * u) - 1.2 * sin(u * PI), 0))
		CayCo.limb(wood, pts, 1.7, 0.32, 14, Color.WHITE)
		balls.append([pts[6] + Vector3(0, 1.0, 0), _g.randf_range(6.4, 7.8)])
		balls.append([pts[4] + bow.normalized() * 4.5 + Vector3(0, 3.4, 0), _g.randf_range(5.8, 7.0)])
		balls.append([pts[5] - bow.normalized() * 5.6 + Vector3(0, 0.8, 0), _g.randf_range(4.8, 6.0)])
		for s: float in [-1.0, 1.0]:       # cành nhánh
			var e: Vector3 = pts[3].lerp(pts[4], 0.5) + (d * 0.6 + Vector3(d.z, 0, -d.x) * s).normalized() * 8.0 + Vector3(0, 3.0, 0)
			CayCo.limb(wood, [pts[3], pts[3].lerp(e, 0.5) - Vector3(0, 0.5, 0), e], 0.48, 0.12, 6, Color.WHITE)
			balls.append([e + Vector3(0, 0.5, 0), _g.randf_range(4.2, 5.4)])
	var peak: Vector3 = axis.call(31.0)
	CayCo.limb(wood, [peak - Vector3(0, 1, 0), peak + Vector3(0.8, 4, 0.4), peak + Vector3(0.2, 9, 1.0)], 2.8, 0.4, 9, Color.WHITE)
	for i in 6:
		var a := TAU * i / 6.0
		balls.append([peak + Vector3(sin(a) * 9.5, 6.5 + 2.0 * (i % 2), cos(a) * 9.5), _g.randf_range(6.6, 8.0)])
	balls.append([peak + Vector3(0, 12.0, 0.8), 8.4])
	var mid := peak + Vector3(0, 4.0, 0)
	for b: Array in balls:
		_ball(leaf, b[0], b[1], 34, mid, 29.0, 2.2)
	var m := ar.veg._join(wood, leaf, "than")
	var x := t._many(m, [Transform3D.IDENTITY], true)
	x.extra_cull_margin = 4.0
	# hốc sáng ở gốc, nhìn thẳng ra đan lô
	var k := TienCanh.Khoi.new()
	var G := PackedVector3Array()
	var U := PackedVector2Array()
	for j in 21:
		for i in 17:
			var u := i / 16.0 * 2.0 - 1.0
			var v := 1.0 - j / 20.0
			var a := PI - u * 0.34
			var h := 0.1 + v * 6.4
			G.append(axis.call(h) + Vector3(sin(a), 0, cos(a)) * (float(girth.call(a, h)) + 0.50))
			U.append(Vector2(i / 16.0, 1.0 - v))
	k.sheet(G, 16, 20, Color.WHITE, Vector2.ONE, false, false, U)
	t._show(k.mesh(), t._mat("hoc_cay"))
	# dây sáng rủ từ tán
	var cords := TienCanh.Khoi.new()
	for i in 120:
		var b: Array = balls[_g.randi() % balls.size()]
		var a := _g.randf() * TAU
		var at: Vector3 = (b[0] as Vector3) + Vector3(sin(a), 0, cos(a)) * float(b[1]) * _g.randf_range(0.1, 0.8) - Vector3(0, float(b[1]) * 0.35, 0)
		var long := minf(_g.randf_range(6.0, 17.0), at.y - top(clampf(at.x, -36, 36), clampf(at.z, 106, 176)) - 3.2)
		if long < 3.0 or Vector2(at.x, at.z).distance_to(TREE) < 7.0:
			continue
		var f := cords.v.size()
		var tone := _g.randf()
		for e: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.25), Vector2(0, 0.25), Vector2(1, 0.5), Vector2(0, 0.5), Vector2(1, 0.75), Vector2(0, 0.75), Vector2(1, 1), Vector2(0, 1)]:
			cords.v.append(at)
			cords.n.append(Vector3.UP)
			cords.uv.append(e)
			cords.uv2.append(Vector2(long, 0))
			cords.c.append(Color(tone, 0, 0))
		cords.ix.append_array([f, f + 1, f + 2, f, f + 2, f + 3, f + 3, f + 2, f + 4, f + 3, f + 4, f + 5, f + 5, f + 4, f + 6, f + 5, f + 6, f + 7, f + 7, f + 6, f + 8, f + 7, f + 8, f + 9])
	x = t._many(cords.mesh(), [Transform3D.IDENTITY])
	x.material_override = t._mat("day_den")
	x.extra_cull_margin = 20.0


## Một chùm tán: quả cầu ghép từ các mảng lá.
func _ball(leaf: TienCanh.Khoi, c: Vector3, r: float, n: int, mid: Vector3, wide: float, size: float) -> void:
	var out := (c - mid) / wide
	for q in n:
		var y := 1.0 - 1.74 * (q + 0.5) / n
		var w := q * 2.39996 + r * 9.0
		var f := sqrt(maxf(1.0 - y * y, 0.0))
		var d := Vector3(sin(w) * f, y * 0.72, cos(w) * f)
		var ao := clampf(0.46 + 0.40 * d.y + 0.26 * out.y + 0.14 * d.dot(out), 0.0, 1.0)
		CayCo._card(leaf, _g, c + d * r * 0.80, (d * 0.9 + out * 0.8 + Vector3(0, 0.2, 0)).normalized(), size * r / 5.0 * _g.randf_range(1.5, 1.95), 0, ao, 0.45, _g.randf() * TAU)


## Cổ thụ quanh vườn và hai bên đường.
func _giant(sd: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var wood := TienCanh.Khoi.new()
	var leaf := TienCanh.Khoi.new()
	var h := g.randf_range(10.5, 13.0)
	var lean := Vector3(g.randf_range(-1.6, 1.6), 0, g.randf_range(-1.6, 1.6))
	var P := PackedVector3Array()
	for j in 11:
		var u := 1.0 - j / 10.0
		var y := h * u - (0.8 if j == 10 else 0.0)
		var r := 0.62 + 0.35 * (1.0 - u) + 1.0 * exp(-maxf(y, 0.0) / 1.1)
		for s in 19:
			var a := TAU * (s % 18) / 18.0
			P.append(Vector3(0, y, 0) + lean * sin(u * 2.2) + Vector3(sin(a), 0, cos(a)) * r * (0.88 + (0.10 + 0.34 * exp(-maxf(y, 0.0) / 1.6)) * pow(0.5 + 0.5 * cos(a * 5.0 + y * 0.22), 1.5)))
	wood.sheet(P, 18, 10, Color.WHITE, Vector2(0.4, 0.8), false, true)
	for i in 5:
		var a := TAU * i / 5.0 + g.randf()
		var d := Vector3(sin(a), 0, cos(a))
		CayCo.limb(wood, [d * 0.45 + Vector3(0, 0.9, 0), d * 1.7 + Vector3(0, 0.12, 0), d * 2.9 - Vector3(0, 1.3, 0)], 0.44, 0.14, 8, Color.WHITE)
	var crown := Vector3(0, h, 0) + lean * sin(2.2)
	var mid := crown + Vector3(0, 1.0, 0)
	var balls := [[crown + Vector3(0, 3.6, 0), 3.4]]
	for i in 7:
		var a := i * 2.39996 + g.randf() * 0.5
		var d := Vector3(sin(a), 0, cos(a))
		var e := crown + d * g.randf_range(4.0, 6.2) + Vector3(0, g.randf_range(-0.6, 2.6), 0)
		var root := Vector3(0, h * (0.66 + 0.04 * i), 0) + lean * sin((0.66 + 0.04 * i) * 2.2)
		CayCo.limb(wood, [root, root.lerp(e, 0.5) - Vector3(0, 0.5, 0), e], 0.34, 0.09, 6, Color.WHITE)
		balls.append([e + Vector3(0, 0.5, 0), g.randf_range(2.5, 3.3)])
	for b: Array in balls:
		_ball(leaf, b[0], b[1], 20, mid, 7.5, 2.5)
	return ar.veg._join(wood, leaf, "co_thu")


func _giants() -> void:
	var kinds := [_giant(3), _giant(8), _giant(14)]
	var lists := [[], [], []]
	var trunks := StaticBody3D.new()
	add_child(trunks)
	var spots := []
	for i in 10:                           # quanh vườn, chừa lối vào phía bắc
		var a := PI + 0.42 + (TAU - 0.84) * i / 9.0
		var r := edge(a) * _g.randf_range(0.74, 0.84)
		spots.append([Vector2(C.x + sin(a) * r, C.y + cos(a) * r), _g.randf_range(0.95, 1.35)])
	for e: Array in [[10.5, 66.0, 0.92], [-11.5, 70.0, 1.0], [-9.5, 52.0, 0.85], [12.0, 49.0, 0.95]]:
		spots.append([Vector2(e[0], e[1]), e[2]])
	for i in spots.size():
		var p: Vector2 = spots[i][0]
		var s: float = spots[i][1]
		if p.distance_to(HUT) < 8.0 or p.distance_to(POOL) < WIDE + 2.0 or p.distance_to(TREE) < 15.0:
			continue
		var y := ar.height(p.x, p.y)
		lists[i % 3].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * s), Vector3(p.x, y - 0.1, p.y)))
		var c := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = 1.15 * s
		cy.height = 7.0
		c.shape = cy
		c.position = Vector3(p.x, y + 3.0, p.y)
		trunks.add_child(c)
	for i in 3:
		t._many(kinds[i], lists[i], true)


# ---------- nấm, linh thảo ----------

## Cây nấm cao 1 mét: thân cong, mũ vòm, phiến dưới mũ.
func _shroom(flat_: float) -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	var turn := func(rows: Array, seg: int) -> void:
		var P := PackedVector3Array()
		var K := PackedColorArray()
		var U := PackedVector2Array()
		for j in rows.size():
			var q: Array = rows[j]
			for s in seg + 1:
				var a := TAU * s / seg
				P.append(Vector3(sin(a) * q[0] + 0.10 * sin(q[1] * 2.4), q[1], cos(a) * q[0]))
				K.append(Color(q[2], q[3], 0, 1))
				U.append(Vector2(float(s) / seg * 4.0, q[1] * 2.0))
		k.sheet(P, seg, rows.size() - 1, K, Vector2.ONE, false, true, U)
	turn.call([[0.075, 0.80, 0, 1.0], [0.070, 0.66, 0, 0.85], [0.078, 0.40, 0, 0.5], [0.105, 0.14, 0, 0.2], [0.135, -0.08, 0, 0.0]], 9)
	var top_ := 1.0 - flat_ * 0.12
	turn.call([[0.0, top_, 1, 0.0], [0.16, top_ - 0.012, 1, 0.22], [0.31, top_ - 0.055, 1, 0.45], [0.43, top_ - 0.125, 1, 0.68], [0.505, top_ - 0.215, 1, 0.88], [0.515, top_ - 0.265, 1, 1.0], [0.48, top_ - 0.270, 1, 1.0]], 20)
	turn.call([[0.49, top_ - 0.268, 0.5, 1.0], [0.30, top_ - 0.215, 0.5, 0.5], [0.07, top_ - 0.20, 0.5, 0.0]], 20)
	return k.mesh()


func _shrooms() -> void:
	var lists := [[], []]
	var spots := []
	for e: Array in [[-10.5, 122.0], [12.5, 119.0], [-14.0, 160.0], [11.0, 165.5], [-31.0, 134.0], [33.0, 139.0], [-7.5, 172.0], [17.0, 170.0], [-29.0, 158.0], [7.4, 108.5], [-7.6, 57.0], [7.8, 60.5], [-6.9, 111.0]]:
		spots.append(Vector2(e[0], e[1]))
	for i in spots.size():
		var big := 3.6 if i < 7 else 1.7
		for j in 6:                        # mỗi cụm một cây lớn, mấy cây con
			var a := j * 2.39996 + i
			var s: float = big * [1.0, 0.62, 0.42, 0.30, 0.22, 0.16][j] * _g.randf_range(0.85, 1.2)
			var r: float = 0.0 if j == 0 else big * (0.36 + 0.10 * j)
			var p: Vector2 = spots[i] + Vector2(sin(a), cos(a)) * r
			var b := Basis(Vector3(cos(a), 0, -sin(a)), 0.05 + 0.03 * j) * Basis(Vector3.UP, _g.randf() * TAU)
			lists[(i + j) % 2].append(Transform3D(b.scaled(Vector3.ONE * s), Vector3(p.x, ar.height(p.x, p.y), p.y)))
			if j == 0 and big > 2.0:
				var c := CylinderShape3D.new()
				c.radius = 0.32
				c.height = 3.0
				t._solid(c, Transform3D(Basis.IDENTITY, Vector3(p.x, ar.height(p.x, p.y) + 1.4, p.y)))
	for i in 170:                          # nấm nhỏ rải quanh rễ và chân cây
		var a := _g.randf() * TAU
		var p := TREE + Vector2(sin(a), cos(a)) * _g.randf_range(8.0, 21.0) if i < 110 else C + Vector2(sin(a), cos(a)) * edge(a) * _g.randf_range(0.70, 0.93)
		if absf(p.x) < 4.0 and p.y < 160.0 or p.distance_to(POOL) < WIDE or over(p.x, p.y) < -50.0:
			continue
		lists[i % 2].append(Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3.ONE * _g.randf_range(0.20, 0.60)), Vector3(p.x, top(p.x, p.y), p.y)))
	var m := t._mat("nam")
	for i in 2:
		var x := t._many(_shroom(float(i)), lists[i])
		x.material_override = m
		x.visibility_range_end = 108.0     # từ vùng khác nhìn sang chỉ còn vài chấm, khỏi vẽ


## Khóm linh thảo: hai tấm ảnh bắt chéo. kind: 0 dương xỉ, 1 hoa chuông, 2 hoa sao.
func _herb(kind: int) -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	var h: float = [0.62, 0.80, 0.74][kind]
	for b in 3:
		var a := b * PI / 3.0 + kind
		var side := Vector3(cos(a), 0, -sin(a)) * h * 0.52
		var o := k.v.size()
		for e: Array in [[-1.0, 0.0], [1.0, 0.0], [1.0, 1.0], [-1.0, 1.0]]:
			k.v.append(side * e[0] + Vector3(sin(a), 0, cos(a)) * 0.10 * e[1] + Vector3(0, h * e[1] - 0.04, 0))
			k.n.append(Vector3.UP)
			k.uv.append(Vector2((kind + 0.5 + e[0] * 0.492) / 3.0, 0.996 - e[1] * 0.99))
			k.c.append(Color(e[1], 0.3 * b, kind * 0.5))
		k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var m := k.mesh()
	m.surface_set_material(0, ar.veg._mat("linh_thao", {"tex": load("res://assets/env/tex/thao_ve.png")}))
	return m


## Luống thuốc vòng cung có bờ đá thấp ở phía đông, còn lại mọc hoang theo mảng.
func _beds(stone: ShaderMaterial) -> void:
	var k := TienCanh.Khoi.new()
	var lists := [[], [], []]
	for l in 3:
		var r := 13.5 + 5.2 * l
		for i in 14 + 5 * l:
			var n := 14 + 5 * l
			var a := lerpf(0.72, 2.42, (i + 0.5) / n)
			if i % 7 == 3:                 # chừa chỗ đi
				continue
			var p := C + Vector2(sin(a), cos(a)) * r
			if p.distance_to(HUT) < 6.0:
				continue
			var y := top(p.x, p.y)
			var b := Basis(Vector3.UP, a) * Basis(Vector3.BACK, _g.randf_range(-0.05, 0.05))
			var tall := _g.randf_range(0.46, 0.62)
			k.box(Transform3D(b, Vector3(p.x, y + tall * 0.5 - 0.12, p.y)), Vector3(r * 1.70 / n * 1.02, tall, 0.44), Color(0.6 + 0.3 * _g.randf(), 0, 0.5, 1))
			t._solid(_brick(Vector3(r * 1.70 / n, tall, 0.44)), Transform3D(b, Vector3(p.x, y + tall * 0.5 - 0.12, p.y)))
		for i in 330 + 110 * l:            # linh thảo trồng thành hàng giữa hai bờ
			var a := lerpf(0.74, 2.40, _g.randf())
			var q := r + 0.9 + 0.85 * (_g.randi() % 4) + _g.randf_range(-0.16, 0.16)
			var p := C + Vector2(sin(a), cos(a)) * q
			if p.distance_to(HUT) < 4.6 or over(p.x, p.y) < -50.0:
				continue
			lists[[1, 2, 0][l]].append(_clump(p))
	t._show(k.mesh(), stone)
	for i in 5200:                         # mọc hoang: từng mảng cùng loài
		var a := _g.randf() * TAU
		var p := C + Vector2(sin(a), cos(a)) * edge(a) * sqrt(_g.randf()) * 0.97
		var road := absf(p.x) - 3.0 if p.y < C.y else 99.0
		if i % 5 == 0:                     # dọc đường phía bắc cầu
			p = Vector2((3.6 + 10.0 * pow(_g.randf(), 1.6)) * (1.0 if _g.randf() < 0.5 else -1.0), _g.randf_range(37.0, 76.0))
			road = 1.0
			if p.length() > 75.0:
				continue
		if road < 0.6 or p.distance_to(C) < YARD + 0.8 or p.distance_to(POOL) < WIDE + 0.6 or p.distance_to(TREE) < 8.0 or p.distance_to(HUT) < 4.6:
			continue
		var n := ar.noise.get_noise_2d(p.x * 3.6, p.y * 3.6 + 300.0)
		if absf(n) < 0.05 and i % 5 != 0:
			continue
		var kind := 0 if n > 0.05 else (1 if ar.noise.get_noise_2d(p.x * 1.4 + 90.0, p.y * 1.4) < 0.04 else 2)
		if kind == 0 and i % 3 == 0:
			continue
		lists[kind].append(_clump(p))
	var had := ar.grass.size()
	for i in 3:
		t._grass(_herb(i), lists[i])
	herbs.assign(ar.grass.slice(had))
	ar.grass.resize(had)
	var tufts := []                        # cỏ mềm phủ nền
	for i in 5200:
		var a := _g.randf() * TAU
		var p := C + Vector2(sin(a), cos(a)) * edge(a) * sqrt(_g.randf()) * 0.99
		if (absf(p.x) < 3.4 and p.y < C.y) or p.distance_to(C) < YARD + 0.3 or p.distance_to(POOL) < WIDE + 0.2 or p.distance_to(TREE) < 7.0 or p.distance_to(HUT) < 3.6:
			continue
		tufts.append(t._tuft(p.x, top(p.x, p.y), p.y, a, p.distance_to(C) / edge(a)))
	t._grass(ar.grass[0].multimesh.mesh, tufts)


func _clump(p: Vector2) -> Transform3D:
	var s := _g.randf_range(0.75, 1.45)
	return Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(s, s * _g.randf_range(0.85, 1.2), s)), Vector3(p.x, ar.height(p.x, p.y) - 0.03, p.y))


static func _brick(s: Vector3) -> BoxShape3D:
	var b := BoxShape3D.new()
	b.size = s
	return b


## Dược lư: đình nhỏ bốn cột giữa luống thuốc, bên trong kệ và chum thuốc.
func _hut() -> void:
	var k := TienCanh.Khoi.new()
	var r := TienCanh.Khoi.new()
	var y := top(HUT.x, HUT.y)
	var o := Transform3D(Basis(Vector3.UP, atan2(C.x - HUT.x, C.y - HUT.y)), Vector3(HUT.x, y, HUT.y))
	k.plinth(o * Transform3D(Basis.IDENTITY, Vector3(0, -0.45, 0)), 6.3, 5.3, 0.82)
	t._solid(_brick(Vector3(6.2, 0.5, 5.2)), o * Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0)))
	for x: float in [-2.5, 2.5]:
		for z: float in [-2.0, 2.0]:
			k.cyl(o * Transform3D(Basis.IDENTITY, Vector3(x, 0.3, z)), 0.20, 0.17, 3.5, 10, TienCanh.RED)
			k.lathe(o * Transform3D(Basis.IDENTITY, Vector3(x, 0.36, z)), [[0.0, 0.32], [0.08, 0.36], [0.20, 0.27], [0.25, 0.20]], 12, TienCanh.WHITE)
			k.bracket(o * Transform3D(Basis(Vector3.UP, 0.0 if z > 0.0 else PI).scaled(Vector3.ONE * 0.62), Vector3(x, 3.76, z)), false, 2)
			if z > 0.0:
				k.lantern(o * Transform3D(Basis.IDENTITY, Vector3(x * 0.72, 3.46, z)), 0.72)
			t._solid(_brick(Vector3(0.4, 3.6, 0.4)), o * Transform3D(Basis.IDENTITY, Vector3(x, 1.9, z)))
	for z: float in [-2.0, 2.0]:
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 3.62, z)), Vector3(5.6, 0.34, 0.26), TienCanh.PAINT)
	for i in 3:                            # đấu củng giữa xà trước
		k.bracket(o * Transform3D(Basis.from_scale(Vector3.ONE * 0.62), Vector3((i - 1) * 1.25, 3.76, 2.0)), false, 2)
	for x: float in [-2.5, 2.5]:
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(x, 3.62, 0)), Vector3(0.26, 0.34, 4.6), TienCanh.PAINT)
	k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 1.7, -2.0)), Vector3(4.6, 2.9, 0.12), TienCanh.DARK)
	for s in 3:                            # kệ sau lưng, trên bày bình thuốc
		k.box(o * Transform3D(Basis.IDENTITY, Vector3(0, 0.95 + 0.80 * s, -1.70)), Vector3(4.3, 0.09, 0.50), TienCanh.RED)
		for i in 7:
			var g := _g.randf_range(0.10, 0.17)
			var at := o * Transform3D(Basis.IDENTITY, Vector3(-1.8 + 0.6 * i, 0.99 + 0.80 * s, -1.68))
			var tint: Color = [Color(0.36, 0.48, 0.42, 1), Color(0.52, 0.33, 0.20, 1), Color(0.55, 0.53, 0.46, 1)][(i + s) % 3]
			k.cyl(at, g * 0.75, g, 0.22, 8, tint)
			k.cyl(at.translated_local(Vector3(0, 0.22, 0)), g, g * 0.45, 0.10, 8, tint)
	for e: Array in [[1.9, 0.9, 0.42], [2.0, 0.0, 0.34], [-1.9, 0.6, 0.46]]:      # chum lớn
		var at := o * Transform3D(Basis.IDENTITY, Vector3(e[0], 0.36, e[1]))
		var pot := Color(0.40, 0.24, 0.15, 1)
		k.lathe(at.scaled_local(Vector3.ONE * float(e[2])), [[0.0, 0.52], [0.25, 0.74], [0.65, 0.96], [1.00, 1.00], [1.30, 0.86], [1.52, 0.60], [1.60, 0.56], [1.72, 0.66]], 14, pot)
		k.lathe(at.scaled_local(Vector3.ONE * float(e[2])).translated_local(Vector3(0, 1.70, 0)), [[0.0, 0.62], [0.14, 0.60], [0.20, 0.20], [0.34, 0.16], [0.38, 0.02]], 10, Color(0.42, 0.10, 0.06, 0.75))
	t._roof(r, k, o * Transform3D(Basis.IDENTITY, Vector3(0, 3.85, 0)), 1.7, 0.0, 4.2, 3.5, 2.1, 0.8)
	t._finish(k, r, true, false)


# ---------- nắng, sương, đom đóm ----------

func _air() -> void:
	var rays := TienCanh.Khoi.new()
	var slope := (t._sun + Vector3(0, 0.5, 0)).normalized()
	for e: Array in [[-6.0, 128.0, 3.0], [8.0, 134.0, 2.2], [-22.0, 148.0, 3.6], [22.0, 146.0, 2.8], [-10.0, 154.0, 2.0], [12.0, 158.0, 3.0], [-30.0, 130.0, 2.6], [29.0, 126.0, 3.2], [2.0, 116.0, 2.0]]:
		var foot := Vector3(e[0], top(e[0], e[1]) - 1.0, e[1])
		var o := rays.v.size()
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			rays.v.append(foot + slope * 26.0 * (1.0 - q.y))
			rays.n.append(slope)
			rays.uv.append(q)
			rays.uv2.append(Vector2(e[2], 0))
			rays.c.append(Color(fposmod(o * 0.137, 1.0), 0, 0))
		rays.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	_rays = t._mat("tia_nang")
	t.mats.append(_rays)
	var x := t._show(rays.mesh(), _rays)
	x.extra_cull_margin = 8.0
	var list := []
	for i in 11:
		var a := TAU * i / 11.0 + _g.randf() * 0.4
		var r := _g.randf_range(14.0, 32.0)
		var px := C.x + sin(a) * r
		var pz := C.y + cos(a) * r
		list.append([Vector3(px, top(px, pz) + 0.9, pz), Vector2(_g.randf_range(7.0, 12.0), _g.randf_range(0.9, 1.7))])
	var mist := t._mat("suong", {"thick": 0.30, "tint": Color(0.52, 0.72, 0.62), "near": 9.0})
	t.mats.append(mist)
	t.veils.append(mist)
	t._quads(list, mist)
	var k := TienCanh.Khoi.new()
	for i in 220:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf()) * 38.0
		var p := Vector2(C.x + sin(a) * r, C.y + cos(a) * r)
		if i % 6 == 0:                     # lác đác dọc đường, dẫn lối
			p = Vector2(_g.randf_range(-14.0, 14.0), _g.randf_range(44.0, 76.0))
		var h := ar.height(p.x, p.y)
		if h < -50.0:
			continue
		var o := k.v.size()
		var c := Color(_g.randf(), _g.randf(), 0)
		var y := h + 0.5 + 6.0 * pow(_g.randf(), 2.0)
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			k.v.append(Vector3(p.x, y, p.y))
			k.n.append(Vector3.UP)
			k.uv.append(e)
			k.c.append(c)
		k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	x = t._show(k.mesh(), t._mat("dom_dom"))
	x.extra_cull_margin = 4.0


func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var p := cam.global_position
	var want := smoothstep(R + 16.0, R - 10.0, Vector2(p.x, p.z).distance_to(C)) * smoothstep(48.0, 24.0, p.y)
	if absf(want - _near) < 0.002:
		return
	_near = move_toward(_near, want, dt * 0.7)
	ar.bloom(_near)
