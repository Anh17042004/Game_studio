class_name ThuyLiem
extends Node3D
## Thủy Liêm Động: vách đá đổ thác sau rừng trúc phía tây. Sau màn nước có ánh sáng lạ, bước xuyên qua là vào hang thạch nhũ.
## Trong hang: linh tuyền hồi máu, tinh thể phát sáng, Thủy Vân Báo canh một gốc Ngọc Tủy Linh Chi và một mảnh bí kíp.
## Lòng hang nằm tách hẳn ở xa (như Huyền Thiên Động Phủ), qua màn nước thì được đưa sang.

const POOL := Vector2(-50, -33)            # vũng nước dưới chân thác
const TURN := 0.32                         # hướng thác quay ra
const WIDE := 5.8
const LIP := 12.6                          # miệng thác cao bấy nhiêu
const BACK := -5.6                         # màn nước, tính từ tâm vũng
const C := Vector2(0, 700)                 # lòng hang
const R := 15.5
const HIGH := 13.5
const SPRING := Vector2(-6.2, -1.5)
const SPA := 4.3
const DAIS := Vector2(3.6, -9.4)
const HOLE := Vector2(-3.5, -3.0)          # lỗ thủng trên trần
const GIFT_T := 2.0
const HEAL := 0.045                        # linh tuyền hồi bấy nhiêu phần máu mỗi giây
const TINT := Color(0.42, 0.95, 0.92)
const TITLE := "Thủy Vân Báo"

var ar: Arena
var t: TienCanh
var s: Spells
var base := 0.0
var on := false                            # đang trong trận
var guest: Player
var mate: Bot                             # tu sĩ khác đang ở trong hang
var _stay := 0.0                          # kẻ ấy đã vào bao lâu
var _grab := 0.0
var _next := 45.0                         # giây thứ mấy của trận thì mới có kẻ tìm tới
var beast := YeuThu.new()
var known := false                         # đã phát hiện lối vào
var taken := false
var turn := 0.0
var _hall := Node3D.new()
var _g := RandomNumberGenerator.new()
var _f := Vector3.ZERO
var _side := Vector3.ZERO
var _white: ColorRect
var _fade := 0.0
var _then := Callable()
var _prize: Node3D
var _beam: MeshInstance3D
var _stone: ShaderMaterial
var _lamps: Array[OmniLight3D] = []
var _said := false
var _away := 0.0
var _drip := 0.0
var _wet := false


func _init(a: Arena) -> void:
	ar = a
	_g.seed = 412
	_f = Vector3(sin(TURN), 0, cos(TURN))
	_side = Vector3(_f.z, 0, -_f.x)


func plan() -> void:
	var p := _out(0.0, 9.0)
	base = ar.raw(p.x, p.z) - 0.1


# ---------- địa hình ----------

func _out(x: float, z: float, y := 0.0) -> Vector3:
	return Vector3(POOL.x, y, POOL.y) + _side * x + _f * z


func _loc(x: float, z: float) -> Vector2:
	var d := Vector3(x - POOL.x, 0, z - POOL.y)
	return Vector2(d.dot(_side), d.dot(_f))


## Chỗ của vách đá và vũng nước, cây cối đừng mọc vào.
func zone(x: float, z: float) -> bool:
	var q := _loc(x, z)
	return absf(q.x) < 15.5 and q.y > -21.0 and q.y < 9.0


## Lối mòn từ đường lát đá vào tới thác.
func lane(x: float, z: float) -> bool:
	var q := _loc(x, z)
	return q.y > 5.0 and q.y < 30.0 and absf(q.x) < 3.4


func pond(x: float, z: float) -> float:
	return Vector2(x, z).distance_to(POOL) / _brim(atan2(x - POOL.x, z - POOL.y))


func _brim(a: float) -> float:
	return WIDE * (1.0 + 0.10 * sin(a * 3.0 + 1.0) + 0.05 * sin(a * 7.0))


## San phẳng quanh vũng rồi khoét lòng vũng xuống.
func dig(x: float, z: float, h: float) -> float:
	var d := Vector2(x, z).distance_to(POOL)
	if d > 13.0:
		return h
	h = lerpf(h, base, smoothstep(13.0, 8.0, d))
	return h - 0.85 * smoothstep(1.06, 0.55, pond(x, z))


func surf() -> float:
	return base - 0.14


static func rim(a: float) -> float:
	return R * (1.0 + 0.10 * sin(a * 2.0 + 0.6) + 0.07 * sin(a * 5.0 + 2.0))


func edge(a: float) -> float:
	return rim(a) + ar.noise.get_noise_2d(sin(a) * 160.0, cos(a) * 160.0 + 90.0) * 3.0


func over(x: float, z: float) -> float:
	x -= C.x
	z -= C.y
	var p := Vector2(x, z)
	var h := ar.noise.get_noise_2d(x * 5.0 + 40.0, z * 5.0) * 0.9 + 0.35
	h = lerpf(h, 0.35, smoothstep(9.0, 13.0, z))
	h -= 1.05 * smoothstep(1.10, 0.55, p.distance_to(SPRING) / SPA)
	return lerpf(h, 1.15, smoothstep(4.3, 2.2, p.distance_to(DAIS)))


static func hold(p: Vector2) -> Vector2:
	return C + (p - C).limit_length(rim(atan2(p.x - C.x, p.y - C.y)) - 0.4)


func hall(q: Vector2, up := 0.0) -> Vector3:
	return Vector3(C.x + q.x, over(C.x + q.x, C.y + q.y) + up, C.y + q.y)


## Mặt nước ở đây, -INF nếu trên cạn.
func water(x: float, z: float) -> float:
	if z > 500.0:
		var d := Vector2(x, z).distance_to(C + SPRING) < SPA + 0.6
		return 0.10 if d and over(x, z) < 0.05 else -INF
	return surf() if Vector2(x, z).distance_to(POOL) < WIDE * 1.2 and ar.land(x, z) < surf() - 0.06 else -INF


