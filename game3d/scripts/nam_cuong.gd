class_name NamCuong
extends Arena
## Nam Cương – Vạn Yêu Cổ Lâm: rừng cổ thụ cao như núi, rễ như trăn, hồ độc dưới sâu, tượng thần thú đổ nát, Thế Giới Thụ rỗng ruột ở giữa.
## Bản này mới là góc mẫu để duyệt hình; đường đi, bot và bảo vật làm sau.

const DEEP := -22.0                        # mặt hồ độc
const TREE := Vector2(4, -200)             # Thế Giới Thụ
const ISLE := Vector2(-2, -86)             # gò đất cuối cầu rễ
const TREES := [[-31.0, -12.0, 1.0], [-47.0, -62.0, 1.2], [-33.0, -112.0, 1.05], [-80.0, -28.0, 1.3], [-88.0, -98.0, 1.4], [-58.0, -160.0, 1.25],
	[35.0, -26.0, 1.08], [53.0, -80.0, 1.25], [40.0, -132.0, 1.05], [82.0, -44.0, 1.3], [92.0, -118.0, 1.4], [70.0, -170.0, 1.2], [-24.0, 44.0, 1.1], [30.0, 40.0, 1.0]]

var kit: TienCanh                          # hộp đồ nghề dựng khối
var bark: ShaderMaterial
var old: ShaderMaterial                    # gỗ chết của Thế Giới Thụ
var shroom: ShaderMaterial
var _g := RandomNumberGenerator.new()
var _trunks := []                          # vỏ từng cây để gắn nấm: [đỉnh khối, số đỉnh một vòng, số vòng, vị trí]
var _mong := []                            # [cụm, tỉ lệ còn lại khi đồ họa thấp và vừa]


func _ready() -> void:
	rng.seed = 11
	_g.seed = 23
	noise.seed = 5
	noise.frequency = 0.018
	noise.fractal_octaves = 4
	tien = TienCanh.new(self)
	duoc = DuocVien.new(self)
	kit = tien
	_light()
	_effects()
	spells.arena = self
	add_child(spells)
	add_child(tien)
	add_child(duoc)
	veg = CayCo.new(self)
	_sky()
	bark = kit._mat("vo_rung", {"pool": DEEP})
	old = kit._mat("vo_rung", {"pool": DEEP - 4.0, "big": 2.7, "moss": 0.72, "dark": Color(0.125, 0.105, 0.115), "pale": Color(0.47, 0.395, 0.335)})
	shroom = kit._mat("nam_yeu")
	_ground()
	_trees()
	_canopy()
	_far_wood()
	_world_tree()
	_bridge()
	_statues()
	_shrooms()
	_plants()
	_air()
	for n: Node in [self, tien, duoc, spells]:
		n.set_process(false)
		n.set_physics_process(false)


func _sky() -> void:
	var m := env.sky.sky_material as ShaderMaterial
	sun.rotation = Vector3(-0.86, PI + 0.62, 0)     # nắng chếch từ sau Thế Giới Thụ, viền sáng thân cây
	sun.light_color = Color(1.0, 0.90, 0.66)
	sun.light_energy = 2.1
	var d := sun.basis.z
	for k: Array in [["noise", spells._noise], ["sun", d], ["top", Color(0.05, 0.19, 0.24)], ["mid", Color(0.13, 0.36, 0.37)], ["haze", Color(0.20, 0.46, 0.43)], ["warm", Color(0.58, 0.76, 0.52)], ["light", 1.0]]:
		m.set_shader_parameter(k[0], k[1])
	env.ambient_light_color = Color(0.36, 0.54, 0.78)
	env.ambient_light_energy = 0.58
	env.fog_light_color = Color(0.17, 0.40, 0.39)
	env.fog_light_energy = 1.0
	env.fog_density = 0.0058
	env.fog_sky_affect = 0.48
	env.fog_sun_scatter = 0.20
	env.fog_height = DEEP + 3.0
	env.fog_height_density = 0.004
	env.glow_intensity = 0.55
	env.glow_hdr_threshold = 1.0
	env.adjustment_saturation = 1.14


# ---------- đồ nghề ----------

## Đường cong mềm qua các điểm mốc.
static func soft(c: PackedVector3Array, n: int) -> PackedVector3Array:
	var o := PackedVector3Array()
	var last := c.size() - 1
	for i in n + 1:
		var u := i / float(n) * last
		var j := mini(int(u), last - 1)
		o.append(c[j].cubic_interpolate(c[j + 1], c[maxi(j - 1, 0)], c[mini(j + 2, last)], u - j))
	return o


## Rễ, cành: ống sần xoắn thớ, to nhỏ theo bảng bán kính. UV bằng mét, COLOR.r là khe tối.
static func snake(k: TienCanh.Khoi, pts: PackedVector3Array, r0: float, r1: float, seg: int, ribs := 4.0, deep := 0.16, sd := 0.0, power := 1.0) -> void:
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var U := PackedVector2Array()
	var last := pts.size() - 1
	var a := Vector3.ZERO
	var run := 0.0
	var wide := TAU * (r0 + r1) * 0.5
	for i in last + 1:
		var d := (pts[mini(i + 1, last)] - pts[maxi(i - 1, 0)]).normalized()
		if i == 0:
			a = d.cross(Vector3(0.21, 0.1, 0.97)).normalized()
		else:
			a = (a - d * a.dot(d)).normalized()
			run += pts[i].distance_to(pts[i - 1])
		var b := a.cross(d)
		var u := i / float(last)
		var r := lerpf(r0, r1, pow(u, power)) * (1.0 + 0.10 * sin(run * 0.9 / maxf(r0, 0.4) + sd * 5.0))
		for s in seg + 1:
			var w := TAU * (s % seg) / seg
			var rib := pow(0.5 + 0.5 * cos(w * ribs + run * 0.35 / maxf(r0, 0.3) + sd), 1.4)
			P.append(pts[i] + (a * cos(w) + b * sin(w)) * r * (1.0 - deep + 1.6 * deep * rib))
			K.append(Color(0.45 + 0.55 * rib, 0, 0))
			U.append(Vector2(wide * s / seg, run))
	k.sheet(P, seg, last, K, Vector2.ONE, false, true, U)


func bed(x: float, z: float) -> float:
	var y := -28.5 + 15.0 * noise.get_noise_2d(x * 1.3 + 40.0, z * 1.3)
	for t: Array in TREES:
		y += 9.0 * exp(-Vector2(x - t[0], z - t[1]).length_squared() / 190.0)
	y += 9.0 * exp(-Vector2(x, z).distance_squared_to(TREE) / 2600.0)
	var o := Vector2(x, z).distance_to(ISLE) + 5.0 * noise.get_noise_2d(x * 4.0, z * 4.0)
	return lerpf(y, 0.6 + 5.0 * noise.get_noise_2d(x * 2.5, z * 2.5), smoothstep(24.0, 11.0, o))


