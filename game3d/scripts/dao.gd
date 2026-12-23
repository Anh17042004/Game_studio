class_name Dao
extends RefCounted
## Mười sáu tuyệt kỹ của ngọc giản Thiên giai: thần thú, hắc ám, ánh sáng, pháp bảo khổng lồ, đại đạo.

const T := Spells.DOWN_T
var s: Spells
var u: Ults
var arena: Arena
var m := {}                        # vật liệu
var g := {}                        # khối
var lags: Array[Dictionary] = []   # vùng thời gian chậm: vị trí, bán kính, chủ


func setup(sp: Spells) -> void:
	s = sp
	u = sp.ults
	arena = sp.arena
	for k: Array in [
		["set", "loe", {"tint": Color(0.62, 0.42, 1.0), "power": 1.5}],
		["to_mau", "loe", {"tint": Color(1.0, 0.10, 0.08), "power": 1.1}],
		["sao", "loe", {"tint": Color(0.45, 0.68, 1.0), "power": 1.5}],
		["loi_vang", "loe", {"tint": Color(1.0, 0.72, 0.28), "power": 1.3}],
		["cot", "cot", {}],
		["cot_trang", "cot", {"tint": Color(1.0, 0.92, 0.72), "speed": -0.5}],
		["nhat", "thien_the", {"kind": 0.0}],
		["nguyet", "thien_the", {"kind": 1.0}],
		["quang", "thien_the", {"kind": 2.0, "tint": Color(1.0, 0.56, 0.18)}],
		["quang_mau", "thien_the", {"kind": 2.0, "tint": Color(0.85, 0.08, 0.06)}],
		["sen", "sen", {}],
		["sen_vang", "sen", {"mono": 1.0, "one": Color(1.0, 0.72, 0.30)}],
		["sen_lua", "sen", {"mono": 1.0, "one": Color(1.0, 0.28, 0.05)}],
		["muc", "net_muc", {}], ["muc_noi", "net_muc_noi", {}], ["quy", "quy", {}],
		["vet_vuot", "vet_vuot", {}], ["ranh", "vet_cao", {}], ["rach", "vet_cao", {"kind": 1.0}],
		["tranh", "tranh", {}],
		["gio", "dong_ho", {}],
		["nhan", "thien_nhan", {}],
		["song", "song", {}],
		["cao", "slash", {"tint": Color(0.60, 0.84, 1.0), "tail": 4.0, "power": 2.2}],
		["cao_den", "slash", {"tint": Color(0.55, 0.14, 0.95), "tail": 4.0, "power": 2.4}],
		["quang_kiem", "slash", {"tint": Color(1.0, 0.84, 0.46), "tail": 4.0, "power": 2.2}],
	]:
		var a := ShaderMaterial.new()
		a.shader = load("res://shaders/%s.gdshader" % k[1])
		a.set_shader_parameter("noise", s._noise)
		a.set_shader_parameter("cells", s._cells)
		for p: String in k[2]:
			a.set_shader_parameter(p, k[2][p])
		m[k[0]] = a
	for k: Array in [["may_trang", Color(0.75, 0.88, 1.0)], ["may_mau", Color(0.95, 0.12, 0.08)], ["may_gio", Color(0.35, 0.60, 0.95)]]:
		var a: ShaderMaterial = s._mats["may"].duplicate()
		a.set_shader_parameter("tint", k[1])
		m[k[0]] = a
	var dong := s._solid("rock_face_03", 0.5, Color(0.42, 0.31, 0.17))
	dong.metallic = 0.75
	dong.roughness = 0.42
	dong.normal_scale = 0.6
	m["dong"] = dong
	var nui := ShaderMaterial.new()
	nui.shader = load("res://shaders/nui_tranh.gdshader")
	nui.set_shader_parameter("rock", load(Arena.ENV + "tex/rock_face_03_diffuse.jpg"))
	nui.set_shader_parameter("grass", load(Arena.ENV + "tex/aerial_grass_rock_diffuse.jpg"))
	m["nui"] = nui
	var co := s._solid("bark_brown_02", 0.6, Color(0.20, 0.17, 0.24))
	m["cong"] = co
	_meshes()
	BachHo.warm()
	HuyenVu.warm()
	CaCon.warm()
	DaiBang.warm()


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"bach_ho": _tiger(by, dir, t)
		&"huyen_vu": _turtle(by, dir, t)
		&"con_bang": _kunpeng(by, dir, t)
		&"van_quy": _ghosts(by, dir, t)
		&"vinh_da": _night(by)
		&"huyet_nguyet": _blood_moon(by, dir, t)
		&"thien_nhan": _eye(by, dir, t)
		&"dai_nhat": _sun(by, dir, t)
		&"lien_dai": _lotus_seat(by)
		&"son_ha": _scroll(by, dir, t)
		&"lo_dinh": _cauldron(by, dir, t)
		&"loi_kiep": _thunder(by, dir, t)
		&"hoa_lien": _fire_lotus(by, dir, t)
		&"quang_am": _stillness(by, dir, t)
		&"tinh_ha": _starfall(by, dir, t)
		&"hoang_tuyen": _ink_cut(by, dir, t)


# ---------- đồ nghề ----------

func _right(flat: Vector3) -> Vector3:
	return flat.cross(Vector3.UP).normalized()


## Địch đứng trong vòng tròn.
func inside(by: Player, at: Vector3, r: float, high := 9.0) -> Array:
	return s._others(by).filter(func(d: Node3D) -> bool:
		var to := d.global_position - at
		return Vector2(to.x, to.z).length() < r and to.y < high)


func warn(by: Player, at: Vector3, r: float, life: float) -> void:
	var a := s._patch(at, r, s._mats["bao"], life, 0.07)
	a.set_instance_shader_parameter("hue", Vector3(1.0, 0.72, 0.32) if by == arena.me else Vector3(1.0, 0.16, 0.10))


## Đổi cả khung hình. Trả về vật liệu để chiêu tự chỉnh từng khung.
func _screen(nodes: Array) -> ShaderMaterial:
	var a := ShaderMaterial.new()
	a.shader = load("res://shaders/man.gdshader")
	a.set_shader_parameter("noise", s._noise)
	a.render_priority = -128
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	var n := s._node(q, a, Vector3.ZERO)
	n.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	nodes.append(n)
	return a


func _eye_at() -> Vector3:
	return arena.rig.cam.global_position if arena.rig.cam.is_inside_tree() else Vector3(0, 5, 20)


## Hướng tấm phẳng quay mặt về camera.
func _to_eye(at: Vector3) -> Basis:
	var d := at - _eye_at()
	return s._face(d.normalized() if d.length() > 0.1 else Vector3.FORWARD)


func _slam(by: Player, id: StringName, at: Vector3, r: float, dmg: float, shake := 1.3, c := Color(1.0, 0.78, 0.42)) -> void:
	arena.sound("giang", at, randf_range(0.9, 1.1))
	arena._quake(at, shake)
	s._lamp(at + Vector3(0, 2, 0), c, 4.5, 0.6)
	arena._ring(at + Vector3(0, 0.35, 0), Vector3.UP, r * 2.8, 0.6, c.b > c.r)
	s._patch(at, r * 1.15, s._mats["nut"], 5.0)
	s._dust(at, r * 0.8, int(8 + r * 2.0))
	s._debris(at, r * 0.6, int(6 + r * 2.0))
	if dmg > 0.0:
		s._crush(by, id, at, r, dmg)


## Tia sét gãy khúc từ a xuống b, có nhánh.
func bolt(a: Vector3, b: Vector3, w: float, mat: Material, life := 0.26, branches := 3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := _jag(Vector3.ZERO, b - a, 15, a.distance_to(b) * 0.045)
	var rad := PackedFloat32Array()
	for i in pts.size():
		rad.append(w * lerpf(0.75, 1.0, i / 14.0))
	var base := s._tube(st, pts, rad, 0, 6)
	for k in branches:
		var i := randi_range(3, 10)
		var end := pts[i] + (b - a) * randf_range(0.12, 0.28) + s._ball(1.0) * a.distance_to(b) * 0.16
		var sub := _jag(pts[i], end, 7, a.distance_to(b) * 0.02)
		var thin := PackedFloat32Array()
		for j in 7:
			thin.append(w * 0.5 * (1.0 - j / 6.5))
		base = s._tube(st, sub, thin, base, 5)
	var n := s._node(st.commit(), mat, a)
	s._add(null, [n], life, func(e: Dictionary, _dt: float) -> void:
		var k: float = e["t"] / life
		n.set_instance_shader_parameter("fade", (1.0 - k * k) * (1.0 if fmod(e["t"] * 28.0, 1.0) > 0.35 else 0.35)))


func _jag(a: Vector3, b: Vector3, n: int, j: float) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in n:
		var k := i / float(n - 1)
		o.append(a.lerp(b, k) + (s._ball(j) if i > 0 and i < n - 1 else Vector3.ZERO))
	return o


## Ống trơn, không sần như rễ cây.
func _pipe(st: SurfaceTool, pts: PackedVector3Array, rad: PackedFloat32Array, base: int, n := 10) -> int:
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var x := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		var y := d.cross(x)
		for k in n + 1:
			var o := x * cos(TAU * k / n) + y * sin(TAU * k / n)
			st.set_normal(o)
			st.set_uv(Vector2(float(k) / n, float(i) / pts.size()))
			st.add_vertex(pts[i] + o * rad[i])
	for i in pts.size() - 1:
		for k in n:
			var o := base + i * (n + 1) + k
			for j: int in [o, o + n + 1, o + n + 2, o, o + n + 2, o + 1]:
				st.add_index(j)
	return base + pts.size() * (n + 1)


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _meshes() -> void:
	# sen: ba lớp cánh
	var st := _st()
	var base := 0
	for ring in 3:
		var n: int = [7, 10, 13][ring]
		for k in n:
			for i in 9:
				for j in 7:
					var v := i / 8.0
					var x := j / 3.0 - 1.0
					var w := 0.30 * pow(sin(PI * clampf(pow(v, 0.75) * 0.93 + 0.07, 0.0, 1.0)), 0.8) * (1.0 + 0.10 * ring)
					st.set_color([Color(1.0, 0.86, 0.42), Color(0.10, 0.72, 0.95), Color(1.0, 0.20, 0.04)][ring])
					st.set_uv(Vector2(j / 6.0, v))
					st.set_uv2(Vector2(TAU * (k + 0.5 * (ring % 2)) / n, ring))
					st.set_normal(Vector3.UP)
					st.add_vertex(Vector3(x * w, v, -0.16 * x * x * sin(PI * v)))
			for i in 8:
				for j in 6:
					var o := base + i * 7 + j
					for q: int in [o, o + 7, o + 8, o, o + 8, o + 1]:
						st.add_index(q)
			base += 63
	g["sen"] = st.commit()
	# cột sáng, mặt cầu, sợi tơ dài 1 mét dọc -Z
	g["cot"] = s._lathe([[1.0, 0.0], [0.96, 0.25], [0.92, 0.5], [0.90, 0.75], [0.90, 1.0]], 28)
	var sp := SphereMesh.new()
	sp.radius = 1.0
	sp.height = 2.0
	sp.radial_segments = 36
	sp.rings = 18
	g["cau"] = sp
	st = _st()
	s._tube(st, PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -0.5), Vector3(0, 0, -1)]), PackedFloat32Array([0.05, 0.05, 0.05]), 0, 6)
	g["to"] = st.commit()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	g["tam"] = q
	st = _st()
	var c := Color.WHITE
	g["gio_xoay"] = s._lathe([[0.72, 0.0], [0.80, 0.25], [0.90, 0.5], [1.0, 0.75], [1.12, 1.0]], 48)
	# vòng sóng: mặt cắt đầu sóng cuộn ra ngoài, bán kính 1
	g["song"] = s._lathe([[0.72, 0.0], [0.80, 0.10], [0.88, 0.34], [0.94, 0.68], [0.985, 0.92], [1.03, 0.98], [1.06, 0.86], [1.035, 0.60], [1.02, 0.30], [1.05, 0.0]], 72)
	# oan hồn: áo choàng rách, đầu cúi
	st = _st()
	u._sect(st, [[2.6, -0.50, 0.04, 0.04], [1.9, -0.42, 0.22, 0.16], [1.1, -0.20, 0.36, 0.30], [0.45, 0.12, 0.42, 0.44], [0.05, 0.40, 0.46, 0.42], [-0.18, 0.62, 0.32, 0.34], [-0.36, 0.72, 0.29, 0.33], [-0.52, 0.70, 0.20, 0.26], [-0.58, 0.68, 0.01, 0.01]], 14, c)
	st.generate_normals()
	var gm := st.commit()
	st = _st()
	base = 0
	for x: float in [-1.0, 1.0]:
		base = s._tube(st, PackedVector3Array([Vector3(x * 0.28, 0.40, -0.15), Vector3(x * 0.42, 0.30, -0.50), Vector3(x * 0.34, 0.42, -0.95), Vector3(x * 0.30, 0.30, -1.20)]), PackedFloat32Array([0.12, 0.09, 0.05, 0.004]), base, 6)
		for i in 3:
			base = s._tube(st, PackedVector3Array([Vector3(x * 0.15 * i, -0.30, 0.35), Vector3(x * 0.2 * i, -0.45, 0.95 + 0.2 * i), Vector3(x * 0.16 * i, -0.30, 1.60 + 0.2 * i)]), PackedFloat32Array([0.14, 0.09, 0.004]), base, 5)
	st.commit(gm)
	g["quy"] = gm
	# cổng quỷ: hai trụ xương cong và xà ngang
	st = _st()
	base = 0
	for x: float in [-1.0, 1.0]:
		base = s._tube(st, PackedVector3Array([Vector3(x * 3.9, -0.3, 0), Vector3(x * 3.7, 1.8, 0), Vector3(x * 3.6, 4.0, 0), Vector3(x * 3.0, 6.0, 0), Vector3(x * 1.6, 7.4, 0), Vector3(0, 7.9, 0)]), PackedFloat32Array([0.62, 0.48, 0.44, 0.42, 0.38, 0.40]), base, 9)
		for i in 5:
			var y := 1.4 + i * 1.25
			var o := Vector3(x * (3.75 - 0.05 * i * i), y, 0)
			base = s._tube(st, PackedVector3Array([o, o + Vector3(x * 0.7, 0.35, 0.1), o + Vector3(x * 1.1, 1.1, 0.0)]), PackedFloat32Array([0.24, 0.16, 0.01]), base, 6)
	st.generate_tangents()
	g["cong"] = st.commit()
	# lò đan, miệng quay xuống
	g["lo"] = s._lathe([[3.25, 0.0], [3.35, 0.0], [3.42, 0.22], [3.20, 0.42], [2.95, 0.60], [3.15, 1.10], [3.30, 1.80], [3.20, 2.60], [2.80, 3.30], [2.10, 3.80], [1.20, 4.05], [0.001, 4.12]], 48)
	st = _st()
	base = 0
	for i in 3:
		var a := TAU * i / 3.0
		var o := Vector3(sin(a), 0, cos(a))
		base = s._tube(st, PackedVector3Array([o * 1.9 + Vector3(0, 3.3, 0), o * 2.45 + Vector3(0, 3.9, 0), o * 2.55 + Vector3(0, 4.5, 0), o * 2.40 + Vector3(0, 5.0, 0), o * 2.62 + Vector3(0, 5.25, 0), o * 2.62 + Vector3(0, 5.30, 0)]), PackedFloat32Array([0.62, 0.52, 0.34, 0.27, 0.40, 0.02]), base, 10)
	for x: float in [-1.0, 1.0]:
		var ear := PackedVector3Array()
		var er := PackedFloat32Array()
		for i in 13:
			var a := PI * i / 12.0
			ear.append(Vector3(x * (3.15 + sin(a) * 1.15), 1.55 - cos(a) * 0.75, 0))
			er.append(0.20)
		base = s._tube(st, ear, er, base, 8)
	for i in 18:
		var a := TAU * i / 18.0
		var o := Vector3(sin(a), 0, cos(a))
		base = s._tube(st, PackedVector3Array([o * 3.15 + Vector3(0, 2.1, 0), o * 3.42 + Vector3(0, 2.1, 0), o * 3.46 + Vector3(0, 2.1, 0)]), PackedFloat32Array([0.16, 0.12, 0.01]), base, 8)
	st.generate_tangents()
	g["chan_lo"] = st.commit()
	# núi trong tranh
	var f := FastNoiseLite.new()
	f.seed = 11
	f.frequency = 0.32
	f.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	st = _st()
	for i in 17:
		for j in 29:
			var v := i / 16.0
			var a := TAU * j / 28.0
			var o := Vector3(sin(a), 0, cos(a))
			var r := 2.7 * pow(1.0 - v * v, 0.55) * (1.0 - 0.38 * v)
			var k := f.get_noise_3d(o.x * 3.0, v * 5.0, o.z * 3.0)
			st.set_uv(Vector2(a, v))
			st.add_vertex(o * r * (1.0 + 0.55 * k) + Vector3(0.7 * v * v, v * 7.4 + k * 0.9 * v, 0))
	for i in 16:
		for j in 28:
			var o := i * 29 + j
			for k: int in [o, o + 29, o + 30, o, o + 30, o + 1]:
				st.add_index(k)
	st.generate_normals()
	st.generate_tangents()
	g["nui"] = st.commit()
	# cuộn tranh và nét mực
	var sc := PlaneMesh.new()
	sc.size = Vector2(34.0, 8.0)
	sc.subdivide_width = 60
	sc.orientation = PlaneMesh.FACE_Z
	g["tranh"] = sc
	var pl := PlaneMesh.new()
	pl.size = Vector2.ONE
	pl.subdivide_width = 12
	pl.orientation = PlaneMesh.FACE_Z
	g["net"] = pl