# ---------- dựng ----------

func build() -> void:
	t = ar.tien
	add_child(_hall)
	_hall.position = Vector3(C.x, 0, C.y)
	_crags()
	_water()
	_dress()
	_room()
	_teeth()
	_glow()
	_hall.visible = false


func _in(m: Mesh, mat: Material) -> MeshInstance3D:
	var x := MeshInstance3D.new()
	x.mesh = m
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_hall.add_child(x)
	return x


## Trồng nhiều bản của một khối trong lòng hang.
func _many(m: Mesh, list: Array, mat: Material = null) -> void:
	if list.is_empty():
		return
	var x := t._many(m, list, false)
	if mat != null:
		x.material_override = mat
	x.reparent(_hall, false)


## Mấy ngọn đá ghép thành vách, chừa khe giữa cho thác đổ.
func _crags() -> void:
	var wall := TienCanh.Khoi.new()
	var kit := {}
	var box: Vector3 = (ar.veg.stones["vach_khoi"][0] as Mesh).get_aabb().size
	for e: Array in [[0.0, -13.6, LIP + 2.4, 6.4, 0.0, 5], [-9.2, -9.6, 11.5, 4.7, 0.35, 4], [9.6, -10.6, 9.6, 4.6, -0.35, 4], [4.8, -17.5, 17.5, 4.6, 0.0, 3]]:
		var c := _out(e[0], e[1], base - 1.6)
		var h: float = e[2] + 1.6
		var w: float = e[3]
		ar.trung._crag(wall, c, h, w, TURN + PI, float(e[0]) * 7.0 + 300.0)
		for i: int in e[5]:                # ốp khối đá nặn quanh mặt trước
			var a: float = TURN + float(e[4]) + (i - (int(e[5]) - 1) * 0.5) * 0.95
			var q := Vector3(sin(a), 0, cos(a))
			var rows := maxi(1, roundi(h / (w * 2.2)))
			for r in rows:
				var tall := h / rows * _g.randf_range(0.98, 1.10) / box.x
				var big := w * _g.randf_range(1.0, 1.25) / box.y
				var up := (r + 0.5) / rows
				var b := TienCanh._facing(q) * Basis(Vector3.RIGHT, _g.randf_range(-0.03, 0.10)) * Basis(Vector3.BACK, PI / 2 + (PI if _g.randf() < 0.5 else 0.0) + _g.randf_range(-0.10, 0.10))
				(kit.get_or_add("vach_khoi", []) as Array).append(Transform3D(b * Basis.from_scale(Vector3(tall, big, big)), c + q * (w * (0.98 - 0.22 * up) - box.z * big * 0.34) + Vector3(0, h * up * 0.95, 0)))
	var m := wall.mesh()
	t._show(m, t.cliff, true)
	t._solid(m.create_trimesh_shape())
	for i in 17:                           # đá tảng quanh vũng, chừa phía trước
		var a := TURN + PI + (i - 8) * 0.29
		var r := _brim(a) + _g.randf_range(0.0, 1.4)
		var n: String = ["tang_1", "tang_2", "tang_4", "tang_5", "tang_6"][i % 5]
		var big := _g.randf_range(0.45, 1.15)
		if absf(i - 8) < 2:
			continue
		var x := POOL.x + sin(a) * r
		var z := POOL.y + cos(a) * r
		(kit.get_or_add(n, []) as Array).append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * big), Vector3(x, ar.land(x, z) - 0.15 * big, z)))
	for e: Array in [[-10.6, -3.6, 4.6, "tang_2"], [-12.4, -6.4, 5.6, "tang_5"], [10.8, -4.6, 4.4, "tang_5"], [12.6, -7.4, 5.2, "tang_1"], [-8.6, -0.8, 2.2, "tang_4"], [8.8, -1.6, 2.4, "tang_6"]]:      # đá lớn hai bên, thấp dần ra trước
		var rock: Mesh = ar.veg.stones[e[3]][0]
		var at := _out(e[0], e[1])
		var big: float = float(e[2]) / rock.get_aabb().size.x
		var tr := Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(big, big * 1.35, big)), Vector3(at.x, ar.land(at.x, at.z) - 0.12 * float(e[2]), at.z))
		(kit.get_or_add(e[3], []) as Array).append(tr)
		t._solid(rock.create_convex_shape(), tr)
	for i in 8:                            # phiến đá lát lối từ rừng trúc vào
		var at := _out(sin(i * 1.7) * 0.8, 7.6 + i * 2.5)
		(kit.get_or_add("tang_5", []) as Array).append(Transform3D(Basis(Vector3.UP, i * 2.1).scaled(Vector3(0.62, 0.16, 0.62)), Vector3(at.x, ar.land(at.x, at.z) - 0.02, at.z)))
	for n: String in kit:
		t._many(ar.veg.stones[n][0], kit[n], true).material_override = ar.veg.stones[n][1]
	# cửa hang: vòm tối, ruột hắt sáng xanh, nhìn thấp thoáng qua màn nước
	var k := TienCanh.Khoi.new()
	var o := _out(0.0, BACK - 0.9, surf() - 0.2)
	for j in 3:
		for i in 19:
			var a := PI * i / 18.0
			var g: float = [0.0, 0.55, 1.0][j]
			k.v.append(o + _side * cos(a) * 2.0 * g + Vector3(0, 0.7 + (sin(a) * 3.9 - 0.7) * g, 0))
			k.n.append(_f)
			k.uv.append(Vector2.ZERO)
			k.c.append([Color(0.34, 1.0, 0.90), Color(0.05, 0.34, 0.36), Color(0.004, 0.018, 0.024)][j])
	for j in 2:
		for i in 18:
			var q := j * 19 + i
			k.ix.append_array([q, q + 1, q + 20, q, q + 20, q + 19])
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.vertex_color_use_as_albedo = true
	dark.cull_mode = BaseMaterial3D.CULL_DISABLED
	t._show(k.mesh(), dark)


