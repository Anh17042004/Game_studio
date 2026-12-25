class_name KiemTrung
extends Node3D
## Thanh Vân Kiếm Trủng ở phía tây: cầu đá có xích, đường nứt giữa hai hàng cự kiếm, đàn kiếm, hai thanh khổng lồ cắm chéo.
## Xa hơn nữa là Thiên Kiếm Phong, ngọn núi hình mũi kiếm có phi kiếm cổ quay vòng quanh.

const C := Vector2(-141, 0)                # tâm thung lũng
const R := 44.0
const DEEP := 40.0
const BASE := 1.4
const YARD := 12.5                         # sân đá nứt quanh đàn kiếm
const FROM := -76.0                        # cầu bắc từ đây
const HALF := 2.7                          # nửa bề rộng cầu
const PEAK := Vector3(-262, 0, -26)        # Thiên Kiếm Phong
const POOL := Vector2(-150, 17)            # linh mạch trong thung lũng

var ar: Arena
var t: TienCanh
var to := -100.0                           # cầu tới đây
var _y0 := 0.0
var _y1 := 0.0
var _g := RandomNumberGenerator.new()
var _steel: ShaderMaterial
var _stone: ShaderMaterial
var _rust: ShaderMaterial
var _mist: ShaderMaterial
var _near := 0.0                           # đang ở trong thung lũng tới mức nào, để đổi sương và màu trời


func _init(a: Arena) -> void:
	ar = a
	_g.seed = 41


## Gọi khi đã có nhiễu địa hình, trước khi dựng.
func plan() -> void:
	t = ar.tien
	to = C.x + edge(PI / 2) - 1.2
	_y0 = ar.land(FROM + 1.0, 0.0) + 0.14
	_y1 = top(to - 0.5, 0.0) + 0.04


# ---------- mặt đứng được ----------

func edge(a: float) -> float:
	return R * (1.0 + 0.20 * ar.noise.get_noise_2d(sin(a) * 62.0 - 310.0, cos(a) * 62.0) + 0.07 * ar.noise.get_noise_2d(sin(a) * 210.0, cos(a) * 210.0 + 90.0))


func top(x: float, z: float) -> float:
	var d := Vector2(x, z) - C
	var k := d.length() / edge(atan2(d.x, d.y))
	var road := smoothstep(3.5, 12.0, absf(z)) if x > C.x else 1.0
	road = minf(road, smoothstep(YARD, YARD + 9.0, d.length()))
	var wall := smoothstep(0.60, 0.90, k) * smoothstep(8.0, 19.0, absf(z) if x > C.x else 99.0)      # bờ thung lũng cao dần, chừa lối vào
	return BASE + ar.noise.get_noise_2d(x * 1.7 + 80.0, z * 1.7) * 3.2 * road + wall * 5.5 - smoothstep(0.90, 1.0, k) * 1.1 * (smoothstep(3.2, 8.0, absf(z)) if x > C.x else 1.0)


func over(x: float, z: float) -> float:
	if x > FROM:
		return -INF
	var d := Vector2(x, z) - C
	if d.length_squared() < 3600.0 and d.length() < edge(atan2(d.x, d.y)):
		return top(x, z) + _step(d.length())
	if x >= to - 1.0 and absf(z) < HALF:
		return deck(x)
	return -INF


## Đàn kiếm ba bậc ở giữa sân.
func _step(d: float) -> float:
	return clampf((6.0 - d) / 2.8, 0.0, 1.0) * 1.35


func deck(x: float) -> float:
	var k := clampf((FROM - x) / (FROM - to), 0.0, 1.0)
	return lerpf(_y0, _y1, k) + sin(k * PI) * 1.5


static func inside(p: Vector2) -> bool:
	return p.x < -52.0 and p.x > -196.0 and absf(p.y) < 58.0


static func hold(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, -195.9, -52.1), clampf(p.y, -57.9, 57.9))


## Lối đi để trống cây đá.
func lane(x: float, z: float) -> bool:
	return x < -62.0 and absf(z) < 9.0


## Rừng trúc hai bên đường sang phía tây, trước khi tới cầu.
func grove(x: float, z: float) -> bool:
	return x < -33.0 and x > -76.0 and absf(z) > 4.6 and absf(z) < 21.0


## Đi bộ từ a tới b mà hai bên cầu khác nhau thì trả về chỗ cần tới trước, không thì INF.
func via(a: Vector3, b: Vector3) -> Vector3:
	var there := b.x < to
	var on_bridge := a.x < FROM + 1.0 and a.x > to - 1.0
	if on_bridge:
		return Vector3(to - 6.0, 0, 0) if there else Vector3(FROM + 7.0, 0, 0)
	if (a.x < to) == there:
		return Vector3.INF
	if there:
		return Vector3(to - 6.0, 0, 0) if absf(a.z) < 1.9 and a.x < FROM + 12.0 else Vector3(FROM + 6.0, 0, 0)
	return Vector3(FROM + 7.0, 0, 0) if absf(a.z) < 1.9 and a.x > to - 12.0 else Vector3(to - 6.0, 0, 0)


# ---------- dựng ----------

func build() -> void:
	_steel = _skin(Color(0.215, 0.25, 0.30), Color(0.55, 0.60, 0.655), 1.0, 0.35, 0.55)
	_stone = _skin(Color(0.25, 0.265, 0.265), Color(0.50, 0.505, 0.475), 0.45, 1.0, 0.0)
	_rust = _skin(Color(0.135, 0.085, 0.07), Color(0.43, 0.235, 0.135), 0.25, 0.35, 0.12)
	_ground()
	span(FROM, to, deck, _rust, Color(0.80, 0.82, 0.86))
	_altar()
	_swords()
	_rocks()
	_bamboo()
	_peak()
	_haze()


func _skin(a: Color, b: Color, runes: float, moss: float, shine: float) -> ShaderMaterial:
	var m := t._mat("kiem_co", {"dark": a, "light": b, "runes": runes, "moss": moss, "shine": shine, "floor_y": BASE})
	t.mats.append(m)
	return m


func _ground() -> void:
	var rock := TienCanh.Khoi.new()
	var turf := TienCanh.Khoi.new()
	var rad := func(a: float) -> float: return edge(a)
	var lip := func(a: float) -> float:
		var r := edge(a) - 1.0
		return top(C.x + sin(a) * r, C.y + cos(a) * r)
	t._cliff(rock, Vector3(C.x, 0, C.y), 120, 10, DEEP, rad, lip, true, 200.0)
	var P := PackedVector3Array()
	for j in 27:
		for s in 121:
			var a := TAU * (s % 120) / 120.0
			var r := edge(a) * j / 26.0
			P.append(Vector3(C.x + sin(a) * r, top(C.x + sin(a) * r, C.y + cos(a) * r), C.y + cos(a) * r))
	turf.sheet(P, 120, 26, Color.WHITE, Vector2.ONE, false, true)
	var m := rock.mesh()
	t._show(m, t.cliff)
	t._solid(m.create_trimesh_shape())
	m = turf.mesh()
	t._show(m, ar._ground_mat)
	t._solid(m.create_trimesh_shape())
	t._dress(Vector3(C.x, 0, C.y), DEEP, rad, lip, [] as Array[Vector2])