# ---------- Bạch Hổ Liệt Không ----------

## Bạch hổ cao như núi hiện ra giữa giông: mắt cháy trong mây trước, rồi thân hình; hút mây trời vào họng,
## gầm rung đất, vung vuốt phải, vuốt trái, cuối cùng chồm lên bổ cả hai vuốt xé trời.
func _tiger(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 3.0
	const BIG := 6.2
	const REACH := 9.1
	var at := s._spot(by, dir, t, 20.0)
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	s._omen(by, at, 0.0, 4.6, m["may_trang"], 12.0)
	if by == arena.me:
		by.rig.gaze(BachHo.END - 1.0, 1.55, 0.06)
	# của mình thì hổ đứng sau lưng địch, quay mặt về mình; của địch thì hổ sừng sững sau lưng nó
	var way := (-flat * 0.93 - _right(flat) * 0.36).normalized() if by == arena.me else flat
	var ho := BachHo.new(s._noise)
	s.add_child(ho)
	ho.fade(0.0)
	var trail := s._node(null, m["vet_vuot"], Vector3.ZERO)
	trail.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	var nodes: Array = [ho, trail]
	var scr := _screen(nodes)
	var home := at - way * REACH
	scr.set_shader_parameter("far_tint", Vector3(0.060, 0.078, 0.100))
	ho.moon(Vector3(0, 0.62, 0) - way * 0.78)
	var face := -flat if by == arena.me else flat
	var sky := u._moon(at, face, nodes)
	sky.set_shader_parameter("deep", Vector3(0.036, 0.048, 0.066))
	sky.set_shader_parameter("mist", Vector3(0.215, 0.250, 0.300))
	sky.set_shader_parameter("shine", Vector3(0.66, 0.74, 0.84))
	# gió xoáy quấn quanh chân
	var gale := ShaderMaterial.new()
	gale.shader = load("res://shaders/gio_xoay.gdshader")
	gale.set_shader_parameter("noise", s._noise)
	var winds: Array[MeshInstance3D] = []
	for i in 3:
		winds.append(s._node(g["gio_xoay"], gale, home))
		winds[i].extra_cull_margin = 30.0
		nodes.append(winds[i])
	var e0 := {"n": 0, "lock": 0, "b": at, "a": home, "go": home, "p": home, "to": t, "way": way, "way0": way, "way1": way, "t0": 0.0, "span": 1.0, "last": 0.0, "flash": 0.0, "bolt": 0}
	var tail: Array[Dictionary] = []          # vị trí các đầu vuốt qua từng nhịp nhỏ
	s._add(by, nodes, BachHo.END, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var gone := smoothstep(5.35, 6.0, now)
		ho.fade(smoothstep(0.50, 1.15, now) * (1.0 - gone))
		scr.set_shader_parameter("storm", smoothstep(0.0, 0.6, now) * (1.0 - smoothstep(5.2, 6.0, now)))
		# chớp sau lưng hổ
		if e0["bolt"] < 4 and now > [0.32, 0.86, BachHo.ROARS, BachHo.HIT[2]][e0["bolt"]]:
			var x: float = [-1.0, 1.0, -0.6, 0.7][e0["bolt"]]
			e0["bolt"] += 1
			e0["flash"] = 1.0
			var far: Vector3 = s.ground(e0["p"] - e0["way"] * 16.0 + _right(e0["way"]) * x * randf_range(13.0, 20.0))
			bolt(far + Vector3(randf_range(-6, 6), 34, 0), far, 0.42, m["sao"], 0.40, 5)
			arena.sound("loi", far, 0.8)
		e0["flash"] = maxf(e0["flash"] - dt * 3.2, 0.0)
		scr.set_shader_parameter("flash", e0["flash"])
		sky.set_shader_parameter("flash", e0["flash"])
		sky.set_shader_parameter("fade", smoothstep(0.0, 0.7, now) * (1.0 - smoothstep(5.2, 6.0, now)))
		gale.set_shader_parameter("fade", smoothstep(0.6, 1.4, now) * (1.0 - gone) * (0.65 + 0.6 * exp(-absf(now - BachHo.ROARS - 0.3) * 2.5)))
		for i in 3:
			winds[i].transform = Transform3D(Basis(Vector3.UP, now * [3.6, -0.0, 5.0][i] + now * 2.0 * i).scaled(Vector3([9.5, 7.0, 12.0][i], [5.5, 9.0, 3.0][i], [9.5, 7.0, 12.0][i])), e0["p"])
		var press := smoothstep(BachHo.INHALE, BachHo.ROARS, now) * (1.0 - gone)
		ho.power(clampf(0.35 * press + 0.65 * exp(-absf(now - BachHo.ROARS - 0.2) * 3.5) + 0.8 * e0["flash"] * press, 0.0, 1.2))
		var mouth: Vector3 = ho.transform * ho.maw
		# mắt cháy hiện ra trước thân hình
		if now > 0.12 and gone < 0.5:
			for q in ho.eyes:
				var p: Vector3 = ho.transform * q
				for j in 2:
					s.bit(4, p + s._ball(0.22), e0["way"] * -1.5 + Vector3(0, randf_range(0.6, 3.2), 0) + s._ball(0.9), randf_range(0.18, 0.42), 0.50, 0.06, Color(0.45, 0.82, 1.0, 0.55), 0.6)
		# sương giông cuộn dưới chân và quanh thân
		if randf() < dt * 60.0:
			var o := s._ball(1.0)
			s.bit(1, s.ground(e0["p"] + Vector3(o.x, 0, o.z).normalized() * randf_range(7.0, 12.0)) + Vector3(0, 0.8 + absf(o.y) * 1.6, 0), Vector3(o.z, 0.10, -o.x).normalized() * 11.0, 1.1, 2.6, 6.0, Color(0.44, 0.43, 0.42, 0.50), 0.5)
		if gone > 0.0:
			s.bit(1, e0["p"] + s._ball(7.0) + Vector3(0, 7.0, 0), Vector3(0, 3.0, 0), 1.0, 3.0, 6.0, Color(0.72, 0.84, 1.0, 0.45), 0.8)
		# thôn thiên: mây trời xoáy vào họng
		if now > BachHo.INHALE and now < BachHo.ROARS - 0.06:
			if not e.has("draw"):
				e["draw"] = true
				arena.sound("gio", mouth, 0.62)
			for i in 4:
				var a := randf() * TAU
				var from: Vector3 = mouth + e0["way"] * randf_range(2.0, 9.0) + Vector3(sin(a) * 11.0, 4.0 + cos(a) * 9.0, 0)
				var life := randf_range(0.30, 0.48)
				s.bit(1 if i < 3 else 4, from, (mouth - from) / life + (mouth - from).cross(e0["way"]) * 0.8, life, 3.4 if i < 3 else 0.5, 0.35, Color(0.78, 0.88, 1.0, 0.75), 0.0)
		if now > BachHo.ROARS and not e.has("roar"):
			e["roar"] = true
			arena.sound("gam", mouth, 0.66)
			arena.sound("giang", mouth, 0.8)
			arena._quake(at, 2.2)
			for i in 40:
				var a := TAU * i / 40.0
				var o := Vector3(sin(a), 0, cos(a))
				s.bit(1, s.ground(at + o * 2.0) + Vector3(0, 0.6, 0), o * randf_range(13.0, 20.0) + Vector3(0, 1.0, 0), 1.3, 1.6, 5.0, Color(0.62, 0.66, 0.70, 0.75), 1.8)
			# uy áp: ai đứng gần cũng nặng chân
			for d in inside(by, at, 14.0, 20.0):
				if d is Player:
					(d as Player).slow(0.7)
		if now > BachHo.ROARS and now < BachHo.ROARS + 0.42:
			if now > e.get("wave", 0.0):
				e["wave"] = now + 0.10
				arena._ring(mouth + e0["way"] * 1.5, (e0["way"] + Vector3(0, -0.35, 0)).normalized(), 24.0, 0.75, true)
				arena._quake(at, 1.0)
			for i in 3:
				s.bit(1, mouth, (e0["way"] + Vector3(0, -0.45, 0) + s._ball(0.45)).normalized() * randf_range(20.0, 32.0), 0.7, 1.0, 5.5, Color(0.80, 0.90, 1.0, 0.40), 1.6)
		# chọn chỗ cào ngay khi nhấc vuốt, nên thấy vuốt giơ lên mà chạy là thoát
		var i: int = e0["lock"]
		if i < 3 and now >= BachHo.LOCK[i]:
			e0["lock"] = i + 1
			if is_instance_valid(e0["to"]) and e0["to"].alive() and (e0["to"].global_position - by.global_position).length() < 30.0:
				e0["b"] = s.ground(e0["to"].global_position)
			var to := Vector3(e0["b"].x - e0["p"].x, 0, e0["b"].z - e0["p"].z)
			e0["way0"] = e0["way"]
			if to.length() > 1.0:
				e0["way1"] = to.normalized()
			e0["a"] = e0["p"]
			e0["go"] = e0["b"] - e0["way1"] * REACH
			e0["t0"] = now
			e0["span"] = BachHo.HIT[i] - now - 0.06
			warn(by, e0["b"], R * (1.0 if i < 2 else 1.25), BachHo.HIT[i] - now)
			arena.sound("gam" if i == 2 else "gio", mouth, 0.85 if i == 2 else 0.9)
		var k := smoothstep(0.0, 1.0, (now - e0["t0"]) / e0["span"])
		var pos: Vector3 = s.ground((e0["a"] as Vector3).lerp(e0["go"], k))
		var speed: float = Vector2(pos.x - e0["p"].x, pos.z - e0["p"].z).length() / maxf(dt, 0.001)
		ho.walk = lerpf(ho.walk, clampf(speed / 6.0, 0.0, 1.0), 1.0 - exp(-10.0 * dt))
		ho.gait += dt * (3.0 + speed * 0.5)
		e0["p"] = pos
		e0["way"] = (e0["way0"] as Vector3).slerp(e0["way1"], clampf(k * 1.4, 0.0, 1.0)).normalized() if (e0["way0"] as Vector3).dot(e0["way1"]) > -0.98 else e0["way1"]
		ho.transform = Transform3D(s._face(e0["way"]).scaled(Vector3.ONE * BIG), pos)
		# chia nhỏ nhịp để vệt vuốt cong mượt dù máy chạy chậm
		var before: float = e0["last"]
		e0["last"] = now
		var n := e0["n"] as int
		if n < 3 and now > BachHo.HIT[n] - BachHo.STRIKE or n > 0 and now < BachHo.HIT[n - 1] + 0.14:
			var x := maxf(before, now - 0.1)
			while x < now:
				x = minf(x + 0.008, now)
				ho.pose(x)
				var h := n if n < 3 and now > BachHo.HIT[n] - BachHo.STRIKE else n - 1
				var pts: Array[Vector3] = []
				for side: int in _hands(h):
					for p: Vector3 in ho.tips[side]:
						pts.append(ho.transform * p)
				tail.append({"t": x, "h": h, "p": pts})
		ho.pose(now)
		_streaks(trail, tail, now, 0.46)
		if n < 3 and now > BachHo.LOCK[n]:
			s._danger(e, e0["b"], Vector3.UP, 0.0, R * (1.0 if n < 2 else 1.25))
			for side: int in _hands(n):
				# linh khí dồn về vuốt đang giơ
				var p: Vector3 = ho.transform * (ho.tips[side][randi() % 4] as Vector3)
				var o := s._ball(3.5)
				s.bit(4, p + o, -o * 2.6, 0.36, 0.55, 0.06, Color(0.62, 0.90, 1.0, 1.0), 0.0)
		if n < 3 and now >= BachHo.HIT[n]:
			e0["n"] = n + 1
			e.erase("danger")
			var hit: Vector3 = e0["b"]
			var r := R * (1.0 if n < 2 else 1.25)
			var lean := Vector3(e0["way"]).rotated(Vector3.UP, [1.15, -1.15, 0.0][n])
			arena.sound("sword", hit, 0.5)
			arena.sound("kiem_tran", hit, 0.6)
			for spark in 26:
				s.bit(4, hit + Vector3(0, 0.5, 0), (lean + s._ball(0.9) + Vector3(0, 0.6, 0)) * randf_range(8.0, 20.0), randf_range(0.3, 0.7), 0.34, 0.04, Color(0.88, 0.95, 1.0, 1.0), 1.4, 9.0)
			_gouge(hit, lean, 9.0 if n < 2 else 13.0)
			if n == 2:
				_gouge(hit, lean.rotated(Vector3.UP, 0.75), 10.0)
				_rift(hit + Vector3(0, 11.0, 0) - e0["way"] * 3.0)
			_slam(by, &"bach_ho", hit, r * (0.8 if n < 2 else 1.3), 0.0, 1.3 if n < 2 else 2.4, Color(0.65, 0.85, 1.0))
			for d in inside(by, hit, r):
				if s._strike(d, by, &"bach_ho", [30.0, 32.0, 46.0][n], lean, true):
					by.hero.hitstop(0.06 if n < 2 else 0.12)
					if n == 2 and d is Player:
						(d as Player).toss(0.6))


## Bên vuốt dùng cho từng nhát: phải, trái, cả hai.
func _hands(n: int) -> Array:
	return [[1], [0], [0, 1]][clampi(n, 0, 2)]


## Vệt sáng theo từng đầu vuốt, cũ thì mảnh và tắt dần.
func _streaks(node: MeshInstance3D, tail: Array[Dictionary], now: float, wide := 0.17) -> void:
	const LAST := 0.24
	while not tail.is_empty() and now - tail[0]["t"] > LAST:
		tail.pop_front()
	if tail.size() < 2:
		node.mesh = null
		return
	var st := _st()
	var eye := _eye_at()
	var any := false
	for i in tail.size() - 1:
		var a: Dictionary = tail[i]
		var b: Dictionary = tail[i + 1]
		if a["h"] != b["h"]:
			continue
		var ka: float = 1.0 - (now - a["t"]) / LAST
		var kb: float = 1.0 - (now - b["t"]) / LAST
		for j in a["p"].size():
			var pa: Vector3 = a["p"][j]
			var pb: Vector3 = b["p"][j]
			var side := (pb - pa).cross(eye - pa)
			if side.length() < 0.0001:
				continue
			side = side.normalized() * wide
			any = true
			for q: Array in [[pa, ka, -1.0], [pb, kb, -1.0], [pb, kb, 1.0], [pa, ka, -1.0], [pb, kb, 1.0], [pa, ka, 1.0]]:
				st.set_uv(Vector2(q[1], q[2] * 0.5 + 0.5))
				st.add_vertex(q[0] + side * q[2] * q[1])
	node.mesh = st.commit() if any else null


## Bốn rãnh cào hằn trên đất, chạy theo hướng vuốt.
func _gouge(at: Vector3, flat: Vector3, size: float) -> void:
	var a := s._patch(at, size * 0.5, m["ranh"], 4.0, 0.09)
	# tấm phủ nằm theo trục thế giới nên phải xoay toạ độ vẽ thay vì xoay lưới
	var st := SurfaceTool.new()
	st.create_from(a.mesh, 0)
	var d := st.commit_to_arrays()
	var uv: PackedVector2Array = d[Mesh.ARRAY_TEX_UV]
	var side := _right(flat)
	for i in uv.size():
		var w := Vector3(uv[i].x * 2.0 - 1.0, 0, uv[i].y * 2.0 - 1.0) * 1.42
		uv[i] = Vector2(w.dot(flat) * 0.5 + 0.5, w.dot(side) * 0.8 + 0.5)
	d[Mesh.ARRAY_TEX_UV] = uv
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
	a.mesh = o


## Trời bị cào rách: bốn vết dài mở ra, bên trong là đêm sao, rồi khép lại.
func _rift(at: Vector3) -> void:
	const LIFE := 1.5
	var n := s._node(g["tam"], m["rach"], at)
	n.sorting_offset = -30.0
	s._add(null, [n], LIFE, func(e: Dictionary, _dt: float) -> void:
		var k: float = e["t"] / LIFE
		var f := _to_eye(at) * Basis(Vector3.BACK, -0.62)
		n.transform = Transform3D(f.scaled_local(Vector3(17.0, 7.0, 1.0)), at)
		n.set_instance_shader_parameter("head", clampf(e["t"] / 0.14, 0.0, 1.0))
		n.set_instance_shader_parameter("age", k))


## Ba vết cào song song.
func _claw(at: Vector3, flat: Vector3, size: float, mat: Material, flip := 0) -> void:
	for i in 3:
		var n := s._node(arena._crescent(), mat, at)
		n.transform = Transform3D((s._face(flat) * Basis(Vector3.BACK, (0.95 if flip % 2 == 0 else -0.95))).scaled(Vector3(size, size, size)), at + Vector3(0, (i - 1) * size * 0.17, 0) + _right(flat) * (i - 1) * size * 0.13)
		s._add(null, [n], 0.55, func(e: Dictionary, _dt: float) -> void:
			var k: float = e["t"] / 0.55
			n.position += flat * _dt * 3.0
			n.set_instance_shader_parameter("head", clampf(k * 5.0 - i * 0.25, 0.0, 1.0) * 1.05)
			n.set_instance_shader_parameter("fade", 1.0 - k * k))


# ---------- Huyền Vũ Trấn Hải ----------

const V_ROAR := 1.20
const V_HIT := 2.05             # hai chân trước giáng xuống, sóng bắt đầu lan
const V_END := 5.4


func _turtle(by: Player, dir: Vector3, t: Node3D) -> void:
	const BIG := 5.0
	const R := 24.0
	const SPEED := 14.0
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	var at := s._spot(by, dir, t, 20.0)
	# của mình thì Huyền Vũ trồi lên sau lưng địch, quay mặt về mình; của địch thì sừng sững sau lưng nó
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var home := s.ground(at - f * 17.0 if by == arena.me else by.global_position - flat * 12.0)
	var foot := s.ground(home + f * 7.5)
	s._omen(by, at, 0.0, 4.6, u._m["may_lam"], 32.0)
	if by == arena.me:
		by.rig.gaze(V_END - 1.0, 1.85, 0.07)
	arena.sound("nuoc", foot, 0.6)
	var vu := HuyenVu.new(s._noise)
	s.add_child(vu)
	vu.fade(0.0)
	vu.moon(Vector3(0, 0.62, 0) - f * 0.70 + side * 0.35)
	vu.fill(3.7)
	var nodes: Array = [vu]
	var scr := _screen(nodes)
	scr.set_shader_parameter("far_tint", Vector3(0.036, 0.062, 0.090))
	scr.set_shader_parameter("cast", Vector3(0.40, 0.52, 0.68))
	var sky := u._moon(at, f, nodes)
	sky.set_shader_parameter("deep", Vector3(0.018, 0.034, 0.054))
	sky.set_shader_parameter("mist", Vector3(0.105, 0.170, 0.225))
	sky.set_shader_parameter("shine", Vector3(0.42, 0.62, 0.78))
	var veil := u._veil(at, f, side, nodes)
	veil.set_shader_parameter("low", Vector3(0.040, 0.070, 0.098))
	veil.set_shader_parameter("high", Vector3(0.20, 0.31, 0.39))
	veil.set_shader_parameter("shine", Vector3(0.48, 0.74, 0.92))
	var wave := s._node(g["song"], m["song"], foot)
	wave.visible = false
	nodes.append(wave)
	var pool := {"n": s._patch(home + f * 3.0, 13.0, s._mats["ao"], V_END - 0.2, 0.10)}
	var e0 := {"flash": 0.0}
	s._add(by, nodes, V_END, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var gone := smoothstep(V_END - 1.0, V_END - 0.1, now)
		var rise := smoothstep(0.22, V_ROAR, now)
		scr.set_shader_parameter("storm", 0.92 * smoothstep(0.0, 0.6, now) * (1.0 - gone))
		sky.set_shader_parameter("fade", smoothstep(0.0, 0.7, now) * (1.0 - gone))
		veil.set_shader_parameter("fade", 0.7 * smoothstep(0.3, 1.2, now) * (1.0 - gone))
		e0["flash"] = maxf(e0["flash"] - dt * 2.8, 0.0)
		scr.set_shader_parameter("flash", e0["flash"] * 0.6)
		for x: ShaderMaterial in [sky, veil]:
			x.set_shader_parameter("flash", 0.7 * e0["flash"])
		if is_instance_valid(pool["n"]):
			pool["n"].set_instance_shader_parameter("fade", smoothstep(0.1, 0.6, now) * (1.0 - gone))
		# ---- diễn xuất ----
		var roar := smoothstep(V_ROAR - 0.10, V_ROAR + 0.10, now) * (1.0 - smoothstep(V_ROAR + 0.35, V_ROAR + 0.6, now))
		var draw := smoothstep(V_ROAR + 0.25, V_HIT - 0.16, now) * (1.0 - smoothstep(V_HIT - 0.11, V_HIT, now))
		var after := exp(-(now - V_HIT) * 4.5) if now > V_HIT else 0.0
		var lunge := smoothstep(V_HIT + 0.25, V_HIT + 0.45, now) * (1.0 - smoothstep(V_HIT + 1.2, V_HIT + 1.9, now))
		vu.fade(smoothstep(0.15, 0.45, now) * (1.0 - gone))
		vu.power(0.42 + 0.80 * roar + 0.45 * draw + 1.1 * after + 0.35 * lunge)
		vu.transform = Transform3D(s._face(f).scaled(Vector3.ONE * BIG), home + Vector3(0, -17.0 * (1.0 - rise) - 2.5 * gone, 0))
		vu.pose({"now": now, "pitch": 0.05 * roar + 0.25 * draw - 0.06 * after, "lift": 0.10 * draw - 0.07 * after, "neck": 0.16 * roar + 0.02 * draw - 0.12 * after, "reach": 0.5 * roar + 0.4 * after, "nod": 0.04 * roar - 0.24 * draw - 0.08 * after - 0.05, "turn": 0.16 * sin(now * 1.3 + 2.4) * (1.0 - draw),
			"open": maxf(maxf(roar, 0.65 * draw), 0.22 + 0.5 * after), "step": [draw, draw * 0.86], "coil": smoothstep(V_ROAR, V_HIT, now) * (1.0 - smoothstep(V_HIT + 0.2, V_HIT + 0.35, now)), "strike": lunge, "hiss": maxf(maxf(0.30, 0.7 * roar), lunge)})
		# ---- nước dạt ra khi trồi lên, hàn khí là là mặt đất ----
		if now < V_ROAR + 0.2:
			for i in 5:
				var a := randf() * TAU
				var o := side * sin(a) * 9.5 + f * cos(a) * 11.0
				s.bit(2, s.ground(home + o * randf_range(0.7, 1.05)) + Vector3(0, 0.2, 0), o.normalized() * 3.5 + Vector3(0, randf_range(6.0, 14.0) * (0.4 + rise), 0), randf_range(0.8, 1.3), 1.1, 2.8, Color(0.50, 0.72, 0.84, 0.65), 0.6, 11.0)
			if rise > 0.35 and rise < 0.98:
				# nước chảy tràn khỏi vành mai
				for i in 4:
					var a := randf() * TAU
					s.bit(2, vu.transform * Vector3(sin(a) * 1.7, 1.05, cos(a) * 2.05), Vector3(0, -2.0, 0), 0.9, 0.8, 1.6, Color(0.55, 0.78, 0.90, 0.6), 0.4, 14.0)
		if randf() < dt * 45.0 and gone < 0.6:
			var a := randf() * TAU
			var o := side * sin(a) + f * cos(a)
			s.bit(1, s.ground(home + f * 4.0 + o * randf_range(5.0, 17.0)) + Vector3(0, 0.5, 0), o * randf_range(1.0, 2.5) + Vector3(0, 0.12, 0), 2.2, 3.2, 6.5, Color(0.46, 0.62, 0.74, 0.30), 0.3)
		if randf() < dt * 14.0 and now > V_ROAR and gone < 0.4:
			s.bit(4, vu.transform * Vector3(randf_range(-1.3, 1.3), 2.2, randf_range(-1.2, 1.4)), Vector3(0, 1.2, 0) + s._ball(0.8), 1.4, 0.22, 0.04, Color(0.45, 0.85, 1.0, 0.9), 0.4)
		var mouth: Vector3 = vu.transform * vu.maw
		if now > V_ROAR and not e.has("roar"):
			e["roar"] = true
			e0["flash"] = 1.0
			arena.sound("rong", mouth, 0.5)
			arena.sound("gam", mouth, 0.55)
			arena._quake(at, 2.0)
		if now > V_ROAR and now < V_ROAR + 0.45:
			if now > e.get("ring", 0.0):
				e["ring"] = now + 0.14
				arena._ring(mouth - f * 16.0, f, 34.0, 0.8, true)   # sau lưng, để không che mặt
			for i in 2:
				s.bit(1, mouth, (f + Vector3(0, -0.75, 0) + s._ball(0.4)).normalized() * randf_range(14.0, 24.0), 0.8, 0.8, 3.6, Color(0.62, 0.84, 0.98, 0.20), 1.6)
		# rắn phun hàn khí
		if lunge > 0.5 and now < V_HIT + 1.3:
			var from: Vector3 = vu.transform * vu.bite
			var to := (at + Vector3(0, 1.0, 0) - from).normalized()
			for i in 3:
				s.bit(1 if i else 4, from, (to + s._ball(0.16)).normalized() * randf_range(16.0, 26.0), 0.75, 0.6 if i else 0.3, 3.6 if i else 0.1, Color(0.62, 0.88, 1.0, 0.42 if i else 0.9), 0.9)
			if not e.has("spit"):
				e["spit"] = true
				arena.sound("gio", from, 1.25)
		if now < V_HIT:
			s._danger(e, foot, Vector3.UP, 0.0, 8.0)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			e0["flash"] = 1.0
			_slam(by, &"huyen_vu", foot, 7.0, 0.0, 2.6, Color(0.35, 0.75, 1.0))
			arena.sound("nuoc_vo", foot, 0.6)
			arena.sound("no", foot, 0.6)
			by.guard(80.0, 6.0)
			wave.visible = true
			for p: Vector3 in vu.paws:
				var q := s.ground(vu.transform * p)
				for i in 16:
					var a := TAU * i / 16.0
					s.bit(2, q + Vector3(sin(a), 0.3, cos(a)), Vector3(sin(a) * 6.0, randf_range(6.0, 12.0), cos(a) * 6.0), 1.0, 0.9, 2.6, Color(0.66, 0.86, 0.96, 0.8), 0.8, 11.0)
		# ---- vòng sóng ----
		var r := 3.0 + (now - V_HIT) * SPEED
		var h := 3.1 * (1.0 - smoothstep(R * 0.60, R, r))
		wave.visible = r < R
		wave.transform = Transform3D(Basis.from_scale(Vector3(r, maxf(h * 1.15, 0.05), r)), foot)
		wave.set_instance_shader_parameter("fade", 1.0 - smoothstep(R * 0.75, R, r))
		if r < R:
			for i in 6:
				var a := randf() * TAU
				var o := Vector3(sin(a), 0, cos(a))
				s.bit(2, s.ground(foot + o * r) + Vector3(0, h * randf_range(0.7, 1.1), 0), o * SPEED * 0.8 + Vector3(0, randf_range(1.0, 3.5), 0), 0.7, 0.6, 1.9, Color(0.66, 0.86, 0.95, 0.75), 1.0, 8.0)
			for d in s._others(by):
				var to: Vector3 = d.global_position - foot
				var far := Vector2(to.x, to.z).length()
				# nhảy cao hơn đầu sóng thì thoát
				if not e["hit"].has(d) and far < r + 0.5 and far > r - SPEED * dt - 2.5 and d.global_position.y - arena.height(d.global_position.x, d.global_position.z) < h * 0.6:
					e["hit"].append(d)
					if s._strike(d, by, &"huyen_vu", 74.0, Vector3(to.x, 0, to.z).normalized(), true) and d is Player:
						(d as Player).toss(0.7)
						(d as Player).slow(2.0))


# ---------- Côn Bằng Phù Dao ----------

const K_LEAP := 0.35               # Côn phá biển mây
const K_LOCK := 1.65               # vòng báo hiện ra, chỗ đánh đã chốt
const K_TURN := 2.05               # hóa hình
const K_CRY := 2.62
const K_GALE := 3.0                # nhịp quạt cánh đầu tiên
const K_STEP := 0.58
const K_DONE := 6.0


## Côn khổng lồ phá biển mây nhảy vọt qua trời, tới đỉnh thì vòi rồng nước nổ tung, Bằng xòe cánh hiện ra, quạt bốn nhịp cuồng phong rồi lướt qua đầu.
func _kunpeng(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 11.0
	const FISH := 3.3
	const BIRD := 3.3
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	var at := s._spot(by, dir, t, 22.0)
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var home := s.ground(at - f * 20.0)
	var top := home + Vector3(0, 15.5, 0)
	s._omen(by, at, 0.0, 4.7, m["may_gio"], 32.0)
	if by == arena.me:
		by.rig.gaze(K_DONE - 0.9, 1.85, 0.10)
	var con := CaCon.new(s._noise)
	var bang := DaiBang.new(s._noise)
	var glow := Vector3(0, 0.62, 0) - f * 0.70 + side * 0.30
	for x: Node3D in [con, bang]:
		s.add_child(x)
	con.fade(0.0)
	con.moon(glow)
	con.fill(2.6)
	bang.fade(0.0)
	bang.moon(glow)
	bang.fill(3.7)
	bang.visible = false
	var nodes: Array = [con, bang]
	var scr := _screen(nodes)
	scr.set_shader_parameter("far_tint", Vector3(0.034, 0.058, 0.090))
	scr.set_shader_parameter("cast", Vector3(0.40, 0.52, 0.70))
	var sky := u._moon(at, f, nodes)
	sky.set_shader_parameter("deep", Vector3(0.016, 0.030, 0.054))
	sky.set_shader_parameter("mist", Vector3(0.085, 0.150, 0.225))
	sky.set_shader_parameter("shine", Vector3(0.36, 0.58, 0.80))
	var veil := u._veil(at, f, side, nodes)
	veil.set_shader_parameter("low", Vector3(0.036, 0.066, 0.100))
	veil.set_shader_parameter("high", Vector3(0.17, 0.29, 0.40))
	veil.set_shader_parameter("shine", Vector3(0.44, 0.72, 0.96))
	# vòi rồng nước ba lớp và quầng nổ, che trọn lúc đổi hình
	var swirl := ShaderMaterial.new()
	swirl.shader = load("res://shaders/hoa_hinh.gdshader")
	swirl.set_shader_parameter("noise", s._noise)
	var tubes: Array[MeshInstance3D] = []
	for i in 3:
		tubes.append(s._node(g["gio_xoay"], swirl, home))
		tubes[i].extra_cull_margin = 40.0
		tubes[i].sorting_offset = 30.0
		tubes[i].set_instance_shader_parameter("turn", i * 0.37)
		nodes.append(tubes[i])
	var blast := ShaderMaterial.new()
	blast.shader = load("res://shaders/loe_sang.gdshader")
	blast.set_shader_parameter("noise", s._noise)
	var q0 := QuadMesh.new()
	q0.size = Vector2.ONE * 62.0
	var star := s._node(q0, blast, top)
	star.extra_cull_margin = 40.0
	star.sorting_offset = 60.0
	star.visible = false
	nodes.append(star)
	arena.sound("gio", home, 0.7)
	var e0 := {"tick": 0, "flash": 0.0, "ph": 0.0, "bolt": 0}
	s._add(by, nodes, K_DONE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var gone := smoothstep(K_DONE - 0.9, K_DONE - 0.1, now)
		scr.set_shader_parameter("storm", 0.92 * smoothstep(0.0, 0.6, now) * (1.0 - gone))
		sky.set_shader_parameter("fade", smoothstep(0.0, 0.7, now) * (1.0 - gone))
		veil.set_shader_parameter("fade", 0.75 * smoothstep(0.2, 1.0, now) * (1.0 - gone))
		e0["flash"] = maxf(e0["flash"] - dt * 2.4, 0.0)
		scr.set_shader_parameter("flash", e0["flash"] * 0.7)
		for x: ShaderMaterial in [sky, veil]:
			x.set_shader_parameter("flash", 0.7 * e0["flash"])
		# biển mây dưới chân trời, chỗ Côn nhô lên
		if now < K_TURN + 0.3 and randf() < dt * 80.0:
			var o := side * randf_range(-24.0, 16.0) + f * randf_range(-5.0, 4.0)
			s.bit(1, s.ground(home + o) + Vector3(0, randf_range(0.2, 2.0), 0), side * randf_range(1.0, 3.0) + Vector3(0, 0.6, 0), 1.9, 4.5, 8.5, Color(0.42, 0.58, 0.74, 0.34), 0.3)
		# ---- Côn ----
		var k := clampf((now - K_LEAP) / (K_TURN - K_LEAP + 0.10), 0.0, 1.0)
		var ease := 1.0 - pow(1.0 - k, 1.55)
		var a := lerpf(-1.42, 0.04, ease)
		var pos := home + side * (sin(a) * 23.0) + Vector3(0, cos(a) * 25.0 - 9.5, 0)
		if now < K_TURN + 0.32:
			var way := (side * cos(a) * 23.0 - Vector3.UP * sin(a) * 25.0 + f * lerpf(5.0, 17.0, ease)).normalized()
			var shrink := 1.0 - 0.25 * smoothstep(K_TURN - 0.05, K_TURN + 0.30, now)
			con.transform = Transform3D(Basis.looking_at(way, (Vector3.UP + f * 0.55).normalized()).scaled(Vector3.ONE * FISH * shrink), pos)
			e0["ph"] += dt * lerpf(6.5, 3.0, ease)
			con.pose({"ph": e0["ph"], "swim": lerpf(1.1, 0.55, ease), "arch": lerpf(0.2, 0.85, ease), "open": 0.10 + 0.75 * smoothstep(1.15, 1.5, now), "row": lerpf(-0.5, 0.75, ease), "sweep": lerpf(0.9, 0.1, ease), "bank": -0.35 * ease})
			con.fade(smoothstep(K_LEAP, K_LEAP + 0.30, now) * (1.0 - smoothstep(K_TURN - 0.02, K_TURN + 0.28, now)))
			con.power(0.30 + 0.35 * smoothstep(0.9, 1.6, now) + 1.2 * smoothstep(K_TURN - 0.40, K_TURN, now))
			if now > K_LEAP and k < 1.0:
				# nước và tinh quang rơi khỏi vây
				for i in 3:
					var p: Vector3 = con.transform * (con.tips[randi() % 4] * randf_range(0.55, 1.0))
					s.bit(2 if i else 4, p + s._ball(0.8), -way * 4.0 + s._ball(1.4), randf_range(0.8, 1.4), 1.0 if i else 0.34, 2.4 if i else 0.05, Color(0.52, 0.78, 0.94, 0.50) if i else Color(0.70, 0.94, 1.0, 1.0), 0.8, 5.0)
		else:
			con.visible = false
		if now > K_LEAP + 0.05 and not e.has("leap"):
			e["leap"] = true
			var p := s.ground(home - side * 21.0)
			arena.sound("nuoc_vo", p, 0.55)
			arena.sound("phuong", p, 0.34)              # tiếng cá voi: tiếng phượng hạ thật trầm
			arena._quake(at, 1.4)
			for i in 26:
				var b := TAU * i / 26.0
				s.bit(1 + i % 2, p + Vector3(sin(b) * 5.0, 0.6, cos(b) * 5.0), Vector3(sin(b) * 5.0, randf_range(7.0, 17.0), cos(b) * 5.0), 1.5, 2.6, 6.0, Color(0.62, 0.80, 0.94, 0.62), 0.9, 9.0)
		# sấm rạch sau lưng
		if e0["bolt"] < 3 and now > [0.95, K_TURN - 0.05, K_CRY][e0["bolt"]]:
			var x: float = [1.0, -0.7, 0.8][e0["bolt"]]
			e0["bolt"] += 1
			e0["flash"] = maxf(e0["flash"], 0.7)
			var far := s.ground(home - f * 14.0 + side * x * randf_range(14.0, 22.0))
			bolt(far + Vector3(randf_range(-7, 7), 38, 0), far, 0.42, m["sao"], 0.42, 5)
			arena.sound("loi", far, 0.8)
		if now >= K_LOCK and now < K_GALE:
			if not e.has("mark"):
				e["mark"] = true
				warn(by, at, R, K_GALE - K_LOCK)
			s._danger(e, at, Vector3.UP, 0.0, R)
		# ---- hóa hình: nước cuốn quanh thân, nổ sáng, thay con ----
		var spin := smoothstep(K_TURN - 0.55, K_TURN - 0.02, now) * (1.0 - smoothstep(K_TURN + 0.30, K_TURN + 0.95, now))
		var pop := exp(-absf(now - K_TURN) * 4.5)
		swirl.set_shader_parameter("fade", spin)
		swirl.set_shader_parameter("burst", pop)
		var open := smoothstep(K_TURN - 0.1, K_TURN + 0.8, now)
		for i in 3:
			var wide: float = [6.5, 10.0, 14.5][i] * (0.70 + 1.1 * open)
			tubes[i].visible = spin > 0.0
			tubes[i].transform = Transform3D((Basis(Vector3.BACK, [0.10, -0.16, 0.05][i]) * Basis(Vector3.UP, now * [5.0, 3.8, 6.2][i])).scaled(Vector3(wide, [38.0, 30.0, 17.0][i], wide)), top - Vector3(0, [19.0, 14.0, 8.0][i], 0))
		if spin > 0.05 and now < K_TURN:
			for i in 4:
				var b := randf() * TAU
				var o := (side * sin(b) + Vector3.UP * cos(b)) * randf_range(11.0, 17.0)
				s.bit(2 if i else 4, top + o, -o * 2.6 + o.cross(f) * 1.6, 0.36, 1.8 if i else 0.6, 0.3, Color(0.60, 0.86, 1.0, 0.75), 0.0)
		star.visible = now > K_TURN - 0.06 and now < K_TURN + 0.80
		blast.set_shader_parameter("age", clampf((now - K_TURN + 0.06) / 0.86, 0.0, 1.0))
		if now > K_TURN - 0.04 and not e.has("turn"):
			e["turn"] = true
			e0["flash"] = 1.0
			arena.sound("no", top, 0.55)
			arena.sound("nuoc_vo", top, 0.75)
			arena._quake(at, 2.2)
			s._lamp(top, Color(0.45, 0.80, 1.0), 6.0, 1.2, bang)
			for i in 2:
				arena._ring(top - f * 6.0, f, 40.0 + 14.0 * i, 0.7 + 0.2 * i, true)
			for i in 5:
				var b := TAU * i / 5.0 + 0.4
				bolt(top + s._ball(2.0), top + (side * sin(b) + Vector3.UP * cos(b)) * randf_range(13.0, 19.0), 0.24, m["sao"], 0.38, 3)
			for i in 44:
				var b := TAU * i / 44.0
				var o := side * sin(b) + Vector3.UP * cos(b)
				s.bit(2 if i % 3 else 4, top + o * 3.0, o * randf_range(14.0, 27.0) + f * randf_range(0.0, 7.0), randf_range(0.7, 1.2), 1.8 if i % 3 else 0.55, 3.2 if i % 3 else 0.05, Color(0.62, 0.88, 1.0, 0.80), 1.5, 3.0)
		# ---- Bằng ----
		var beat_t := now - K_GALE
		var last := K_GALE + K_STEP * 3.0
		if now > K_TURN - 0.02:
			var spread := smoothstep(K_TURN + 0.05, K_TURN + 0.55, now)
			var glide := smoothstep(last + 0.25, K_DONE, now)
			var gale := smoothstep(K_GALE - 0.45, K_GALE - 0.15, now) * (1.0 - smoothstep(last + 0.15, last + 0.45, now))
			var cry := smoothstep(K_CRY - 0.12, K_CRY, now) * (1.0 - smoothstep(K_GALE - 0.05, K_GALE + 0.2, now))
			# giữa nhịp quạt xuống trùng đúng lúc gió tới
			var ph := PI + TAU * beat_t / K_STEP if gale > 0.0 else PI + sin(now * 2.0) * 0.6
			var hover := 0.8 * sin(now * 2.2) - 1.0 * gale * sin(ph)
			var p2 := top + Vector3(0, hover + 7.0 * glide, 0) + f * (4.0 * spread + 30.0 * glide * glide)
			bang.visible = true
			bang.transform = Transform3D((s._face(f) * Basis(Vector3.UP, 0.16 * sin(now * 1.3)) * Basis(Vector3.RIGHT, lerpf(lerpf(1.15, 0.80, spread), 0.02, glide))).scaled(Vector3.ONE * BIRD * lerpf(0.62, 1.0, smoothstep(K_TURN, K_TURN + 0.45, now))), p2)
			bang.pose({"ph": ph, "beat": 0.72 * gale, "fold": 1.0 - spread, "lift": lerpf(0.9, 0.34, spread) - 0.22 * glide, "bend": 1.30 * (1.0 - glide), "nod": -0.10 + 0.16 * cry, "turn": 0.30 * sin(now * 1.7) * (1.0 - glide), "open": maxf(cry, 0.30 * gale), "tuck": lerpf(0.10, 1.0, glide), "row": 0.30 * gale * maxf(-cos(ph), 0.0), "fan": 0.25 * (1.0 - glide)})
			bang.fade(smoothstep(K_TURN - 0.02, K_TURN + 0.32, now) * (1.0 - smoothstep(K_DONE - 0.55, K_DONE - 0.05, now)))
			bang.power(0.15 + 0.9 * pop + 0.45 * cry + 0.45 * gale * maxf(-cos(ph), 0.0))
			if spread > 0.6 and gone < 0.5:
				for i in 2:
					var tip: Vector3 = bang.transform * bang.hands[i]
					s.bit(1 if randf() < 0.7 else 4, tip + s._ball(1.2), -f * 2.0 + s._ball(1.0), 0.7, 1.4, 3.0, Color(0.58, 0.80, 0.96, 0.34), 0.6)
			if now > K_CRY and not e.has("cry"):
				e["cry"] = true
				arena.sound("phuong", p2, 0.58)
				arena._quake(at, 1.4)
				arena._ring(p2 - f * 8.0, f, 46.0, 0.9, true)
			if beat_t > -0.2 and now < last + 0.35:
				# cuồng phong từ cánh ập xuống sân
				for i in 5:
					var from: Vector3 = p2 + side * randf_range(-20.0, 20.0) + Vector3(0, randf_range(-3.0, 2.0), 0)
					var to := s.ground(at + side * randf_range(-R, R) + f * randf_range(-R, R)) + Vector3(0, randf_range(0.3, 3.0), 0)
					var life := randf_range(0.45, 0.65)
					s.bit(1 if i < 3 else 2, from, (to - from) / life, life, 1.6, 4.0, Color(0.60, 0.76, 0.90, 0.36), 0.0)
				for i in 4:
					var q := s.ground(at + Vector3(randf_range(-R, R), 0, randf_range(-R, R)))
					s.bit(1 if i < 2 else 3, q + Vector3(0, randf_range(0.2, 3.5), 0), f * randf_range(12.0, 22.0) + Vector3(0, randf_range(-1.0, 2.0), 0), 0.8, 1.2 if i < 2 else 0.22, 2.8 if i < 2 else 0.18, Color(0.62, 0.74, 0.86, 0.42) if i < 2 else Color(0.35, 0.45, 0.20, 1.0), 0.8)
		if beat_t > 0.0 and now < last + 0.3:
			for d in inside(by, at, R, 14.0):
				# nấp sau vật cản thì gió không tới
				if s._wall(d.aim(), d.aim() - f * 5.0).is_empty() and d is Player:
					(d as Player).drag(f * 5.0)
		if e0["tick"] < 4 and beat_t > e0["tick"] * K_STEP:
			e0["tick"] += 1
			e.erase("danger")
			arena.sound("gio", at, 0.9)
			arena.sound("giang", at, 1.1)
			arena._quake(at, 1.3)
			e0["flash"] = maxf(e0["flash"], 0.35)
			arena._ring(at + Vector3(0, 0.5, 0), Vector3.UP, R * 2.2, 0.6, true)
			for i in 5:
				_blade(at + side * (i - 2.0) * 4.2 - f * R + Vector3(0, randf_range(1.0, 2.6), 0), f, 4.4, R * 2.2, m["cao"])
			for d in inside(by, at, R, 14.0):
				if s._wall(d.aim(), d.aim() - f * 5.0).is_empty() and s._strike(d, by, &"con_bang", 25.0, f, e0["tick"] == 1) and d is Player and e0["tick"] == 4:
					(d as Player).toss(0.6))


## Lưỡi sáng bay thẳng, chỉ để nhìn.
func _blade(at: Vector3, flat: Vector3, size: float, far: float, mat: Material) -> void:
	var n := s._node(arena._crescent(), mat, at)
	var roll := randf_range(-0.7, 0.7)
	s._add(null, [n], 0.6, func(e: Dictionary, _dt: float) -> void:
		var k: float = e["t"] / 0.6
		n.transform = Transform3D((s._face(flat) * Basis(Vector3.BACK, roll)).scaled(Vector3.ONE * size), at + flat * far * k)
		n.set_instance_shader_parameter("fade", sin(PI * k)))


# ---------- Vạn Quỷ Xuất Quan ----------

func _ghosts(by: Player, dir: Vector3, t: Node3D) -> void:
	const LONG := 21.0
	const WIDE := 3.9
	const N := 34
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	var far := 13.0
	if t != null:
		far = clampf(Vector2(t.global_position.x - by.global_position.x, t.global_position.z - by.global_position.z).length(), 3.0, 21.0)
	# cổng mở sau lưng địch, âm binh tràn ngược về phía người gọi
	var at := s.ground(by.global_position + flat * (far + 8.0))
	flat = -flat
	var right := _right(flat)
	s._omen(by, at + flat * 6.0, 0.0, 3.4, u._m["may_tim"])
	arena.sound("ma", at, 0.9)
	for i in 4:
		warn(by, s.ground(at + flat * (3.0 + i * 5.2)), WIDE, T)
	var gate := s._node(g["cong"], m["cong"], at, true)
	var hole := s._node(g["tam"], u._m["dia"], at)
	var dark := s._node(g["tam"], u._m["dat"], at)
	hole.sorting_offset = -18.0      # âm binh luôn vẽ đè lên cổng
	dark.sorting_offset = -20.0
	var army := s._many(g["quy"], m["quy"], at, N, LONG + 6.0)
	army.custom_aabb = AABB(Vector3.ONE * -LONG, Vector3.ONE * LONG * 2.0)
	var seed_: Array[Vector3] = []
	for i in N:
		seed_.append(Vector3(randf_range(-1, 1), randf(), i / float(N)))
	s._add(by, [gate, hole, dark, army], T + 3.6, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var after := now - T
		var up := smoothstep(0.1, 0.8, now) * (1.0 - smoothstep(T + 2.7, T + 3.5, now))
		var face := s._face(flat)
		gate.transform = Transform3D(face, at + Vector3(0, -8.6 * (1.0 - up), 0))
		var k := smoothstep(0.75, T + 0.1, now) * (1.0 - smoothstep(T + 2.3, T + 2.8, now))
		hole.transform = Transform3D((face * Basis(Vector3.BACK, now * 0.8)).scaled(Vector3.ONE * maxf(4.6 * k, 0.01)), at + Vector3(0, 3.5, 0) + flat * 0.1)
		dark.transform = Transform3D(face.scaled(Vector3.ONE * maxf(3.6 * k, 0.01)), at + Vector3(0, 3.5, 0) + flat * 0.05)
		hole.set_instance_shader_parameter("fade", k)
		dark.set_instance_shader_parameter("fade", k)
		for i in N:
			var q := seed_[i]
			var go := after * 13.0 - q.z * 21.0
			var show := smoothstep(0.0, 1.5, go) * (1.0 - smoothstep(LONG - 5.0, LONG, go))
			var p := flat * clampf(go, 0.0, LONG) + right * q.x * lerpf(1.2, WIDE, smoothstep(0.0, 6.0, go))
			var y := arena.height(at.x + p.x, at.z + p.z) - at.y + 0.6 + q.y * 3.2 + sin(now * 5.0 + i) * 0.25
			var b := face * Basis(Vector3.BACK, sin(now * 4.0 + i * 1.3) * 0.25)
			army.multimesh.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * maxf(show * (1.0 + 0.45 * absf(q.x)), 0.001)), p + Vector3(0, y, 0)))
		if after < 0.0:
			s._danger(e, at + flat * 9.0, Vector3.UP, 0.0, 9.0)
			return
		var front := minf(after * 13.0, LONG)
		var back := maxf(after * 13.0 - 21.0, 0.0)
		s._danger(e, at + flat * front + Vector3(0, 1, 0), flat, 13.0, WIDE)
		if after < 2.6:
			var p := at + flat * randf_range(back, front) + right * randf_range(-WIDE, WIDE)
			s.bit(1, s.ground(p) + Vector3(0, 0.5, 0), flat * 5.0, 0.9, 1.4, 2.8, Color(0.10, 0.06, 0.16, 0.6), 1.0)
			s.bit(4, p + Vector3(0, randf_range(0.5, 3.0), 0), flat * 7.0, 0.7, 0.24, 0.03, Color(0.62, 0.30, 1.0, 1.0), 0.6)
		if not e.has("next"):
			e["next"] = 0.0
			arena._quake(at, 0.9)
		if after >= e["next"] and back < LONG:
			e["next"] += 0.32
			for d in s._others(by):
				var to: Vector3 = d.global_position - at
				var l := to.dot(flat)
				if l > back and l < front + 0.5 and absf(to.dot(right)) < WIDE and to.y < 5.0:
					if s._strike(d, by, &"van_quy", 17.0, flat, false):
						s.sap(d, by, 17.0)
						if d is Player:
							(d as Player).slow(0.5))