func _water() -> void:
	var k := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	for j in 9:
		for i in 49:
			var a := TAU * (i % 48) / 48.0
			var r := WIDE * 1.25 * j / 8.0
			var x := POOL.x + sin(a) * r
			var z := POOL.y + cos(a) * r
			P.append(Vector3(x, surf(), z))
			K.append(Color(clampf((surf() - ar.land(x, z)) / 0.7, 0.0, 1.0), 0, 0))
	k.sheet(P, 48, 8, K, Vector2.ONE, false, true)
	var m := t._mat("linh_tuyen")
	t.mats.append(m)
	t._show(k.mesh(), m)
	var fall := TienCanh.Khoi.new()
	for e: Array in [[0.0, 2.5, 0.0], [-2.9, 0.8, -0.5], [3.2, 0.6, -0.8]]:
		_sheet(fall, e[0], e[1], base + LIP + float(e[2]) * 2.0, BACK + float(e[2]), surf())
	t._show(fall.mesh(), t._fall)
	var mist := []
	for i in 3:
		mist.append([_out((i - 1) * 2.4, BACK + 1.6 + 0.4 * (i % 2), surf() + 1.0), Vector2(3.6, 1.9)])
	t._quads(mist, t._haze).sorting_offset = 3.0


## Một dải nước: vọt ra khỏi miệng đá rồi rơi thẳng.
func _sheet(k: TienCanh.Khoi, x0: float, half: float, top: float, z0: float, foot: float) -> void:
	var P := PackedVector3Array()
	var U := PackedVector2Array()
	for j in 17:
		var v := j / 16.0
		var out := -2.4 + 2.4 * sqrt(minf(v * 5.0, 1.0)) + 0.5 * v
		var y := top - (top - foot) * maxf(v - 0.05, 0.0) / 0.95 + 0.25 * (1.0 - v)
		for i in 9:
			var x := i / 8.0 * 2.0 - 1.0
			P.append(_out(x0 + x * half * (0.82 + 0.22 * v), z0 + out - 0.35 * x * x, y))
			U.append(Vector2(i / 8.0, 1.6 + (top - y)))
			k.uv2.append(Vector2(half * 2.0, v * 0.86))
	k.sheet(P, 8, 16, Color.WHITE, Vector2.ONE, false, false, U)


## Tùng trên đỉnh, dây leo rủ hai bên thác, bụi quanh chân.
func _dress() -> void:
	var pine := []
	for e: Array in [[-7.6, -10.5, 10.6, 0.80], [8.8, -11.5, 8.7, 0.9], [5.0, -16.5, 16.2, 0.75], [-2.8, -15.0, LIP + 1.2, 0.62]]:
		pine.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * float(e[3])), _out(e[0], e[1], base + float(e[2]) - 0.7)))
	t._many(ar.veg.pine(12, 5.6), pine, true)
	var wet: Array[Vector3] = []
	for e: Vector2 in [Vector2(-9.2, 3.4), Vector2(9.6, 1.0), Vector2(-7.4, 9.6)]:
		var p := _out(e.x, e.y)
		wet.append(Vector3(p.x, ar.land(p.x, p.z), p.z))
	t.willows(wet)
	var hang := []
	var b := TienCanh._facing(_f)
	for i in 11:
		var x: float = [-7.4, -6.2, -5.0, -4.2, 4.4, 5.4, 6.6, 7.6, -9.6, 9.6, 10.8][i]
		hang.append(Transform3D(b.scaled(Vector3.ONE * _g.randf_range(1.0, 1.9)), _out(x, -5.4 - absf(x) * 0.10, base + _g.randf_range(5.5, 9.5))))
	t._many(ar.veg.vine(), hang)
	var bush := []
	for i in 16:
		var a := TURN + PI + _g.randf_range(-2.1, 2.1)
		var r := WIDE + _g.randf_range(1.4, 4.0)
		var x := POOL.x + sin(a) * r
		var z := POOL.y + cos(a) * r
		bush.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.55, 1.05)), Vector3(x, ar.land(x, z) - 0.1, z)))
	t._many(ar.veg.bush(4), bush)


# ---------- lòng hang ----------

func _skin(a: float, u: float) -> Vector3:
	var q := Vector3(sin(a), 0, cos(a))
	var r := edge(a) * pow(maxf(cos(u * PI * 0.5), 0.0), 0.62)
	var h := HIGH * sin(u * PI * 0.5) - 1.4 * (1.0 - u)
	var p := q * r + Vector3(0, h, 0)
	p += Vector3(HOLE.x, 0, HOLE.y) * u * u                          # đỉnh vòm lệch về phía linh tuyền
	var g := p * 1.5
	var big := t._cell.get_noise_3dv(g)
	var gap := clampf((t._gap.get_noise_3dv(g) + 1.0) * 1.6, 0.0, 1.0)
	return p - (p - Vector3(0, 4, 0)).normalized() * (big * 1.1 - 0.7 * (1.0 - gap)) * smoothstep(1.0, 0.85, u)