## Cầu đá hai nhịp có xích từ hoành độ from tới to_, dọc theo trục z = 0. at(x): độ cao mặt cầu.
## turn xoay cả cầu sang hướng khác, khi đó hoành độ đo dọc hướng đã xoay.
func span(from: float, to_: float, at: Callable, rail: Material, tint: Color, turn := Basis.IDENTITY) -> void:
	var k := TienCanh.Khoi.new()
	var W := TienCanh.WHITE * tint
	var way := signf(to_ - from)
	var col := PackedVector3Array()
	var n := 20
	var dx := (to_ + way - from) / n
	for i in n:
		var a := Vector3(from + dx * i, at.call(from + dx * i), 0)
		var b := Vector3(from + dx * (i + 1), at.call(from + dx * (i + 1)), 0)
		var w := Vector3(0, 0, HALF)
		k.quad(a + w, a - w, b - w, b + w, Vector3.UP, W * (0.9 + 0.16 * _g.randf()), HALF * 2.0, a.distance_to(b), Vector2(0, i * 1.3))
		col.append_array([a + w, a - w, b - w, a + w, b - w, b + w])
		var u := func(q: float) -> float: return 0.9 + 6.0 * pow(absf(fposmod(q * 2.0, 1.0) * 2.0 - 1.0), 2.4)      # hai nhịp vòm
		var la := a - Vector3(0, u.call(i / float(n)), 0)
		var lb := b - Vector3(0, u.call((i + 0.999) / float(n)), 0)
		for s: float in [-1.0, 1.0]:
			k.quad(a + w * s, b + w * s, lb + w * s, la + w * s, Vector3(0, 0, s), W * Color(0.86, 0.85, 0.84, 1.0), a.distance_to(b), a.y - la.y, Vector2(i * 1.3, 0))
		k.quad(la - w, la + w, lb + w, lb - w, Vector3.DOWN, W * Color(0.55, 0.55, 0.6, 1.0), HALF * 2.0, 1.3)
	var r0 := from - way * 2.6             # dốc thoai thoải nối đất với mặt cầu, bước lên không vấp
	var ground := turn * Vector3(r0, 0, 0)
	var foot := Vector3(r0, ar.land(ground.x, ground.z) - 0.05, 0)
	var lip := Vector3(from, at.call(from), 0)
	var hw := Vector3(0, 0, HALF)
	k.quad(foot + hw, foot - hw, lip - hw, lip + hw, Vector3.UP, W * 0.98, HALF * 2.0, 2.6)
	col.append_array([foot + hw, foot - hw, lip - hw, foot + hw, lip - hw, lip + hw])
	# trụ giữa cắm xuống mây
	var mid := from + dx * n * 0.5
	k.cyl(Transform3D(Basis.IDENTITY, Vector3(mid, TienCanh.SEA - 4.0, 0)), 3.4, 2.4, float(at.call(mid)) - TienCanh.SEA - 2.5, 10, W * Color(0.8, 0.8, 0.82, 1.0))
	var iron := TienCanh.Khoi.new()
	for s: float in [-1.0, 1.0]:           # trụ lan can cách xa, nối bằng xích
		var last := Vector3.INF
		for i in 8:
			var x := from + way * 0.4 + (to_ - way * 0.6 - from) * i / 7.0
			var p := Vector3(x, at.call(x), s * (HALF - 0.22))
			k.box(Transform3D(Basis.IDENTITY, p + Vector3(0, 0.62, 0)), Vector3(0.42, 1.30, 0.42), W)
			k.box(Transform3D(Basis.IDENTITY, p + Vector3(0, 1.30, 0)), Vector3(0.56, 0.14, 0.56), W)
			k.cyl(Transform3D(Basis.IDENTITY, p + Vector3(0, 1.36, 0)), 0.20, 0.06, 0.42, 6, W)
			if last != Vector3.INF:
				chain(iron, last + Vector3(0, 1.05, 0), p + Vector3(0, 1.05, 0), 0.40, 0.17)
			last = p
	if t._cung == null:
		t._cung = t._mat("cung", {"stone": ar._tex("rock_face_03"), "wood": ar._tex("oak_wood_planks")})
		t._ngoi = t._mat("ngoi")
	t._show(k.mesh(), t._cung).basis = turn
	t._show(iron.mesh(), rail).basis = turn
	var c := ConcavePolygonShape3D.new()
	c.backface_collision = true
	c.set_faces(col)
	t._solid(c, Transform3D(turn, Vector3.ZERO))
	for s: float in [-1.0, 1.0]:           # tường trong suốt thấp ngang lan can: đi bộ không trượt khỏi cầu, nhảy thì qua được
		for i in 4:
			var x0 := from + (to_ - from) * i / 4.0
			var x1 := from + (to_ - from) * (i + 1) / 4.0
			var wall := BoxShape3D.new()
			wall.size = Vector3(absf(x1 - x0), 1.5, 0.3)
			t._solid(wall, Transform3D(turn, turn * Vector3((x0 + x1) * 0.5, float(at.call((x0 + x1) * 0.5)) + 0.6, s * HALF)))


## Xích sắt: từng mắt xoay vuông góc nhau.
static func chain(k: TienCanh.Khoi, from: Vector3, to_: Vector3, sag: float, big: float) -> void:
	var n := maxi(int((from.distance_to(to_) + sag * 0.8) / (big * 1.5)), 2)
	for i in n:
		var u := (i + 0.5) / n
		var p := from.lerp(to_, u) - Vector3(0, sin(u * PI) * sag, 0)
		var p2 := from.lerp(to_, u + 0.5 / n) - Vector3(0, sin((u + 0.5 / n) * PI) * sag, 0)
		var d := (p2 - p).normalized()
		var side := d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized().rotated(d, PI / 2 * (i % 2))
		for e: float in [-1.0, 1.0]:
			k.tube([p - d * big + side * e * big * 0.12, p + side * e * big * 0.42, p + d * big + side * e * big * 0.12], big * 0.15, big * 0.15, 3, Color(0.45, 0.0, 0.5, 1.0))


