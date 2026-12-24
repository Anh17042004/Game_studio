class_name PhapB
extends RefCounted
## Mười hai chiêu thường đợt hai: bùa, dây, lụa, phi đao, lôi dực, nguyên thần...

var s: Spells
var a: Dao
var arena: Arena
var m := {}
var g := {}


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	arena = sp.arena
	for k: Array in [["bua", "bua", {}], ["lua", "dai", {"kind": 0.0}], ["day", "dai", {"kind": 1.0}], ["cuong", "cuong", {}], ["that", "lua_that", {"layer": 0.0}], ["that_loi", "lua_that", {"layer": 1.0}],
			["canh", "canh_loi", {}], ["cat", "cat_bay", {}], ["than", "nguyen_anh", {}],
			["trang", "cot", {"tint": Color(0.86, 0.95, 1.0), "speed": 2.6}], ["vang", "cot", {"tint": Color(1.0, 0.74, 0.30), "speed": 0.6}], ["mau", "cot", {"tint": Color(1.0, 0.10, 0.06), "speed": 1.8}],
			["chau", "linh_chau", {"deep": Color(0.02, 0.14, 0.42), "lit": Color(0.55, 0.90, 1.0), "bob": 0.0, "veins": 0.40}],
			["dao_sang", "slash", {"tint": Color(0.86, 0.94, 1.0), "tail": 4.0, "power": 2.4}], ["mau_chem", "slash", {"tint": Color(1.0, 0.16, 0.08), "tail": 4.0, "power": 2.2}]]:
		m[k[0]] = s.than._mat(k[1], k[2])
	m["thep"] = s.than._mat("gai_thep")
	_meshes()


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"dinh_than": _still(by, dir, t)
		&"hoan_vi": _swap(by, dir, t)
		&"phi_sa": _sand(by, dir)
		&"tam_muoi": _breath(by, dir, t)
		&"chi_dia": _steel(by, dir, t)
		&"dinh_hai": _pearls(by, dir, t)
		&"khon_tien": _rope(by, dir, t)
		&"hon_lang": _silk(by, dir, t)
		&"tram_tien": _gourd(by, dir, t)
		&"loi_duc": _wings(by, dir, t)
		&"nhien_huyet": _blood(by)
		&"nguyen_than": _spirit(by, dir, t)


# ---------- đồ nghề ----------

func _meshes() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.80, 1.68)
	g["bua"] = q
	# họng lửa dài 1 mét dọc -Z, loe dần
	var st := a._st()
	const N := 28
	for r in 11:
		var v := r / 10.0
		for i in N + 1:
			var x := TAU * i / N
			var w := 0.035 + 0.20 * pow(v, 0.85)
			st.set_uv(Vector2(float(i) / N, v))
			st.set_normal(Vector3(cos(x), sin(x), 0.2).normalized())
			st.add_vertex(Vector3(cos(x) * w, sin(x) * w, -v))
	for r in 10:
		for i in N:
			var o := r * (N + 1) + i
			for j: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(j)
	g["hong"] = st.commit()
	# lưỡi thép mọc từ đất: thân bốn cạnh, mũi nhọn, hơi cong
	st = a._st()
	var ring := [[0.0, 0.20], [0.35, 0.185], [0.72, 0.12], [1.0, 0.0]]
	st.set_smooth_group(-1)
	for k in 4:
		for r in 3:
			var c0 := Vector3([1, 0, -1, 0][k], 0, [0, 1, 0, -1][k] * 0.42)
			var c1 := Vector3([0, -1, 0, 1][k], 0, [1, 0, -1, 0][k] * 0.42)
			var y0: float = ring[r][0]
			var y1: float = ring[r + 1][0]
			var bend := func(y: float) -> Vector3: return Vector3(0, y, -0.16 * y * y)
			var p := [bend.call(y0) + c0 * ring[r][1], bend.call(y0) + c1 * ring[r][1], bend.call(y1) + c1 * ring[r + 1][1], bend.call(y1) + c0 * ring[r + 1][1]]
			for j: int in [0, 2, 1, 0, 3, 2]:
				st.set_uv(Vector2(j % 2, y0 if j < 2 else y1))
				st.add_vertex(p[j])
	st.generate_normals()
	st.generate_tangents()
	g["gai"] = st.commit()
	g["canh"] = _wing()
	var o := SphereMesh.new()
	o.radius = 0.30
	o.height = 0.60
	o.radial_segments = 20
	o.rings = 10
	g["hat"] = o


## Một cánh phải: mười một lông dài xòe quạt, một hàng lông phủ ngắn. Gốc cánh ở gốc tọa độ, xòe sang +X, lưng cánh quay ra +Z.
func _wing() -> ArrayMesh:
	var st := a._st()
	var base := 0
	for row in 2:
		var n := 11 if row == 0 else 8
		for i in n:
			var k := float(i) / (n - 1)
			var out := Vector3(0.10 + 1.55 * k, 0.55 * sin(k * 2.0) + 0.10, 0.10 * k)      # vai cánh
			var ang := lerpf(-1.35, 0.42, pow(k, 1.15))                                     # lông trong rủ xuống, lông ngoài chĩa lên
			var long := (1.15 + 1.25 * sin(PI * (0.18 + 0.62 * k))) * (1.0 if row == 0 else 0.52)
			var way := Vector3(cos(ang), sin(ang), 0.10)
			var side := Vector3(-sin(ang), cos(ang), 0.0)
			var w := (0.17 if row == 0 else 0.15)
			for r in 7:
				var v := r / 6.0
				var c := out + way * long * v + Vector3(0, -0.16 * v * v, 0.22 * v * v - 0.02 * row)
				for e: float in [0.0, 1.0]:
					st.set_color(Color(k, float(row), 0))
					st.set_uv(Vector2(e, v))
					st.set_normal(Vector3(0, 0, 1))
					st.add_vertex(c + side * (e * 2.0 - 1.0) * w * (1.0 - 0.35 * v))
			for r in 6:
				var o := base + r * 2
				for j: int in [o, o + 2, o + 3, o, o + 3, o + 1]:
					st.add_index(j)
			base += 14
	return st.commit()


func _strip(mat: Material) -> MeshInstance3D:
	var n := s._node(ImmediateMesh.new(), mat, Vector3.ZERO)
	n.custom_aabb = AABB(Vector3.ONE * -400.0, Vector3.ONE * 800.0)
	return n


## Vẽ lại dải: các điểm giữa, nửa bề rộng từng điểm; up trống thì dải luôn quay mặt về máy quay.
func _band(n: MeshInstance3D, pts: PackedVector3Array, wide: PackedFloat32Array, up := PackedVector3Array()) -> void:
	var im: ImmediateMesh = n.mesh
	im.clear_surfaces()
	if pts.size() < 2:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var eye := a._eye_at()
	var run := 0.0
	for i in pts.size():
		var d := pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
		d = d.normalized() if d.length() > 0.0001 else Vector3.FORWARD
		var side := (d.cross(eye - pts[i]) if up.is_empty() else up[i] - d * up[i].dot(d)).normalized()
		if i > 0:
			run += pts[i].distance_to(pts[i - 1])
		for e: float in [-1.0, 1.0]:
			im.surface_set_uv(Vector2(run, e * 0.5 + 0.5))
			im.surface_set_normal(side.cross(d).normalized())
			im.surface_add_vertex(pts[i] + side * wide[i] * e)
	im.surface_end()


## Bay lượn theo địch: hướng mới sau dt giây.
func _turn(way: Vector3, pos: Vector3, to: Variant, rate: float, dt: float) -> Vector3:
	if is_instance_valid(to) and to.alive():
		return way.slerp(((to as Node3D).aim() - pos).normalized(), 1.0 - exp(-rate * dt)).normalized()
	return way