func _room() -> void:
	_stone = t._mat("hang", {"spring": Vector3(C.x + SPRING.x, 0.5, C.y + SPRING.y)})
	var k := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	for j in 23:
		var u := 0.86 * (1.0 - j / 22.0)
		for i in 73:
			var a := TAU * (i % 72) / 72.0
			var p := _skin(a, u)
			P.append(p)
			K.append(Color(clampf(0.45 + 0.5 * t._gap.get_noise_3dv(p * 1.5) + 0.5, 0.15, 1.0), 1.0, 0.0))
	for i in 73:                           # giếng trời ăn lên
		var p := P[i]
		P.insert(i, p + Vector3(0, 7.0, 0) + (p - Vector3(HOLE.x * 0.74, p.y, HOLE.y * 0.74)) * 0.15)
		K.insert(i, Color(1.0, 1.0, 0.0))
	k.sheet(P, 72, 23, K, Vector2.ONE, true, true)
	var m := k.mesh()
	_in(m, _stone)
	_shape(m.create_trimesh_shape())
	k = TienCanh.Khoi.new()
	P = []
	K = []
	var n := 76
	for j in n + 1:
		for i in n + 1:
			var x := lerpf(-R - 4.0, R + 4.0, i / float(n))
			var z := lerpf(-R - 4.0, R + 4.0, j / float(n))
			P.append(Vector3(x, over(C.x + x, C.y + z), z))
			K.append(Color(0.62 + 0.5 * ar.noise.get_noise_2d(x * 9.0, z * 9.0), 1.0, 0.0))
	k.sheet(P, n, n, K, Vector2.ONE, false, false)
	m = k.mesh()
	_in(m, _stone)
	_shape(m.create_trimesh_shape())
	k = TienCanh.Khoi.new()                # linh tuyền
	P = []
	K = []
	for j in 7:
		for i in 41:
			var a := TAU * (i % 40) / 40.0
			var q := SPRING + Vector2(sin(a), cos(a)) * (SPA + 0.8) * j / 6.0
			P.append(Vector3(q.x, 0.10, q.y))
			K.append(Color(clampf((0.10 - over(C.x + q.x, C.y + q.y)) / 0.7, 0.0, 1.0), 0, 0))
	k.sheet(P, 40, 6, K, Vector2.ONE, false, true)
	_in(k.mesh(), t._mat("linh_tuyen", {"dim": 1.25}))
	# khối đá nặn ốp chân vách
	var kit := {}
	for i in 19:
		var a := TAU * i / 19.0 + 0.1
		if absf(angle_difference(a, 0.0)) < 0.30:
			continue
		var name_: String = ["vach_khoi", "tang_1", "tang_5", "vach_khoi", "tang_2"][i % 5]
		var box: Vector3 = (ar.veg.stones[name_][0] as Mesh).get_aabb().size
		var q := Vector3(sin(a), 0, cos(a))
		var r := edge(a) - 0.6
		var b := TienCanh._facing(-q)
		var x: Transform3D
		if name_ == "vach_khoi":
			var big := _g.randf_range(3.6, 5.0) / box.y
			x = Transform3D(b * Basis(Vector3.BACK, PI / 2 + _g.randf_range(-0.12, 0.12)) * Basis.from_scale(Vector3(_g.randf_range(6.0, 8.5) / box.x, big, big)), q * (r + box.z * big * 0.15) + Vector3(0, 2.6, 0))
		else:
			x = Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(2.2, 3.6) / box.x), q * (r - 0.7) + Vector3(0, 0.2, 0))
		(kit.get_or_add(name_, []) as Array).append(x)
	for name_: String in kit:
		_many(ar.veg.stones[name_][0], kit[name_], t._mat("hang", {"spring": Vector3(C.x + SPRING.x, 0.5, C.y + SPRING.y), "lift": 0.8}))
	var loose := t._mat("hang", {"spring": Vector3(C.x + SPRING.x, 0.5, C.y + SPRING.y), "lift": 1.0, "tint": Color(0.92, 1.05, 1.10)})
	var chips := [[], []]                  # đá vụn, nấm sáng trên nền
	for i in 74:
		var a := _g.randf() * TAU
		var q := Vector2(sin(a), cos(a)) * R * sqrt(_g.randf_range(0.10, 0.86))
		if q.distance_to(SPRING) < SPA + 0.2 or q.distance_to(DAIS) < 2.2:
			continue
		var out := q.length() / R
		chips[i % 2].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(1, 0.7, 1) * _g.randf_range(0.10, 0.22) * (0.6 + 1.8 * out * out)), Vector3(q.x, over(C.x + q.x, C.y + q.y) - 0.02, q.y)))
	for i in 21:                           # cuội viền linh tuyền
		var a := TAU * (i + _g.randf_range(-0.3, 0.3)) / 21.0
		var q := SPRING + Vector2(sin(a), cos(a)) * (SPA + _g.randf_range(-0.25, 0.35))
		chips[i % 2].append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(1, 0.75, 1) * _g.randf_range(0.16, 0.40)), Vector3(q.x, over(C.x + q.x, C.y + q.y) - 0.05, q.y)))
	_many(ar.veg.stones["tang_4"][0], chips[0], loose)
	_many(ar.veg.stones["tang_6"][0], chips[1], loose)
	# màn nước nhìn từ trong ra: lối về
	k = TienCanh.Khoi.new()
	P = []
	var U := PackedVector2Array()
	var z0 := edge(0.0) - 1.0
	for j in 9:
		for i in 9:
			P.append(Vector3((i / 4.0 - 1.0) * 2.7, 8.6 - 8.5 * j / 8.0, z0 + 0.3 * absf(i / 4.0 - 1.0)))
			U.append(Vector2(i / 8.0, 1.5 + 8.5 * j / 8.0))
			k.uv2.append(Vector2(5.4, 0.05 + 0.6 * j / 8.0))
	k.sheet(P, 8, 8, Color.WHITE, Vector2.ONE, true, false, U)
	_in(k.mesh(), t._mat("thac", {"body": Color(0.62, 0.90, 0.95), "dim": 1.15}))


func _shape(sh: Shape3D) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = sh
	b.add_child(c)
	_hall.add_child(b)