func _altar() -> void:
	var k := TienCanh.Khoi.new()
	var W := TienCanh.WHITE * Color(0.72, 0.75, 0.80, 1.0)
	var y := top(C.x, C.y)
	for i in 3:
		k.cyl(Transform3D(Basis.IDENTITY, Vector3(C.x, y - 0.6 + 0.45 * i, C.y)), 5.4 - 1.1 * i, 5.3 - 1.1 * i, 1.05, 28, W * (0.92 + 0.05 * i))
		k.cyl(Transform3D(Basis.IDENTITY, Vector3(C.x, y + 0.45 * (i + 1) - 0.005, C.y)), 5.3 - 1.1 * i, 0.01, 0.01, 28, W)
	var cone := ConvexPolygonShape3D.new()   # khối va chạm thoai thoải để đi bộ lên được, không phải nhảy từng bậc
	var pts := PackedVector3Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector3(C.x + sin(a) * 6.0, y - 0.02, C.y + cos(a) * 6.0))
		pts.append(Vector3(C.x + sin(a) * 3.2, y + 1.35, C.y + cos(a) * 3.2))
	cone.points = pts
	t._solid(cone)
	for i in 8:                            # tám trụ thấp khắc phù quanh sân
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(C.x + sin(a) * (YARD - 1.2), 0, C.y + cos(a) * (YARD - 1.2))
		p.y = top(p.x, p.z)
		var h: float = [1.9, 1.2, 2.2, 1.6, 0.8, 2.2, 1.9, 1.4][i]
		var b := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, [0.0, 0.14, 0.0, -0.05, 0.2, 0.0, 0.06, -0.1][i])
		k.box(Transform3D(b, p + Vector3(0, h * 0.5 - 0.2, 0)), Vector3(0.8, h + 0.4, 0.8), W)
		k.box(Transform3D(b, p + b * Vector3(0, h, 0)), Vector3(1.0, 0.2, 1.0), W)
		t._box(Vector3(0.9, h, 0.9), p + Vector3(0, h * 0.5, 0))
	t._show(k.mesh(), t._cung, true)
	_fires()


## Bốn chảo lửa đồng trên trụ quanh đàn: điểm ấm duy nhất giữa thung lũng lạnh.
func _fires() -> void:
	var bowl := TienCanh.Khoi.new()
	var fire := TienCanh.Khoi.new()
	var bits := TienCanh.Khoi.new()
	var g := RandomNumberGenerator.new()
	g.seed = 77
	for i: int in [0, 2, 5, 6]:
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(C.x + sin(a) * (YARD - 1.2), 0, C.y + cos(a) * (YARD - 1.2))
		p.y = top(p.x, p.z) + float([1.9, 1.2, 2.2, 1.6, 0.8, 2.2, 1.9, 1.4][i]) + 0.1
		bowl.cyl(Transform3D(Basis.IDENTITY, p), 0.20, 0.26, 0.16, 12, Color(0.55, 0.0, 0.4, 1.0))
		bowl.cyl(Transform3D(Basis.IDENTITY, p + Vector3(0, 0.16, 0)), 0.26, 0.58, 0.26, 12, Color(0.75, 0.0, 0.5, 1.0))
		bowl.cyl(Transform3D(Basis.IDENTITY, p + Vector3(0, 0.42, 0)), 0.62, 0.60, 0.07, 12, Color(1.0, 0.0, 0.5, 1.0))
		for q in 2:                        # hai lớp lửa lồng nhau
			var o := fire.v.size()
			for r in 7:
				var v := r / 6.0
				var w := (0.50 - 0.18 * q) * (0.75 + 0.8 * v - 1.35 * v * v)
				for s in 11:
					var b := TAU * s / 10.0
					var d := Vector3(sin(b), 0, cos(b))
					fire.v.append(p + Vector3(0, 0.40 + v * (1.75 - 0.35 * q), 0) + d * w)
					fire.n.append(d)
					fire.uv.append(Vector2(s / 10.0 + i * 0.13 + q * 0.4, v))
					fire.c.append(Color.WHITE)
			for r in 6:
				for s in 10:
					var j := o + r * 11 + s
					fire.ix.append_array([j, j + 1, j + 11, j + 1, j + 12, j + 11])
		for n in 9:                        # tàn lửa lượn quanh
			var o := bits.v.size()
			var c := Color(g.randf(), g.randf(), 0)
			for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				bits.v.append(p + Vector3(g.randf_range(-0.2, 0.2), 1.2 + n * 0.45, g.randf_range(-0.2, 0.2)))
				bits.n.append(Vector3.UP)
				bits.uv.append(e)
				bits.c.append(c)
			for v in range(1, 4):
				bits.v[o + v] = bits.v[o]
			bits.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	t._show(bowl.mesh(), _rust)
	var x := t._show(fire.mesh(), t._mat("cot_lua", {"fade": 1.0, "tint": Color(1.0, 0.90, 0.72)}))
	x.visibility_range_end = 120.0
	x = t._show(bits.mesh(), t._mat("dom_dom", {"one": Vector3(1.0, 0.46, 0.12), "two": Vector3(1.0, 0.70, 0.30), "big": 0.7}))
	x.extra_cull_margin = 4.0
	x.visibility_range_end = 60.0


# ---------- kiếm ----------

## Nối các vành đa giác thành khối cạnh sắc: mỗi mặt một dải riêng. tone: độ sáng từng đỉnh của vành; rune: mặt nào khắc chữ.
static func _loft(k: TienCanh.Khoi, rows: Array, tone: Array, rune: Array, tall: float) -> void:
	var m: int = rows[0].size()
	for f in m:
		var g := (f + 1) % m
		var P := PackedVector3Array()
		var K := PackedColorArray()
		var U := PackedVector2Array()
		var wide: float = (rows[0][f] as Vector3).distance_to(rows[0][g])
		var run := (rows[0][f] as Vector3).y
		for j in rows.size():
			var r: PackedVector3Array = rows[j]
			if j > 0:
				run -= (r[f] as Vector3).distance_to(rows[j - 1][f])
			for e: Array in [[f, 0.0], [g, 1.0]]:
				var p: Vector3 = r[e[0]]
				P.append(p)
				K.append(Color(tone[e[0]], rune[f], clampf(p.y / tall, 0.0, 1.0), 1.0))
				U.append(Vector2((e[1] - 0.5) * wide, run))
		k.sheet(P, 1, rows.size() - 1, K, Vector2.ONE, false, false, U)