func _sparks(at: Vector3, n: int, v: float, c: Color, size := 0.22) -> void:
	for i in n:
		s.bit(4, at, s._ball(1.0).normalized() * randf_range(v * 0.3, v), randf_range(0.35, 0.7), size, 0.02, c, 1.6)


# ---------- Định Thân Thuật ----------

func _still(by: Player, dir0: Vector3, t: Node3D) -> void:
	const SPEED := 21.0
	const LIFE := 1.15
	const HOLD := 1.1
	var from := by.hero.hand() + dir0 * 0.5
	arena.sound("chuong", from, 2.2)
	arena.sound("dash", from, 1.6)
	var charm := s._node(g["bua"], m["bua"], from)
	var word := Label3D.new()
	word.text = "Định"
	word.font = Hud.BRUSH
	word.font_size = 120
	word.pixel_size = 0.0031
	word.outline_size = 0
	word.modulate = Color(0.66, 0.03, 0.01)
	word.position = Vector3(0, 0.02, 0.02)
	word.render_priority = 2
	charm.add_child(word)
	var trail := _strip(m["day"])
	var line := PackedVector3Array()
	var e0 := {"p": from, "dir": dir0}
	s._add(by, [charm, trail], LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if e.has("on"):
			# dính trước trán, ba vòng kim quang khóa quanh người
			var d: Variant = e["on"]
			if not is_instance_valid(d) or not d.alive():
				e["t"] = LIFE + HOLD
				return
			var k: float = now - e["at"]
			var out := 1.0 - smoothstep(HOLD - 0.15, HOLD + 0.2, k)
			var pos: Vector3 = d.aim() + Vector3(0, 0.35, 0) + (a._eye_at() - d.aim()).normalized() * 0.75
			charm.transform = Transform3D(a._to_eye(pos).scaled(Vector3.ONE * lerpf(2.3, 1.5, smoothstep(0.0, 0.16, k))), pos)
			charm.set_instance_shader_parameter("hot", 0.35 + exp(-k * 5.0) * 1.2)
			charm.set_instance_shader_parameter("fade", out)
			word.modulate.a = out
			return
		var was: Vector3 = e0["p"]
		e0["dir"] = _turn(e0["dir"], was, t, 2.2, dt)
		var pos: Vector3 = was + e0["dir"] * SPEED * dt
		e0["p"] = pos
		line.append(pos)
		if line.size() > 14:
			line.remove_at(0)
		var wide := PackedFloat32Array()
		for i in line.size():
			wide.append(0.07 * i / 14.0)
		_band(trail, line, wide)
		charm.transform = Transform3D(a._to_eye(pos).scaled(Vector3.ONE * smoothstep(0.0, 0.12, now)), pos)
		charm.set_instance_shader_parameter("hot", 0.25)
		s.bit(4, pos + s._ball(0.3), -e0["dir"] * 2.0, 0.5, 0.18, 0.02, Color(1.0, 0.78, 0.34, 1.0), 1.0)
		s._danger(e, pos, e0["dir"], SPEED, 1.0)
		if not s._wall(was, pos).is_empty():
			e["t"] = LIFE
			_sparks(pos, 10, 5.0, Color(1.0, 0.74, 0.32, 1.0))
			return
		if now > LIFE - 0.12:
			charm.set_instance_shader_parameter("fade", (LIFE - now) / 0.12)
			word.modulate.a = (LIFE - now) / 0.12
		for d in s._others(by):
			if Geometry3D.get_closest_point_to_segment(d.aim(), was, pos).distance_to(d.aim()) < 1.0 and not e.has("on") and s._strike(d, by, &"dinh_than", 26.0, e0["dir"], true):
				e["on"] = d
				e["at"] = now
				e["life"] = now + HOLD + 0.25
				e.erase("danger")
				trail.visible = false
				_bind_rings(d, HOLD)
				arena.sound("chuong", pos, 1.3)
				arena._ring(d.aim(), Vector3.UP, 4.0, 0.35, true)
				_sparks(pos, 18, 7.0, Color(1.0, 0.78, 0.34, 1.0))
				if d.has_method("freeze"):
					d.freeze(HOLD))


func _bind_rings(d: Node3D, life: float) -> void:
	var rings: Array = []
	for i in 3:
		rings.append(s._node(a.g["cot"], m["vang"], d.global_position))
	s._add(null, rings, life + 0.2, func(e: Dictionary, _dt: float) -> void:
		if not is_instance_valid(d):
			e["t"] = life + 1.0
			return
		var k: float = e["t"]
		var out := smoothstep(0.0, 0.10, k) * (1.0 - smoothstep(life - 0.1, life + 0.2, k))
		for i in 3:
			var n: MeshInstance3D = rings[i]
			var r := lerpf(2.4, 0.78 + 0.08 * i, smoothstep(0.0, 0.18, k))
			var tilt := Basis(Vector3(cos(i * 2.1 + k), 0, sin(i * 2.1 + k)), 0.30)
			n.transform = Transform3D(tilt * Basis.from_scale(Vector3(r, 0.34, r)), d.global_position + Vector3(0, 0.35 + 0.55 * i, 0))
			n.set_instance_shader_parameter("fade", out * 2.6))


# ---------- Di Hình Hoán Vị ----------