func road(z: float) -> Vector3:
	return Vector3(3.4 * sin(z * 0.055 + 0.3) + 1.4 * sin(z * 0.13), 0.7 * sin(z * 0.07 + 1.0) + 0.02 * maxf(-z - 40.0, 0.0), z)


func half(z: float) -> float:
	return 3.5 + 0.45 * sin(z * 0.21) + 0.3 * sin(z * 0.53 + 1.0) + 3.0 * smoothstep(-58.0, -76.0, z)


## Mặt cầu rễ.
func deck(x: float, z: float) -> float:
	var c := road(z)
	var u := clampf((x - c.x) / half(z), -1.0, 1.0)
	return c.y + 1.15 * sqrt(maxf(1.0 - u * u, 0.0)) - 1.15 + 0.16 * sin(u * 9.0 + z * 0.16) * (1.0 - u * u) + 0.35 * noise.get_noise_2d(x * 9.0, z * 5.0)


# ---------- đất, hồ ----------

func _ground() -> void:
	var land_ := TienCanh.Khoi.new()
	var pool := TienCanh.Khoi.new()
	var n := 62
	var P := PackedVector3Array()
	for j in n + 1:
		for i in n + 1:
			var x := -165.0 + 330.0 * i / n
			var z := -270.0 + 340.0 * j / n
			P.append(Vector3(x, bed(x, z), z))
	land_.sheet(P, n, n, Color.WHITE, Vector2.ONE, false)
	kit._show(land_.mesh(), kit._mat("dat_rung", {"pool": DEEP}))
	P = PackedVector3Array()
	var K := PackedColorArray()
	for p in range((n + 1) * (n + 1)):
		var x := -165.0 + 330.0 * (p % (n + 1)) / n
		var z := -270.0 + 340.0 * (p / (n + 1)) / n
		P.append(Vector3(x, DEEP, z))
		K.append(Color(clampf((DEEP - bed(x, z)) / 7.0, 0.0, 1.0), 0, 0))
	pool.sheet(P, n, n, K, Vector2.ONE, false)
	kit._show(pool.mesh(), kit._mat("doc_tri"))


# ---------- cổ thụ ----------

## Một cây cổ thụ cao tám chục mét: bạnh rễ, rễ trăn, cành ngang, tán bồng, rễ gió rủ.
func _titan(sd: int, near := true) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var w := TienCanh.Khoi.new()
	var leaf := TienCanh.Khoi.new()
	var H := g.randf_range(80.0, 92.0)
	var R := g.randf_range(4.2, 5.0)
	var ph := g.randf() * TAU
	var twist := g.randf_range(0.018, 0.032) * (1.0 if sd % 2 == 0 else -1.0)
	var axis := func(h: float) -> Vector3: return Vector3(sin(h * 0.045 + ph) * 3.4 - sin(ph) * 3.4, h, cos(h * 0.038 + ph) * 3.0 - cos(ph) * 3.0)
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var U := PackedVector2Array()
	var seg := 48 if near else 24
	var rows := 30 if near else 14
	for j in rows + 1:
		var h := H * pow(1.0 - j / float(rows), 2.0) - (4.0 if j == rows else 0.0)
		var y := maxf(h, 0.0)
		var c: Vector3 = axis.call(h)
		for s in seg + 1:
			var a := TAU * (s % seg) / seg
			var rib := pow(0.5 + 0.5 * cos((a + h * twist) * 6.0 + 0.8 * sin(h * 0.07 + a * 2.0)), 1.25)
			var r := R * (1.0 - 0.42 * h / H) + 2.0 * exp(-y / 10.0) + 4.2 * exp(-y / 3.6)
			r *= 0.72 + (0.50 * exp(-y / 13.0) + 0.30) * rib + 0.05 * cos(a * 17.0 + h * 0.2)
			P.append(c + Vector3(sin(a), 0, cos(a)) * r)
			K.append(Color(0.12 + 0.88 * rib, 0, 0))
			U.append(Vector2(TAU * R * s / seg, h))
	w.sheet(P, seg, rows, K, Vector2.ONE, false, true, U)
	for i in 9:                            # rễ như trăn: bò xuống thân, trườn ra, chui xuống rồi trồi lên
		var a := TAU * (i + g.randf_range(-0.25, 0.25)) / 9.0
		var d := Vector3(sin(a), 0, cos(a))
		var e := Vector3(d.z, 0, -d.x) * g.randf_range(1.6, 3.4) * (1.0 if i % 2 == 0 else -1.0)
		var h0 := g.randf_range(8.0, 19.0)
		var far := g.randf_range(20.0, 30.0)
		var c := PackedVector3Array([axis.call(h0) + d * R * 0.6, axis.call(h0 * 0.55) + d * (R + 1.8) + e * 0.6, d * (R + 5.0) - e * 0.6 + Vector3(0, 3.6, 0), d * (R + far * 0.35) - e * 1.1 + Vector3(0, 1.0 + 3.6 * (i % 3), 0),
			d * (R + far * 0.6) + e * 0.7 + Vector3(0, -0.4, 0), d * (R + far * 0.82) + e * 1.6 + Vector3(0, 0.8 + 1.5 * (i % 2), 0), d * (R + far) - Vector3(0, 6.0, 0)])
		snake(w, soft(c, 26 if near else 12), g.randf_range(1.35, 1.95), 0.55, 9 if near else 6, 3.0, 0.13, i)
	var balls := []
	for i in 8:
		var a := i * 2.39996 + g.randf() * 0.5
		var d := Vector3(sin(a), 0, cos(a))
		var e := Vector3(d.z, 0, -d.x) * g.randf_range(-5.0, 5.0)
		var u := 0.46 + 0.52 * i / 7.0
		var from: Vector3 = axis.call(H * u)
		var long := g.randf_range(17.0, 25.0) * (1.15 - 0.45 * u)
		var tip := from + d * long + Vector3(0, long * g.randf_range(0.25, 0.55), 0)
		var c := soft(PackedVector3Array([from, from + d * long * 0.35 + e * 0.6 + Vector3(0, long * 0.02, 0), from + d * long * 0.7 + e * 0.4 + Vector3(0, long * 0.20, 0), tip]), 8)
		snake(w, c, 3.1 - 1.2 * u, 0.30, 8, 3.0, 0.14, i, 0.55)
		balls.append([tip + Vector3(0, 2.0, 0), g.randf_range(6.0, 8.0)])
		balls.append([c[5] + e.normalized() * 5.0 + Vector3(0, 3.0, 0), g.randf_range(5.0, 6.8)])
		balls.append([c[6] - e.normalized() * 5.5 + Vector3(0, 1.0, 0), g.randf_range(4.6, 6.2)])
		for q in 2:                        # rễ gió
			var at := c[3 + 3 * q]
			var l := g.randf_range(12.0, 30.0)
			w.tube([at, at + Vector3(0.4, -l * 0.5, 0.3), at + Vector3(-0.2, -l, 0.1)], 0.15, 0.05, 4, Color.WHITE)
	var top_: Vector3 = axis.call(H)
	for i in 5:
		balls.append([top_ + Vector3(sin(i * 1.26) * 7.0, 1.5 + (i % 2) * 3.0, cos(i * 1.26) * 7.0), 7.6])
	balls.append([top_ + Vector3(0, 7.0, 0), 8.2])
	var mid := top_ - Vector3(0, 14.0, 0)
	for b: Array in balls:
		duoc._ball(leaf, b[0], b[1], 52, mid, 26.0, 1.5)
	var m: ArrayMesh = veg._join(w, leaf, "yeu")
	m.surface_set_material(0, bark)
	(veg.light[m] as ArrayMesh).surface_set_material(0, bark)
	return m