## Thạch nhũ rủ từ trần, măng đá mọc từ nền, vài cột đã nối liền nhau.
func _teeth() -> void:
	var k := TienCanh.Khoi.new()
	for i in 58:
		var a := _g.randf() * TAU
		var u := _g.randf_range(0.42, 0.80)
		var top := _skin(a, u)
		if Vector2(top.x, top.z).distance_to(HOLE) < 4.2:
			continue
		var long := _g.randf_range(1.0, 3.8) * (1.4 if i % 7 == 0 else 1.0)
		var w := long * _g.randf_range(0.10, 0.16)
		_cone(k, top + Vector3(0, 0.7, 0), top - Vector3(_g.randf_range(-0.2, 0.2), long, 0), w)
	for i in 22:
		var a := _g.randf_range(0.45, TAU - 0.45)
		var q := Vector2(sin(a), cos(a)) * (edge(a) - _g.randf_range(0.8, 3.2))
		if q.distance_to(SPRING) < SPA + 0.4 or q.distance_to(DAIS) < 2.8:
			continue
		var foot := Vector3(q.x, over(C.x + q.x, C.y + q.y) - 0.3, q.y)
		var long := _g.randf_range(0.8, 2.8)
		_cone(k, foot, foot + Vector3(0, long, 0), long * 0.20)
	for e: Array in [[2.25, 1.0], [4.35, 0.85], [5.35, 0.7]]:      # cột đá thắt giữa
		var a: float = e[0]
		var q := Vector2(sin(a), cos(a)) * (edge(a) - 3.4)
		var foot := Vector3(q.x, over(C.x + q.x, C.y + q.y) - 0.4, q.y)
		_cone(k, foot, foot + Vector3(0, 7.2, 0), 1.0 * float(e[1]), 0.34)
		_cone(k, foot + Vector3(0, 13.0, 0), foot + Vector3(0, 5.6, 0), 1.35 * float(e[1]), 0.36)
		var c := CylinderShape3D.new()
		c.radius = 0.75
		c.height = 9.0
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = c
		cs.position = foot + Vector3(0, 4.5, 0)
		body.add_child(cs)
		_hall.add_child(body)
	_in(k.mesh(), t._mat("hang", {"spring": Vector3(C.x + SPRING.x, 0.5, C.y + SPRING.y), "grain": 2.4, "tint": Color(0.84, 0.98, 1.0)}))


## Một nhũ đá: thon dần, có ngấn vòng như sáp chảy.
func _cone(k: TienCanh.Khoi, from: Vector3, to: Vector3, w: float, tip := 0.03) -> void:
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var ph := _g.randf() * TAU
	for j in 11:
		var v := j / 10.0
		var r := lerpf(w, w * tip, pow(v, 0.62)) * (1.0 + 0.10 * sin(v * 23.0 + ph) + 0.06 * sin(v * 51.0))
		for i in 11:
			var a := TAU * (i % 10) / 10.0
			P.append(from.lerp(to, v) + Vector3(sin(a), 0, cos(a)) * r * (1.0 + 0.16 * sin(a * 3.0 + ph)))
			K.append(Color(clampf(0.55 + 0.35 * v + 0.12 * sin(v * 23.0 + ph), 0.0, 1.0), 1.0, 0.0))
	k.sheet(P, 10, 10, K, Vector2.ONE, to.y > from.y, true)