func _swap(by: Player, dir: Vector3, t: Node3D) -> void:
	const FAR := 22.0
	const GO := 0.24
	const R := 2.8
	var home := by.global_position
	var flat := s.ults._flat(dir)
	var ok := t is Player and t.global_position.distance_to(home) < FAR and not (t as Player).giant() and (t as Player).kiep.is_empty() and not (t as Player).clash
	var there: Vector3 = t.global_position if ok else Vector3.ZERO
	if not ok:
		var far := 11.0
		if t != null and t.global_position.distance_to(home) < FAR:
			flat = s.ults._flat(t.global_position - home)
			far = maxf(Vector2(t.global_position.x - home.x, t.global_position.z - home.z).length() - 1.8, 0.0)
		there = home + flat * far
		var w := s._wall(home + Vector3(0, 1.2, 0), there + Vector3(0, 1.2, 0))
		if not w.is_empty():
			there = (w["position"] as Vector3) - flat * 0.9
		there = s.ground(there)
	arena.sound("ma", home, 1.4)
	arena.sound("kiem_tran", there, 1.6)
	var qs := QuadMesh.new()
	qs.size = Vector2.ONE
	var warps: Array = []
	var pools: Array = []
	for p: Vector3 in [home, there]:
		var n := s._node(qs, s.than.m["gon"], p + Vector3(0, 1.1, 0))
		n.scale = Vector3.ONE * 6.0
		n.set_instance_shader_parameter("inward", 1.0)
		warps.append(n)
		pools.append(s._node(a.g["cot"], m["trang"], p))
	var e0 := {"home": home, "there": there}
	# ai cũng đang bước đi, nên chỗ đổi lấy đúng lúc đổi
	s._add(by, warps + pools, 0.95, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		for i in 2:
			var n: MeshInstance3D = warps[i]
			n.set_instance_shader_parameter("age", clampf(now / GO if now < GO else (now - GO) / 0.5, 0.0, 1.0))
			n.set_instance_shader_parameter("inward", 1.0 if now < GO else 0.0)
			var c: MeshInstance3D = pools[i]
			c.scale = Vector3(1.1, 5.0 + 6.0 * now, 1.1) * Vector3(lerpf(0.4, 1.0, smoothstep(0.0, GO, now)), 1, lerpf(0.4, 1.0, smoothstep(0.0, GO, now)))
			c.set_instance_shader_parameter("fade", 0.45 * smoothstep(0.0, GO, now) * (1.0 - smoothstep(GO + 0.05, GO + 0.45, now)))
		if now < GO:
			var x := now * 26.0
			for i in 2:
				var p: Vector3 = [e0["home"], e0["there"]][i]
				s.bit(4, p + Vector3(sin(x) * 1.5, 0.3 + now * 7.0, cos(x) * 1.5), Vector3(0, 1.5, 0), 0.5, 0.28, 0.03, Color(0.66, 0.55, 1.0, 1.0) if i else Color(0.45, 0.88, 1.0, 1.0), 1.0)
			s._danger(e, home, Vector3.UP, 0.0, R)
			return
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		if by.dead:
			return
		var live: bool = ok and is_instance_valid(t) and t.alive() and not (t as Player).giant() and (t as Player).kiep.is_empty() and not (t as Player).clash and not by.clash
		if not by is Khach:
			e0["home"] = by.global_position
		if live:
			e0["there"] = t.global_position
		elif ok:
			e0["there"] = s.ground(there)
		var p0: Vector3 = e0["home"]
		var p1: Vector3 = e0["there"]
		if not by is Khach and not by.clash:
			_put(by, p1)
		if live and not t is Khach:
			_put(t as Player, p0)
			(t as Player).slow(1.6)
		if not by is Khach:
			var look := p0 - p1
			by.face = atan2(look.x, look.z)
		_streaks(p0, p1)
		# chỗ cũ của mình, nay là chỗ địch, nổ tung
		arena.sound("strike", p0, 1.2)
		arena.sound("no", p0, 1.5)
		arena._quake(p0, 0.45)
		arena._ring(p0 + Vector3(0, 0.4, 0), Vector3.UP, R * 3.0, 0.35, true)
		arena._ring(p1 + Vector3(0, 0.3, 0), Vector3.UP, R * 1.8, 0.35)
		_sparks(p0 + Vector3(0, 1, 0), 26, 11.0, Color(0.62, 0.50, 1.0, 1.0), 0.30)
		_sparks(p1 + Vector3(0, 1, 0), 14, 6.0, Color(0.45, 0.88, 1.0, 1.0))
		s._lamp(p0 + Vector3(0, 1, 0), Color(0.60, 0.50, 1.0), 4.5, 0.4)
		var hurt: Array = a.inside(by, p0, R, 3.5) if ok else a.inside(by, p1, R, 3.5)
		if live and not hurt.has(t):
			hurt.append(t)
		for d in hurt:
			s._strike(d, by, &"hoan_vi", 40.0, Vector3.UP, true))


func _put(p: Player, at: Vector3) -> void:
	p.global_position = at + Vector3(0, 0.05, 0)
	p.velocity = Vector3.ZERO
	p._lunge_t = 0.0
	p.reset_physics_interpolation()


func _streaks(p0: Vector3, p1: Vector3) -> void:
	var way := p1 - p0
	if way.length() < 0.5:
		return
	var n: Array = []
	var x := way.normalized()
	for k in 2:
		for up: Vector3 in [Vector3.UP, a._right(s.ults._flat(way))]:
			var q := QuadMesh.new()
			q.size = Vector2(way.length(), 1.9)
			var node := s._node(q, s.than.m["luot"], (p0 + p1) * 0.5 + Vector3(0, 1.05, 0))
			var xx := x if k == 0 else -x
			node.basis = Basis(xx, up, xx.cross(up).normalized())
			n.append(node)
	s._add(null, n, 0.5, func(e: Dictionary, _dt: float) -> void:
		for node: MeshInstance3D in n:
			node.set_instance_shader_parameter("age", e["t"] / 0.5))


# ---------- Phi Sa Tẩu Thạch ----------

func _sand(by: Player, dir: Vector3) -> void:
	const FAR := 18.0
	const SPEED := 15.0
	const WIDE := 3.0
	const N := 16
	var flat := s.ults._flat(dir)
	var side := a._right(flat)
	var from := by.global_position
	arena.sound("gio", from, 0.8)
	arena.sound("re", from, 1.4)
	var tubes: Array = []
	for i in 3:
		tubes.append(s._node(a.g["gio_xoay"], m["cat"], from))
	var rocks := s._many(s._meshes["da"], s._stone, from, N, 30.0)
	var put: Array = []
	for i in N:
		put.append([randf() * TAU, randf_range(0.5, 1.0), randf_range(-2.6, 1.6), Basis.from_euler(s._ball(PI)).scaled(Vector3.ONE * randf_range(0.14, 0.46)), randf_range(6.0, 11.0)])
	s._add(by, tubes + [rocks], FAR / SPEED + 0.8, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var gone := minf(now * SPEED, FAR)
		var at := s.ground(from + flat * (1.6 + gone))
		var k := smoothstep(0.0, 0.25, now) * (1.0 - smoothstep(FAR / SPEED, FAR / SPEED + 0.7, now))
		var r := WIDE * lerpf(0.55, 1.0, smoothstep(0.0, 0.5, now))
		for i in 3:
			var n: MeshInstance3D = tubes[i]
			var w: float = r * [1.0, 0.72, 1.22][i]
			# lốc nằm: trục ngang theo hướng thổi, miệng loe về phía trước
			n.transform = Transform3D(Basis(side, flat, side.cross(flat)) * Basis.from_scale(Vector3(w, 5.2 - i, w * 0.72)), at + Vector3(0, w * 0.52, 0) - flat * (3.6 - i * 0.6))
			n.set_instance_shader_parameter("fade", k * [0.9, 1.0, 0.55][i])
			n.set_instance_shader_parameter("turn", i * 0.37)
		for i in N:
			var q: Array = put[i]
			var x: float = q[0] + now * q[4]
			var o: Vector3 = side * sin(x) * r * q[1] * 0.9 + Vector3(0, r * 0.55 + cos(x) * r * 0.55 * q[1], 0) + flat * q[2]
			var b: Basis = Basis(side, now * q[4]) * q[3]
			rocks.multimesh.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * maxf(k, 0.01)), at + o - from))
		if k > 0.4:
			for i in 5:
				var x := randf() * TAU
				s.bit(1, at - flat * randf_range(0.0, 3.0) + side * sin(x) * r + Vector3(0, 0.4 + absf(cos(x)) * r * 0.9, 0), flat * SPEED * 0.55 + s._ball(2.0), 0.8, 1.3, 3.2, Color(0.86, 0.69, 0.42, 0.62), 1.6)
		if gone >= FAR:
			e.erase("danger")
			return
		s._danger(e, at, flat, SPEED, WIDE)
		for d in s._others(by):
			var to: Vector3 = d.global_position - at
			if not e["hit"].has(d) and absf(to.dot(flat)) < 1.8 and absf(to.dot(side)) < r and to.y < 3.4 and to.y > -3.0:
				e["hit"].append(d)
				if s._strike(d, by, &"phi_sa", 38.0, flat + Vector3(0, 0.2, 0), true) and d is Player:
					(d as Player).blind_t = maxf((d as Player).blind_t, 2.5)
					(d as Player).slow(1.5)
			elif e["hit"].has(d) and absf(to.dot(flat)) < 2.6 and absf(to.dot(side)) < r and d is Player:
				(d as Player).drag(flat * 6.0))


# ---------- Tam Muội Chân Hỏa ----------