func _trees() -> void:
	var kinds := [_titan(4), _titan(9), _titan(15), _titan(4, false), _titan(9, false), _titan(15, false)]
	var lists := [[], [], [], [], [], []]
	for i in TREES.size():
		var t: Array = TREES[i]
		var y := bed(t[0], t[1]) - 1.5
		var far := Vector2(t[0], t[1]).length() > 88.0
		var at := Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3.ONE * t[2]), Vector3(t[0], y, t[1]))
		lists[i % 3 + (3 if far else 0)].append(at)
		_trunks.append([(kinds[i % 3 + (3 if far else 0)] as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX], 25 if far else 49, 15 if far else 31, at])
	for i in 6:
		var x := kit._many(kinds[i], lists[i])
		if i < 3:                          # đồ họa thấp: cây gần cũng dùng bản ít khối
			leafy.pop_back()
			leafy.append([x, kinds[i], veg.light[kinds[i + 3]]])


## Trần lá khép kín trên đầu, chừa một khoảng trời quanh Thế Giới Thụ.
func _canopy() -> void:
	var leaf := TienCanh.Khoi.new()
	for i in 6:
		var a := i * 1.05
		duoc._ball(leaf, Vector3(sin(a) * 9.0 * (i % 2 + 0.5), 1.5 * (i % 3), cos(a) * 8.0), 7.5, 34, Vector3(0, -4, 0), 20.0, 1.9)
	var m: ArrayMesh = veg._join(null, leaf, "yeu")
	var list := []
	for i in 78:
		var x := _g.randf_range(-105.0, 105.0)
		var z := _g.randf_range(-190.0, 45.0)
		if absf(x - 3.0) < 15.0 + 0.10 * maxf(-z, 0.0) and z < 8.0:
			continue
		list.append(Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3(1.25, 0.8, 1.25) * _g.randf_range(0.9, 1.35)), Vector3(x, _g.randf_range(44.0, 60.0) - 0.05 * absf(x), z)))
	kit._many(m, list)


## Rừng xa: ba lớp cổ thụ mờ dần trong sương, khép kín chân trời.
func _far_wood() -> void:
	var w := TienCanh.Khoi.new()
	var leaf := TienCanh.Khoi.new()
	for s in 3:
		var x := (s - 1) * 24.0
		var z: float = [4.0, -9.0, 7.0][s]
		var r: float = [4.6, 6.0, 4.0][s]
		var P := PackedVector3Array([Vector3(x * 0.9, 96, z), Vector3(x + 2.0, 60, z), Vector3(x - 1.0, 28, z), Vector3(x, 10, z), Vector3(x, 2, z), Vector3(x, -8, z)])
		var Q := PackedVector3Array()
		var R := [0.6, 0.8, 0.95, 1.25, 2.1, 3.4]
		for j in 6:
			for i in 10:
				var a := TAU * (i % 9) / 9.0
				Q.append(P[j] + Vector3(sin(a), 0, cos(a)) * r * float(R[j]) * (1.0 + 0.22 * cos(a * 3.0 + s)))
		w.sheet(Q, 9, 5, Color(0.7, 0, 0), Vector2(4.0, 14.0), false, true)
		for i in 5:
			var a := i * 2.4 + s
			duoc._ball(leaf, Vector3(x + sin(a) * 13.0, 54.0 + 9.0 * i + 4.0 * s, z + cos(a) * 9.0), 11.0, 15, Vector3(x, 60, z), 30.0, 2.6)
		w.tube([Vector3(x, 40 + 6 * s, z), Vector3(x + 12.0, 44 + 6 * s, z + 3.0), Vector3(x + 22.0, 54 + 6 * s, z)], 1.6, 0.4, 5, Color(0.7, 0, 0))
	var m: ArrayMesh = veg._join(w, leaf, "yeu")
	m.surface_set_material(0, bark)
	(veg.light[m] as ArrayMesh).surface_set_material(0, bark)
	var list := []
	for ring in 3:
		var n: int = [10, 17, 25][ring]
		for i in n:
			var a := TAU * (i + 0.5 * (ring % 2) + _g.randf_range(-0.2, 0.2)) / n
			var r := 125.0 + 42.0 * ring + _g.randf_range(-8.0, 8.0)
			var p := Vector2(sin(a) * r, -92.0 + cos(a) * r * 1.12)
			if p.distance_to(TREE) < 66.0 or (p.y < -200.0 and absf(p.x - TREE.x) < 34.0 + 0.16 * (-200.0 - p.y)):
				continue
			list.append(Transform3D(Basis(Vector3.UP, -a + PI * (i % 2)).scaled(Vector3.ONE * _g.randf_range(0.9, 1.35)), Vector3(p.x, DEEP - 2.0, p.y)))
	kit._many(m, list)


# ---------- Thế Giới Thụ ----------