## Tinh thể, nấm sáng, tia nắng rọi qua giếng trời, đom đóm và đèn.
func _glow() -> void:
	var list := []
	var hues := []
	for e: Array in [[1.05, 3.9, 0.0], [2.0, 2.6, 0.9], [2.9, 4.6, 0.0], [3.85, 3.0, 0.8], [4.75, 4.3, 0.1], [5.5, 2.6, 0.9]]:      # mỗi cụm một khối lớn, mấy khối con xúm quanh
		var a: float = e[0]
		var mid := Vector2(sin(a), cos(a)) * (edge(a) - 1.3)
		for i in 5:
			var b := _g.randf() * TAU
			var q := mid + (Vector2(sin(b), cos(b)) * _g.randf_range(0.9, 2.0) if i > 0 else Vector2.ZERO)
			var big: float = float(e[1]) * (1.0 if i == 0 else _g.randf_range(0.18, 0.50))
			var lean := Basis(Vector3(cos(a), 0, -sin(a)), _g.randf_range(-0.45, -0.10)) * Basis(Vector3.FORWARD, _g.randf_range(-0.3, 0.3))
			list.append(Transform3D(lean * Basis(Vector3.UP, b).scaled(Vector3.ONE * big), Vector3(q.x, over(C.x + q.x, C.y + q.y) - 0.12 * big, q.y)))
			hues.append(clampf(float(e[2]) + _g.randf_range(-0.15, 0.15), 0.0, 1.0))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = ar.lt._cluster()
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(_g.randf(), hues[i], 0, 0))
	var x := MultiMeshInstance3D.new()
	x.multimesh = mm
	x.material_override = t._mat("linh_thach")
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hall.add_child(x)
	var rays := TienCanh.Khoi.new()
	for e: Array in [[-4.0, -2.6, 1.5], [-6.0, -1.2, 1.0], [-2.6, -4.0, 0.8], [-5.2, -4.6, 0.6], [-7.4, -2.8, 0.7]]:
		var foot := Vector3(e[0], 0.1, e[1])
		var up := (Vector3(HOLE.x * 0.8, 17.0, HOLE.y * 0.8) - foot).normalized()
		var o := rays.v.size()
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			rays.v.append(foot + up * 17.5 * (1.0 - q.y))
			rays.n.append(up)
			rays.uv.append(q)
			rays.uv2.append(Vector2(e[2], 0))
			rays.c.append(Color(fposmod(o * 0.137, 1.0), 0, 0))
		rays.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	_in(rays.mesh(), t._mat("tia_nang", {"tint": Vector3(0.80, 0.98, 0.92), "dim": 1.6})).extra_cull_margin = 8.0
	var fly := TienCanh.Khoi.new()
	for i in 90:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf()) * 13.0
		var at := Vector3(sin(a) * r, 0.6 + 6.0 * pow(_g.randf(), 1.6), cos(a) * r)
		var o := fly.v.size()
		var c := Color(_g.randf(), _g.randf(), 0)
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			fly.v.append(at)
			fly.n.append(Vector3.UP)
			fly.uv.append(e)
			fly.c.append(c)
		fly.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	_in(fly.mesh(), t._mat("dom_dom")).extra_cull_margin = 4.0
	var mist := []
	for i in 9:                            # sương bò sát nền
		var a := TAU * i / 9.0 + 0.3
		var r := 6.0 + 5.0 * (i % 2)
		mist.append([Vector3(sin(a) * r, 0.9, cos(a) * r), Vector2(_g.randf_range(4.0, 6.0), _g.randf_range(0.7, 1.2))])
	var fog := t._quads(mist, t._mat("suong", {"thick": 0.34, "tint": Color(0.30, 0.62, 0.64), "near": 6.0}))
	fog.reparent(_hall, false)
	var caps := [[], []]                   # nấm sáng mọc cụm chân vách và quanh cột đá
	for i in 11:
		var a := _g.randf_range(0.5, TAU - 0.5)
		var mid := Vector2(sin(a), cos(a)) * (edge(a) - _g.randf_range(2.2, 4.0))
		if mid.distance_to(SPRING) < SPA + 0.8 or mid.distance_to(DAIS) < 2.6:
			continue
		for j in 5:
			var q := mid + Vector2(sin(j * 2.4 + i), cos(j * 2.4 + i)) * 0.42 * sqrt(j)
			caps[(i + j) % 2].append(Transform3D(Basis(Vector3.UP, j * 1.3).scaled(Vector3.ONE * _g.randf_range(0.35, 0.8) * (1.5 if j == 0 else 0.8)), Vector3(q.x, over(C.x + q.x, C.y + q.y), q.y)))
	for i in 2:
		_many(ar.duoc._shroom(float(i)), caps[i], t._mat("nam"))
	var buds := []
	for i in 9:
		var a := _g.randf() * TAU
		var q := SPRING + Vector2(sin(a), cos(a)) * SPA * _g.randf_range(0.2, 0.75)
		buds.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.8, 1.4)), Vector3(q.x, 0.14, q.y)))
	_many(ar.duoc._lotus(), buds, t._mat("sen"))
	for e: Array in [[Vector3(SPRING.x + 1.0, 3.6, SPRING.y), Color(0.42, 0.96, 0.92), 6.0, 22.0], [Vector3(DAIS.x, 4.6, DAIS.y + 2.0), Color(1.0, 0.80, 0.50), 4.0, 13.0], [Vector3(0, 4.0, 11.0), Color(0.62, 0.86, 1.0), 3.4, 14.0]]:
		var l := OmniLight3D.new()
		l.position = e[0]
		l.light_color = e[1]
		l.light_energy = e[2]
		l.omni_range = e[3]
		l.omni_attenuation = 1.1
		l.shadow_enabled = false
		_hall.add_child(l)
		_lamps.append(l)


# ---------- luật chơi ----------

func setup(sp: Spells) -> void:
	s = sp
	beast.leo = true
	add_child(beast)
	beast.setup(sp, hall(Vector2(1.6, -3.6)))
	beast.title = TITLE
	beast.size *= 1.45
	beast.ho.scale *= 1.45
	beast.full = 170.0
	beast.yard = 12.5
	beast.see = 11.0
	beast.k = 0.85
	beast.bite = 0.62
	beast.leave()
	_prize = Node3D.new()
	_hall.add_child(_prize)
	_prize.position = hall(DAIS) - Vector3(C.x, 0, C.y)
	var herb := MeshInstance3D.new()
	herb.mesh = ar.duoc._herb(1)
	herb.scale = Vector3.ONE * 1.5
	herb.position = Vector3(-0.7, 0, 0)
	_prize.add_child(herb)
	var k := TienCanh.Khoi.new()           # cuộn ngọc giản nằm trên bệ đá
	k.cyl(Transform3D(Basis.IDENTITY, Vector3(0.6, 0.3, 0)), 0.62, 0.5, 0.6, 8, TienCanh.WHITE)
	var lie := Basis(Vector3.BACK, PI / 2.0) * Basis.IDENTITY
	k.cyl(Transform3D(lie, Vector3(0.6, 0.74, 0)), 0.13, 0.13, 0.86, 10, Color(0.30, 0.62, 0.46, 0.5))
	for x: float in [0.13, 1.07]:
		k.cyl(Transform3D(lie, Vector3(x, 0.74, 0)), 0.17, 0.17, 0.10, 10, TienCanh.GOLD)
	var scroll := MeshInstance3D.new()
	scroll.mesh = k.mesh()
	scroll.material_override = ar.tien._cung
	_prize.add_child(scroll)
	_beam = MeshInstance3D.new()
	_beam.mesh = sp.dao.g["cot"]
	_beam.material_override = sp.than._mat("cot", {"tint": Color(0.46, 1.0, 0.80) * 0.16, "speed": -0.5, "low": 0.3})
	_beam.scale = Vector3(1.1, 7.0, 1.1)
	_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_prize.add_child(_beam)
	var top := CanvasLayer.new()
	top.layer = 4
	add_child(top)
	_white = ColorRect.new()
	_white.color = Color(0.88, 0.97, 1.0, 0.0)
	_white.set_anchors_preset(Control.PRESET_FULL_RECT)
	_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_white.visible = false
	top.add_child(_white)
	close()


func open() -> void:
	close()
	on = true
	_next = randf_range(170.0, 330.0) if randf() < 0.7 else INF      # người chơi có dư thời gian tới trước; có trận chẳng ai tìm ra