func _breath(by: Player, dir0: Vector3, t: Node3D) -> void:
	const LIFE := 1.6
	const LONG := 10.0
	arena.sound("lua", by.aim(), 0.75)
	arena.sound("lua", by.aim(), 1.3)
	var skin := s._node(g["hong"], m["that"], by.aim())
	var core := s._node(g["hong"], m["that_loi"], by.aim())
	var e0 := {"dir": dir0, "tick": 0.12, "out": 0.0}
	var eye := {"n": 0}
	s._add(by, [skin, core], LIFE + 0.35, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead or by.stun_t > 0.0 or by.lag_t > 0.0:
			e["t"] = maxf(now, LIFE)
		var mouth := by.global_position + Vector3(0, 1.52 * by.big, 0)
		if is_instance_valid(t) and t.alive() and now < LIFE:
			var want: Vector3 = ((t as Node3D).aim() - mouth).normalized()
			var off := (e0["dir"] as Vector3).angle_to(want)
			if off > 0.001 and off < 1.4:
				e0["dir"] = (e0["dir"] as Vector3).slerp(want, minf(0.55 * dt / off, 1.0)).normalized()
		var dir: Vector3 = e0["dir"]
		mouth += dir * 0.35
		if not by is Khach and now < LIFE and by._dash_t <= 0.0:
			by.face = atan2(dir.x, dir.z)
		var reach := smoothstep(0.0, 0.42, now)
		var out := 1.0 - smoothstep(LIFE, LIFE + 0.3, now)
		var stop := LONG
		var w := s._wall(mouth, mouth + dir * LONG)
		if not w.is_empty():
			stop = maxf(mouth.distance_to(w["position"]) + 0.6, 1.5)
		for i in 2:
			var n: MeshInstance3D = [skin, core][i]
			var wide: float = LONG * [1.05, 0.62][i]
			n.transform = Transform3D(s._face(dir) * Basis(Vector3.BACK, now * [1.5, -2.6][i]) * Basis.from_scale(Vector3(wide, wide, stop * [1.12, 0.92][i])), mouth)
			n.set_instance_shader_parameter("fade", out)
			n.set_instance_shader_parameter("reach", lerpf(0.05, 1.25, reach))
		if now > LIFE:
			e.erase("danger")
			return
		e0["out"] += dt * 170.0
		while e0["out"] > 1.0:
			e0["out"] -= 1.0
			var v := randf()
			var x := s._ball(1.0) * (0.15 + 1.5 * v)
			if randf() < 0.72:
				s.bit(0, mouth + dir * v * stop * 0.9 * reach + x * 0.6, dir * randf_range(5.0, 11.0) + Vector3(0, 1.0, 0) + x, randf_range(0.25, 0.5), 0.6 + 1.1 * v, 1.0 + 1.9 * v, Color(1, 1, 1, 0.9), 1.6)
			else:
				s.bit(4, mouth + dir * v * stop * reach + x, dir * 6.0 + s._ball(3.0) + Vector3(0, 1.5, 0), randf_range(0.5, 1.0), 0.16, 0.02, [Color(1.0, 0.62, 0.20, 1.0), Color(0.62, 0.36, 1.0, 1.0)][int(randf() < 0.3)], 1.0, -1.0)
		s._danger(e, mouth + dir * minf(5.0, stop), dir, 0.0, 3.2)
		if now >= e0["tick"] + 0.2:
			e0["tick"] += 0.2
			eye["n"] += 1
			if eye["n"] % 3 == 1:
				s._lamp(mouth + dir * 3.0, Color(1.0, 0.50, 0.16), 3.5, 0.45)
			for d in s._others(by):
				var to: Vector3 = d.aim() - mouth
				var along := to.dot(dir)
				if along > -0.3 and along < stop * reach and (to - dir * along).length() < 0.75 + along * 0.21:
					if s._strike(d, by, &"tam_muoi", 6.0, dir, eye["n"] % 3 == 1, eye["n"] % 3 != 1):
						e["burn"] = e.get("burn", 0) + 1
						if e["burn"] == 3:
							s.ignite(d, by))


# ---------- Chỉ Địa Thành Cương ----------

func _steel(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 2.5
	const WAIT := 0.64
	const ROW := 9
	const N := 9
	var at := s._spot(by, dir, t, 17.0)
	var from := by.global_position
	var flat := s.ults._flat(at - from + dir * 0.01)
	arena.sound("kiem_tran", from, 0.7)
	arena.sound("re", from, 1.2)
	a.warn(by, at, R, WAIT)
	var long := Vector2(at.x - from.x, at.z - from.z).length()
	var row := s._many(g["gai"], m["thep"], from, ROW, 22.0)
	var big := s._many(g["gai"], m["thep"], at, N, 6.0)
	row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var side := a._right(flat)
	var rnd: Array = []
	for i in ROW + N:
		rnd.append([randf_range(-0.7, 0.7), randf_range(0.8, 1.2), randf_range(-0.25, 0.25)])
	s._add(by, [row, big], 2.4, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var down := 1.0 - smoothstep(1.75, 2.3, now)
		for i in ROW:
			var k := (i + 1.0) / (ROW + 1.0)
			var q: Array = rnd[i]
			var p := s.ground(from + flat * (1.2 + (long - 1.2) * k) + side * q[0])
			var up := smoothstep(WAIT * k - 0.05, WAIT * k + 0.07, now) * (1.0 - smoothstep(WAIT * k + 0.45, WAIT * k + 0.85, now))
			row.multimesh.set_instance_transform(i, Transform3D(s._face(flat) * Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.UP, q[2]) * Basis.from_scale(Vector3.ONE * (0.7 + 0.9 * k) * q[1]), p - from + Vector3(0, -2.2 * (1.0 - up), 0)))
			if up > 0.5 and not e.has(i):
				e[i] = true
				arena.sound("hit", p, 0.6 + 0.05 * i)
				for j in 5:
					s.bit(4, p + Vector3(0, 0.3, 0), Vector3(0, 3, 0) + s._ball(3.0), 0.5, 0.16, 0.02, Color(1.0, 0.60, 0.22, 1.0), 1.0, 6.0)
				s.bit(1, p + Vector3(0, 0.3, 0), Vector3(0, 1.0, 0) + s._ball(1.0), 0.9, 0.8, 2.0, Color(0.50, 0.48, 0.46, 0.55), 1.5)
		var rise := smoothstep(WAIT - 0.03, WAIT + 0.09, now) * (0.93 + 0.07 * sin(minf(now, WAIT + 0.4) * 30.0)) * down
		for i in N:
			var x := TAU * i / (N - 1.0) if i > 0 else 0.0
			var q: Array = rnd[ROW + i]
			var o := Vector3(sin(x), 0, cos(x)) * (R * 0.66 if i > 0 else 0.0)
			var b := (s._face(-o.normalized()) if i > 0 else s._face(flat)) * Basis(Vector3.RIGHT, -0.30 if i > 0 else -0.05) * Basis(Vector3.UP, q[2])
			var size: float = (2.0 if i > 0 else 3.5) * q[1]
			big.multimesh.set_instance_transform(i, Transform3D(b * Basis.from_scale(Vector3(size, size * 1.15, size)), o + Vector3(0, -size * 1.05 * (1.0 - rise), 0)))
		if now < WAIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		s._patch(at, R * 1.25, m["cuong"], 2.6, 0.09)
		arena.sound("strike", at, 0.7)
		arena.sound("kiem_tran", at, 0.5)
		arena._quake(at, 0.55)
		arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, R * 2.6, 0.35)
		s._lamp(at + Vector3(0, 1, 0), Color(1.0, 0.55, 0.20), 4.0, 0.5)
		_sparks(at + Vector3(0, 0.6, 0), 28, 11.0, Color(1.0, 0.62, 0.24, 1.0), 0.20)
		s._dust(at, 1.2, 6)
		for d in a.inside(by, at, R, 3.4):
			if s._strike(d, by, &"chi_dia", 42.0, Vector3.UP, true) and d is Player:
				(d as Player).bind(0.9))


# ---------- Định Hải Thần Châu ----------