func _world_tree() -> void:
	var w := TienCanh.Khoi.new()
	var y0 := bed(TREE.x, TREE.y) - 3.0
	var o := Vector3(TREE.x, y0, TREE.y)
	var H := 178.0
	var axis := func(h: float) -> Vector3: return o + Vector3(sin(h * 0.022) * 7.0, h, cos(h * 0.027) * 4.0 - 4.0)
	var door := func(a: float, h: float) -> float: return smoothstep(1.5, 0.85, Vector2(angle_difference(a, 0.0) / 0.62, (h - 43.0) / 27.0).length())
	var girth := func(a: float, h: float) -> Array:
		var y := maxf(h, 0.0)
		var t := a + h * 0.017
		var rib := pow(0.5 + 0.5 * cos(t * 7.0), 1.3)
		var fine := 0.5 + 0.5 * cos(t * 19.0 + 2.0 * sin(h * 0.05))
		var r := 19.5 - 5.5 * smoothstep(0.0, 120.0, h) + 5.0 * smoothstep(118.0, 170.0, h) + 7.0 * exp(-y / 20.0) + 13.0 * exp(-y / 7.0)
		var k: float = 1.0 - 0.75 * float(door.call(a, h))
		return [r * (0.80 + (0.30 * exp(-y / 22.0) + 0.19) * rib * k + 0.05 * fine * k + 0.12 * (1.0 - k)), 0.26 + 0.52 * rib + 0.22 * fine]
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var U := PackedVector2Array()
	var seg := 112
	var rows := 54
	for j in rows + 1:
		var u := 1.0 - j / float(rows)
		for s in seg + 1:
			var a := TAU * (s % seg) / seg
			var crown := 0.80 + 0.20 * pow(absf(sin(a * 2.5 + 0.7) * 0.7 + 0.3 * sin(a * 9.0)), 0.8)      # ngọn gãy lởm chởm
			var h := H * pow(u, 1.25) * lerpf(1.0, crown, smoothstep(0.55, 1.0, u)) - (6.0 if j == rows else 0.0)
			var q: Array = girth.call(a, h)
			P.append(axis.call(h) + Vector3(sin(a), 0, cos(a)) * float(q[0]))
			K.append(Color(q[1], clampf(1.5 - Vector2(angle_difference(a, 0.0) / 0.62, (h - 43.0) / 26.0).length(), 0.0, 1.0), 0))
			U.append(Vector2(120.0 * s / seg, h))
	w.sheet(P, seg, rows, K, Vector2.ONE, false, true, U)
	# vành cửa hang: thân cây cuộn mép
	for ring in 2:
		var c := PackedVector3Array()
		for i in 41:
			var t := TAU * i / 40.0
			var a := sin(t) * (0.60 + 0.06 * ring)
			var h := 43.0 - cos(t) * (25.0 + 2.0 * ring)
			c.append(axis.call(h) + Vector3(sin(a), 0, cos(a)) * (float(girth.call(a, h)[0]) + 0.6 - 0.8 * ring))
		snake(w, c, 2.6, 2.6, 9, 3.0, 0.22, ring * 2.0)
	for i in 13:                           # rễ khổng lồ vắt qua hồ
		var a := TAU * (i + _g.randf_range(-0.2, 0.2)) / 13.0
		var d := Vector3(sin(a), 0, cos(a))
		var e := Vector3(d.z, 0, -d.x) * _g.randf_range(6.0, 12.0) * (1.0 if i % 2 == 0 else -1.0)
		var h0 := _g.randf_range(20.0, 46.0) if absf(angle_difference(a, 0.0)) > 0.8 else 9.0
		var far := _g.randf_range(58.0, 84.0)
		var c := PackedVector3Array([axis.call(h0) + d * 14.0, axis.call(h0 * 0.6) + d * 24.0 + e * 0.4, o + d * 33.0 - e * 0.4 + Vector3(0, 11.0, 0), o + d * (20.0 + far * 0.5) - e + Vector3(0, 9.0 + 5.0 * (i % 3), 0), o + d * (20.0 + far * 0.75) + e * 0.4 + Vector3(0, 4.0, 0), o + d * (20.0 + far) + e - Vector3(0, 10.0, 0)])
		snake(w, soft(c, 20), 5.2, 1.5, 12, 4.0, 0.17, i)
	for i in 11:                           # cành chết vươn như móng vuốt
		var a := i * 2.39996 + 0.5
		var d := Vector3(sin(a), 0, cos(a))
		var e := Vector3(d.z, 0, -d.x) * _g.randf_range(-14.0, 14.0)
		var h0 := 84.0 + 7.6 * i
		var l := _g.randf_range(44.0, 66.0) * (1.0 - 0.03 * i)
		var at: Vector3 = axis.call(h0)
		var c := soft(PackedVector3Array([at + d * 9.0, at + d * l * 0.42 + e * 0.5 + Vector3(0, l * 0.06, 0), at + d * l * 0.76 + e + Vector3(0, l * 0.26, 0), at + d * l + e * 0.4 + Vector3(0, l * 0.62, 0)]), 13)
		snake(w, c, 4.6, 0.35, 10, 3.0, 0.16, i, 0.8)
		for q in 4:
			var from := c[4 + 2 * q]
			var b := (d * 0.55 + Vector3(d.z, 0, -d.x) * (1.0 if q % 2 == 0 else -1.0) + Vector3(0, 0.55, 0)).normalized()
			var l2 := l * (0.42 - 0.06 * q)
			var tw := soft(PackedVector3Array([from, from + b * l2 * 0.5 + Vector3(0, -l2 * 0.06, 0), from + b * l2 + Vector3(0, l2 * 0.35, 0)]), 6)
			snake(w, tw, 1.7 - 0.3 * q, 0.14, 6, 3.0, 0.1, q)
			snake(w, soft(PackedVector3Array([tw[3], tw[3] + (b + d).normalized() * l2 * 0.3, tw[3] + (b + d).normalized() * l2 * 0.5 + Vector3(0, l2 * 0.28, 0)]), 4), 0.7, 0.08, 5, 3.0, 0.1, q)
	kit._show(w.mesh(), old)
	var inner := kit._mat("long_cay", {"ragged": 1.0})
	var k := TienCanh.Khoi.new()
	var hole := func(a0: float, h0: float, wa: float, hh: float) -> void:
		var G := PackedVector3Array()
		var V := PackedVector2Array()
		var seen := k.v.size()
		for j in 17:
			for i in 17:
				var u := i / 8.0 - 1.0
				var v := 1.0 - j / 8.0
				var a := a0 + u * wa
				var h := h0 + v * hh
				G.append(axis.call(h) + Vector3(sin(a), 0, cos(a)) * (float(girth.call(a, h)[0]) + 0.55))
				V.append(Vector2(i / 16.0, j / 16.0))
		k.sheet(G, 16, 16, Color.WHITE, Vector2.ONE, false, false, V)
		for i in k.v.size() - seen:
			k.uv2.append(Vector2.ZERO)
	for e: Array in [[-0.80, 78.0, 0.20, 5.5], [0.52, 88.0, 0.24, 7.0], [-0.20, 101.0, 0.17, 5.0], [0.95, 60.0, 0.16, 5.0], [-1.05, 44.0, 0.17, 6.0], [0.15, 122.0, 0.22, 6.0]]:
		hole.call(e[0], e[1], e[2], e[3])
	kit._show(k.mesh(), inner)
	_hollow(axis)