# ---------- Vĩnh Dạ Giáng Lâm ----------

func _night(by: Player) -> void:
	const R := 13.0
	const STAY := 4.2
	s._omen(by, by.global_position, 0.0, STAY, u._m["may_tim"])
	if by == arena.me:
		by.rig.gaze(T * 0.8, 0.5)
	arena.sound("ma", by.aim(), 0.7)
	var nodes: Array = []
	var scr := _screen(nodes)
	var n := 12
	var eyes := s._many(g["cau"], m["to_mau"], Vector3.ZERO, n * 2, 200.0)
	eyes.custom_aabb = AABB(Vector3.ONE * -200, Vector3.ONE * 400)
	nodes.append(eyes)
	var land := {"n": s._patch(by.global_position, R, u._m["dat"], T + STAY, 0.06)}
	var at := by.global_position
	s._add(by, nodes, T + STAY, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var k := smoothstep(0.25, T, now) * (1.0 - smoothstep(T + STAY - 0.6, T + STAY, now))
		var lost: bool = by != arena.me and arena.me.global_position.distance_to(at) < R
		scr.set_shader_parameter("night", k * 0.88)
		scr.set_shader_parameter("blind", 1.0 if lost else 0.0)
		if is_instance_valid(land["n"]):
			land["n"].set_instance_shader_parameter("fade", k * 0.40)
		for i in n:
			var a := i * 2.4 + floorf(now * 0.8 + i * 0.37) * 1.7
			var blink := smoothstep(0.0, 0.12, fmod(now * 0.8 + i * 0.37, 1.0)) * smoothstep(1.0, 0.85, fmod(now * 0.8 + i * 0.37, 1.0))
			var p := s.ground(at + Vector3(sin(a), 0, cos(a)) * (5.0 + (i * 37 % 8))) + Vector3(0, 1.2 + (i % 4) * 0.7, 0)
			var x := _to_eye(p).x * (0.17 + 0.03 * (i % 3))
			for j in 2:
				eyes.multimesh.set_instance_transform(i * 2 + j, Transform3D(Basis.from_scale(Vector3(0.11, 0.055 * maxf(blink, 0.02), 0.11) * maxf(k, 0.01)), p + x * (j * 2.0 - 1.0)))
		if now < T:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		by.swift_t = maxf(by.swift_t, 0.3)
		if not e.has("next"):
			e["next"] = 0.0
			arena.sound("giang", at, 0.7)
			arena._quake(at, 0.8)
		for d in inside(by, at, R):
			if d is Player:
				(d as Player).blind_t = 0.3
		if now - T >= e["next"] and now < T + STAY - 0.4:
			e["next"] += 0.55
			for d in inside(by, at, R):
				var a := randf() * TAU
				_claw(d.aim() + Vector3(0, 0.2, 0), Vector3(sin(a), 0, cos(a)), 1.9, m["cao_den"], randi() % 2)
				arena.sound("sword", d.aim(), 0.7)
				if s._strike(d, by, &"vinh_da", 14.0, Vector3(sin(a), 0, cos(a))):
					s.sap(d, by, 14.0))