func _pearls(by: Player, dir: Vector3, t: Node3D) -> void:
	const N := 6
	const SPEED := 23.0
	const LIFE := 2.9
	arena.sound("ngoc", by.aim(), 0.7)
	arena.sound("nuoc", by.aim(), 1.4)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = a.g["tam"]
	mm.instance_count = N
	var beads := MultiMeshInstance3D.new()
	beads.multimesh = mm
	beads.material_override = m["chau"]
	beads.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	beads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beads.custom_aabb = AABB(Vector3.ONE * -400.0, Vector3.ONE * 800.0)
	s.add_child(beads)
	var tails: Array = []
	var ball: Array = []
	for i in N:
		mm.set_instance_custom_data(i, Color(i * 0.17, 0.0, 0, 0))
		tails.append(_strip(m["duoi"] if m.has("duoi") else _tail()))
		ball.append({"p": by.aim(), "dir": dir, "go": 0.42 + 0.13 * i, "on": true, "line": PackedVector3Array()})
	s._add(by, [beads] + tails, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var flat := s.ults._flat(dir)
		var side := a._right(flat)
		var lead: Dictionary = {}
		var left := 0
		for i in N:
			var b: Dictionary = ball[i]
			var last := i == N - 1
			var size := (0.40 if last else 0.25) * smoothstep(0.0, 0.25, now) * 2.4
			if not b["on"]:
				mm.set_instance_custom_data(i, Color(i * 0.17, 0.0, 0, 0))
				(tails[i] as MeshInstance3D).visible = false
				continue
			left += 1
			if now < b["go"]:
				# xòe thành vòng cung sau lưng rồi mới lần lượt phóng
				var x := lerpf(-1.15, 1.15, i / (N - 1.0))
				var o := side * sin(x) * 1.9 + Vector3(0, 1.15 + cos(x) * 1.25, 0) - flat * 0.5
				b["p"] = by.global_position + o * smoothstep(0.0, 0.32, now) + Vector3(0, 1.0 * (1.0 - smoothstep(0.0, 0.32, now)), 0)
			else:
				if not b.has("off"):
					b["off"] = true
					arena.sound("dash", b["p"], 1.5 + 0.08 * i)
					var to: Vector3 = (t as Node3D).aim() if is_instance_valid(t) and t.alive() else by.aim() + dir * 16.0
					b["dir"] = ((to - b["p"]) as Vector3).normalized()
				var was: Vector3 = b["p"]
				b["dir"] = _turn(b["dir"], was, t, 1.6, dt)
				b["p"] = was + b["dir"] * SPEED * dt
				if lead.is_empty():
					lead = b
				var hit: bool = not s._wall(was, b["p"]).is_empty() or now > b["go"] + 1.15
				for d in s._others(by):
					if Geometry3D.get_closest_point_to_segment(d.aim(), was, b["p"]).distance_to(d.aim()) < (1.25 if last else 0.9) and s._strike(d, by, &"dinh_hai", 15.0 if last else 7.5, b["dir"], last):
						hit = true
						if d is Player:
							(d as Player).slow(1.4 if last else 0.6)
				if hit:
					b["on"] = false
					var p: Vector3 = b["p"]
					arena.sound("nuoc_vo" if last else "hit", p, 1.3)
					arena._ring(p, b["dir"], 4.5 if last else 2.4, 0.3, true)
					for j in (26 if last else 10):
						s.bit(2, p, s._ball(1.0).normalized() * randf_range(2.0, 8.0 if last else 5.0) + Vector3(0, 1.5, 0), randf_range(0.4, 0.8), 0.40, 0.10, Color(0.62, 0.88, 1.0, 0.9), 1.4, 7.0)
					if last:
						arena._quake(p, 0.4)
						s._lamp(p, Color(0.45, 0.80, 1.0), 4.0, 0.4)
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, b["p"]))
			mm.set_instance_custom_data(i, Color(i * 0.17, size, 0, 0))
			var line: PackedVector3Array = b["line"]
			line.append(b["p"])
			if line.size() > 12:
				line.remove_at(0)
			b["line"] = line
			var wide := PackedFloat32Array()
			for j in line.size():
				wide.append(size * 0.36 * j / 12.0)
			_band(tails[i], line, wide)
			(tails[i] as MeshInstance3D).set_instance_shader_parameter("fade", smoothstep(b["go"], b["go"] + 0.15, now))
		if lead.is_empty():
			e.erase("danger")
		else:
			s._danger(e, lead["p"], lead["dir"], SPEED, 1.2)
		if left == 0:
			e["t"] = LIFE)


func _tail() -> ShaderMaterial:
	var x := ShaderMaterial.new()
	x.shader = load("res://shaders/duoi_chau.gdshader")
	m["duoi"] = x
	return x


# ---------- Khổn Tiên Thằng ----------

func _rope(by: Player, dir0: Vector3, t: Node3D) -> void:
	const SPEED := 17.0
	const LIFE := 1.5
	const HOLD := 1.5
	const N := 46
	var from := by.hero.hand() + dir0 * 0.4
	arena.sound("ngoc", from, 1.4)
	arena.sound("dash", from, 0.9)
	var rope := _strip(m["day"])
	var line := PackedVector3Array()
	var e0 := {"p": from, "dir": dir0, "turn": 0.0}
	s._add(by, [rope], LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if e.has("on"):
			var d: Variant = e["on"]
			var k: float = now - e["at"]
			if not is_instance_valid(d) or not d.alive():
				e["t"] = 99.0
				return
			# dây quấn từ chân lên vai rồi siết lại, đuôi dây còn vẫy
			var pts := PackedVector3Array()
			var wide := PackedFloat32Array()
			var wrap := smoothstep(0.0, 0.28, k)
			var out := 1.0 - smoothstep(HOLD - 0.1, HOLD + 0.25, k)
			var c: Vector3 = d.global_position
			for i in 72:
				var v := i / 71.0
				var x := v * TAU * 4.2 + k * 1.2
				var r := lerpf(1.7, 0.42 + 0.05 * sin(v * 9.0), wrap) + (1.0 - out) * 1.2
				if v > 0.90:
					r += (v - 0.90) * 7.0
				pts.append(c + Vector3(sin(x) * r, 0.25 + v * 1.25 + (0.10 * sin(k * 9.0) if v > 0.9 else 0.0), cos(x) * r))
				wide.append(0.085 * (1.0 if v < 0.95 else (1.0 - v) * 20.0))
			_band(rope, pts, wide)
			rope.set_instance_shader_parameter("fade", out)
			if randf() < 0.4:
				s.bit(4, c + Vector3(randf_range(-0.5, 0.5), randf_range(0.3, 1.5), randf_range(-0.5, 0.5)), Vector3(0, 0.8, 0), 0.5, 0.18, 0.02, Color(1.0, 0.80, 0.36, 1.0), 0.5)
			return
		var was: Vector3 = e0["p"]
		e0["dir"] = _turn(e0["dir"], was, t, 4.5, dt)
		var pos: Vector3 = was + e0["dir"] * SPEED * dt
		e0["p"] = pos
		line.append(pos)
		if line.size() > N:
			line.remove_at(0)
		# thân dây uốn như rắn
		var side := (e0["dir"] as Vector3).cross(Vector3.UP).normalized()
		var pts := PackedVector3Array()
		var wide := PackedFloat32Array()
		for i in line.size():
			var v := float(i) / N
			var w := sin(i * 0.62 + now * 20.0) * 0.34 * (1.0 - v * 0.6) * minf(now * 5.0, 1.0)
			pts.append(line[i] + side * w + Vector3(0, cos(i * 0.62 + now * 20.0) * 0.22 * (1.0 - v * 0.6), 0))
			wide.append(0.11 * minf(i / 6.0, 1.0) * (1.0 if i < line.size() - 2 else 0.6))
		_band(rope, pts, wide)
		rope.set_instance_shader_parameter("fade", 1.0 - smoothstep(LIFE - 0.25, LIFE, now))
		s.bit(4, pos + s._ball(0.15), s._ball(0.8), 0.5, 0.24, 0.02, Color(1.0, 0.80, 0.36, 1.0), 1.0)
		s._danger(e, pos, e0["dir"], SPEED, 1.0)
		if not s._wall(was, pos).is_empty():
			e["t"] = LIFE
			_sparks(pos, 10, 5.0, Color(1.0, 0.78, 0.34, 1.0))
			return
		for d in s._others(by):
			if not e.has("on") and Geometry3D.get_closest_point_to_segment(d.aim(), was, pos).distance_to(d.aim()) < 0.95 and s._strike(d, by, &"khon_tien", 30.0, e0["dir"], true):
				e["on"] = d
				e["at"] = now
				e["life"] = now + HOLD + 0.3
				e.erase("danger")
				arena.sound("kiem_tran", pos, 1.5)
				arena._ring(d.aim(), Vector3.UP, 3.4, 0.3, true)
				_sparks(pos, 16, 6.0, Color(1.0, 0.80, 0.36, 1.0))
				if d is Player:
					(d as Player).bind(HOLD))