## Lòng cây rỗng: vách trong ngậm sáng, bảy tầng hang bám vách, cầu rễ bắc ngang, đèn và nấm.
func _hollow(axis: Callable) -> void:
	var wall := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var U := PackedVector2Array()
	for j in 13:
		var h := 76.0 - 64.0 * j / 12.0
		for s in 33:
			var a := 0.45 + (TAU - 0.90) * s / 32.0
			P.append(axis.call(h) + Vector3(sin(a), 0, cos(a)) * (13.4 + 0.8 * sin(a * 9.0 + h * 0.1)) * (0.55 if j == 0 else 1.0))
			K.append(Color(clampf(1.05 - (h - 12.0) / 60.0, 0.0, 1.0) * lerpf(0.35, 1.0, smoothstep(1.3, 0.2, absf(a - PI))) + 0.30 * exp(-pow((h - 42.0) / 9.0, 2.0)) * smoothstep(1.2, 0.0, absf(a - PI)), 0, 0))
			U.append(Vector2(s / 32.0, j / 12.0))
	wall.sheet(P, 32, 12, K, Vector2.ONE, false, false, U)
	wall.quad(axis.call(14.0) + Vector3(-15, 0, -15), axis.call(14.0) + Vector3(15, 0, -15), axis.call(14.0) + Vector3(15, 0, 17), axis.call(14.0) + Vector3(-15, 0, 17), Vector3.UP, Color(0.9, 0, 0), 1.0, 1.0)
	kit._show(wall.mesh(), kit._mat("long_cay"))
	var w := TienCanh.Khoi.new()
	var lamps := TienCanh.Khoi.new()
	var caps := []
	for i in 8:
		var h := 21.0 + 6.4 * i
		var mid: float = PI + [0.95, -1.0, 0.25, -1.25, 1.2, -0.35, 1.0, -0.9][i]
		var span := 0.80 + 0.25 * (i % 3)
		for low in 2:                      # thềm hang: mặt trên và bụng thềm
			P = PackedVector3Array()
			K = PackedColorArray()
			U = PackedVector2Array()
			for j in 4:
				for s in 17:
					var u := s / 8.0 - 1.0
					var a := mid + u * span
					var deep := (5.4 + 1.3 * sin(s * 1.7 + i)) * sqrt(maxf(1.0 - u * u, 0.0)) * j / 3.0
					var y := (0.25 * sin(s * 0.9 + i) if low == 0 else -0.5 - 3.4 * (1.0 - j / 3.0) * (1.0 - u * u) - 0.3 * absf(sin(s * 1.9)))
					P.append(axis.call(h) + Vector3(0, y, 0) + Vector3(sin(a), 0, cos(a)) * (13.6 - deep))
					K.append(Color(0.9 if low == 0 else 0.45, 0, 0))
					U.append(Vector2(s * 0.8, j * 1.8))
			w.sheet(P, 16, 3, K, Vector2.ONE, low == 0, false, U)
		for q in 3:
			var a := mid + (q - 1) * span * 0.55
			var p: Vector3 = axis.call(h) + Vector3(sin(a), 0, cos(a)) * (10.6 - 0.7 * q)
			if q == i % 3:
				caps.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (2.6 + 0.7 * (i % 2))), p))
			else:
				_spark(lamps, p + Vector3(0, 1.7, 0), Color(1.0, 0.66, 0.26) if i % 3 != 1 else Color(0.25, 0.95, 0.85), 2.6)
	for e: Array in [[27.4, 2.2, 33.8, 4.3], [40.2, 1.9, 46.6, 4.4], [53.0, 4.2, 59.4, 2.2]]:      # cầu rễ nối các tầng
		var a: Vector3 = axis.call(e[0]) + Vector3(sin(e[1]), 0, cos(e[1])) * 11.0
		var b: Vector3 = axis.call(e[2]) + Vector3(sin(e[3]), 0, cos(e[3])) * 11.0
		snake(w, soft(PackedVector3Array([a, a.lerp(b, 0.33) + Vector3(0, -1.6, 3.0), a.lerp(b, 0.67) + Vector3(0, -1.4, 3.6), b]), 10), 0.9, 0.7, 7, 3.0, 0.15, e[0])
	kit._show(w.mesh(), kit._mat("vo_rung", {"pool": -200.0, "moss": 0.35, "inner": Vector3(0.40, 0.19, 0.065), "dark": Color(0.07, 0.045, 0.035), "pale": Color(0.36, 0.24, 0.15)}))
	kit._show(lamps.mesh(), kit._mat("den_hang")).extra_cull_margin = 6.0
	var core := TienCanh.Khoi.new()        # lõi Thế Giới Thụ: hạt giống linh quang lơ lửng giữa lòng cây
	_spark(core, axis.call(43.0) + Vector3(0, 0, 3.0), Color(1.0, 0.74, 0.34), 26.0)
	kit._show(core.mesh(), kit._mat("den_hang", {"rays": 1.0})).extra_cull_margin = 30.0
	kit._many(_mushroom(0.0), caps).material_override = shroom


static func _spark(k: TienCanh.Khoi, at: Vector3, c: Color, r: float) -> void:
	var o := k.v.size()
	for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.v.append(at)
		k.n.append(Vector3.UP)
		k.uv.append(e)
		k.uv2.append(Vector2(r, 0))
		k.c.append(c)
	k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])


# ---------- cầu rễ ----------