# ---------- Huyết Nguyệt Đồng Tế ----------

func _blood_moon(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 12.0
	const STAY := 3.6
	const N := 10
	var at := s._spot(by, dir, t, 21.0)
	var flat := u._flat(dir)
	s._omen(by, at, 0.0, STAY, m["may_mau"])
	warn(by, at, R, T)
	arena.sound("ma", at, 1.25)
	var moon_at := at + flat * 7.0 + Vector3(0, 13.0, 0)
	var nodes: Array = []
	var scr := _screen(nodes)
	var moon := s._node(g["cau"], m["nguyet"], moon_at)
	var glow := s._node(g["tam"], m["quang_mau"], moon_at)
	var silk := s._many(g["to"], m["to_mau"], Vector3.ZERO, N, 200.0)
	silk.custom_aabb = AABB(Vector3.ONE * -200, Vector3.ONE * 400)
	nodes.append_array([moon, glow, silk])
	var tied: Array[Dictionary] = []
	s._add(by, nodes, T + STAY + 0.5, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var after := now - T
		var k := smoothstep(0.1, T, now) * (1.0 - smoothstep(STAY, STAY + 0.45, after))
		scr.set_shader_parameter("red", k * 0.48)
		moon.transform = Transform3D(Basis(Vector3.UP, now * 0.15).scaled(Vector3.ONE * 3.9 * maxf(k, 0.01)), moon_at + Vector3(0, 5.0 * (1.0 - k), 0))
		moon.set_instance_shader_parameter("fade", k)
		glow.transform = Transform3D(_to_eye(moon.position).scaled(Vector3.ONE * 11.0), moon.position + (moon.position - _eye_at()).normalized() * 4.0)
		glow.set_instance_shader_parameter("fade", k)
		if after < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("next"):
			e["next"] = 0.35
			arena.sound("re", at, 0.6)
			for d in inside(by, at, R, 14.0).slice(0, 5):
				tied.append({"d": d, "hp": d.hp})
		for i in range(tied.size() - 1, -1, -1):
			var d: Variant = tied[i]["d"]
			# chạy ra khỏi vùng trăng thì tơ đứt
			if not is_instance_valid(d) or not d.alive() or Vector2(d.global_position.x - at.x, d.global_position.z - at.z).length() > R + 1.5:
				tied.remove_at(i)
		# ai bị đánh thêm thì những người cùng nối chịu một phần
		var spread := 0.0
		var who: Node3D = null
		for x in tied:
			var lost: float = x["hp"] - x["d"].hp
			if lost > 4.0 and lost > spread:
				spread = lost
				who = x["d"]
		for x in tied:
			if who != null and x["d"] != who:
				s._strike(x["d"], by, &"huyet_nguyet", spread * 0.4, Vector3.ZERO, false, true)
		if after >= e["next"] and after < STAY:
			e["next"] += 0.6
			var last: bool = e["next"] > STAY
			arena.sound("hit", at, 0.6)
			for x in tied:
				if s._strike(x["d"], by, &"huyet_nguyet", 34.0 if last else 13.0, Vector3.DOWN, last, not last):
					s.sap(x["d"], by, 26.0)
		for x in tied:
			x["hp"] = x["d"].hp
		for i in N:
			var tr := Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)
			var n := tied.size()
			var a := Vector3.ZERO
			var b := Vector3.ZERO
			if i < n:
				a = tied[i]["d"].aim()
				b = moon.position
			elif i < n * 2 and n > 1:
				a = tied[i - n]["d"].aim()
				b = tied[(i - n + 1) % n]["d"].aim()
			if a != b and after < STAY:
				var l := a.distance_to(b)
				var thick := 1.7 + 0.7 * sin(now * 14.0 + i)
				tr = Transform3D(s._face((b - a) / l) * Basis.from_scale(Vector3(thick, thick, l)), a)
				if randf() < 0.5:
					s.bit(4, a, (b - a) / 0.9, 0.9, 0.26, 0.10, Color(1.0, 0.12, 0.08, 1.0), 0.0)
			silk.multimesh.set_instance_transform(i, tr))