## Kiếm cắm mũi xuống đất, cao 10 mét tính từ mặt đất tới núm chuôi.
## style: 0 chắn tay cánh én, 1 chắn tay vuông như bia đá, 2 chắn tay móc câu; sharp: số khúc dọc lưỡi.
static func sword(sd: int, style: int, sharp := 9, broken := false) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var k := TienCanh.Khoi.new()
	var w: float = [0.66, 0.84, 0.74][style]
	var th: float = [0.20, 0.30, 0.20][style]
	var up := 6.6 if not broken else g.randf_range(4.5, 6.0)
	var rows := []
	var ys := [[up, 0.0, 0.0]]             # [độ cao, mẻ trái, mẻ phải]: lưỡi thẳng, chỉ mẻ ở vài chỗ
	for i in range(1, sharp):
		var y := lerpf(up, 0.6, i / float(sharp)) + g.randf_range(-0.2, 0.2)
		var d := g.randf_range(0.10, 0.30)
		if sharp > 4 and g.randf() < 0.55:
			var l := g.randf() < 0.5
			ys.append_array([[y + d * 0.55, 0.0, 0.0], [y, d if l else 0.0, 0.0 if l else d], [y - d * 1.1, 0.0, 0.0]])
	ys.append_array([[0.4, 0.0, 0.0], [-1.4, 0.0, 0.0]])
	for i in ys.size():
		var y: float = ys[i][0]
		var q := w * lerpf(0.84, 1.0, clampf(y / 6.6, 0.0, 1.0))
		var l: float = q * (1.0 - ys[i][1])
		var r: float = q * (1.0 - ys[i][2])
		var jag := 0.0 if not broken or i > 0 else 0.5
		var c := q * 0.34                  # sống hẹp, vát dài ra lưỡi: nhìn nghiêng vẫn ra kiếm chứ không ra cột đá
		var e := th * 0.72
		rows.append(PackedVector3Array([Vector3(-c, y + jag, e), Vector3(-0.17 * w, y, e * 0.55), Vector3(0.17 * w, y + jag * 0.6, e * 0.55), Vector3(c, y, e), Vector3(r, y - jag, 0),
			Vector3(c, y, -e), Vector3(0.17 * w, y + jag * 0.6, -e * 0.55), Vector3(-0.17 * w, y, -e * 0.55), Vector3(-c, y + jag, -e), Vector3(-l, y - jag * 0.4, 0)]))
	_loft(k, rows, [0.62, 0.34, 0.34, 0.62, 1.0, 0.62, 0.34, 0.34, 0.62, 1.0], [0, 1, 0, 0, 0, 0, 1, 0, 0, 0], 10.0)
	if broken:
		return k.mesh()
	# vai lưỡi và chắn tay
	var square := func(x: float, y: float, z: float) -> PackedVector3Array: return PackedVector3Array([Vector3(-x, y, z), Vector3(x, y, z), Vector3(x, y, -z), Vector3(-x, y, -z)])
	_loft(k, [square.call(w * 0.80, 7.0, th * 1.5), square.call(w * 0.95, 6.55, th * 1.7), square.call(w * 0.62, 6.15, th * 1.35)], [0.9, 0.9, 0.7, 0.7], [0, 0, 0, 0], 10.0)
	var span: float = [1.32, 1.30, 1.42][style]
	var side := func(s: float, x: float, y: float, h: float, z: float) -> PackedVector3Array:
		return PackedVector3Array([Vector3(s * x, y + h, -z * s), Vector3(s * x, y + h, z * s), Vector3(s * x, y - h, z * s), Vector3(s * x, y - h, -z * s)])
	for s: float in [-1.0, 1.0]:           # thanh ngang thẳng dày, hai đầu loe thành vai cuộn
		var arm := []
		var z := th * 1.7
		match style:
			0: for e: Array in [[0.0, 0.0, 0.40, 1.15], [0.45, 0.0, 0.30, 1.0], [0.72, -0.05, 0.24, 0.9], [0.80, -0.12, 0.38, 1.05], [0.95, -0.20, 0.42, 1.05], [1.0, -0.24, 0.30, 0.9], [1.0, -0.24, 0.0, 0.0]]:
				arm.append(side.call(s, span * e[0], 7.05 + e[1], e[2], z * e[3]))
			1: for e: Array in [[0.0, 0.0, 0.46, 1.1], [0.60, 0.0, 0.40, 1.0], [0.62, 0.0, 0.56, 1.15], [0.96, 0.0, 0.56, 1.15], [1.0, 0.0, 0.48, 1.05], [1.0, 0.0, 0.0, 0.0]]:
				arm.append(side.call(s, span * e[0], 7.05 + e[1], e[2], z * e[3]))
			2: for e: Array in [[0.0, 0.04, 0.42, 1.15], [0.30, 0.06, 0.30, 1.0], [0.62, 0.02, 0.24, 0.9], [0.84, -0.14, 0.26, 0.9], [0.98, -0.42, 0.24, 0.85], [0.92, -0.70, 0.14, 0.7], [0.80, -0.84, 0.0, 0.2]]:
				arm.append(side.call(s, span * e[0], 7.05 + e[1], e[2], z * e[3]))
		_loft(k, arm, [1.0, 1.0, 0.6, 0.6], [0, 0, 0, 0], 10.0)
	for s: float in [-1.0, 1.0]:           # khuyên nổi giữa chắn tay
		var boss := []
		for e: Array in [[0.02, 1.0], [0.20, 1.0], [0.24, 0.72], [0.34, 0.72], [0.34, 1.02], [0.44, 0.94], [0.46, 0.0]]:
			var P := PackedVector3Array()
			for i in 8:
				var a := -s * TAU * i / 8.0
				P.append(Vector3(sin(a) * e[0], 7.05 + cos(a) * e[0], s * th * 1.95 * e[1]))
			boss.append(P)
		_loft(k, boss, [0.9, 0.7, 0.7, 0.9, 0.9, 0.7, 0.7, 0.9], [0, 0, 0, 0, 0, 0, 0, 0], 10.0)
	# chuôi quấn dây, núm
	var ring := func(y: float, r: float, m: int, flat := 1.0) -> PackedVector3Array:
		var P := PackedVector3Array()
		for i in m:
			var a := TAU * (i + 0.5) / m
			P.append(Vector3(sin(a) * r, y, cos(a) * r * flat))
		return P
	var grip := []
	for i in 11:
		grip.append(ring.call(9.15 - i * 0.18, 0.235 if i % 2 == 0 else 0.185, 7))
	_loft(k, grip, [0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6], [0, 0, 0, 0, 0, 0, 0], 10.0)
	if style == 1:                         # núm tròn dẹt khắc xoáy
		var disc := []
		for i in 9:
			var u := -1.0 + i / 4.0
			disc.append(ring.call(9.62 - u * 0.56, maxf(sqrt(maxf(1.0 - u * u, 0.0)) * 0.56, 0.02), 8, 0.42))
		_loft(k, disc, [0.9, 0.7, 0.7, 0.9, 0.9, 0.7, 0.7, 0.9], [0, 0, 0, 0, 0, 0, 0, 0], 10.0)
	else:
		_loft(k, [ring.call(10.05, 0.02, 6), ring.call(9.78, 0.30, 6), ring.call(9.42, 0.42, 6), ring.call(9.12, 0.25, 6)], [0.9, 0.9, 0.9, 0.9, 0.9, 0.9], [0, 0, 0, 0, 0, 0], 10.0)
	return k.mesh()