func _bridge() -> void:
	var w := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var K := PackedColorArray()
	var U := PackedVector2Array()
	var rows := 84
	var seg := 34
	for j in rows + 1:
		var z := 34.0 - 118.0 * j / rows
		var c := road(z)
		var h := half(z)
		for s in seg + 1:
			var a := -TAU * (s % seg) / seg - PI * 0.5
			var rib := 0.5 + 0.5 * cos(a * 5.0 + z * 0.10)
			var x := c.x + cos(a) * h
			var y: float
			if sin(a) >= 0.0:
				y = deck(x, z)
			else:
				y = c.y - 1.15 - (3.3 + 0.7 * rib) * pow(-sin(a), 0.8) + 0.35 * noise.get_noise_2d(x * 9.0, z * 5.0)
				x = c.x + cos(a) * h * (1.0 + 0.12 * rib * sin(-a))
			P.append(Vector3(x, y, z))
			K.append(Color(1.0 if sin(a) >= 0.0 else 0.40 + 0.6 * rib, 0, exp(-pow(cos(a) / 0.42, 2.0)) if sin(a) >= 0.0 else 0.0))
			U.append(Vector2(20.0 * s / seg, -z))
	w.sheet(P, seg, rows, K, Vector2.ONE, true, true, U)
	for i in 6:                            # rễ con quấn quanh như trăn
		var c := PackedVector3Array()
		var ph := TAU * i / 6.0
		var way_ := 1.0 if i % 2 == 0 else -1.0
		for j in 47:
			var z := 33.0 - 114.0 * j / 46.0
			var a := ph + way_ * (z * 0.045 + 0.6 * sin(z * 0.11 + i))
			var m := road(z) - Vector3(0, 1.9, 0)
			var up := sin(a)
			var x := m.x + cos(a) * (half(z) + 0.35)
			c.append(Vector3(x, deck(clampf(x, m.x - half(z) * 0.97, m.x + half(z) * 0.97), z) - 0.12 if up > 0.0 else m.y + up * 3.6, z))
		snake(w, c, [0.62, 0.40, 0.52, 0.34, 0.46, 0.36][i], [0.45, 0.36, 0.42, 0.30, 0.34, 0.32][i], 7, 3.0, 0.13, i)
	for e: Array in [[14.0, 1.0, 21.0], [-6.0, -1.0, 17.0], [-22.0, 1.0, 16.0], [-37.0, -1.0, 24.0], [-54.0, 1.0, 20.0], [26.0, -1.0, 19.0]]:      # rễ buông xuống hồ
		var a := road(e[0]) + Vector3(e[1] * 3.0, -2.2, 0)
		snake(w, soft(PackedVector3Array([a - Vector3(e[1] * 2.0, -0.6, 2.0), a + Vector3(e[1] * 1.6, 0.2, 0), a + Vector3(e[1] * 5.0, -5.0, -1.5), a + Vector3(e[1] * e[2] * 0.5, -12.0, 1.5), a + Vector3(e[1] * e[2] * 0.62, -19.0, -1.0), a + Vector3(e[1] * e[2], -25.0, 2.0)]), 16), 1.25, 0.55, 9, 3.0, 0.15, e[0])
	var m := w.mesh()
	kit._show(m, bark)
	kit._solid(m.create_trimesh_shape())


# ---------- tượng thần thú ----------

func _statues() -> void:
	ThanhLong.warm()
	var S := 15.0
	var m := kit._mat("tuong_co", {"size": S, "pool": DEEP, "eye_glow": Vector3(0.10, 1.10, 0.62), "eye_at": Vector4(0.36, 0.23, -0.46, 0.17)})
	var at := Vector3(27.0, 0.5, -52.0)
	var look := Vector3(-0.62, -0.10, 0.78).normalized()
	var b := Basis.looking_at(look) * Basis(Vector3.BACK, 0.12)
	for i in 2:
		var x := kit._show(_bald(ThanhLong._g[["dau", "ham"][i]]), m)
		x.transform = Transform3D(b.scaled(Vector3.ONE * S), at)
		if i == 1:
			x.transform = x.transform * Transform3D(Basis(Vector3.RIGHT, -0.36), Vector3(0, -0.10, 0.12))
	var w := TienCanh.Khoi.new()           # cổ và khúc thân trồi lên khỏi hồ
	var back := -look
	var neck := soft(PackedVector3Array([at + back * 6.0, at + back * 13.0 + Vector3(0, 2.0, 0), at + back * 20.0 + Vector3(3, -3.0, 0), at + back * 24.0 + Vector3(6, -14.0, 3), at + back * 24.0 + Vector3(9, -30.0, 6)]), 16)
	var coil := soft(PackedVector3Array([Vector3(42, -28, -60), Vector3(35, -15, -52), Vector3(24, -10.5, -42), Vector3(12.5, -16, -33), Vector3(10, -29, -28)]), 18)
	for p: PackedVector3Array in [neck, coil]:
		snake(w, p, 4.3 if p == neck else 3.5, 3.9 if p == neck else 2.4, 16, 8.0, 0.05)
		for i in range(1, p.size() - 1):   # vây lưng
			var d := (p[i + 1] - p[i - 1]).normalized()
			var side := d.cross(Vector3.UP).normalized()
			var up := side.cross(d)
			var r := 4.0 if p == neck else 3.1
			w.tube([p[i] + up * r * 0.85, p[i] + up * (r + 1.5) + d * 0.5, p[i] + up * (r + 2.6) + d * 1.6], 0.75, 0.10, 5, Color.WHITE)
	kit._show(w.mesh(), kit._mat("tuong_co", {"size": 1.0, "pool": DEEP}))
	# mãnh hổ đá nửa chìm
	var ho := BachHo.new(spells._noise, true)
	ho.body.mesh = _bare(BachHo._lean)
	ho.body.material_override = kit._mat("tuong_co", {"size": 10.0, "pool": DEEP, "eye_glow": Vector3(0.9, 0.55, 0.12)})
	ho.mane.visible = false
	ho.shade.visible = false
	ho.body.sorting_offset = 0.0
	var roar := 0.0
	for i in 60:
		if ho._at(i * 0.05)[5] > ho._at(roar)[5]:
			roar = i * 0.05
	ho.pose(roar)
	var eye := ho.eyes[1]
	(ho.body.material_override as ShaderMaterial).set_shader_parameter("eye_at", Vector4(absf(eye.x), eye.y, eye.z, 0.09))
	ho.body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ho.transform = Transform3D((Basis(Vector3.UP, PI + 0.62) * Basis(Vector3.BACK, 0.12)).scaled(Vector3.ONE * 14.5), Vector3(-31.0, -20.0, -47.0))
	add_child(ho)
	ho.set_process(false)