func close() -> void:
	if guest != null:
		_leave(false)
	if mate != null and is_instance_valid(mate):
		mate.den = false
	mate = null
	_next = 45.0
	on = false
	known = false
	taken = false
	turn = 0.0
	_said = false
	_away = 0.0
	_fade = 0.0
	_then = Callable()
	_white.visible = false
	_prize.visible = true
	beast.leave()
	ar.targets.erase(beast)


func mouth(up := 0.0) -> Vector3:
	return _out(0.0, BACK, surf() + up)


func _physics_process(dt: float) -> void:
	if ar.me == null or s == null:
		return
	if _fade > 0.0:
		var was := _fade
		_fade = maxf(_fade - dt, 0.0)
		if was > 0.5 and _fade <= 0.5 and _then.is_valid():
			_then.call()
			_then = Callable()
		_white.visible = _fade > 0.0
		_white.color.a = smoothstep(0.9, 0.55, _fade) * smoothstep(0.0, 0.42, _fade)
	if on and ar.wire == null:
		_share(dt)
	var p := ar.me
	if guest != null:
		_inner(dt)
		return
	if ar.wire != null or ar.tg.guest != null:
		return
	var q := _loc(p.global_position.x, p.global_position.z)
	if p.global_position.distance_to(mouth()) < 13.0 and not _said and q.y > BACK:
		_said = true
		ar.hint.emit("Sau màn thác thấp thoáng ánh sáng lạ")
	if _fade <= 0.0 and absf(q.x) < 2.1 and q.y < BACK + 1.7 and q.y > BACK - 2.4 and p.global_position.y < base + 4.0 and ar.tg._fit(p):
		if on and ar.su.outside(p.global_position):
			return
		_enter(p)


func _enter(p: Player) -> void:
	_fade = 0.9
	_white.visible = true
	ar.sound("nuoc", p.aim(), 1.2)
	_then = func() -> void:
		if not ar.tg._fit(p):
			return
		guest = p
		known = true
		p.settle()
		ar.clear_shots()
		_hall.visible = true
		ar.cave(1.0)
		_place(p, hall(Vector2(0, edge(0.0) - 8.0), 0.15), PI)
		for b in ar.targets:
			if b is Bot and (b as Bot).foe == p:
				(b as Bot).foe = null
		if not taken:
			_guard()
			ar.hint.emit("%s canh giữ linh thảo và mảnh bí kíp trong hang" % TITLE)
		_away = 0.0


## Đánh thức thú canh. Người vào sau thì thú vẫn giữ nguyên vết thương người trước gây ra.
func _guard() -> void:
	if ar.targets.has(beast) or (mate != null and guest != null):
		return
	if beast.home == Vector3.ZERO or not beast.alive():
		beast.sleep()
	ar.targets.append(beast)


func _rest() -> void:
	ar.targets.erase(beast)
	if beast.alive():
		beast.leave()


# ---------- tu sĩ khác vào hang ----------

## Kẻ biết đường ngầm đi về đâu: vòng ra trước thác rồi mới xuyên qua màn nước.
func lure(b: Bot, far: float) -> Vector3:
	if not on or not b.delver or b.den or taken or mate != null or far < 12.0 or ar.su.t < _next or b.hp < b.top * 0.65 or ar.su.room(mouth()) < 12.0:
		return Vector3.INF
	var q := _loc(b.global_position.x, b.global_position.z)
	return mouth() if q.y > BACK and q.y < 11.5 and absf(q.x) < 3.6 else s.ground(_out(0.0, 9.5))


## Trong hang đánh ai: người chơi đứng gần thì lo người trước, còn không thì đánh thú canh.
func prey(b: Bot) -> Node3D:
	var o: Node3D = beast if beast.alive() and not taken else null
	if guest != null and guest.alive() and (o == null or guest.global_position.distance_to(b.global_position) < 10.0):
		o = guest
	return o


## Trong hang đi đâu. INF: cứ đánh đã.
func task(b: Bot) -> Vector3:
	if _stay > 80.0 or b.hp < b.top * 0.25 or ar.su.outside(_out(0.0, 0.0)):
		return hall(Vector2(0, edge(0.0) - 1.0))
	if beast.alive() and not taken:
		return Vector3.INF
	if b.hp < b.top * 0.55:
		return hall(SPRING)
	return hall(DAIS) if not taken else hall(Vector2(0, edge(0.0) - 1.0))


func _share(dt: float) -> void:
	if mate == null:
		if taken or ar.su.t < _next:
			return
		for b: Node3D in ar.targets:
			if b is Bot and (b as Bot).delver and ar.tg._fit(b):
				var q := _loc(b.global_position.x, b.global_position.z)
				if absf(q.x) < 2.6 and q.y < BACK + 2.2 and q.y > BACK - 2.4 and b.global_position.y < base + 4.0 and not ar.su.outside(b.global_position):
					_let(b)
					return
		return
	if not is_instance_valid(mate) or not mate.alive():
		if is_instance_valid(mate):
			mate.den = false
		mate = null
		_next = ar.su.t + 60.0
		if guest == null:
			_rest()
		return
	_stay += dt
	var q := Vector2(mate.global_position.x - C.x, mate.global_position.z - C.y)
	if q.distance_to(SPRING) < SPA:
		mate.hp = minf(mate.hp + mate.top * HEAL * dt, mate.top)
	if (q.y > edge(0.0) - 2.6 and absf(q.x) < 3.0 and _stay > 4.0 and task(mate).distance_to(hall(Vector2(0, edge(0.0) - 1.0))) < 1.0) or _stay > 110.0:
		_see_off()
		return
	if taken or beast.alive():
		return
	_grab = _grab + dt if q.distance_to(DAIS) < 2.6 else 0.0
	if _grab >= GIFT_T:
		_take(mate)