# ---------- Hỗn Thiên Lăng ----------

func _silk(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 8.0
	const SWEEP := 0.52
	const LIFE := 1.25
	const N := 40
	var flat := s.ults._flat((t.global_position - by.global_position) if t != null and t.global_position.distance_to(by.global_position) < 16.0 else dir)
	arena.sound("dash", by.aim(), 0.55)
	arena.sound("gio", by.aim(), 1.3)
	var silk := _strip(m["lua"])
	var seg := {"old": -1.9}
	s._add(by, [silk], LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var c := by.global_position + Vector3(0, 1.15, 0)
		var k := smoothstep(0.0, SWEEP, now)
		var back := smoothstep(SWEEP + 0.12, LIFE - 0.08, now)
		var head := lerpf(-1.9, 1.75, k)
		var pts := PackedVector3Array()
		var wide := PackedFloat32Array()
		var up := PackedVector3Array()
		for i in N:
			var v := i / (N - 1.0)
			# gốc lụa ở tay đi trước, ngọn lụa đuổi theo sau
			var ang := head - 1.35 * v * v * (1.0 - 0.7 * back) * (1.0 - 0.45 * k)
			var r := (0.5 + (R - 0.5) * v) * smoothstep(0.0, 0.16, now) * (1.0 - 0.86 * back)
			var o := flat.rotated(Vector3.UP, -ang)
			var wave := (sin(v * 9.0 - now * 15.0) + 0.45 * sin(v * 19.0 - now * 22.0)) * (0.15 + 0.52 * v) * (1.0 - 0.5 * back)
			pts.append(c + o * r + Vector3(0, wave + 0.35 * v, 0))
			var roll := sin(v * 11.0 - now * 11.0) * 1.25
			up.append((Vector3.UP * cos(roll) + o * sin(roll)).normalized())
			wide.append(0.52 * smoothstep(0.0, 0.30, v) * (1.0 - 0.95 * smoothstep(0.80, 1.0, v)))
		_band(silk, pts, wide, up)
		silk.set_instance_shader_parameter("fade", 1.0 - smoothstep(LIFE - 0.18, LIFE, now))
		if k < 1.0:
			for i in 2:
				var q := pts[randi_range(12, N - 1)]
				s.bit(4, q, s._ball(1.5), 0.6, 0.24, 0.02, [Color(1.0, 0.30, 0.18, 1.0), Color(1.0, 0.78, 0.36, 1.0)][i], 1.0)
			s._danger(e, by.global_position + flat * R * 0.5, Vector3.UP, 0.0, R * 0.6)
		else:
			e.erase("danger")
		var was: float = seg["old"]
		seg["old"] = head
		for d in s._others(by):
			var to: Vector3 = d.global_position - by.global_position
			var far := Vector2(to.x, to.z).length()
			var at := flat.signed_angle_to(Vector3(to.x, 0, to.z).normalized(), Vector3.DOWN) if far > 0.1 else 0.0
			var hit: Array = e["hit"]
			if not hit.has(d) and far < R + 0.3 and absf(to.y) < 3.2 and at > was - 0.5 and at <= head:
				hit.append(d)
				if s._strike(d, by, &"hon_lang", 40.0, -to.normalized(), true):
					e[d.get_instance_id()] = now
					arena._ring(d.aim(), to.normalized(), 3.2, 0.3, true)
					_sparks(d.aim(), 14, 6.0, Color(1.0, 0.34, 0.20, 1.0))
			# lụa quấn được ai thì kéo người đó về
			if d is Player and e.has(d.get_instance_id()) and now < e[d.get_instance_id()] + 0.45 and far > 2.6:
				(d as Player).drag(-to.normalized() * 15.0))


# ---------- Trảm Tiên Phi Đao ----------

## Hồ lô mở miệng, một đường bạch quang vọt lên, đao có mắt nhìn khóa địch rồi lướt ngang cổ.
func _gourd(by: Player, dir: Vector3, t: Node3D) -> void:
	const WAIT := 0.78
	const FLY := 0.16
	const LIFE := 1.75
	var flat := s.ults._flat(dir)
	var side := a._right(flat)
	arena.sound("ngoc", by.aim(), 0.55)
	arena.sound("chuong", by.aim(), 2.4)
	var pot := s._node(s._meshes["ho_lo"], s._lacquer(), by.aim(), true)
	var beam := s._node(a.g["cot"], m["trang"], by.aim())
	var blade := s._node(arena._crescent(), m["dao_sang"], by.aim())
	var mark := s._node(a.g["cot"], m["trang"], by.aim())
	mark.visible = false
	var e0 := {"to": by.aim() + dir * 18.0, "from": Vector3.ZERO}
	var hold := func(now: float) -> Vector3:
		return by.global_position + side * 0.95 + Vector3(0, 2.15 + 0.08 * sin(now * 5.0), 0) - flat * 0.2
	var s0 := s._add(by, [pot, beam, blade, mark], LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var c: Vector3 = hold.call(now)
		var show := smoothstep(0.0, 0.2, now) * (1.0 - smoothstep(LIFE - 0.4, LIFE, now))
		pot.transform = Transform3D(Basis(flat, 0.12 * sin(now * 4.0)) * Basis(Vector3.UP, now * 2.0) * Basis.from_scale(Vector3.ONE * maxf(0.42 * show, 0.01)), c - Vector3(0, 0.45, 0))
		var top := c + Vector3(0, 0.12, 0)
		var open := smoothstep(0.18, 0.40, now) * (1.0 - smoothstep(WAIT + 0.1, WAIT + 0.5, now))
		beam.transform = Transform3D(Basis.from_scale(Vector3(0.10, 4.2 * smoothstep(0.18, 0.46, now), 0.10)), top)
		beam.set_instance_shader_parameter("fade", open * 0.8)
		if now < WAIT:
			if is_instance_valid(t) and t.alive() and t.global_position.distance_to(by.global_position) < 26.0:
				e0["to"] = (t as Node3D).aim()
				# vệt trắng nhỏ trên đầu người bị nhắm, thấy là phải lướt
				mark.visible = true
				mark.transform = Transform3D(Basis.from_scale(Vector3(0.34, 3.0, 0.34)), (t as Node3D).global_position + Vector3(0, 1.9, 0))
				mark.set_instance_shader_parameter("fade", smoothstep(0.2, 0.7, now) * 0.55)
			var x := now * 15.0
			var p := top + Vector3(sin(x) * 0.35, 1.05 * smoothstep(0.22, 0.6, now) + 0.1, cos(x) * 0.35)
			blade.transform = Transform3D(Basis(Vector3.UP, x) * Basis(Vector3.BACK, 0.4) * Basis.from_scale(Vector3.ONE * 1.05 * smoothstep(0.22, 0.4, now) + Vector3.ONE * 0.001), p)
			e0["from"] = p
			s.bit(4, top + Vector3(randf_range(-0.1, 0.1), 0, randf_range(-0.1, 0.1)), Vector3(0, randf_range(3.0, 7.0), 0), 0.6, 0.18, 0.02, Color(0.88, 0.96, 1.0, 1.0), 0.6)
			s._danger(e, e0["to"], Vector3.UP, 0.0, 1.6)
			return
		mark.visible = false
		var k := clampf((now - WAIT) / FLY, 0.0, 1.0)
		var way: Vector3 = ((e0["to"] as Vector3) - (e0["from"] as Vector3))
		var q: Vector3 = (e0["from"] as Vector3) + way * k * (1.0 + 2.0 / maxf(way.length(), 1.0))
		blade.transform = Transform3D((s._face(way.normalized()) * Basis(Vector3.RIGHT, PI * 0.5)) * Basis.from_scale(Vector3.ONE * 1.5), q)
		blade.set_instance_shader_parameter("fade", 1.0 - smoothstep(WAIT + FLY, WAIT + FLY + 0.25, now))
		if k >= 1.0 and not e.has("go"):
			e["go"] = true
			e.erase("danger")
			var at: Vector3 = e0["to"]
			arena.sound("sword", at, 1.5)
			arena.sound("strike", at, 1.4)
			a._claw(at, s.ults._flat(way), 1.5, m["dao_sang"], 1)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 5.0, 0.28, true)
			s._lamp(at, Color(0.88, 0.95, 1.0), 4.0, 0.3)
			_sparks(at, 22, 9.0, Color(0.88, 0.96, 1.0, 1.0))
			var thin := s._node(a.g["to"], m["trang_soi"] if m.has("trang_soi") else _line_mat(), e0["from"])
			thin.transform = Transform3D(s._face(way.normalized()) * Basis.from_scale(Vector3(0.9, 0.9, way.length())), e0["from"])
			s._add(null, [thin], 0.3, func(x: Dictionary, _d: float) -> void: thin.set_instance_shader_parameter("fade", 1.0 - x["t"] / 0.3))
			for d in s._others(by):
				if d.aim().distance_to(at) < 1.5:
					# người sắp gục thì đao nặng thêm một nửa
					var weak: bool = d is Player and (d as Player).hp < (d as Player).top * 0.35
					s._strike(d, by, &"tram_tien", 44.0 * (1.5 if weak else 1.0), s.ults._flat(way), true))
	s._danger(s0, e0["to"], Vector3.UP, 0.0, 1.6)