## Hổ chỉ giữ lớp da, bỏ lớp lông phủ ngoài.
static func _bare(m: Mesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var lay: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
	var src: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var ix := PackedInt32Array()
	for i in range(0, src.size(), 3):
		if lay[src[i]].y < 0.01:
			ix.append_array([src[i], src[i + 1], src[i + 2]])
	a[Mesh.ARRAY_INDEX] = ix
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return o


## Bỏ lông bờm của mô hình, chỉ giữ da, sừng, răng: tượng đá đọc rõ khối hơn và nhẹ hơn.
static func _bald(m: Mesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var col: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var src: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(col.size()))
	var ix := PackedInt32Array()
	for i in range(0, src.size(), 3):
		if absf(col[src[i]].a - 0.8) > 0.09:
			ix.append_array([src[i], src[i + 1], src[i + 2]])
	a[Mesh.ARRAY_INDEX] = ix
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return o


# ---------- nấm, hoa cỏ ----------

## Điểm trên vỏ cây thứ i, hướng a, cao h.
func _on_bark(i: int, a: float, h: float) -> Vector3:
	var v: PackedVector3Array = _trunks[i][0]
	var w: int = _trunks[i][1]
	var t: Transform3D = _trunks[i][3]
	var best := 0
	for j in int(_trunks[i][2]):
		if absf((t * v[j * w]).y - h) < absf((t * v[best * w]).y - h):
			best = j
	var mid := Vector3.ZERO
	for s in w - 1:
		mid += t * v[best * w + s] / (w - 1)
	var o := mid
	var top_ := -2.0
	for s in w - 1:
		var p := t * v[best * w + s]
		var k := (p - mid).normalized().dot(Vector3(sin(a), 0, cos(a)))
		if k > top_:
			top_ = k
			o = p
	return Vector3(o.x, h, o.z)


## Cây nấm cao 1 mét, mũ vòm có gờ rủ.
func _mushroom(flat_: float) -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	var h := 1.0 - flat_ * 0.14
	for part: Array in [[[[0.060, h - 0.18, 0, 1.0], [0.066, 0.42, 0, 0.45], [0.13, -0.10, 0, 0.0]], 7], [[[0.0, h, 1, 0.0], [0.20, h - 0.022, 1, 0.30], [0.38, h - 0.095, 1, 0.62], [0.50, h - 0.215, 1, 0.90], [0.515, h - 0.285, 1, 1.0]], 16], [[[0.505, h - 0.28, 0.5, 1.0], [0.06, h - 0.18, 0.5, 0.0]], 16]]:
		var P := PackedVector3Array()
		var K := PackedColorArray()
		var U := PackedVector2Array()
		var seg: int = part[1]
		for q: Array in part[0]:
			for s in seg + 1:
				var a := TAU * s / seg
				P.append(Vector3(sin(a) * q[0] + 0.10 * sin(q[1] * 2.4), float(q[1]) + (0.018 * sin(a * 5.0) if float(q[3]) > 0.85 and float(q[2]) > 0.2 else 0.0), cos(a) * q[0]))
				K.append(Color(q[2], q[3], 0))
				U.append(Vector2(float(s) / seg * 4.0, q[1] * 2.0))
		k.sheet(P, seg, (part[0] as Array).size() - 1, K, Vector2.ONE, false, true, U)
	return k.mesh()


## Nấm quạt mọc ngang thân cây.
func _shelf() -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	for low in 2:
		var P := PackedVector3Array()
		var K := PackedColorArray()
		var U := PackedVector2Array()
		for j in 6:
			var r := sin(j / 5.0 * PI * 0.5)
			for s in 17:
				var a := PI * (s / 16.0) - PI * 0.5
				var q := r * (1.0 + 0.10 * sin(a * 7.0) * r)
				P.append(Vector3(sin(a) * q, (0.34 * pow(maxf(1.0 - r * r, 0.0), 0.62) if low == 0 else -0.02 - 0.09 * (1.0 - r)) + 0.05 * sin(a * 5.0) * r, cos(a) * q))
				K.append(Color(1.0 if low == 0 else 0.5, r, 0))
				U.append(Vector2(s / 4.0, r))
		k.sheet(P, 16, 5, K, Vector2.ONE, low == 1, false, U)
	return k.mesh()


func _shrooms() -> void:
	var lists := [[], []]
	for e: Array in [[7.6, -20.0, 9.0], [-13.0, -30.0, 13.0], [14.0, -8.0, 11.0], [-15.0, 2.0, 12.0], [18.0, -72.0, 12.0], [-17.0, -78.0, 10.0], [-22.0, -26.0, 15.0], [22.0, -14.0, 14.0], [-38.0, -84.0, 15.0], [44.0, -56.0, 14.0], [30.0, -100.0, 13.0], [-24.0, -132.0, 14.0], [10.0, -92.0, 5.0], [-13.0, -90.0, 6.0]]:
		for j in 7:
			var a := j * 2.39996 + float(e[0])
			var s: float = float(e[2]) * [1.0, 0.70, 0.50, 0.36, 0.28, 0.20, 0.14][j] * _g.randf_range(0.85, 1.15)
			var r: float = 0.0 if j == 0 else float(e[2]) * (0.30 + 0.08 * j)
			var x := float(e[0]) + sin(a) * r
			var z := float(e[1]) + cos(a) * r
			var b := Basis(Vector3(cos(a), 0, -sin(a)), 0.07 + 0.02 * j) * Basis(Vector3.UP, _g.randf() * TAU)
			lists[j % 2].append(Transform3D(b.scaled(Vector3(1.0, 1.0, 1.0) * s), Vector3(x, maxf(bed(x, z), DEEP - 1.5) - 0.2, z)))
	for i in 84:                           # nấm nhỏ dọc mép cầu
		var z := _g.randf_range(-74.0, 26.0)
		var s := 1.0 if i % 2 == 0 else -1.0
		var x := road(z).x + s * half(z) * _g.randf_range(0.72, 0.93)
		lists[(i / 2) % 2].append(Transform3D((Basis(Vector3.BACK, -s * 0.35) * Basis(Vector3.UP, _g.randf() * TAU)).scaled(Vector3.ONE * _g.randf_range(0.25, 1.05) * (1.7 if i % 11 == 0 else 1.0)), Vector3(x, deck(x, z) - 0.06, z)))
	for i in 2:
		kit._many(_mushroom(float(i)), lists[i]).material_override = shroom
	var fans := []
	for i in TREES.size():
		var t: Array = TREES[i]
		var a0 := atan2(-float(t[0]), 8.0 - float(t[1]))      # quay về phía cầu
		for j in 12:
			var nest := j / 4
			var a: float = a0 + [-0.75, 0.55, -0.1][nest] + 0.16 * i + (j % 4 - 1.5) * 0.26
			var h: float = bed(t[0], t[1]) + 13.0 + 11.0 * nest + 5.0 * sin(i * 2.1 + nest) + [0.0, 1.5, 3.4, 2.2][j % 4]
			var s: float = [2.0, 3.4, 2.3, 1.2][j % 4] * _g.randf_range(0.8, 1.15)
			fans.append(Transform3D((Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.10)).scaled(Vector3(s, s, s)), _on_bark(i, a, h) - Vector3(sin(a), 0, cos(a)) * 0.35))
	kit._many(_shelf(), fans).material_override = shroom