# ---------- Thiên Nhãn Thẩm Phán ----------

func _eye(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 1.9
	const STAY := 3.2
	var at := s._spot(by, dir, t, 22.0)
	s._omen(by, at, R + 0.6, STAY, s._mats["may"])
	arena.sound("chuong", at, 0.55)
	var top := at + Vector3(0, 13.5, 0)
	var eye := s._node(g["tam"], m["nhan"], top)
	var beam := s._node(g["cot"], m["cot"], at)
	var core := s._node(g["cot"], m["cot_trang"], at)
	beam.extra_cull_margin = 16.0
	core.extra_cull_margin = 16.0
	var e0 := {"p": at, "to": t, "next": 0.0, "mark": 0.0}
	var s0 := s._add(by, [eye, beam, core], T + STAY + 0.5, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var after := now - T
		var k := smoothstep(0.25, 0.85, now) * (1.0 - smoothstep(STAY + 0.05, STAY + 0.45, after))
		eye.transform = Transform3D(_to_eye(top).scaled(Vector3.ONE * 6.4), top)
		eye.set_instance_shader_parameter("open", k * (0.92 + 0.08 * sin(now * 9.0)))
		var look: Vector3 = (e0["p"] as Vector3) - at
		eye.set_instance_shader_parameter("gaze", Vector2(clampf(look.dot(eye.basis.x.normalized()) * 0.12, -1.0, 1.0), -0.9))
		if after < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R + 0.6)
			beam.set_instance_shader_parameter("fade", 0.0)
			core.set_instance_shader_parameter("fade", 0.0)
			return
		if not e.has("go"):
			e["go"] = true
			arena.sound("giang", at, 1.3)
			arena._quake(at, 1.0)
		var to: Vector3 = e0["p"]
		if is_instance_valid(e0["to"]) and e0["to"].alive():
			to = e0["to"].global_position
		# cột sáng chậm hơn người chạy
		var p: Vector3 = s.ground((e0["p"] as Vector3).move_toward(Vector3(to.x, e0["p"].y, to.z), 4.2 * dt))
		e0["p"] = p
		var lit := smoothstep(0.0, 0.10, after) * (1.0 - smoothstep(STAY - 0.1, STAY + 0.3, after))
		var slope := top - p
		for x: Array in [[beam, R], [core, R * 0.42]]:
			var n: MeshInstance3D = x[0]
			n.transform = Transform3D(Basis(Quaternion(Vector3.UP, slope.normalized())) * Basis.from_scale(Vector3(x[1], slope.length(), x[1])), p)
			n.set_instance_shader_parameter("fade", lit * randf_range(1.2, 1.5))
		if after > STAY:
			e.erase("danger")
			return
		s._danger(e, p, Vector3.UP, 0.0, R)
		for i in 2:
			var a := randf() * TAU
			s.bit(4, p + Vector3(sin(a), 0.1, cos(a)) * R, Vector3(sin(a) * 3.0, randf_range(2.0, 6.0), cos(a) * 3.0), 0.7, 0.28, 0.03, Color(1.0, 0.74, 0.30, 1.0), 1.0, 5.0)
		s.bit(1, p + s._ball(1.0), Vector3(0, 2.0, 0), 0.9, 1.0, 2.6, Color(0.62, 0.50, 0.34, 0.55), 1.0)
		e0["mark"] -= dt
		if e0["mark"] <= 0.0:
			e0["mark"] = 0.35
			s._patch(p, R * 1.1, s._mats["sem"], 5.0)
			arena._quake(p, 0.30)
		e0["next"] -= dt
		if e0["next"] <= 0.0:
			e0["next"] += 0.2
			for d in inside(by, p, R + 0.3, 14.0):
				if s._strike(d, by, &"thien_nhan", 7.5, Vector3.ZERO, false, true) and d is Player:
					(d as Player).seen_t = 3.0)
	s._danger(s0, at, Vector3.UP, 0.0, R + 0.6)