func _line_mat() -> ShaderMaterial:
	m["trang_soi"] = s.than._mat("spirit", {"tint": Color(0.86, 0.94, 1.0), "power": 2.2})
	return m["trang_soi"]


# ---------- Lôi Dực ----------

func _wings(by: Player, dir: Vector3, t: Node3D) -> void:
	const LIFE := 5.0
	const RUSH := 0.34
	const FAST := 38.0
	var flat := s.ults._flat((t.global_position - by.global_position) if t != null and t.global_position.distance_to(by.global_position) < 18.0 else dir)
	arena.sound("loi", by.aim(), 1.3)
	arena.sound("dash", by.aim(), 0.8)
	var wing: Array = []
	for i in 2:
		wing.append(s._node(g["canh"], m["canh"], by.aim()))
	by.swift_t = maxf(by.swift_t, LIFE - 0.5)
	by.slow_t = 0.0
	if not by is Khach and by.bound_t <= 0.0 and not by.giant():
		by._lunge = flat * FAST
		by._lunge_t = RUSH
		by.face = atan2(flat.x, flat.z)
	var e0 := {"p": by.aim(), "bolt": 0.0, "from": by.global_position}
	arena._ring(by.aim(), flat, 4.5, 0.35, true)
	s._add(by, wing, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead or by.giant():
			e["t"] = LIFE
			return
		var out := smoothstep(0.0, 0.12, now) * (1.0 - smoothstep(LIFE - 0.45, LIFE, now))
		var b := Basis(Vector3.UP, by.hero.global_rotation.y + PI)          # +Z của cánh là sau lưng
		var beat := sin(now * (16.0 if now < RUSH + 0.3 else 5.0))
		var open := lerpf(0.25, 1.0, smoothstep(0.0, 0.16, now))
		for i in 2:
			var n: MeshInstance3D = wing[i]
			var x := 1.0 if i == 0 else -1.0
			var turn := Basis(Vector3.UP, x * (0.35 + 0.30 * beat + (0.75 if now < RUSH else 0.0)))
			n.transform = Transform3D(b * turn * Basis.from_scale(Vector3(x * open, open, 1.0) * 0.98), by.global_position + Vector3(0, 1.22, 0) + b.z * 0.20 + b.x * x * 0.08)
			n.set_instance_shader_parameter("fade", out)
			n.set_instance_shader_parameter("flash", exp(-now * 4.0) * 1.2 + (0.5 if randf() < 0.05 else 0.0))
		var pos := by.aim()
		var was: Vector3 = e0["p"]
		e0["p"] = pos
		if randf() < 0.5:
			s.bit(4, pos + b.z * 0.4 + b.x * randf_range(-1.6, 1.6) + Vector3(0, randf_range(-0.4, 1.0), 0), s._ball(1.2), 0.4, 0.18, 0.02, Color(0.62, 0.76, 1.0, 1.0), 1.0)
		if now < RUSH + 0.06:
			s._danger(e, pos + flat * 5.0, flat, FAST, 2.0)
			e0["bolt"] -= dt
			if e0["bolt"] <= 0.0 and was.distance_to(pos) > 0.05:
				e0["bolt"] = 0.06
				a.bolt(pos + s._ball(0.6), pos - flat * 3.2 + s._ball(0.9), 0.05, a.m["set"], 0.22, 1)
			for d in s._others(by):
				if not e["hit"].has(d) and Geometry3D.get_closest_point_to_segment(d.aim(), was, pos).distance_to(d.aim()) < 1.9:
					e["hit"].append(d)
					if s._strike(d, by, &"loi_duc", 42.0, flat, true):
						a.bolt(d.aim() + Vector3(0, 7, 0), d.aim(), 0.09, a.m["set"], 0.3)
						_sparks(d.aim(), 18, 8.0, Color(0.70, 0.80, 1.0, 1.0))
						s._lamp(d.aim(), Color(0.62, 0.72, 1.0), 4.0, 0.3)
						if d is Player:
							(d as Player).slow(0.8)
		else:
			e.erase("danger"))


# ---------- Nhiên Huyết Quyết ----------