func _plants() -> void:
	var lists := [[], [], []]
	var tufts := []
	for i in 2600:
		var z := _g.randf_range(-76.0, 32.0)
		var u := (1.0 - pow(_g.randf(), 1.7) * 0.75) * (1.0 if _g.randf() < 0.5 else -1.0)
		var x := road(z).x + u * half(z) * 0.95
		if noise.get_noise_2d(x * 6.0, z * 6.0) < -0.12:
			continue
		var t := Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.6, 1.3)), Vector3(x, deck(x, z) - 0.05, z))
		if i % 5 < 2:
			tufts.append(t)
		else:
			lists[0 if i % 10 < 7 else 1].append(t)
	for i in 5200:                         # gò đất cuối cầu, bờ hồ
		var p := ISLE + Vector2.from_angle(_g.randf() * TAU) * 27.0 * sqrt(_g.randf())
		var y := bed(p.x, p.y)
		if i % 3 == 0:
			p = Vector2(_g.randf_range(-70.0, 70.0), _g.randf_range(-130.0, 20.0))
			y = bed(p.x, p.y)
		if y < DEEP + 1.0:
			continue
		var t := Transform3D(Basis(Vector3.UP, _g.randf() * TAU).scaled(Vector3.ONE * _g.randf_range(0.8, 1.7) * (1.8 if i % 3 == 0 else 1.0)), Vector3(p.x, y - 0.05, p.y))
		if i % 4 < 2:
			tufts.append(t)
		else:
			lists[i % 2 if noise.get_noise_2d(p.x * 3.0, p.y * 3.0) > 0.0 else 0].append(t)
	for i in 2:
		var x := kit._many(duoc._herb(i), lists[i])
		_mong.append([x, [0.5, 0.8, 1.0]])
	var g := kit._many(veg.tuft(), tufts)
	_mong.append([g, [0.35, 0.7, 1.0]])
	var vines := []
	for i in 66:                           # dây leo rủ hai bên cầu
		var z := _g.randf_range(-70.0, 30.0)
		var s := 1.0 if i % 2 == 0 else -1.0
		vines.append(Transform3D((Basis(Vector3.UP, s * PI * 0.5 + _g.randf_range(-0.3, 0.3))).scaled(Vector3(1.6, 1.0, 1.0) * _g.randf_range(0.9, 1.9)), Vector3(road(z).x + s * (half(z) + 0.25), road(z).y - 1.1, z)))
	kit._many(veg.vine(), vines)
	var rocks := []
	for i in 26:
		var a := _g.randf() * TAU
		var p := ISLE + Vector2(sin(a), cos(a)) * _g.randf_range(12.0, 24.0)
		if absf(p.x - ISLE.x) < 5.0:
			continue
		rocks.append(Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3.ONE * _g.randf_range(0.5, 1.7)), Vector3(p.x, bed(p.x, p.y) - 0.4, p.y)))
	var x := kit._many(veg.stones["tang_2"][0], rocks, true)
	x.material_override = veg.stones["tang_1"][1]


# ---------- không khí ----------

func _air() -> void:
	var slope := sun.basis.z
	var rays := TienCanh.Khoi.new()
	for e: Array in [[-10.0, -14.0, 4.0], [9.0, -26.0, 3.0], [-17.0, -46.0, 6.0], [17.0, -58.0, 5.0], [-6.0, -70.0, 4.5], [26.0, -90.0, 7.0], [-30.0, -86.0, 7.0], [6.0, -112.0, 8.0], [-50.0, -40.0, 7.0], [52.0, -34.0, 6.0], [-14.0, -128.0, 9.0], [34.0, -8.0, 4.0]]:
		var foot := Vector3(e[0], DEEP + 3.0, e[1])
		var o := rays.v.size()
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			rays.v.append(foot + slope * 92.0 * (1.0 - q.y))
			rays.n.append(slope)
			rays.uv.append(q)
			rays.uv2.append(Vector2(e[2], 0))
			rays.c.append(Color(fposmod(o * 0.137, 1.0), 0, 0))
		rays.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	kit._show(rays.mesh(), kit._mat("tia_nang", {"tint": Vector3(0.95, 0.94, 0.62), "dim": 0.9})).extra_cull_margin = 12.0
	var violet := []
	var jade := []
	for i in 34:
		var x := _g.randf_range(-70.0, 70.0)
		var z := _g.randf_range(-150.0, 18.0)
		(violet if i % 2 == 0 else jade).append([Vector3(x, DEEP + _g.randf_range(2.0, 9.0), z), Vector2(_g.randf_range(16.0, 30.0), _g.randf_range(3.5, 7.0))])
	for i in 7:                            # mây quấn chân và ngang thân Thế Giới Thụ
		jade.append([Vector3(TREE.x + _g.randf_range(-46.0, 46.0), [-8.0, 2.0, 12.0, 86.0, 104.0, -4.0, 6.0][i], TREE.y + 38.0 + i * 2.0), Vector2(_g.randf_range(34.0, 52.0), _g.randf_range(7.0, 11.0))])
	kit._quads(violet, kit._mat("suong", {"thick": 0.52, "tint": Color(0.46, 0.33, 0.66), "near": 12.0}))
	kit._quads(jade, kit._mat("suong", {"thick": 0.40, "tint": Color(0.40, 0.70, 0.60), "near": 12.0}))
	kit._quads([[Vector3(TREE.x, 8.0, TREE.y + 34.0), Vector2(20.0, 26.0)]], kit._mat("suong", {"thick": 0.34, "tint": Color(1.0, 0.72, 0.36)}))
	var k := TienCanh.Khoi.new()
	for i in 420:
		var z := _g.randf_range(-120.0, 26.0)
		var x := road(z).x + (_g.randf_range(-9.0, 9.0) if i % 3 == 0 else _g.randf_range(-48.0, 48.0))
		var y := road(z).y + (0.6 + 6.0 * pow(_g.randf(), 1.6) if i % 3 == 0 else _g.randf_range(-20.0, 22.0))
		var o := k.v.size()
		var c := Color(_g.randf(), _g.randf(), 0)
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			k.v.append(Vector3(x, y, z))
			k.n.append(Vector3.UP)
			k.uv.append(e)
			k.c.append(c)
		k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	kit._show(k.mesh(), kit._mat("dom_dom", {"one": Vector3(0.45, 1.0, 0.80), "two": Vector3(0.78, 0.50, 1.0), "big": 1.8, "near": 7.0})).extra_cull_margin = 4.0


func height(x: float, z: float) -> float:
	return deck(x, z) if absf(x - road(z).x) < half(z) and z > -70.0 else bed(x, z)


func solid(p: Vector3) -> bool:
	return height(p.x, p.z) > DEEP


func quality(q: int) -> void:
	fine = q
	sun.shadow_enabled = q > 0
	env.glow_enabled = q > 0
	_film(q)
	sun.directional_shadow_max_distance = 60.0 if q == 2 else 30.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q == 2 else DirectionalLight3D.SHADOW_ORTHOGONAL
	var vp := get_viewport()
	vp.scaling_3d_scale = SHARP[q]
	vp.mesh_lod_threshold = [5.0, 2.0, 1.0][q]
	vp.msaa_3d = Viewport.MSAA_4X
	for b: Array in leafy:
		b[0].multimesh.mesh = (b[2] if b.size() > 2 else veg.light[b[1]]) if q == 0 else b[1]
	for t: Array in _mong:
		var mm: MultiMesh = t[0].multimesh
		mm.visible_instance_count = int(mm.instance_count * float(t[1][q]))