func _swords() -> void:
	var big := [sword(3, 0), sword(8, 1), sword(15, 2)]
	var skin := [_rust, _stone, _steel]
	var put := [[], [], []]
	var iron := TienCanh.Khoi.new()
	var plant := func(kind: int, x: float, z: float, tall: float, yaw: float, lean: Vector2, wide := 1.0) -> Transform3D:
		if Vector2(x, z).distance_to(POOL) < 7.5:      # chừa chỗ ngồi thiền
			return Transform3D()
		var s := tall / 10.0
		var b := Basis(Vector3(1, 0, 0), lean.x) * Basis(Vector3(0, 0, 1), lean.y) * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(s * wide, s, s * wide))
		var at := Transform3D(b, Vector3(x, ar.height(x, z) - 0.15, z))
		put[kind].append(at)
		if tall > 4.0:
			var c := BoxShape3D.new()
			c.size = Vector3(1.3 * s * wide, tall * 0.9, 0.5 * s * wide)
			t._solid(c, Transform3D(b.orthonormalized(), at.origin + b.orthonormalized() * Vector3(0, tall * 0.42, 0)))
		return at
	# hai hàng dọc đường vào, cao thấp xen nhau, nối bằng xích
	for s: float in [-1.0, 1.0]:
		var last := Transform3D()
		for i in 7:
			var x := to - 4.0 - i * 5.6
			var z: float = s * (6.6 + [0.0, 1.8, 0.2, 1.3, 0.0, 1.6, 2.4][i])
			var tall: float = [9.5, 14.5, 8.0, 12.0, 7.0, 16.0, 9.0][i if s > 0.0 else (i + 3) % 7]
			var at: Transform3D = plant.call([0, 1, 0, 2, 0, 1, 2][i if s > 0.0 else (i + 2) % 7], x, z, tall, PI / 2 + s * 0.25 + _g.randf_range(-0.2, 0.2), Vector2(_g.randf_range(-0.05, 0.05), _g.randf_range(-0.05, 0.05)))
			if i > 0:
				chain(iron, last * Vector3(0, 6.7, 0), at * Vector3(0, 6.7, 0), _g.randf_range(1.6, 3.4), 0.30)
			last = at
	# vòng kiếm quanh sân
	for i in 15:
		var a := TAU * i / 15.0 + 0.2
		var r := _g.randf_range(17.0, 23.0)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		if x > C.x and absf(z) < 11.0:
			continue
		plant.call(i % 3, x, z, _g.randf_range(6.0, 15.0), a + _g.randf_range(-0.6, 0.6), Vector2(_g.randf_range(-0.16, 0.16), _g.randf_range(-0.16, 0.16)))
	# rải khắp thung lũng
	for i in 46:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf_range(0.20, 0.95)) * (R - 4.0)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		if (x > C.x and absf(z) < 8.0) or r < YARD + 2.5:
			continue
		plant.call(_g.randi() % 3, x, z, _g.randf_range(3.0, 7.5), _g.randf() * TAU, Vector2(_g.randf_range(-0.30, 0.30), _g.randf_range(-0.30, 0.30)))
	for i in 3:
		var x := t._many(big[i], put[i], true)
		x.material_override = skin[i]
	t._show(iron.mesh(), _rust)
	# hai thanh khổng lồ cắm chéo chữ V sau đàn kiếm
	var giant := sword(27, 0, 22)
	var giant2 := sword(31, 2, 22)
	for s: float in [-1.0, 1.0]:
		var x := C.x - 21.0
		var z := s * 6.0
		var b := Basis(Vector3.RIGHT, s * 0.36) * Basis(Vector3.BACK, 0.10) * Basis(Vector3.UP, PI / 2 + s * 0.20) * Basis.from_scale(Vector3(4.0, 4.4, 4.0))
		var at := Transform3D(b, Vector3(x, ar.height(x, z) - 1.0, z))
		t._show(giant if s > 0.0 else giant2, _steel).transform = at
		var c := BoxShape3D.new()
		c.size = Vector3(5.0, 34.0, 1.6)
		t._solid(c, Transform3D(b.orthonormalized(), at.origin + b.orthonormalized() * Vector3(0, 15.0, 0)))
	# hàng trăm kiếm gãy nhỏ cắm kín mặt đất
	var small := [sword(5, 0, 2), sword(9, 1, 2, true)]
	var lots := [[], []]
	for i in 330:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf_range(0.05, 0.96)) * (R - 2.5)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		if (x > C.x and absf(z) < 4.2 + _g.randf() * 2.0) or r < 7.0 + _g.randf() * 8.0:
			continue
		var s := _g.randf_range(0.10, 0.24)
		lots[i % 2].append(Transform3D(Basis(Vector3.RIGHT, _g.randf_range(-0.4, 0.4)) * Basis(Vector3.BACK, _g.randf_range(-0.4, 0.4)) * Basis(Vector3.UP, _g.randf() * TAU) * Basis.from_scale(Vector3(s * 1.15, s, s * 1.15)), Vector3(x, ar.height(x, z) - 0.05, z)))
	for i in 2:
		for q in 4:                        # chia bốn góc để góc sau lưng khỏi vẽ
			var some := (lots[i] as Array).filter(func(p: Transform3D) -> bool: return int(p.origin.x > C.x) + 2 * int(p.origin.z > C.y) == q)
			var x := t._many(small[i], some)
			x.material_override = [_rust, _steel][i]
			x.visibility_range_end = 85.0


# ---------- đá, núi, sương ----------