func _blood(by: Player) -> void:
	const R := 4.6
	const LIFE := 6.0
	const COST := 0.08
	var at := by.global_position
	arena.sound("gam", at, 1.5)
	arena.sound("no", at, 1.2)
	arena._quake(at, 0.5)
	if not by is Khach:
		by.hp = maxf(by.hp - by.top * COST, 1.0)
	by.fury_t = LIFE
	arena._ring(at + Vector3(0, 0.25, 0), Vector3.UP, R * 2.8, 0.40, true)
	s._lamp(by.aim(), Color(1.0, 0.16, 0.08), 2.6, 0.6)
	for i in 26:
		var x := TAU * i / 26.0
		var o := Vector3(sin(x), 0, cos(x))
		s.bit(0, at + o * 0.8 + Vector3(0, 0.5, 0), o * randf_range(7.0, 12.0) + Vector3(0, randf_range(0.5, 3.0), 0), randf_range(0.35, 0.6), 0.7, 1.4, Color(1.0, 0.16, 0.12, 0.8), 2.4)
	for d in a.inside(by, at, R, 4.0):
		s._strike(d, by, &"nhien_huyet", 44.0, ((d.global_position - at) + Vector3(0, 0.6, 0)).normalized(), true)
	var pillar := s._node(a.g["cot"], m["mau"], at)
	var ring := s._node(a.g["gio_xoay"], m["that_mau"] if m.has("that_mau") else _blood_mat(), at)
	s._add(by, [pillar, ring], LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if by.dead or (by.fury_t <= 0.0 and now > 0.2):
			e["t"] = LIFE
			return
		var c := by.global_position
		pillar.transform = Transform3D(Basis.from_scale(Vector3(1.5 + 2.0 * now, 9.0, 1.5 + 2.0 * now)), c)
		pillar.set_instance_shader_parameter("fade", 0.7 * (1.0 - smoothstep(0.10, 0.65, now)))
		var out := smoothstep(0.0, 0.3, now) * (1.0 - smoothstep(LIFE - 0.6, LIFE, now))
		ring.transform = Transform3D(Basis(Vector3.UP, now * 3.0) * Basis.from_scale(Vector3(0.74, 2.5, 0.74) * by.big), c + Vector3(0, 0.15, 0))
		(ring.material_override as ShaderMaterial).set_shader_parameter("fade", out * 0.42)
		if randf() < 0.7:
			var x := randf() * TAU
			s.bit(4, c + Vector3(sin(x) * 0.6, randf_range(0.1, 1.4), cos(x) * 0.6), Vector3(0, randf_range(1.2, 2.8), 0), 0.8, 0.20, 0.02, Color(1.0, 0.22, 0.12, 1.0), 0.6))


func _blood_mat() -> ShaderMaterial:
	m["that_mau"] = s.than._mat("cot_lua", {"tint": Color(1.0, 0.34, 0.30)})
	return m["that_mau"]


# ---------- Nguyên Thần Xuất Khiếu ----------

func _spirit(by: Player, dir: Vector3, t: Node3D) -> void:
	const SPEED := 17.0
	const REACH := 0.95              # bay tối đa chừng này giây rồi ra đòn
	const HITS := [0.10, 0.36, 0.70]
	const LIFE := 2.6
	const HEAL := 14.0
	arena.sound("chuong", by.aim(), 1.7)
	arena.sound("ngoc", by.aim(), 1.1)
	var soul := Hero.new()
	s.add_child(soul)
	soul.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	soul.sword.visible = false
	var tint := Vector3(1.0, 0.66, 0.20) if by == arena.me else Vector3(0.62, 0.42, 1.0)
	for c in soul.cloth:
		c.material_override = m["than"]
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.set_instance_shader_parameter("tint", tint)
	for x in soul._arcs:
		x.visible = false
	soul.position = by.global_position
	var trail := _strip(m["day"])
	arena._ring(by.aim(), Vector3.UP, 3.0, 0.4, true)
	var e0 := {"p": by.global_position + Vector3(0, 0.25, 0), "n": 0, "dir": s.ults._flat(dir)}
	var glow := Color(tint.x, tint.y, tint.z, 1.0)
	s._add(by, [soul, trail], LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var p: Vector3 = e0["p"]
		var fade := smoothstep(0.0, 0.18, now)
		var pace := Vector3.ZERO
		if not e.has("at"):
			var goal: Vector3 = p + e0["dir"] * 3.0
			if is_instance_valid(t) and t.alive() and t.global_position.distance_to(by.global_position) < 24.0:
				goal = (t as Node3D).global_position
			var to := goal - p
			if now > 0.12:
				e0["dir"] = s.ults._flat(to + e0["dir"] * 0.01)
				pace = to.normalized() * SPEED
				p += pace * dt
				p.y = maxf(p.y, arena.height(p.x, p.z) + 0.15)
			s._danger(e, p, e0["dir"], SPEED, 1.8)
			if to.length() < 1.7 or now > REACH + 0.12:
				e["at"] = now
		else:
			var k: float = now - e["at"]
			var n: int = e0["n"]
			if n < 3:
				# áp sát theo địch trong lúc ra đòn, nhưng chậm hơn bước chạy
				if is_instance_valid(t) and t.alive():
					var to: Vector3 = (t as Node3D).global_position - p
					e0["dir"] = s.ults._flat(to + e0["dir"] * 0.01)
					if to.length() > 1.5 and to.length() < 8.0:
						pace = to.normalized() * 6.0
						p += pace * dt
				if k >= HITS[n]:
					e0["n"] = n + 1
					soul.act("Spell_Simple_Shoot", [1.9, 1.9, 1.3][n])
					var at: Vector3 = p + e0["dir"] * 1.2 + Vector3(0, 1.15, 0)
					arena.sound("palm", at, [1.4, 1.2, 0.85][n])
					arena._ring(at, e0["dir"], [2.6, 3.0, 5.0][n], 0.28, true)
					_sparks(at, [8, 10, 24][n], [4.0, 5.0, 9.0][n], glow)
					if n == 2:
						e.erase("danger")
						arena._quake(at, 0.4)
						s._lamp(at, Color(glow, 1.0), 4.0, 0.35)
					for d in s._others(by):
						if d.aim().distance_to(at) < 2.0:
							s._strike(d, by, &"nguyen_than", [12.0, 12.0, 24.0][n], e0["dir"], n == 2, n < 2)
			elif k > 0.95:
				# về lại thân, mang theo chút sinh khí
				var to := by.global_position + Vector3(0, 0.2, 0) - p
				e0["dir"] = s.ults._flat(to + e0["dir"] * 0.01)
				pace = to.normalized() * 24.0
				p += pace * dt if to.length() > 24.0 * dt else to
				if to.length() < 1.0 and not e.has("home"):
					e["home"] = true
					e["t"] = LIFE - 0.18
					if not by.dead:
						by.hp = minf(by.hp + HEAL, by.top)
						arena._ring(by.aim(), Vector3.UP, 2.4, 0.35, true)
			if e.has("home"):
				fade = clampf((LIFE - now) / 0.18, 0.0, 1.0)
		fade *= 1.0 - smoothstep(LIFE - 0.18, LIFE, now)
		e0["p"] = p
		soul.position = p
		soul.rotation.y = atan2(e0["dir"].x, e0["dir"].z)
		soul.drive(pace, false, dt)
		for c in soul.cloth:
			c.set_instance_shader_parameter("fade", fade * 1.5)
			c.set_instance_shader_parameter("hot", 1.0)
		# sợi tơ vàng nối nguyên thần với thân xác
		var pts := PackedVector3Array()
		var wide := PackedFloat32Array()
		var p0 := by.aim()
		var p1 := p + Vector3(0, 1.1, 0)
		for i in 20:
			var v := i / 19.0
			pts.append(p0.lerp(p1, v) + Vector3(0, sin(PI * v) * 0.6 + 0.10 * sin(v * 12.0 - now * 10.0), 0))
			wide.append(0.022)
		_band(trail, pts, wide)
		trail.set_instance_shader_parameter("fade", fade * 0.8)
		if randf() < 0.8:
			s.bit(4, p + Vector3(randf_range(-0.4, 0.4), randf_range(0.2, 1.7), randf_range(-0.4, 0.4)), Vector3(0, 0.8, 0), 0.7, 0.20, 0.02, glow, 0.6))