func _let(b: Bot) -> void:
	mate = b
	_stay = 0.0
	_grab = 0.0
	ar.sound("nuoc", b.aim(), 1.2)
	b.settle()
	b.den = true
	_move(b, hall(Vector2(0, edge(0.0) - 6.0), 0.15), PI)
	_guard()
	for o in ar.targets:
		if o is Bot and o != b and (o as Bot).foe == b:
			(o as Bot).foe = null


func _see_off() -> void:
	var b := mate
	mate = null
	_next = ar.su.t + 60.0
	b.den = false
	if guest == null:
		_rest()
	var back := _out(0.0, 7.6)
	if ar.su.outside(back):
		back = ar.su.safe()
	_move(b, s.ground(back) + Vector3(0, 0.15, 0), TURN)
	ar.sound("nuoc", b.aim(), 1.2)


func _move(b: Bot, at: Vector3, yaw: float) -> void:
	b.global_position = at
	b.velocity = Vector3.ZERO
	b.face = yaw
	b.rig.yaw = yaw + PI
	b.foe = null
	b._want = Vector3.INF
	b._free_at = Vector3.INF
	b.reset_physics_interpolation()


func _place(p: Player, at: Vector3, yaw: float) -> void:
	p.global_position = at
	p.velocity = Vector3.ZERO
	p.face = yaw
	p.reset_physics_interpolation()
	p.rig.yaw = yaw + PI
	p.rig.snap()


func _leave(calm := true) -> void:
	var p := guest
	guest = null
	_hall.visible = false
	ar.cave(0.0)
	if mate == null:
		_rest()
	if p == null or not is_instance_valid(p):
		return
	var back := _out(0.0, 7.6)
	if on and ar.su.outside(back):
		back = ar.su.safe()
	_place(p, s.ground(back) + Vector3(0, 0.15, 0), TURN)
	if calm:
		ar.sound("nuoc", p.aim(), 1.2)


func _inner(dt: float) -> void:
	var p := guest
	if not is_instance_valid(p) or not p.alive():
		if not is_instance_valid(p) or not on:
			_leave(false)
		return
	var q := Vector2(p.global_position.x - C.x, p.global_position.z - C.y)
	if _fade <= 0.0 and q.y > edge(0.0) - 2.4 and absf(q.x) < 3.0:
		_fade = 0.9
		_white.visible = true
		_then = _leave
		return
	if on and ar.su.outside(_out(0.0, 0.0)):           # Kiếp Khí tràn tới cửa hang thì không nấp mãi được
		if _away == 0.0:
			ar.hint.emit("Kiếp Khí đã tràn tới cửa hang, động sắp sập")
			ar.sound("giang", p.aim(), 0.8)
		_away += dt
		p.rig.shake(0.05)
		if _away > 12.0 and _fade <= 0.0:
			_fade = 0.9
			_white.visible = true
			_then = _leave
			return
	var wet := q.distance_to(SPRING) < SPA
	if wet and p.hp < p.top:
		p.hp = minf(p.hp + p.top * HEAL * dt, p.top)
		if randf() < dt * 9.0:
			s.bit(4, p.aim() + s._ball(0.8), Vector3(0, randf_range(1, 3), 0), 0.9, 0.24, 0.03, Color(TINT, 1.0), 0.6)
	if wet and not _wet:
		ar.hint.emit("Linh tuyền: đứng trong suối thì vết thương tự lành")
	_wet = wet
	_drip -= dt
	if _drip < 0.0:                        # giọt nước rơi từ nhũ đá
		_drip = randf_range(0.8, 2.6)
		var a := randf() * TAU
		ar.sound("nuoc_vo", hall(Vector2(sin(a), cos(a)) * 9.0, 2.0), randf_range(2.2, 3.0))
	if taken or beast.alive():
		return
	var near := q.distance_to(DAIS) < 2.6
	turn = move_toward(turn, GIFT_T if near else 0.0, dt * (1.0 if near else 2.0))
	if turn >= GIFT_T:
		_take(p)


func _take(p: Player) -> void:
	taken = true
	_prize.visible = false
	var at := hall(DAIS, 1.0)
	ar.sound("ngoc", at, 0.7)
	ar.sound("chuong", at, 1.3)
	for i in 34:
		var a := randf() * TAU
		s.bit(4, at, Vector3(sin(a) * randf_range(1, 4), randf_range(3, 8), cos(a) * randf_range(1, 4)), 1.3, 0.34, 0.03, Color(0.56, 1.0, 0.84, 1.0), 1.0, 4.0)
	p.hp = minf(p.hp + p.top * 0.40, p.top)
	if not on:
		ar.hint.emit("Trong trận, nơi này cho tu vi, 12 linh thạch và Thủy Vân Tâm Pháp")
		_said = false
		return
	ar.tu.gain(p, TuLuyen.NEED[p.realm] * 0.5)
	p.stones += 12
	if not p.arts.has(&"thuy_van"):
		p.arts.append(&"thuy_van")
	ar.shout = {"by": p, "text": "Thủy Vân Tâm Pháp", "tint": TINT, "t": 0.0}
	if p != ar.me:
		ar.hint.emit("%s đã lấy được Thủy Vân Tâm Pháp trong Thủy Liêm Động" % p.title)
		return
	ar.hint.emit("Thủy Vân Tâm Pháp: mọi chiêu hồi nhanh hơn 15% tới hết trận")


func marks() -> Array:
	if guest != null:
		var o := [[hall(Vector2(0, edge(0.0) - 1.6), 3.4), "Màn nước, lối ra", Color(0.62, 0.90, 1.0)]]
		if not taken:
			o.append([hall(DAIS, 3.0), "Ngọc Tủy Linh Chi, bí kíp", TINT])
		return o
	if not known or taken or ar.wire != null or (on and ar.su.outside(mouth())):
		return []
	return [[mouth(5.0), "Thủy Liêm Động", TINT]]