func _rocks() -> void:
	var st: Dictionary = ar.veg.stones
	var by := {}
	var add := func(n: String, at: Transform3D) -> void: by.get_or_add(n, []).append(at)
	# vách dựng ôm ba phía thung lũng: ngọn đá kín bốn mặt, nhìn từ ngoài cũng không hở
	var wall := TienCanh.Khoi.new()
	for j in 13:
		var a := PI / 2 + 0.75 + (TAU - 1.5) * j / 12.0
		var back := smoothstep(1.3, 0.2, absf(angle_difference(a, -PI / 2)))      # càng về phía sau càng cao
		var r := edge(a) * lerpf(0.86, 0.93, back)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		var h := _g.randf_range(8.0, 13.0) + 6.0 * back
		var wide := _g.randf_range(4.2, 6.4) + 2.0 * back
		_crag(wall, Vector3(x, top(x, z) - 3.0, z), h, wide, a, j * 31.0)
		if j % 2 == 0:
			_crag(wall, Vector3(x + cos(a) * 5.5 - sin(a) * 2.0, top(x, z) - 3.0, z - sin(a) * 5.5 - cos(a) * 2.0), h * 0.55, 3.6, a, j * 31.0 + 9.0)
	_crag(wall, Vector3(C.x - 39.0, BASE - 4.0, 1.0), 42.0, 8.5, -PI / 2, 700.0)      # núi đá sau hai thanh khổng lồ
	var m := wall.mesh()
	t._show(m, t.cliff, true)
	for h: ConvexPolygonShape3D in _hulls:       # mỗi phiến là một khối đặc, không lọt vào kẽ giữa các phiến được
		t._solid(h)
	_hulls.clear()
	for j in 40:                           # đá vỡ rải hai bên đường và quanh sân
		var a := _g.randf() * TAU
		var r := _g.randf_range(YARD + 2.0, R - 6.0)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		if (x > C.x and absf(z) < 5.5) or Vector2(x, z).distance_to(POOL) < 7.0:
			continue
		var n: String = ["tang_1", "tang_2", "tang_4", "tang_5", "tang_6"][j % 5]
		var s := _g.randf_range(0.5, 1.7)
		var at := Transform3D(Basis(Vector3.UP, _g.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), Vector3(x, ar.height(x, z) + 0.1 * s, z))
		add.call(n, at)
		if s > 0.9:
			var hull := (st[n][0] as Mesh).create_convex_shape() as ConvexPolygonShape3D
			var pts := hull.points
			for v in pts.size():
				pts[v] = at * pts[v]
			hull.points = pts
			t._solid(hull)
	for n: String in by:
		var x := t._many(st[n][0], by[n])
		x.material_override = st[n][1]
		if ar.veg.far.has(n):
			var thin := t._many(ar.veg.far[n][0], by[n])
			thin.material_override = ar.veg.far[n][1]
			_thin.append([x, thin])
	# cây tùng khô và cỏ thưa quanh bờ
	var pine := []
	for j in 16:
		var a := PI / 2 + 0.7 + (TAU - 1.4) * _g.randf()
		var r := edge(a) * _g.randf_range(0.80, 0.95)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		pine.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.7, 1.25)), Vector3(x, top(x, z) - 0.2, z)))
	t._many(ar.veg.pine(23, 6.2), pine)
	t._many(ar.veg.bush(4, true), _tops)
	var tufts := []
	for j in 2600:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf_range(0.08, 1.0)) * edge(a) * 0.98
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		if r < YARD + 0.5 or (x > C.x and absf(z) < 3.6) or ar.noise.get_noise_2d(x * 4.0, z * 4.0) < -0.05:
			continue
		tufts.append(t._tuft(x, top(x, z), z, a, r / edge(a)))
	var keep := [_g.state, t._g.state]     # rải thêm mà không làm xê dịch những thứ dựng sau
	for j in 7600:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf_range(0.08, 1.0)) * edge(a) * 0.98
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		if r < YARD + 1.2 or (x > C.x and absf(z) < 5.0) or ar.noise.get_noise_2d(x * 3.1 + 40.0, z * 3.1) < -0.16 + 0.22 * _g.randf():
			continue
		tufts.append(t._tuft(x, top(x, z), z, a, r / edge(a)))
	t._grass(ar.grass[0].multimesh.mesh, tufts)
	# lau trắng mọc từng vạt ven đường và chân vách
	var reeds := []
	for j in 5200:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf_range(0.10, 0.94)) * edge(a)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		if r < YARD + 2.0 or (x > C.x and absf(z) < 5.6) or Vector2(x, z).distance_to(POOL) < 5.0 or ar.noise.get_noise_2d(x * 2.3 - 70.0, z * 2.3 + 15.0) < 0.17:
			continue
		var s := _g.randf_range(0.75, 1.30)
		reeds.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, top(x, z) - 0.08, z)))
	_g.state = keep[0]
	t._g.state = keep[1]
	t._grass(_reed(), reeds)


## Khóm lau: vài cọng cao ngang ngực, bông trắng rủ theo gió.
func _reed() -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = 12
	var k := TienCanh.Khoi.new()
	for i in 7:
		var a := i * 2.4 + g.randf_range(-0.3, 0.3)
		var h := g.randf_range(1.05, 1.75)
		var way := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-way.z, 0, way.x)
		var foot := way * g.randf_range(0.04, 0.26)
		var at := func(u: float) -> Vector3: return foot + way * (0.10 * u + 0.34 * pow(u, 3.0)) * h * 0.7 + Vector3(0, h * (u - 0.16 * pow(u, 4.0)), 0)
		var tone := g.randf()
		var strip := func(us: Array, ws: Array, uv: float, flat: Vector3) -> void:
			var o := k.v.size()
			for q in us.size():
				for e: float in [-1.0, 1.0]:
					k.v.append(at.call(us[q]) + flat * e * float(ws[q]))
					k.n.append(Vector3.UP)
					k.uv.append(Vector2(uv, 0))
					k.c.append(Color(minf(us[q], 1.0) * 1.15, tone, 1.0))
			for q in us.size() - 1:
				k.ix.append_array([o + q * 2, o + q * 2 + 1, o + q * 2 + 2, o + q * 2 + 1, o + q * 2 + 3, o + q * 2 + 2])
		strip.call([0.0, 0.45, 0.80], [0.007, 0.006, 0.004], 1.5, side)
		for q in 9:                        # bông lau: chùm tua mảnh tỏa dần rồi rủ về một phía
			var o := k.v.size()
			var from: Vector3 = at.call(0.70 + q * 0.030)
			var fan := side * ((q % 3) - 1.0) * 0.55 + way * (0.55 + 0.1 * (q % 2)) + Vector3(0, 1.0 - q * 0.05, 0)
			var len := h * (0.23 - q * 0.010)
			for r in 4:
				var u := r / 3.0
				var mid := from + fan * len * u + (way * 0.35 - Vector3(0, 0.75, 0)) * len * u * u
				for e: float in [-1.0, 1.0]:
					k.v.append(mid + (side if q % 2 == 0 else Vector3(way.x * 0.6, 0.8, way.z * 0.6)) * e * [0.004, 0.013, 0.011, 0.001][r])
					k.n.append(Vector3.UP)
					k.uv.append(Vector2(0.1, 0))
					k.c.append(Color(0.80 + 0.40 * u, tone, 1.0))
			for r in 3:
				k.ix.append_array([o + r * 2, o + r * 2 + 1, o + r * 2 + 2, o + r * 2 + 1, o + r * 2 + 3, o + r * 2 + 2])
		if i % 2 == 0:                     # lá dài gập xuống
			var o := k.v.size()
			var b := side * (1.0 if i % 4 == 0 else -1.0) + way * 0.4
			for q in 4:
				var u := q / 3.0
				for e: float in [-1.0, 1.0]:
					k.v.append(foot + b * u * 0.55 + Vector3(0, h * (0.10 + 0.62 * u - 0.44 * u * u), 0) + way * e * 0.012 * (1.0 - u * 0.9))
					k.n.append(Vector3.UP)
					k.uv.append(Vector2(1.5, 0))
					k.c.append(Color(0.15 + u * 0.6, tone, 1.0))
			for q in 3:
				k.ix.append_array([o + q * 2, o + q * 2 + 1, o + q * 2 + 2, o + q * 2 + 1, o + q * 2 + 3, o + q * 2 + 2])
	var m := k.mesh()
	m.surface_set_material(0, ar.veg.grass_mat)
	return m