# ---------- Đại Nhật Lâm Trần ----------

func _sun(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 10.0
	const STAY := 2.8
	var at := s._spot(by, dir, t, 22.0)
	s._omen(by, at, R, STAY, u._m["may_do"])
	arena.sound("lua", at, 0.5)
	var ball := s._node(g["cau"], m["nhat"], at + Vector3(0, 17, 0))
	var glow := s._node(g["tam"], m["quang"], at)
	s._lamp(ball.position, Color(1.0, 0.62, 0.24), 7.0, T + STAY, ball)
	var e0 := {"next": 0.0, "end": false}
	var s0 := s._add(by, [ball, glow], T + STAY + 0.35, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var after := now - T
		var mid := at + Vector3(0, lerpf(17.0, 5.4, smoothstep(0.1, T, now)), 0)
		var pop := smoothstep(STAY - 0.35, STAY, after)
		var size := 2.3 * smoothstep(0.05, 0.6, now) * (1.0 + 0.03 * sin(now * 17.0)) * (1.0 - 0.75 * pop)
		var out := smoothstep(STAY, STAY + 0.3, after)
		ball.transform = Transform3D(Basis(Vector3.UP, now * 0.6).scaled(Vector3.ONE * maxf(size + out * 9.0, 0.01)), mid)
		ball.set_instance_shader_parameter("fade", 1.0 - out)
		glow.transform = Transform3D(_to_eye(mid).scaled(Vector3.ONE * maxf(size * 3.7, 0.01)), mid)
		glow.set_instance_shader_parameter("fade", (1.1 + 0.15 * sin(now * 13.0)) * (1.0 - out))
		for i in 3:
			var o := s._ball(1.0).normalized()
			s.bit(0, mid + o * size * 0.95, o * 2.6 + Vector3(0, 1.2, 0), randf_range(0.4, 0.8), 1.3, 0.4, Color(1, 1, 1, 0.8), 0.6)
		if after < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if randf() < 0.7:
			var a := randf() * TAU
			var q := s.ground(at + Vector3(sin(a), 0, cos(a)) * sqrt(randf()) * R)
			s.bit(1, q + Vector3(0, 0.2, 0), Vector3(0, 2.4, 0), 1.2, 0.7, 1.8, Color(0.36, 0.30, 0.26, 0.4), 0.6)
			s.bit(4, q, Vector3(0, randf_range(2.0, 5.0), 0), 0.9, 0.18, 0.03, Color(1.0, 0.50, 0.14, 1.0), 0.4)
		if not e.has("mark"):
			e["mark"] = true
			s._patch(at, R * 0.62, s._mats["sem"], 8.0)
			arena._quake(at, 0.8)
		e0["next"] -= dt
		if e0["next"] <= 0.0 and after < STAY - 0.3:
			e0["next"] += 0.42
			for d in inside(by, at, R, 12.0):
				# bóng râm sau vật cản là chỗ trốn
				if s._wall(mid, d.aim()).is_empty():
					var far := Vector2(d.global_position.x - at.x, d.global_position.z - at.z).length() / R
					if s._strike(d, by, &"dai_nhat", lerpf(13.0, 5.0, far), Vector3.ZERO, false, true):
						s.ignite(d, by)
		if after >= STAY and not e0["end"]:
			e0["end"] = true
			e.erase("danger")
			s._boom(mid - Vector3(0, 2.0, 0), by, Vector3.UP, 0.0)
			_slam(by, &"dai_nhat", at, R * 0.6, 46.0, 1.5, Color(1.0, 0.66, 0.26)))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Liên Đài Phổ Độ ----------

func _lotus_seat(by: Player) -> void:
	const R := 4.6
	const STAY := 5.0
	var at := s.ground(by.global_position)
	s._omen(by, at, 0.0, STAY, s._mats["may"])
	if by == arena.me:
		by.rig.gaze(1.6, 0.7)
	arena.sound("chuong", at, 1.1)
	arena.sound("ngoc", at, 0.7)
	var seat := s._node(g["sen"], m["sen_vang"], at)
	seat.extra_cull_margin = 6.0
	var ring: Array[MeshInstance3D] = []
	for i in 6:
		ring.append(s._node(g["sen"], m["sen_vang"], at))
	var pillar := s._node(g["cot"], m["cot_trang"], at)
	var seal := s._node(g["tam"], u._m["hao"], at)
	var nodes: Array = [seat, pillar, seal]
	nodes.append_array(ring)
	s._add(by, nodes, T + STAY, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var after := now - T * 0.6
		var out := 1.0 - smoothstep(T + STAY - 0.6, T + STAY, now)
		var k := smoothstep(0.1, 0.6, now) * out
		seat.transform = Transform3D(Basis(Vector3.UP, now * 0.25).scaled(Vector3.ONE * maxf(1.55 * k, 0.01)), at + Vector3(0, -0.10, 0))
		seat.set_instance_shader_parameter("hole", 0.75)
		seat.set_instance_shader_parameter("open", smoothstep(0.35, 1.1, now))
		seat.set_instance_shader_parameter("fade", k)
		pillar.transform = Transform3D(Basis.from_scale(Vector3(2.7, 13.0, 2.7)), at)
		pillar.set_instance_shader_parameter("fade", 0.30 * k * smoothstep(0.4, 0.9, now))
		seal.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0) * Basis(Vector3.BACK, now * 0.4) * Basis.from_scale(Vector3.ONE * R), at + Vector3(0, 0.14, 0))
		seal.set_instance_shader_parameter("fade", 0.8 * k)
		for i in 6:
			var a := TAU * i / 6.0 + now * 0.9
			ring[i].transform = Transform3D(Basis(Vector3.UP, now * 1.5 + i).scaled(Vector3.ONE * maxf(0.42 * k, 0.01)), at + Vector3(sin(a) * R * 0.86, 1.3 + 0.35 * sin(now * 2.0 + i), cos(a) * R * 0.86))
			ring[i].set_instance_shader_parameter("open", 0.65 + 0.35 * sin(now * 2.2 + i))
			ring[i].set_instance_shader_parameter("fade", k)
		if randf() < 0.8:
			var a := randf() * TAU
			s.bit(4, at + Vector3(sin(a), 0.2, cos(a)) * randf_range(0.5, R), Vector3(0, randf_range(1.0, 2.6), 0), 1.3, 0.20, 0.03, Color(1.0, 0.82, 0.46, 1.0), 0.2)
		if after < 0.0:
			return
		if not e.has("go"):
			e["go"] = true
			arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, R * 2.6, 0.7)
			by.guard(60.0, STAY)
			for d in inside(by, at, R + 0.6, 4.0):
				var o: Vector3 = d.global_position - at
				if s._strike(d, by, &"lien_dai", 34.0, Vector3(o.x, 0.2, o.z).normalized(), true) and d is Player:
					(d as Player).toss(0.5)
		if not by.dead and Vector2(by.global_position.x - at.x, by.global_position.z - at.z).length() < R:
			by.hp = minf(by.hp + 26.0 * dt, Player.MAX_HP)
			by.cleanse())