## Ốp khối đá nặn quanh thân ngọn đá, phía quay vào thung lũng, để vách có thớ có khe chứ không tròn trơn.
func _face(add: Callable, c: Vector3, h: float, w: float, n: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = int(absf(c.x * 13.0 + c.z * 7.0))
	var way := atan2(C.x - c.x, C.y - c.z)
	var box: Vector3 = (ar.veg.stones["vach_khoi"][0] as Mesh).get_aabb().size
	for i in n:
		var a := way + (i - (n - 1) * 0.5) * 1.05
		var q := Vector3(sin(a), 0, cos(a))
		var rows := maxi(1, roundi(h / (w * 2.6)))
		for r in rows:
			var tall := h / rows * g.randf_range(1.02, 1.14) / box.x      # khối dựng đứng: cạnh dài thành chiều cao
			var s := w * g.randf_range(1.15, 1.4) / box.y
			var up := (r + 0.5) / rows
			var b := TienCanh._facing(q) * Basis(Vector3.RIGHT, g.randf_range(-0.03, 0.10)) * Basis(Vector3.BACK, PI / 2 + (PI if g.randf() < 0.5 else 0.0) + g.randf_range(-0.08, 0.08))
			add.call("vach_khoi", Transform3D(b * Basis.from_scale(Vector3(tall, s, s)), c + q * (w * (1.02 - 0.20 * up) - box.z * s * 0.30) + Vector3(0, h * up * 0.97, 0)))


## Một cụm phiến đá dựng như lưỡi kiếm: nứt dọc thành từng phiến mỏng cao thấp khác nhau, đầu vát chéo.
func _crag(k: TienCanh.Khoi, c: Vector3, h: float, w: float, a: float, sd: float) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = int(sd * 7.0) + 3
	var out := Vector3(sin(a), 0, cos(a))
	var side := Vector3(cos(a), 0, -sin(a))
	var n := 6 if h < 30.0 else 9
	for j in n:
		var t_ := (j + 0.5) / n * 2.0 - 1.0
		var tall := h * (1.12 - 0.50 * absf(t_) ** 1.3) * g.randf_range(0.70, 1.12) if j != n / 2 else h * 1.22
		var at := c + side * (t_ * w * 1.05) + out * g.randf_range(-0.42, 0.42) * w
		_blade(k, at, tall, w * g.randf_range(0.34, 0.50), w * g.randf_range(0.62, 0.95), a + g.randf_range(-0.45, 0.45), out * g.randf_range(-0.10, 0.02) + side * (t_ * 0.07 + g.randf_range(-0.04, 0.04)), sd + j * 17.0, g)
	for j in 3:                             # chân cụm: khối vỡ thấp che chỗ phiến cắm xuống đất
		_blade(k, c - out * w * g.randf_range(0.7, 1.05) + side * w * (j - 1) * 0.85, h * g.randf_range(0.16, 0.34), w * 0.42, w * 0.50, a + g.randf_range(-0.8, 0.8), -out * 0.12, sd + 200.0 + j * 9.0, g)
	# gieo _g đúng số lần cũ, để đá và cây rải sau đó trên cả bản đồ không xê dịch
	_g.randf_range(0.02, 0.12)
	for j in 3:                             # bụi cây bám bậc đá thấp
		_g.randi_range(1, 3)
		_g.randi_range(0, 23)
		_g.randf_range(0.9, 1.6)
		_tops.append(t._put(c - out * w * g.randf_range(0.75, 1.0) + side * w * g.randf_range(-0.8, 0.8) + Vector3(0, h * g.randf_range(0.10, 0.22), 0), g.randf_range(0.8, 1.3)))


## Một phiến: tiết diện dẹt có góc, bậc nứt ngang, đỉnh vát.
func _blade(k: TienCanh.Khoi, c: Vector3, h: float, thin: float, wide: float, a: float, lean: Vector3, sd: float, g: RandomNumberGenerator) -> void:
	const NU := 11
	const NV := 9
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var x := Vector3(cos(a), 0, -sin(a))
	var z := Vector3(sin(a), 0, cos(a))
	var cut := g.randf_range(0.22, 0.42) * (1.0 if g.randf() < 0.5 else -1.0)
	var step1 := g.randf_range(0.42, 0.70)      # vai đá: từ đây lên thu hẹp hẳn
	for r in NV + 1:
		var u := 1.0 - r / float(NV)
		var f := lerpf(1.16, 0.84, u) * (1.0 - 0.20 * smoothstep(step1 - 0.03, step1 + 0.03, u))
		if r == 0:
			f *= 0.05
		elif r == 1:
			u = 0.997
			f *= 0.80
		elif r == 2:
			u = 0.955
			f *= 0.96
		for i in NU + 1:
			var b := TAU * (i % NU) / NU + 0.2
			var q := Vector2(cos(b), sin(b))
			q *= 0.88 / maxf(maxf(absf(q.x), absf(q.y)), 0.74 * (absf(q.x) + absf(q.y)))      # chữ nhật vát góc
			var dir := (x * q.x + z * q.y)
			var s := Vector3(dir.x * wide * 1.6 + sd, h * u * 0.35, dir.z * wide * 1.6 + sd * 0.4)
			var big := t._cell.get_noise_3dv(s)
			var small := t._cell.get_noise_3dv(s * 2.6)
			var col := t._cell.get_noise_3dv(Vector3(q.x * 7.0 + sd, h * u * 0.06, q.y * 7.0))
			var m := 1.0 + 0.15 * big + 0.08 * small + 0.13 * col
			var y := h * u + q.x * wide * f * cut * 4.0 * smoothstep(0.62, 1.0, u)
			P.append(c + lean * h * u + (x * q.x * wide + z * q.y * thin) * f * m + Vector3(0, y, 0))
			K.append(Color(clampf(0.50 + 0.95 * col + 0.45 * small + (0.25 if r < 3 else 0.0), 0.0, 1.0), 1.0, 0.0))
	k.sheet(P, NU, NV, K, Vector2.ONE, false, true)
	var pts := PackedVector3Array()
	for r: int in [1, 4, 7, NV]:
		for i in range(0, NU, 2):
			pts.append(P[r * (NU + 1) + i])
	var hull := ConvexPolygonShape3D.new()
	hull.points = pts
	_hulls.append(hull)


var _tops := []
var _hulls: Array[ConvexPolygonShape3D] = []
var _thin := []
var _tick := 0

func _process(dt: float) -> void:
	_tick += 1
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var p := cam.global_position
	var off := Vector2(p.x, p.z).distance_to(C)
	if _tick % 6 == 0:
		var far: bool = off > R + [0.0, 20.0, 45.0][ar.fine]
		for e: Array in _thin:
			e[0].visible = not far
			e[1].visible = far
	# vào thung lũng thì trời sầm xuống, sương dày lên; ra ngoài lại trong
	var want := smoothstep(R + 16.0, R - 6.0, off) * smoothstep(34.0, 16.0, p.y)
	if absf(want - _near) < 0.002:
		return
	_near = move_toward(_near, want, dt * 0.7)
	ar.mood(_near)


func _bamboo() -> void:
	var spots := [[], [], [], []]
	var trunks := StaticBody3D.new()
	ar.add_child(trunks)
	var put := []
	for i in 400:
		var x := _g.randf_range(-74.0, -35.0)
		var z := _g.randf_range(5.2, 20.0) * (1.0 if _g.randf() < 0.5 else -1.0)
		var p := Vector2(x, z)
		if p.length() > 75.0 or put.size() >= 46 or ar.dong.lane(x, z):
			continue
		var tight := lerpf(2.6, 4.4, clampf((absf(z) - 5.0) / 12.0, 0.0, 1.0))      # sát đường thì dày
		if put.any(func(q: Vector2) -> bool: return q.distance_to(p) < tight):
			continue
		put.append(p)
		var s := _g.randf_range(0.85, 1.2)
		var side := 0 if z < 0.0 else 1
		var out := Basis(Vector3.RIGHT, -0.05 if z > 0.0 else 0.05)          # hơi ngả ra giữa đường thành vòm
		spots[side * 2 + put.size() % 2].append(Transform3D(out * Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, ar.land(x, z) - 0.1, z)))
		var c := CollisionShape3D.new()
		var y := CylinderShape3D.new()
		y.radius = 0.62 * s
		y.height = 4.0
		c.shape = y
		c.position = Vector3(x, ar.land(x, z) + 1.8, z)
		trunks.add_child(c)
	var kinds := [ar.veg.bamboo(51), ar.veg.bamboo(58)]
	for i in 4:
		t._many(kinds[i % 2], spots[i], true)


func _peak() -> void:
	var k := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var tall := 172.0
	for r in 23:
		var u := 1.0 - r / 22.0              # 1 ở đỉnh
		for i in 25:
			var a := TAU * (i % 24) / 24.0
			var q := Vector3(sin(a), 0, cos(a))
			# mặt cắt hình thoi như lưỡi kiếm: rộng theo trục z, mỏng theo trục x
			var dia := 1.0 / (absf(q.z) + absf(q.x) * 2.1)
			var w := 30.0 * (1.0 - pow(u, 5.0)) * lerpf(1.0, 0.72, u)
			w += 16.0 * exp(-pow((u - 0.20) / 0.05, 2.0)) * pow(absf(q.z), 3.0)          # hai vai núi như chắn tay
			w += 14.0 * smoothstep(0.16, 0.0, u)
			var s := Vector3(q.x * 16.0, u * tall * 0.10, q.z * 16.0)
			var big := t._cell.get_noise_3dv(s)
			var gap := clampf((t._gap.get_noise_3dv(s) + 1.0) * 1.6, 0.0, 1.0)
			P.append(PEAK + q * w * dia * (1.0 + 0.13 * big - 0.07 * (1.0 - gap)) + Vector3(0, TienCanh.SEA - 10.0 + tall * u + big * 3.0 * (1.0 - u), 0))
			K.append(Color(clampf(0.46 + 0.45 * gap + 0.1 * big, 0.0, 1.0), 1.0, 0.0))
	k.sheet(P, 24, 22, K, Vector2.ONE, false, true)
	t._show(k.mesh(), t.cliff)
	# phi kiếm cổ quay vòng quanh núi
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = Nhe.lod(sword(5, 0, 2))
	mm.instance_count = 108
	for i in 108:
		var ring := i % 3
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, PEAK + Vector3(0, [78.0, 92.0, 106.0][ring] + _g.randf_range(-3.5, 3.5), 0)))
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(i / 108.0 + _g.randf() * 0.006, [52.0, 43.0, 35.0][ring] + _g.randf_range(-3.0, 3.0), [0.050, -0.066, 0.085][ring], _g.randf_range(0.75, 1.35)))
	var x := MultiMeshInstance3D.new()
	x.multimesh = mm
	x.material_override = t._mat("kiem_vong")
	x.visibility_range_end = 300.0         # đứng tận Huyết Trì hay Cổ Dược Viên thì vòng kiếm đã chìm trong mây
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.custom_aabb = AABB(PEAK + Vector3(-62, 60, -62), Vector3(124, 62, 124))
	add_child(x)


func _haze() -> void:
	var list := []
	for i in 13:                           # sương bò sát đất giữa các hàng kiếm
		var a := TAU * i / 13.0 + _g.randf()
		var r := _g.randf_range(16.0, 36.0)
		var x := C.x + sin(a) * r
		var z := C.y + cos(a) * r
		list.append([Vector3(x, top(x, z) + 1.5, z), Vector2(_g.randf_range(9.0, 14.0), _g.randf_range(1.8, 3.0))])
	_mist = t._mat("suong", {"thick": 0.40, "tint": Color(0.70, 0.76, 0.82), "near": 9.0})
	t.mats.append(_mist)
	t.veils.append(_mist)
	t._quads(list, _mist)