# ---------- Sơn Hà Đồ Quyển ----------

func _scroll(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 3.7
	const GAP := 0.62
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(dir)
	s._omen(by, at, 0.0, 3.2, m["may_trang"])
	arena.sound("re", at + Vector3(0, 8, 0), 0.5)
	arena.sound("chuong", at, 0.8)
	var sky := at + flat * 6.0 + Vector3(0, 12.0, 0)
	var roll := s._node(g["tranh"], m["tranh"], sky)
	roll.extra_cull_margin = 4.0
	var e0 := {"n": 0, "to": t, "spot": at}
	s._add(by, [roll], T + GAP * 2.0 + 1.9, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var out := smoothstep(T + GAP * 2.0 + 1.0, T + GAP * 2.0 + 1.8, now)
		roll.transform = Transform3D(s._face(flat) * Basis(Vector3.RIGHT, 0.28), sky)
		roll.set_instance_shader_parameter("open", smoothstep(0.1, 0.9, now) * (1.0 - out))
		if e0["n"] < 3 and now > T - 0.55 + e0["n"] * GAP:
			var p: Vector3 = e0["spot"]
			if is_instance_valid(e0["to"]) and e0["to"].alive() and e0["to"].global_position.distance_to(at) < 14.0:
				p = s.ground(e0["to"].global_position)
			elif e0["n"] > 0:
				p = s.ground(at + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)))
			_peak(by, p, sky, R, e0["n"])
			e0["n"] += 1)


func _peak(by: Player, p: Vector3, sky: Vector3, r: float, i: int) -> void:
	const FALL := 0.62
	const STAY := 4.5
	warn(by, p, r, FALL)
	var turn := i * 2.1
	var n := s._node(g["nui"], m["nui"], sky, true)
	var body := StaticBody3D.new()
	body.collision_layer = 0
	body.collision_mask = 0
	var c := CollisionShape3D.new()
	var y := CylinderShape3D.new()
	y.radius = 2.1
	y.height = 5.0
	c.shape = y
	c.position.y = 2.0
	body.add_child(c)
	body.position = p
	s.add_child(body)
	var s0 := s._add(by, [n, body], FALL + STAY, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var k := clampf(now / FALL, 0.0, 1.0)
		var pos := sky.lerp(p, k * k)
		var sink := smoothstep(STAY - 0.9, STAY, now - FALL)
		n.transform = Transform3D(Basis(Vector3.UP, turn + (1.0 - k) * 1.2).scaled(Vector3.ONE * lerpf(0.25, 1.0, smoothstep(0.0, 0.7, k))), pos + Vector3(0, -0.5 - sink * 7.0, 0))
		if k < 1.0:
			s.bit(1, pos + s._ball(1.2), s._ball(0.6), 0.8, 1.2, 2.4, Color(0.10, 0.11, 0.13, 0.75), 1.0)
			return
		if not e.has("down"):
			e["down"] = true
			e.erase("danger")
			_slam(by, &"son_ha", p, r, 42.0, 1.2, Color(0.80, 0.88, 1.0))
			# núi thành vật cản, đẩy mọi người ra khỏi chân núi trước
			for d in arena.targets + [arena.me]:
				if d is Player:
					var o := Vector3(d.global_position.x - p.x, 0, d.global_position.z - p.z)
					if o.length() < 2.6 and d.global_position.y - p.y < 6.0:
						d.global_position = s.ground(p + (o.normalized() if o.length() > 0.05 else Vector3.BACK) * 2.7) + Vector3(0, 0.1, 0)
			body.collision_layer = 1
		if sink > 0.3:
			body.collision_layer = 0)
	s._danger(s0, p, Vector3.UP, 0.0, r)


# ---------- Vạn Tượng Lô Đỉnh ----------

func _cauldron(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 3.6
	const STAY := 2.5
	var at := s._spot(by, dir, t, 22.0)
	s._omen(by, at, R, STAY + 0.6, u._m["may_do"])
	arena.sound("chuong", at + Vector3(0, 9, 0), 0.6)
	var pot := s._node(g["lo"], m["dong"], at, true)
	var feet := s._node(g["chan_lo"], m["dong"], at, true)
	pot.material_overlay = u._m["vang"]
	var e0 := {"next": 0.0, "in": [], "end": false}
	var s0 := s._add(by, [pot, feet], T + STAY + 1.0, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var after := now - T
		var y := lerpf(11.0, 8.0, smoothstep(0.1, 0.9, now))
		if now > T - 0.16:
			var k := clampf((now - T + 0.16) / 0.16, 0.0, 1.0)
			y *= 1.0 - k * k
		var up := smoothstep(STAY, STAY + 0.8, after)
		y += up * 11.0
		var size := smoothstep(0.1, 0.7, now) * (1.0 - smoothstep(STAY + 0.6, STAY + 0.95, after))
		var shake := sin(now * 60.0) * 0.03 * float(after > 0.0 and after < STAY)
		pot.transform = Transform3D(Basis(Vector3.UP, now * 0.35 * float(after < 0.0) + T * 0.35 * float(after >= 0.0)).scaled(Vector3.ONE * 1.12 * maxf(size, 0.01)), at + Vector3(shake, y, 0))
		feet.transform = pot.transform
		if after < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			_slam(by, &"lo_dinh", at, R, 26.0, 1.2, Color(1.0, 0.62, 0.24))
			arena.sound("chuong", at, 0.7)
			e0["in"] = inside(by, at, R - 0.3, 4.0)
		# người bị nhốt: camera nhìn xuyên thành lò
		var me_in: bool = (e0["in"] as Array).has(arena.me)
		pot.transparency = 0.72 if me_in and after < STAY else 0.0
		feet.transparency = pot.transparency
		if after < STAY:
			for i in 4:
				var a := randf() * TAU
				var o := Vector3(sin(a), 0, cos(a))
				var hue: Color = [Color(1, 1, 1, 0.9), Color(1, 0.8, 0.5, 0.9)][i % 2]
				s.bit(0, at + o * 3.7 + Vector3(0, 0.25, 0), o * 1.5 + Vector3(0, 2.2, 0), 0.55, 0.9, 0.3, hue, 0.8)
				if i < 2:
					s.bit(4, at + o * 3.75 + Vector3(0, 0.2, 0), o * 2.0 + Vector3(0, randf_range(2.0, 5.0), 0), 0.8, 0.22, 0.03, [Color(0.25, 0.80, 1.0), Color(1.0, 0.86, 0.40)][i], 0.8)
			for d: Variant in (e0["in"] as Array).duplicate():
				if not is_instance_valid(d) or not d.alive():
					e0["in"].erase(d)
					continue
				var o := Vector3(at.x - d.global_position.x, 0, at.z - d.global_position.z)
				if o.length() > R + 0.8:
					e0["in"].erase(d)          # đã lướt xuyên thành lò
				elif o.length() > R - 1.0 and d is Player:
					(d as Player).drag(o.normalized() * 9.0)
			e0["next"] -= dt
			if e0["next"] <= 0.0:
				e0["next"] += 0.4
				for d in e0["in"]:
					if s._strike(d, by, &"lo_dinh", 8.0, Vector3.ZERO, false, true):
						s.ignite(d, by)
		elif not e0["end"]:
			e0["end"] = true
			s._boom(at + Vector3(0, 1.0, 0), by, Vector3.UP, 0.0)
			for c: Array in [[Color(1.0, 0.42, 0.12), 1.0], [Color(0.25, 0.80, 1.0), 1.25], [Color(1.0, 0.88, 0.45), 1.5]]:
				for i in 16:
					var a := TAU * i / 16.0
					s.bit(4, at + Vector3(0, 0.6, 0), Vector3(sin(a) * 9.0, 4.0 * c[1], cos(a) * 9.0) * c[1], 0.9, 0.42, 0.05, c[0], 1.8, 4.0)
			for d in inside(by, at, R + 0.6, 5.0):
				var o: Vector3 = d.global_position - at
				if s._strike(d, by, &"lo_dinh", 38.0, Vector3(o.x, 0.3, o.z).normalized(), true) and d is Player:
					(d as Player).toss(0.6))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Cửu Trọng Lôi Kiếp ----------

func _thunder(by: Player, dir: Vector3, t: Node3D) -> void:
	const GAP := 0.30
	const WAIT := 0.42
	var at := s._spot(by, dir, t, 22.0)
	s._omen(by, at, 0.0, 4.0, u._m["may_tim"])
	var e0 := {"n": 0, "to": t}
	var due: Array[Dictionary] = []
	s._add(by, [], T + GAP * 9.0 + 1.6, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if now < T and randf() < 0.22:
			var a := randf() * TAU
			var p := at + Vector3(sin(a) * 7.0, 14.5, cos(a) * 7.0)
			bolt(p, p + s._ball(5.0), 0.05, m["set"], 0.14, 1)
		var n: int = e0["n"]
		if n < 9 and now > T - WAIT + n * GAP + (0.45 if n == 8 else 0.0):
			e0["n"] += 1
			var p := at
			if is_instance_valid(e0["to"]) and e0["to"].alive() and e0["to"].global_position.distance_to(at) < 18.0:
				p = s.ground(e0["to"].global_position)
			elif n > 0 and e0["to"] == null:
				p = s.ground(at + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5)))
			var r := 1.9 + 0.09 * n if n < 8 else 4.6
			warn(by, p, r, WAIT + (0.2 if n == 8 else 0.0))
			due.append({"p": p, "r": r, "n": n, "t": now + WAIT + (0.2 if n == 8 else 0.0)})
			s._danger(e, p, Vector3.UP, 0.0, r)
			e["id"] = "l%d" % Time.get_ticks_usec()
		for x in due.duplicate():
			if now < x["t"]:
				continue
			due.erase(x)
			var p: Vector3 = x["p"]
			var big: float = x["n"] / 8.0
			var last: bool = x["n"] == 8
			var top := p + Vector3(randf_range(-2, 2), 16.0, randf_range(-2, 2))
			bolt(top, p, 0.17 + 0.33 * big, m["set"], 0.28 + 0.3 * big, 3 + int(big * 3.0))
			if last:
				for i in 4:
					bolt(top + s._ball(3.0), p + s._ball(2.4) * Vector3(1, 0, 1), 0.20, m["set"], 0.5, 3)
			arena.sound("loi", p, 1.35 - 0.5 * big)
			arena._quake(p, 0.4 + 0.9 * big)
			s._lamp(p + Vector3(0, 1.5, 0), Color(0.68, 0.52, 1.0), 4.0 + 4.0 * big, 0.3)
			s._patch(p, x["r"] * 0.9, s._mats["sem"], 5.0)
			arena._ring(p + Vector3(0, 0.3, 0), Vector3.UP, x["r"] * 2.6, 0.45, true)
			for i in 10 + int(14 * big):
				s.bit(4, p + Vector3(0, 0.2, 0), s._ball(1.0).normalized() * randf_range(4.0, 11.0) + Vector3(0, 4.0, 0), 0.7, 0.20, 0.02, Color(0.72, 0.56, 1.0, 1.0), 1.4, 9.0)
			if last:
				_slam(by, &"loi_kiep", p, x["r"], 58.0, 1.5, Color(0.70, 0.55, 1.0))
			else:
				for d in inside(by, p, x["r"], 14.0):
					s._strike(d, by, &"loi_kiep", 6.0 + 1.3 * x["n"], Vector3.DOWN, x["n"] > 4))


# ---------- Tam Sắc Hỏa Liên ----------

func _fire_lotus(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 8.0
	const GO := 1.35
	const HUSH := 0.60
	var at := s._spot(by, dir, t, 20.0)
	s._omen(by, at, 0.0, 2.4, u._m["may_do"])
	warn(by, at, R, GO + HUSH)
	arena.sound("lua", by.aim(), 0.8)
	var from := by.aim() + u._flat(dir) * 1.3 + Vector3(0, 0.3, 0)
	var end := at + Vector3(0, 2.6, 0)
	var bud := s._node(g["sen"], m["sen"], from)
	bud.extra_cull_margin = 12.0
	var core := s._node(g["cau"], m["loi_vang"], from)
	s._lamp(from, Color(1.0, 0.60, 0.30), 4.0, GO + HUSH, bud)
	var s0 := s._add(by, [bud, core], GO + HUSH + 1.3, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var k := smoothstep(0.15, GO, now)
		var pos := from.lerp(end, k) + Vector3(0, sin(PI * k) * 2.6, 0)
		var hush := smoothstep(GO, GO + 0.35, now)
		var after := now - GO - HUSH
		var size := lerpf(0.30, 1.75, smoothstep(0.0, 0.5, now)) * (1.0 - 0.12 * hush)
		if after < 0.0:
			bud.transform = Transform3D((Basis(Vector3.RIGHT, 0.25 * (1.0 - k)) * Basis(Vector3.UP, now * 5.0 * (1.0 - hush) + 6.0)).scaled(Vector3.ONE * size), pos)
			bud.set_instance_shader_parameter("open", 0.80 * (1.0 - hush) + 0.05)
			core.transform = Transform3D(Basis.from_scale(Vector3.ONE * (0.26 + 0.05 * sin(now * 30.0)) * size), pos + Vector3(0, 0.35 * size, 0))
			s._danger(e, at, Vector3.UP, 0.0, R)
			if hush < 0.2:
				for c: Color in [Color(1.0, 0.36, 0.10), Color(0.20, 0.78, 1.0), Color(1.0, 0.86, 0.42)]:
					s.bit(4, pos + s._ball(0.8), s._ball(1.4), 0.7, 0.26, 0.03, c, 1.0)
			elif randf() < 0.8:
				# im lặng: mọi đốm lửa bị hút vào nụ sen
				var o := s._ball(1.0).normalized() * 4.0
				s.bit(4, pos + o, -o / 0.4, 0.4, 0.16, 0.05, Color(1.0, 0.80, 0.50, 1.0), 0.0)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			for i in 3:
				var a := TAU * i / 3.0
				s._boom(at + Vector3(sin(a) * 2.6, 1.4, cos(a) * 2.6), by, Vector3.UP, 0.0)
			_slam(by, &"hoa_lien", at, R, 108.0, 1.8, Color(1.0, 0.60, 0.28))
			arena._ring(at + Vector3(0, 2.4, 0), Vector3.UP, 24.0, 0.8, true)
			for d in inside(by, at, R):
				s.ignite(d, by)
			for c: Color in [Color(1.0, 0.36, 0.10), Color(0.20, 0.78, 1.0), Color(1.0, 0.86, 0.42)]:
				for i in 18:
					s.bit(4, end, s._ball(1.0).normalized() * randf_range(8.0, 19.0) + Vector3(0, 3, 0), randf_range(0.7, 1.2), 0.42, 0.04, c, 1.8, 5.0)
		# hoa khổng lồ nở bung rồi tan
		var b := 1.0 - pow(1.0 - clampf(after / 0.45, 0.0, 1.0), 3.0)
		bud.transform = Transform3D(Basis(Vector3.UP, 6.0 + after * 0.5).scaled(Vector3.ONE * lerpf(1.0, 7.0, b)), at + Vector3(0, 0.3, 0))
		bud.set_instance_shader_parameter("open", b)
		bud.set_instance_shader_parameter("fade", 1.0 - smoothstep(0.45, 1.25, after))
		core.transform = Transform3D(Basis.from_scale(Vector3.ONE * lerpf(0.5, 4.5, b)), at + Vector3(0, 1.5, 0))
		core.set_instance_shader_parameter("fade", 1.6 * (1.0 - smoothstep(0.05, 0.45, after))))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Nhất Niệm Quang Âm ----------

func _stillness(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 10.0
	const STAY := 2.4
	var at := s._spot(by, dir, t, 18.0)
	s._omen(by, at, R, STAY, m["may_trang"])
	arena.sound("khac", at)
	var nodes: Array = []
	var scr := _screen(nodes)
	var dial := {"n": s._patch(at, R, m["gio"], T + STAY + 0.4, 0.10)}
	var stand := s._node(g["tam"], m["gio"], at)
	nodes.append(stand)
	var hang: Array[Dictionary] = []
	for i in 40:
		var a := randf() * TAU
		hang.append({"o": Vector3(sin(a), 0, cos(a)) * sqrt(randf()) * R + Vector3(0, randf_range(0.4, 5.5), 0), "s": randf()})
	var motes := s._many(s._meshes["da"], m["sao"], at, 40, R + 4.0)
	motes.custom_aabb = AABB(Vector3.ONE * -14, Vector3.ONE * 28)
	nodes.append(motes)
	var zone := {"at": at, "r": R, "by": by, "on": false}
	lags.append(zone)
	s._add(by, nodes, T + STAY + 0.5, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var after := now - T
		var k := smoothstep(0.35, T, now) * (1.0 - smoothstep(STAY, STAY + 0.2, after))
		scr.set_shader_parameter("still", k)
		scr.set_shader_parameter("flash", 0.55 * exp(-absf(after) * 14.0) + 0.6 * exp(-absf(after - STAY) * 12.0))
		# kim chạy nhanh rồi khựng lại đúng lúc thời gian đứng
		var turn := 9.0 * (1.0 - pow(1.0 - clampf(now / T, 0.0, 1.0), 2.0)) + maxf(after, 0.0) * 0.12
		for n: Variant in [dial["n"], stand]:
			if is_instance_valid(n):
				n.set_instance_shader_parameter("turn", turn)
				n.set_instance_shader_parameter("fade", smoothstep(0.1, 0.5, now) * (1.0 - smoothstep(STAY, STAY + 0.4, after)) * (0.75 if n == stand else 0.9))
		var up := at + Vector3(0, 8.2, 0) + u._flat(at - by.global_position + Vector3(0.001, 0, 0)) * 4.0
		stand.transform = Transform3D(_to_eye(up).scaled(Vector3(4.6, 4.6, 4.6)), up)
		for i in 40:
			var h := hang[i]
			var grow := smoothstep(0.3, T, now) * (1.0 - smoothstep(STAY, STAY + 0.25, after))
			motes.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(h["s"] * 9.0, h["s"] * 5.0 + minf(now, T) * 2.0, 0)).scaled(Vector3.ONE * maxf(grow * (0.05 + 0.10 * h["s"]), 0.001)), h["o"] + Vector3(0, minf(now, T) * 0.6, 0)))
		if after < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		e.erase("danger")
		zone["on"] = after < STAY
		if after < STAY:
			for d in inside(by, at, R, 14.0):
				if d is Player:
					(d as Player).lag_t = 0.12
			for x in arena._shots:
				var n: Node3D = x["node"]
				if x["by"] != by and Vector2(n.position.x - at.x, n.position.z - at.z).length() < R:
					n.position -= x["dir"] * x["speed"] * dt * 0.75
					x["t"] -= dt * 0.75
		elif not e.has("done"):
			e["done"] = true
			arena.sound("khac", at, 0.7)
			arena.sound("giang", at, 1.5)
			arena._quake(at, 1.1)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, R * 2.6, 0.5, true)
			for i in 40:
				var p: Vector3 = at + hang[i]["o"]
				s.bit(4, p, (p - at).normalized() * 9.0, 0.6, 0.30, 0.03, Color(0.60, 0.84, 1.0, 1.0), 1.5)
			for d in inside(by, at, R, 14.0):
				s._strike(d, by, &"quang_am", 72.0, (d.global_position - at + Vector3(0, 0.1, 0)).normalized(), true), func() -> void: lags.erase(zone))


# ---------- Tinh Hà Trụy Địa ----------

func _starfall(by: Player, dir: Vector3, t: Node3D) -> void:
	const N := 18
	const FALL := 0.62
	const R := 9.5
	const HIT := 2.7
	var at := s._spot(by, dir, t, 22.0)
	arena.sound("sam", by.aim())
	arena.sound("ngoc", at, 0.4)
	if by == arena.me:
		by.rig.gaze(T + 3.0, 1.0)
	var nodes: Array = []
	var scr := _screen(nodes)
	var stars: Array[Dictionary] = []
	for i in N:
		var a := randf() * TAU
		stars.append({"o": Vector3(sin(a), 0, cos(a)) * sqrt(randf()) * R, "t": T + i * 0.155, "aim": i % 3 == 0, "state": 0})
	var tail_mat: ShaderMaterial = s._mats["duoi"].duplicate()
	tail_mat.set_shader_parameter("tint", Color(0.42, 0.62, 1.0))
	var e0 := {"to": t}
	s._add(by, nodes, T + N * 0.155 + 1.6, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		scr.set_shader_parameter("stars", smoothstep(0.1, 0.9, now) * (1.0 - smoothstep(e["life"] - 0.7, e["life"], now)))
		for x in stars:
			if x["state"] == 0 and now > x["t"] - FALL:
				x["state"] = 1
				var p := at + (x["o"] as Vector3)
				if x["aim"] and is_instance_valid(e0["to"]) and e0["to"].alive() and e0["to"].global_position.distance_to(at) < 14.0:
					p = e0["to"].global_position
				p = s.ground(p)
				warn(by, p, HIT, FALL)
				var way := Vector3(0.45, -1.0, 0.25).normalized()
				var from := p - way * 26.0
				var ball := s._node(g["cau"], m["sao"], from)
				var tail := s._node(s._meshes["duoi"], tail_mat, from)
				tail.extra_cull_margin = 12.0
				var s0 := s._add(by, [ball, tail], FALL, func(q: Dictionary, _d: float) -> void:
					var k: float = q["t"] / FALL
					var pos := from.lerp(p, pow(k, 1.25))
					ball.transform = Transform3D(Basis.from_scale(Vector3.ONE * 0.48), pos)
					tail.transform = Transform3D(s._face(way).scaled(Vector3(5.0, 5.0, 3.2)), pos)
					s.bit(4, pos + s._ball(0.4), -way * 3.0 + s._ball(1.5), 0.6, 0.32, 0.03, Color(0.55, 0.75, 1.0, 1.0), 1.0))
				s._danger(s0, p, Vector3.UP, 0.0, HIT)
				x["p"] = p
			elif x["state"] == 1 and now >= x["t"]:
				x["state"] = 2
				var p: Vector3 = x["p"]
				arena.sound("no", p, 1.5)
				arena._quake(p, 0.45)
				s._lamp(p + Vector3(0, 1, 0), Color(0.55, 0.72, 1.0), 4.0, 0.3)
				arena._ring(p + Vector3(0, 0.3, 0), Vector3.UP, HIT * 2.6, 0.45, true)
				s._patch(p, HIT, s._mats["sem"], 4.0)
				s._dust(p, 1.6, 6)
				for i in 12:
					s.bit(4, p, s._ball(1.0).normalized() * randf_range(4.0, 11.0) + Vector3(0, 4, 0), 0.8, 0.26, 0.03, Color(0.55, 0.76, 1.0, 1.0), 1.4, 9.0)
				for d in inside(by, p, HIT):
					s._strike(d, by, &"tinh_ha", 22.0, (d.global_position - p + Vector3(0, 0.1, 0)).normalized(), true))


# ---------- Hoàng Tuyền Nhất Kiếm ----------

func _ink_cut(by: Player, dir: Vector3, t: Node3D) -> void:
	const LONG := 30.0
	const WIDE := 2.3
	const CUT := 1.0
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	var right := _right(flat)
	var o := by.global_position
	if by == arena.me:
		by.rig.gaze(CUT + 1.0, 0.7)
	arena.sound("sam", o, 1.4)
	for i in 5:
		warn(by, s.ground(o + flat * (3.5 + i * 6.0)), WIDE, CUT)
	var nodes: Array = []
	var scr := _screen(nodes)
	var strokes: Array[MeshInstance3D] = []
	for i in 3:
		strokes.append(s._node(g["net"], m["muc"] if i == 0 else m["muc_noi"], o))
		strokes[i].set_instance_shader_parameter("head", 0.0)
	nodes.append_array(strokes)
	s._add(by, nodes, CUT + 1.7, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var after := now - CUT
		scr.set_shader_parameter("ink", smoothstep(0.05, 0.55, now) * (1.0 - smoothstep(0.75, 1.55, after)))
		scr.set_shader_parameter("flash", exp(-maxf(after, 0.0) * 16.0) * float(after >= 0.0) * 0.9)
		if now > CUT - 0.42 and not e.has("draw"):
			e["draw"] = true
			arena.sound("rut_kiem", by.aim())
		if now > CUT - 0.16 and not e.has("swing"):
			e["swing"] = true
			by.hero.slash(2, false)
		var mid := o + flat * (LONG * 0.5 + 0.8)
		mid.y = maxf(arena.height(mid.x, mid.z), o.y)
		for i in 3:
			# một nét nằm trên đất đúng đường chém, hai nét chéo cắt ngang khung hình
			if i > 0:
				var c := o + flat * 10.0 + Vector3(0, 2.6, 0)
				var f := _to_eye(c) * Basis(Vector3.BACK, 0.34 if i == 1 else 0.27)
				strokes[i].transform = Transform3D(Basis(f.x * 25.0, f.y * (4.6 if i == 1 else 1.3), f.z), c + Vector3(0, 0.6 if i == 1 else 3.0, 0))
				strokes[i].set_instance_shader_parameter("head", clampf((after + 0.05 - i * 0.03) / 0.10, 0.0, 1.0))
				strokes[i].set_instance_shader_parameter("fade", 1.0 - smoothstep(0.35, 1.2, after))
				continue
			var b := Basis(flat, right, Vector3.UP)
			b.z = b.x.cross(b.y).normalized()
			var wide := WIDE * 2.3
			strokes[i].transform = Transform3D(Basis(b.x * LONG, b.y * wide, b.z), mid + Vector3(0, 0.18, 0))
			strokes[i].set_instance_shader_parameter("head", clampf((after + 0.02 - i * 0.03) / 0.10, 0.0, 1.0))
			strokes[i].set_instance_shader_parameter("fade", 1.0 - smoothstep(0.55, 1.6, after))
		if after < 0.0:
			s._danger(e, o + flat * 12.0, Vector3.UP, 0.0, 12.0)
			return
		if not e.has("cut"):
			e["cut"] = true
			e.erase("danger")
			arena.sound("kiem_tran", o, 0.5)
			arena._quake(o + flat * 6.0, 1.5)
			for i in 26:
				var p := o + flat * randf_range(2.0, LONG) + right * randf_range(-1.5, 1.5) + Vector3(0, randf_range(0.5, 3.0), 0)
				s.bit(1, p, right * randf_range(-6, 6) + Vector3(0, randf_range(0, 4), 0), 1.2, 0.35, 1.3, Color(0.03, 0.03, 0.04, 0.9), 2.5, 4.0)
			for d in s._others(by):
				var to: Vector3 = d.global_position - o
				var l := to.dot(flat)
				if l > 0.0 and l < LONG and absf(to.dot(right)) < WIDE and absf(to.y - flat.y * l) < 6.0:
					if s._strike(d, by, &"hoang_tuyen", 118.0, flat, true):
						by.hero.hitstop(0.14)
						for i in 14:
							s.bit(3, d.aim(), flat * randf_range(2.0, 8.0) + s._ball(4.0) + Vector3(0, 2, 0), 1.6, 0.34, 0.26, Color(0.80, 0.05, 0.05, 1.0), 1.2, 3.0))
