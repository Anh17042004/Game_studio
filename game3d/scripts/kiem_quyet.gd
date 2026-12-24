class_name KiemQuyet
extends RefCounted
## Nhất Kiếm Khai Thiên, Luân Hồi Quyền, Tam Thế Thân, Phiên Thiên Ấn.

const T := Spells.DOWN_T
const GOLD := Color(1.0, 0.80, 0.42)
const REALM := [Color(1.0, 0.82, 0.42), Color(0.50, 0.82, 1.0), Color(1.0, 0.28, 0.14), Color(0.46, 0.88, 0.34), Color(0.66, 0.48, 1.0), Color(1.0, 0.52, 0.12)]
var s: Spells
var a: Dao
var u: Ults
var th: ThanThong
var arena: Arena
var m := {}
var g := {}


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	u = sp.ults
	th = sp.than
	arena = sp.arena
	for k: Array in [["cong", "cong_troi", {}], ["troi", "anh_troi", {}], ["khai", "kiem_loi", {"tint": Color(1.0, 0.76, 0.36), "deep": Color(0.95, 0.50, 0.12)}], ["vet_khai", "vet_loi", {"tint": Color(1.0, 0.62, 0.24)}],
			["khe_vang", "khe_loi", {"tint": Color(1.0, 0.62, 0.24)}], ["cot_troi", "cot", {"tint": Color(1.0, 0.78, 0.42), "speed": 2.6}], ["trut", "quang_trut", {}], ["rach", "rach_troi", {}], ["quat", "chem_troi", {}], ["kim_kiem", "kiem_kim", {}], ["an_ky", "an_ky", {}], ["dao", "luc_dao", {}], ["quyen", "quyen", {}], ["duoi", "duoi_quyen", {}], ["manh", "coi_vo", {}], ["song", "song_vo", {}], ["vo_khong", "vo_khong", {}], ["quang", "quang_dat", {}],
			["loe_vang", "loe_sang", {"tint": Vector3(1.0, 0.60, 0.20), "heart": Vector3(1.0, 0.94, 0.80)}],
			["an", "an_ngoc", {}], ["dau", "dau_an", {}], ["nut_dia", "nut_dia", {}], ["xua", "tam_the", {"kind": 0.0}], ["sau", "tam_the", {"kind": 1.0}], ["g_xua", "guong", {"kind": 0.0}], ["g_sau", "guong", {"kind": 1.0}], ["g_dat", "guong", {"kind": 2.0}], ["luoi", "luoi", {}],
			["hq_sau", "hao_quang", {"tint": Color(0.55, 0.80, 1.0)}]]:
		m[k[0]] = th._mat(k[1], k[2])
	for k: String in ["xua", "sau"]:
		(m[k] as ShaderMaterial).set_shader_parameter("tex", load("res://assets/hero/bach_y_mau.png"))
	for k: String in ["an", "dau"]:
		(m[k] as ShaderMaterial).set_shader_parameter("face", load("res://assets/skill/an_mat.png"))
	(m["an"] as ShaderMaterial).set_shader_parameter("carve", load("res://assets/skill/an_ben.svg"))
	(m["an"] as ShaderMaterial).set_shader_parameter("rock", load(Arena.ENV + "tex/cliff_side_diffuse.jpg"))
	_cloud_mesh()
	_gate_mesh()
	_sky_blade_mesh()
	_sky_light_mesh()
	_seal_mesh()
	_shard_mesh()
	_tail_mesh()


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"khai_thien": _split_sky(by, dir, t)
		&"luan_hoi": _six_paths(by, dir, t)
		&"tam_the": _three_lives(by, dir, t)
		&"phien_thien": _great_seal(by, dir, t)


## Đứng tại chỗ ra chiêu, mặt hướng về phía đánh.
func _root(by: Player, clip: String, rate: float, hold: float) -> void:
	if by.flying:
		by._land()
	by.hero.stop_act()
	by.hero.full(clip, rate)
	by._lunge = Vector3.ZERO
	by._lunge_t = hold


func _look(by: Player, flat: Vector3) -> void:
	by.face = atan2(flat.x, flat.z)
	by._aim_dir = flat
	by._aim_t = 0.2


func _track(by: Player, t: Node3D, flat: Vector3, dt: float) -> Vector3:
	if is_instance_valid(t) and t.alive():
		return u._flat(flat.slerp(u._flat(t.global_position - by.global_position), 1.0 - exp(-9.0 * dt)))
	return flat


func _hue(by: Player, c: Vector3) -> Vector3:
	return c if by == arena.me else Vector3(1.0, 0.16, 0.10)


func _grid(st: SurfaceTool, base: int, w: int, h: int) -> void:
	for i in h:
		for j in w:
			var o := base + i * (w + 1) + j
			for k: int in [o, o + w + 1, o + w + 2, o, o + w + 2, o + 1]:
				st.add_index(k)


# ---------- Nhất Kiếm Khai Thiên ----------

func _cloud_mesh() -> void:
	var st := a._st()
	const W := 36
	const H := 54
	for half in 2:
		var sg := 1.0 if half == 0 else -1.0
		for i in H + 1:
			for j in W + 1:
				var v := j / float(W)
				st.set_uv(Vector2(v, float(i) / H))
				st.set_normal(Vector3.DOWN)
				st.add_vertex(Vector3(sg * (0.01 + pow(v, 1.6) * 190.0), 0, 40.0 - 260.0 * i / H))
		_grid(st, half * (W + 1) * (H + 1), W, H)
	g["bien"] = st.commit()
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 230
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 230:
		var far := (i + 0.5) / 230.0
		var sg := 1.0 if i % 2 == 0 else -1.0
		var x := sg * (2.0 + pow(rng.randf(), 1.5) * lerpf(70.0, 130.0, far))
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x, rng.randf_range(-7.0, 3.0) - 5.0 * (1.0 - far), -lerpf(6.0, 175.0, 1.0 - far))))
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(rng.randf(), lerpf(0.90, 0.12, far), rng.randf_range(24.0, 40.0) * lerpf(1.35, 0.75, far), x))
	g["may_bong"] = mm


func _box(st: SurfaceTool, at: Vector3, size: Vector3, c: Color) -> void:
	st.set_color(c)
	for f in 6:
		var n: Vector3 = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD][f]
		var x := n.cross(Vector3.UP if absf(n.y) < 0.5 else Vector3.RIGHT)
		var y := x.cross(n)
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_normal(n)
			st.set_uv(q * 0.5 + Vector2(0.5, 0.5))
			st.add_vertex(at + (n + x * q.x + y * q.y) * size * 0.5)


func _column(st: SurfaceTool, at: Vector3, r: float, h: float, c: Color) -> void:
	st.set_color(c)
	const N := 14
	for i in N:
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var x := TAU * (i + q.x) / N
			var n := Vector3(sin(x), 0, cos(x))
			st.set_normal(n)
			st.set_uv(Vector2((i + q.x) / N, q.y))
			st.add_vertex(at + n * r * (1.0 + 0.10 * absf(q.y - 0.5)) + Vector3(0, q.y * h, 0))


## Mái cong: bốn góc hất lên, sống mái ở giữa. Alpha màu = 0 để vật liệu biết là ngói.
func _roof(st: SurfaceTool, y: float, w: float, d: float, h: float, c: Color) -> void:
	st.set_color(Color(c.r, c.g, c.b, 0.0))
	const N := 24
	const K := 10
	var spot := func(i: int, j: int) -> Vector3:
		var x := i / float(N) * 2.0 - 1.0
		var z := j / float(K) * 2.0 - 1.0
		var e := absf(z)
		var side := maxf((absf(x) - 0.72) / 0.28, 0.0)
		var top := h * pow(1.0 - e, 1.45) * (1.0 - 0.35 * side)
		return Vector3(x * w * (1.0 + 0.05 * e), y + top + h * 0.42 * pow(absf(x), 5.0) * (0.45 + 0.55 * e), z * d)
	for i in N:
		for j in K:
			var p := [spot.call(i, j), spot.call(i + 1, j), spot.call(i + 1, j + 1), spot.call(i, j + 1)]
			var n: Vector3 = ((p[1] - p[0]) as Vector3).cross(p[3] - p[0]).normalized()
			if n.y < 0.0:
				n = -n
			for q: int in [0, 1, 2, 0, 2, 3]:
				st.set_normal(n)
				st.set_uv(Vector2((i + (1 if q == 1 or q == 2 else 0)) / float(N) * w * 1.3, (j + (1 if q > 1 else 0)) / float(K) * 7.0))
				st.add_vertex(p[q])
	# nẹp vàng dọc diềm và sống mái
	for x: float in [-1.0, 1.0]:
		_box(st, Vector3(x * w * 0.97, y + h * 0.62, 0), Vector3(w * 0.05, h * 0.55, d * 0.22), Color(0.95, 0.66, 0.26))
	_box(st, Vector3(0, y + h * 1.03, 0), Vector3(w * 1.55, h * 0.13, d * 0.16), Color(0.95, 0.66, 0.26))


func _gate_mesh() -> void:
	const JADE := Color(0.72, 0.74, 0.74)
	const TRIM := Color(0.95, 0.66, 0.26)
	const TILE := Color(0.60, 0.36, 0.10)
	const RED := Color(0.30, 0.055, 0.045)
	var st := a._st()
	for x: float in [-23.0, -9.5, 9.5, 23.0]:
		var mid := absf(x) < 12.0
		var h := 27.0 if mid else 20.0
		_column(st, Vector3(x, 0, 0), 1.75 if mid else 1.35, h, JADE)
		for y: float in [9.0, h - 3.0]:
			_column(st, Vector3(x, y, 0), 2.1 if mid else 1.65, 0.9, TRIM)
		_box(st, Vector3(x, 3.0, 0), Vector3(5.4, 6.0, 5.4), JADE)
	for k: Array in [[0.0, 20.5, 22.0, 2.2, RED], [0.0, 25.4, 23.5, 2.0, JADE], [-16.2, 15.6, 13.4, 1.8, RED], [16.2, 15.6, 13.4, 1.8, RED], [-16.2, 19.0, 15.0, 1.6, JADE], [16.2, 19.0, 15.0, 1.6, JADE]]:
		_box(st, Vector3(k[0], k[1], 0), Vector3(k[2], k[3], 2.6), k[4])
		_box(st, Vector3(k[0], k[1] - k[3] * 0.5, 0), Vector3(k[2], 0.35, 3.0), TRIM)
	for i in 11:                    # đấu củng đỡ mái
		_box(st, Vector3((i - 5) * 2.1, 27.2, 0), Vector3(0.9, 1.6, 5.0), TRIM if i % 2 == 0 else RED)
	_box(st, Vector3(0, 23.0, 1.7), Vector3(8.6, 3.4, 0.5), TRIM)
	_box(st, Vector3(0, 23.0, 2.0), Vector3(7.6, 2.6, 0.4), Color(0.05, 0.12, 0.30))
	_roof(st, 28.0, 15.5, 6.0, 5.0, TILE)
	_box(st, Vector3(0, 34.0, 0), Vector3(17.0, 3.2, 3.0), RED)
	_roof(st, 35.6, 11.8, 5.0, 5.6, TILE)
	for x: float in [-17.6, 17.6]:
		var base := SurfaceTool.new()
		base.begin(Mesh.PRIMITIVE_TRIANGLES)
		_roof(base, 20.0, 9.4, 4.8, 4.0, TILE)
		st.append_from(base.commit(), 0, Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
	g["cong"] = st.commit()
	var d := a._st()
	_box(d, Vector3(3.9, 9.6, 0), Vector3(7.7, 19.2, 0.7), RED)
	for i in 5:
		for j in 7:
			_box(d, Vector3(1.0 + i * 1.45, 1.6 + j * 2.7, 0.5), Vector3(0.52, 0.52, 0.4), TRIM)
	_box(d, Vector3(0.35, 9.6, 0.1), Vector3(0.45, 19.2, 0.9), TRIM)
	g["canh"] = d.commit()


## Cự kiếm kim quang: thân sáu mặt dày bằng nửa bề ngang, chắn kiếm hình mây cuộn, trục Y từ 0 tới 1.
func _sky_blade_mesh() -> void:
	var st := a._st()
	# mỗi hàng: cao, nửa bề ngang, nửa bề dày, phần (0 chuôi, 0.5 chắn, 1 lưỡi)
	var rows := [[0.0, 0.10, 0.10, 0.5], [0.0015, 0.23, 0.23, 0.5], [0.0040, 0.23, 0.23, 0.5], [0.0055, 0.13, 0.13, 0.5], [0.0060, 0.14, 0.14, 0.0], [0.0250, 0.15, 0.15, 0.0], [0.0255, 0.30, 0.24, 0.5], [0.0275, 1.02, 0.26, 0.5], [0.0300, 1.20, 0.22, 0.5], [0.0318, 1.12, 0.24, 0.5], [0.0322, 0.68, 0.36, 0.5], [0.0350, 0.60, 0.34, 0.5]]
	for i in 29:
		var z := lerpf(0.0355, 1.0, i / 28.0)
		var w := lerpf(0.60, 0.50, z) * (1.0 - pow(maxf((z - 0.84) / 0.16, 0.0), 1.35))
		rows.append([z, w, w * 0.52, 1.0])
	const X := [-1.0, -0.42, 0.42, 1.0, 0.42, -0.42, -1.0]
	const Z := [0.0, 1.0, 1.0, 0.0, -1.0, -1.0, 0.0]
	for i in rows.size() - 1:
		for j in 6:
			var p: Array[Vector3] = []
			var u: Array[Vector2] = []
			for q: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)]:
				var r: Array = rows[i + q.x]
				p.append(Vector3(X[j + q.y] * r[1], r[0], Z[j + q.y] * r[2]))
				u.append(Vector2(X[j + q.y] * 0.5 + 0.5, r[0]))
			var n := Vector3((Z[j + 1] - Z[j]) * 0.52, 0, -(X[j + 1] - X[j])).normalized()
			if n.dot(Vector3(X[j] + X[j + 1], 0, Z[j] + Z[j + 1])) < 0.0:
				n = -n
			var flip := (p[1] - p[0]).cross(p[2] - p[0]).dot(n) > 0.0
			for k: int in ([0, 2, 1, 0, 3, 2] if flip else [0, 1, 2, 0, 2, 3]):
				st.set_color(Color(maxf(rows[i][3], rows[i + 1][3]) if rows[i][3] != 0.5 else rows[i][3], 0, 0))
				st.set_uv(u[k])
				st.set_normal(n)
				st.add_vertex(p[k])
	g["khai"] = st.commit()


## Các khối ánh sáng của chiêu khai thiên: quạt chém, đường rạch trên mây, chùm thiên quang.
func _sky_light_mesh() -> void:
	var st := a._st()
	const N := 40
	for i in N + 1:
		var x := deg_to_rad(lerpf(2.0, 97.0, i / float(N)))
		for j in 7:
			var r := lerpf(0.04, 1.0, j / 6.0)
			st.set_uv(Vector2(i / float(N), j / 6.0))
			st.set_normal(Vector3.RIGHT)
			st.add_vertex(Vector3(0, sin(x) * r, -cos(x) * r))
	_grid(st, 0, 6, N)
	g["quat"] = st.commit()
	st = a._st()
	for i in 41:
		for j in 5:
			st.set_uv(Vector2(j / 4.0, i / 40.0))
			st.set_normal(Vector3.DOWN)
			st.add_vertex(Vector3((j / 4.0 - 0.5) * 34.0, 0, 14.0 - 230.0 * i / 40.0))
	_grid(st, 0, 4, 40)
	g["rach"] = st.commit()
	var rows := []
	for i in 13:
		rows.append([lerpf(1.0, 2.3, i / 12.0), i / 12.0])
	g["trut"] = s._lathe(rows, 22)


## Hất kiếm từ đất lên trời: mũi kiếm rạch một đường sáng qua biển mây, mây dạt hai bên, cổng trời mở, thiên quang đổ xiên xuống dọc đường chém.
func _split_sky(by: Player, dir: Vector3, t: Node3D) -> void:
	const RISE := 0.48              # mũi kiếm bắt đầu hất lên
	const TOP := 0.66               # tới đỉnh trời, đường rạch chạy hết trần mây
	const PART := 0.86              # giữ đường rạch hai phần mười giây rồi mây mới rẽ
	const LOCK := 1.28
	const HIT := 1.92
	const LIFE := 5.0
	const FAR := 40.0
	const HALF := 3.8
	const LONG := 100.0
	const BIG := 2.5                # trời cao gấp hai lần rưỡi so với bản đầu
	const HIGH := 108.0
	var flat := u._flat((t.global_position - by.global_position) if t != null else dir)
	_root(by, "Khai_Thien", 1.0, HIT + 0.15)
	arena.gloom(LIFE)
	arena.sound("sam", by.aim(), 0.8)
	if by == arena.me:
		by.rig.gaze(HIT + 1.7, 1.35, 0.42, 4.5, 13.0, 1.1)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.80)
	scr.set_shader_parameter("dome", 1.0)
	scr.set_shader_parameter("flash_tint", Vector3(0.62, 0.46, 0.26))
	var sea_mat := th._mat("bien_may")
	var c0 := by.global_position
	var face := Basis.looking_at(flat, Vector3.UP)              # trục -Z của khối chỉ theo hướng chém
	var wide_box := AABB(Vector3(-230, -60, -260), Vector3(460, 120, 340))
	var sea := s._node(g["bien"], sea_mat, c0 + Vector3(0, HIGH, 0))
	sea.basis = face.scaled(Vector3.ONE * BIG)
	sea.custom_aabb = wide_box
	sea.sorting_offset = -160.0
	var seat := c0 + flat * 232.0 + Vector3(0, 120.0, 0)
	var door := seat + Vector3(0, 9.0 * BIG, 0)                 # lòng cửa, nơi thiên quang đổ ra
	var beam := (door - (c0 + flat * 20.0)).normalized()
	scr.set_shader_parameter("sun_dir", beam)
	var q := QuadMesh.new()
	q.size = Vector2(150, 130) * BIG
	var sky := s._node(q, m["troi"], seat + flat * 60.0 + Vector3(0, 48, 0))
	sky.basis = s._face(-flat)
	sky.sorting_offset = -190.0
	var stand := Basis(Vector3.UP, atan2(-flat.x, -flat.z)).scaled(Vector3.ONE * BIG)
	var gate := s._node(g["cong"], m["cong"], seat)
	gate.basis = stand
	gate.sorting_offset = -80.0
	var doors: Array[MeshInstance3D] = []
	for i in 2:
		var d := s._node(g["canh"], m["cong"], seat)
		d.sorting_offset = -79.0
		doors.append(d)
	var blade := s._node(g["khai"], m["kim_kiem"], c0)
	blade.custom_aabb = AABB(Vector3(-4, -0.1, -4), Vector3(8, 1.3, 8))
	blade.visible = false
	var puff_mat := th._mat("may_bong", {"big": BIG, "puff": 2.5, "may_a": load("res://assets/env/may/may_a.png"), "may_b": load("res://assets/env/may/may_b.png"), "door": door})
	var puffs := MultiMeshInstance3D.new()
	puffs.multimesh = g["may_bong"]
	puffs.material_override = puff_mat
	puffs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puffs.custom_aabb = wide_box
	puffs.sorting_offset = -120.0
	s.add_child(puffs)
	puffs.transform = Transform3D(face.scaled(Vector3.ONE * BIG), c0 + Vector3(0, HIGH, 0))
	var cut := s._node(g["rach"], m["rach"], c0 + Vector3(0, HIGH + 9.0, 0))
	cut.basis = face.scaled(Vector3.ONE * BIG)
	cut.sorting_offset = -60.0
	var fans: Array[MeshInstance3D] = []
	for i in 3:                    # ba lớp quạt sát nhau cho vệt chém có bề dày khi nhìn gần dọc
		var f := s._node(g["quat"], m["quat"], c0)
		f.sorting_offset = -20.0
		fans.append(f)
	nodes.append_array([sea, puffs, sky, gate, blade, cut])
	nodes.append_array(doors)
	nodes.append_array(fans)
	var side := a._right(flat)
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < HIT:
			e["t"] = LIFE
			return
		var gone := 1.0 - smoothstep(LIFE - 0.9, LIFE - 0.05, now)
		if now < HIT:
			_look(by, flat)
		# kiếm khí tụ dọc mặt đất rồi hất ngược lên đỉnh trời
		var k := clampf((now - RISE) / (TOP - RISE), 0.0, 1.0)
		var up := k * k * (3.0 - 2.0 * k)
		var x := deg_to_rad(lerpf(5.0, 78.0, up))
		var way := (flat * cos(x) + Vector3.UP * sin(x)).normalized()
		var hand := by.hero.hand()
		var wide := side.rotated(way, 0.45)
		blade.visible = now > RISE - 0.16
		blade.transform = Transform3D(Basis(wide * 0.95, way * LONG * lerpf(0.25, 1.0, smoothstep(RISE - 0.16, RISE + 0.06, now)), wide.cross(way) * 0.95), hand + way * 0.4)
		blade.set_instance_shader_parameter("hot", 1.0 - smoothstep(TOP, TOP + 0.3, now))
		blade.set_instance_shader_parameter("fade", smoothstep(RISE - 0.16, RISE - 0.04, now) * (1.0 - smoothstep(PART + 0.05, PART + 0.42, now)))
		for i in 3:
			fans[i].transform = Transform3D(face.scaled(Vector3.ONE * LONG * (1.0 + 0.02 * i)), hand + side * (i - 1) * 0.35)
			fans[i].set_instance_shader_parameter("run", up * 0.80 + 0.03)
			fans[i].set_instance_shader_parameter("fade", smoothstep(RISE - 0.02, RISE + 0.05, now) * (1.0 - smoothstep(TOP + 0.02, PART + 0.12, now)) * 0.8)
		# đường rạch chạy từ chân trời lên đỉnh đầu, đứng sáng một nhịp, rồi nở ra khi mây dạt
		var run := smoothstep(RISE + 0.05, TOP + 0.03, now)
		var slit := run * (1.0 - smoothstep(PART + 0.05, PART + 0.45, now))
		cut.set_instance_shader_parameter("run", run)
		cut.set_instance_shader_parameter("wide", smoothstep(PART, PART + 0.42, now))
		cut.visible = now > RISE and now < PART + 0.45
		if now >= RISE and not e.has("fan"):
			e["fan"] = true
			arena.sound("sword", hand, 0.55)
			for i in 26:
				s.bit(4, c0 + flat * randf_range(1.0, 14.0) + side * randf_range(-1.0, 1.0) + Vector3(0, 0.3, 0), flat * randf_range(2.0, 10.0) + Vector3(0, randf_range(8.0, 26.0), 0) + side * randf_range(-3.0, 3.0), 0.8, 0.42, 0.04, GOLD, 1.0)
			for i in 12:
				s.bit(1, c0 + flat * (2.0 + i * 1.3) + Vector3(0, 0.3, 0), side * (1.0 if i % 2 == 0 else -1.0) * randf_range(3.0, 7.0) + Vector3(0, 2.0, 0), 1.1, 1.0, 3.2, Color(0.72, 0.64, 0.52, 0.7), 2.6)
		if now >= TOP and not e.has("top"):
			e["top"] = true
			arena.sound("giang", c0 + flat * 14.0 + Vector3(0, 12, 0), 0.6)
			arena._quake(c0, 1.6)
		if now >= PART and not e.has("rip"):
			e["rip"] = true
			arena.sound("sam", c0 + flat * 16.0 + Vector3(0, 10, 0), 0.55)
		var flash := 0.55 * exp(-(now - TOP) * 6.0) if now >= TOP else 0.0
		var open := smoothstep(PART, PART + 0.95, now)
		var show := smoothstep(PART + 0.12, PART + 0.72, now) * gone
		var swing := smoothstep(LOCK, HIT - 0.12, now)
		var pour := smoothstep(HIT - 0.20, HIT, now)
		var hit := exp(-maxf(now - HIT, 0.0) * 1.5) * pour
		var glow := swing * (1.0 + 0.9 * hit)
		for mt: ShaderMaterial in [sea_mat, puff_mat]:
			mt.set_shader_parameter("fade", smoothstep(0.0, 0.42, now) * gone)
			mt.set_shader_parameter("open", open)
			mt.set_shader_parameter("slit", slit)
			mt.set_shader_parameter("glow", (0.25 * show + 0.75 * minf(glow, 1.2)) * gone)
		# cả cảnh sáng dần theo cửa trời: màn giông vơi bớt, nắng vàng rọi từ phía cổng
		if now >= HIT:
			flash += 0.35 * exp(-(now - HIT) * 7.0)
		scr.set_shader_parameter("flash", flash)
		scr.set_shader_parameter("storm", 0.80 * smoothstep(0.0, 0.5, now) * (1.0 - smoothstep(LIFE - 0.7, LIFE, now)) * (1.0 - 0.34 * swing * gone - 0.22 * hit))
		scr.set_shader_parameter("cast", Vector3(0.42, 0.50, 0.66).lerp(Vector3(0.92, 0.74, 0.50), clampf(0.45 * swing + 0.5 * hit, 0.0, 1.0) * gone))
		scr.set_shader_parameter("sun_k", (0.35 * show + 0.65 * glow) * gone)
		arena.dawn(beam, (0.55 * swing + 1.1 * hit + 0.5 * slit) * gone)
		gate.set_instance_shader_parameter("fade", show)
		gate.set_instance_shader_parameter("glow", glow)
		sky.set_instance_shader_parameter("fade", show)
		sky.set_instance_shader_parameter("glow", glow)
		for i in 2:
			var sg := -1.0 if i == 0 else 1.0
			var hinge := seat - side * sg * 7.7 * BIG
			var ang := swing * 1.75
			var leaf := (side * sg * cos(ang) + flat * sin(ang)).normalized()
			doors[i].transform = Transform3D(Basis(-leaf, Vector3.UP, -leaf.cross(Vector3.UP)).scaled(Vector3.ONE * BIG), hinge + leaf * 7.7 * BIG)
			doors[i].set_instance_shader_parameter("fade", show)
			doors[i].set_instance_shader_parameter("glow", glow * 0.4)
		if now >= LOCK and not e.has("lane"):
			e["lane"] = true
			arena.sound("chuong", by.aim(), 0.55)
			if is_instance_valid(t) and t.alive():
				flat = u._flat(t.global_position - by.global_position)
				side = a._right(flat)
			e["from"] = by.global_position
			var w := th._lane(by.global_position, flat, FAR, HALF, m["khe_vang"])
			w.set_instance_shader_parameter("hue", _hue(by, Vector3(1.0, 0.74, 0.34)))
			s._add(null, [w], HIT - LOCK, func(x_: Dictionary, _d: float) -> void: w.set_instance_shader_parameter("warn", clampf(x_["t"] / (HIT - LOCK), 0.01, 1.0)))
		if now >= LOCK - 0.1 and now < HIT:
			s._danger(e, by.aim(), flat, 66.0, HALF)
		if now >= HIT - 0.20 and not e.has("done"):
			e["done"] = true
			_heaven_falls(by, e["from"], flat, FAR, HALF, door)
		if now >= HIT:
			e.erase("danger")
		# mưa linh quang rơi từ khe trời
		if now > PART + 0.5 and gone > 0.5 and randf() < dt * 40.0:
			s.bit(4, c0 + flat * randf_range(0.0, 34.0) + side * randf_range(-9.0, 9.0) + Vector3(0, randf_range(5.0, 18.0), 0), Vector3(0, -2.2, 0) + s._ball(0.8), 1.8, 0.26, 0.05, GOLD, 0.1),
		func() -> void: arena.dawn(Vector3.UP, 0.0))
	s._danger(s0, by.aim(), flat, 66.0, HALF)


## Thiên quang từ lòng cửa đổ xuống: chín chùm chạm đất nối nhau từ gần ra xa, chạm tới đâu đánh tới đó.
func _heaven_falls(by: Player, from: Vector3, flat: Vector3, far: float, half: float, door: Vector3) -> void:
	const DROP := 0.20              # ánh sáng đi từ cửa tới đất
	const STEP := 0.032
	var side := a._right(flat)
	var spots: Array[Vector3] = []
	var beams: Array[MeshInstance3D] = []
	for i in 9:
		var p := s.ground(from + flat * (4.0 + i * (far - 5.0) / 8.0))
		spots.append(p)
		var b := s._node(g["trut"], m["trut"], p)
		var long := door + side * (i - 4) * 1.5 - p
		var z := side.cross(long.normalized()).normalized()
		b.basis = Basis(side * 2.3, long, z * 2.3)
		b.sorting_offset = 10.0
		beams.append(b)
	var lit := th._lane(from - flat * 5.0, flat, far + 12.0, half * 4.2, m["quang"])
	lit.set_instance_shader_parameter("tint", Vector3(1.0, 0.68, 0.30))
	beams.append(lit)
	s._add(by, beams, 2.3, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if now >= DROP and not e.has("hit0"):
			e["hit0"] = true
			arena.sound("giang", from + flat * 10.0, 0.7)
			arena.sound("no", from + flat * 14.0, 0.7)
			arena._quake(from + flat * 6.0, 2.6)
			s._lamp(from + flat * 9.0 + Vector3(0, 4, 0), GOLD, 9.0, 1.2)
			s._lamp(from + flat * 24.0 + Vector3(0, 4, 0), GOLD, 9.0, 1.4)
			s._linger(by, &"khai_thien", from, half, 2.8, 5.0, flat, far)
			s._wave(by, &"khai_thien", from, 8.0, 40.0, flat, far)
			var crack := th._lane(from + flat * 1.2, flat, far, half * 1.5, m["khe_vang"])
			s._add(null, [crack], 6.0, func(x_: Dictionary, _d: float) -> void: crack.set_instance_shader_parameter("age", x_["t"]))
		var reach := far * clampf((now - DROP) / (STEP * 8.0), 0.0, 1.0) + 3.0
		if now >= DROP and now < DROP + STEP * 8.0 + 0.10:
			for d in th._in_lane(by, from, flat, minf(reach, far), half):
				if not e["hit"].has(d):
					e["hit"].append(d)
					if s._strike(d, by, &"khai_thien", 92.0, Vector3(flat.x, -1.0, flat.z).normalized(), true) and d is Player:
						(d as Player).press_down(0.8)
		lit.set_instance_shader_parameter("fade", 0.85 * smoothstep(DROP - 0.05, DROP + 0.10, now) * (1.0 - smoothstep(0.6, 2.1, now)))
		for i in 9:
			var x := now - i * STEP
			beams[i].set_instance_shader_parameter("fall", clampf(x / DROP, 0.0, 1.0))
			beams[i].set_instance_shader_parameter("fade", 0.42 * smoothstep(0.0, 0.05, x) * (1.0 - smoothstep(DROP + 0.35, DROP + 1.25, x)))
			if x >= DROP and not e.has(i):
				e[i] = true
				var p := spots[i]
				arena._ring(p + Vector3(0, 0.3, 0), Vector3.UP, 7.5, 0.45)
				var seal := s._patch(p, 3.1, m["an_ky"], 1.9, 0.12)
				seal.sorting_offset = 4.0
				s._debris(p, 2.4, 4)
				for j in 6:
					var z := side * (1.0 if j % 2 == 0 else -1.0)
					s.bit(1, p + flat * randf_range(-2, 2) + Vector3(0, 0.4, 0), z * randf_range(5.0, 12.0) + Vector3(0, randf_range(1.0, 5.0), 0), randf_range(1.0, 1.9), 1.6, 4.6, Color(0.86, 0.70, 0.48, 0.75), 2.6)
					s.bit(4, p + s._ball(1.0) + Vector3(0, 1, 0), z * randf_range(2.0, 9.0) + Vector3(0, randf_range(5.0, 15.0), 0), 1.0, 0.42, 0.03, GOLD, 1.2, 7.0)
			# kim quang bốc ngược lên từ ấn ký
			if x > DROP and x < DROP + 1.1 and randf() < dt * 16.0:
				s.bit(4, spots[i] + Vector3(randf_range(-2.6, 2.6), 0.2, randf_range(-2.6, 2.6)), Vector3(randf_range(-0.4, 0.4), randf_range(4.0, 9.0), randf_range(-0.4, 0.4)), 1.3, 0.24, 0.03, GOLD, 0.5))


# ---------- Luân Hồi Quyền ----------

## Một cửa cõi cắt sẵn thành chín mươi mảnh lồi ghép kín, mảnh ở giữa nhỏ hơn.
func _shard_mesh() -> void:
	const N := 90
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var mid := PackedVector2Array()
	for i in N:
		mid.append(Vector2.from_angle(i * 2.39996 + rng.randf_range(-0.3, 0.3)) * pow((i + 0.6) / N, 0.62) * 0.97)
	var st := a._st()
	for i in N:
		var cell := PackedVector2Array()
		for k in 28:
			cell.append(Vector2.from_angle(TAU * k / 28.0))
		for j in N:
			if j == i or cell.is_empty():
				continue
			var n := mid[j] - mid[i]
			var c := n.dot((mid[i] + mid[j]) * 0.5)
			var cut := PackedVector2Array()
			for k in cell.size():
				var p := cell[k]
				var q := cell[(k + 1) % cell.size()]
				var dp := n.dot(p) - c
				var dq := n.dot(q) - c
				if dp <= 0.0:
					cut.append(p)
				if (dp < 0.0 and dq > 0.0) or (dp > 0.0 and dq < 0.0):
					cut.append(p.lerp(q, dp / (dp - dq)))
			cell = cut
		if cell.size() < 3:
			continue
		var heart := Vector2.ZERO
		for p in cell:
			heart += p / cell.size()
		var r := [rng.randf(), rng.randf(), rng.randf()]
		for k in cell.size():
			for v: Array in [[heart, 1.0], [cell[k], 0.0], [cell[(k + 1) % cell.size()], 0.0]]:
				var p: Vector2 = v[0]
				st.set_color(Color(r[0], r[1], v[1], r[2]))
				st.set_uv(Vector2(p.x * 0.5 + 0.5, 0.5 - p.y * 0.5))
				st.set_uv2(heart)
				st.set_normal(Vector3.BACK)
				st.add_vertex(Vector3(p.x, p.y, 0) * 2.7)
	g["manh"] = st.commit()


## Đuôi khí: một trục sáng thuôn và sáu dải lụa mảnh quấn quanh, chạy từ cổ tay (y = 0) về sau.
func _tail_mesh() -> void:
	const H := 40
	var st := a._st()
	for i in H + 1:
		var v := i / float(H)
		for j in 17:
			var x := TAU * j / 16.0
			var o := Vector3(sin(x), 0, cos(x))
			st.set_color(Color(1, 0, 0))
			st.set_uv(Vector2(j / 16.0, v))
			st.set_normal(o)
			st.add_vertex(o * 0.15 * (1.0 - 0.75 * v) + Vector3(0, v * 2.4, 0))
	_grid(st, 0, 16, H)
	for k in 6:
		var base := (H + 1) * 17 + k * (H + 1) * 3
		for i in H + 1:
			var v := i / float(H)
			var x := TAU * (k / 6.0 + v * 1.1)
			var r := 0.17 + 0.17 * sqrt(v) + 0.03 * sin(v * 9.0 + k * 2.0)
			var wide := lerpf(0.30, 0.10, v) * (1.0 if k % 2 == 0 else 0.7)
			for j in 3:
				var o := Vector3(sin(x + (j - 1) * wide), 0, cos(x + (j - 1) * wide))
				st.set_color(Color(k / 6.0, 0, 0))
				st.set_uv(Vector2(j / 2.0, v))
				st.set_normal(o)
				st.add_vertex(o * r + Vector3(0, v * 2.4, 0))
		_grid(st, base, 2, H)
	g["duoi"] = st.commit()


## Từ chỗ đứng nhìn dọc đường quyền, vật chắn cao đầu tiên (cổng, vách, cây) cách bao xa.
func _clear(from: Vector3, flat: Vector3, far: float) -> float:
	var q := PhysicsShapeQueryParameters3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(4.6, 2.2, 0.6)
	q.shape = b
	q.collision_mask = 1
	q.transform = Transform3D(s._face(flat), s.ground(from + flat * 2.0) + Vector3(0, 5.0, 0))
	q.motion = flat * far
	var free := arena.get_world_3d().direct_space_state.cast_motion(q)
	return 2.0 + far * (free[0] if free.size() > 0 else 1.0)


## Sáu cõi luân hồi quay thành bánh xe sau lưng, xếp thành đường hầm rồi một đấm phá nát lần lượt cả sáu.
func _six_paths(by: Player, dir: Vector3, t: Node3D) -> void:
	const LOCK := 1.02
	const HIT := 1.50
	const FLY := 0.74
	const LIFE := 3.9
	const HALF := 3.8
	const HUB := 7.0
	const WIDE := 1.55              # cửa cõi nở ra bấy nhiêu lần khi thành đường hầm
	var st0 := {"flat": u._flat((t.global_position - by.global_position) if t != null else dir), "far": 32.0}
	_root(by, "Bat_An", 1.25, HIT + 0.35)
	arena.gloom(LIFE)
	arena.sound("chuong", by.aim(), 0.6)
	arena.sound("gam", by.aim(), 0.5)
	if by == arena.me:
		by.rig.gaze(LOCK, 3.2, 0.09)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.82)
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE * 5.4
	var gates: Array[MeshInstance3D] = []
	for i in 6:
		var d := s._node(qm, m["dao"], by.global_position)
		d.set_instance_shader_parameter("kind", float(i))
		d.set_instance_shader_parameter("fade", 0.0)
		gates.append(d)
	var hq := QuadMesh.new()
	hq.size = Vector2.ONE * 15.6
	var wheel := s._node(hq, u._m["hao"], by.global_position)
	wheel.sorting_offset = -10.0
	var fist := s._node(load("res://assets/hero/nam_dam.res"), m["quyen"], by.global_position)
	fist.visible = false
	fist.sorting_offset = 30.0
	nodes.append_array(gates)
	var tail := s._node(g["duoi"], m["duoi"], by.global_position)
	tail.visible = false
	tail.sorting_offset = 28.0
	var floor_q := PlaneMesh.new()
	floor_q.size = Vector2.ONE * 22.0
	var lit := s._node(floor_q, m["quang"], by.global_position)
	nodes.append_array([wheel, fist, tail, lit])
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < HIT:
			e["t"] = LIFE
			return
		if now < LOCK:
			st0["flat"] = _track(by, t, st0["flat"], dt)
		var flat: Vector3 = st0["flat"]
		var side := a._right(flat)
		if now < HIT + 0.25:
			_look(by, flat)
		var p := by.global_position
		var hub := p + Vector3(0, HUB, 0) + flat * 0.6
		var turn := now * 1.2 + now * now * 2.6
		var line := smoothstep(LOCK, HIT - 0.10, now)
		wheel.transform = Transform3D(s._face(-flat) * Basis(Vector3.BACK, turn * 0.5), hub - flat * 0.3)
		wheel.set_instance_shader_parameter("fade", smoothstep(0.1, 0.6, now) * (1.0 - smoothstep(LOCK, HIT, now)) * 0.9)
		if now >= LOCK and not e.has("lane"):
			e["lane"] = true
			e["from"] = p
			# gặp cổng hay vách cao thì đường hầm co lại vừa đủ, không xếp cõi xuyên qua công trình
			var room := _clear(p, flat, 32.0)
			if room > 15.0 and room < 32.0:
				st0["far"] = room - 0.6
			by.hero.full("Dam", 0.42 / (HIT - LOCK))
			if by == arena.me:
				by.rig.gaze(HIT - LOCK + FLY + 0.55, 2.4, 0.02, 7.5)
			arena.sound("dash", p, 0.5)
			var w := th._lane(p, flat, st0["far"], HALF, m["khe_vang"])
			w.set_instance_shader_parameter("hue", _hue(by, Vector3(1.0, 0.74, 0.34)))
			s._add(null, [w], HIT - LOCK, func(x: Dictionary, _d: float) -> void: w.set_instance_shader_parameter("warn", clampf(x["t"] / (HIT - LOCK), 0.01, 1.0)))
		if now >= LOCK - 0.25 and now < HIT:
			s._danger(e, by.aim(), flat, 44.0, HALF)
		var far: float = st0["far"]
		var gap := (far - 8.5) / 5.0
		var go := clampf((now - HIT) / FLY, 0.0, 1.0)
		# mũi quyền khựng lại một nhịp ở mỗi cõi rồi mới bung qua
		var beat := go * 6.6
		var reach := minf(4.6 + gap * (beat - 0.8 - 0.75 * sin(TAU * (beat - 0.8)) / TAU), far)
		if go <= 0.0:
			reach = 0.0
		# đứng phía địch nhìn lại thì cõi chưa vỡ phải che nắm đấm
		var behind := (arena.rig.get_viewport().get_camera_3d().global_position - fist.position).dot(flat) < 0.0
		fist.sorting_offset = 30.0 if behind else 0.0
		tail.sorting_offset = 28.0 if behind else -2.0
		var broken := 0
		for i in 6:
			var ang := turn + TAU * i / 6.0
			var born := smoothstep(0.08 + 0.09 * i, 0.32 + 0.09 * i, now)
			if born > 0.0 and not e.has("g%d" % i):
				e["g%d" % i] = true
				arena.sound("kiem_tran", p, 0.6 + 0.12 * i)
				s._lamp(hub, REALM[i], 2.5, 0.35)
			var on := hub + (side * sin(ang) + Vector3.UP * cos(ang)) * 4.45 * (0.35 + 0.65 * born)
			var dist := 4.6 + i * gap
			var goal := s.ground(p + flat * dist) + Vector3(0, 4.4, 0)
			if e.has("from"):
				goal = s.ground(e["from"] + flat * dist) + Vector3(0, 4.4, 0)
			var arch := on.lerp(goal, line) + Vector3(0, sin(line * PI) * 2.0, 0)
			var near := smoothstep(gap, 0.0, dist - reach) if go > 0.0 else 0.0
			gates[i].transform = Transform3D(s._face(-flat) * Basis.from_scale(Vector3.ONE * lerpf(born * 0.80, WIDE, line)), arch + flat * near * 0.35)
			gates[i].sorting_offset = float(-i) if now > LOCK and behind else 0.0
			gates[i].set_instance_shader_parameter("fade", born * (1.0 - 0.30 * line))
			gates[i].set_instance_shader_parameter("strain", near)
			if e.has("b%d" % i):
				broken += 1
			elif go > 0.0 and reach >= dist - 0.05:
				e["b%d" % i] = true
				broken += 1
				gates[i].visible = false
				_break_realm(goal, flat, side, i, WIDE)
				fist.set_instance_shader_parameter("aura", Vector3(REALM[i].r, REALM[i].g, REALM[i].b))
		if now >= HIT and not e.has("go"):
			e["go"] = true
			arena.sound("palm", p, 0.5)
			arena.sound("giang", p, 1.1)
			arena._quake(p, 1.6)
			scr.set_shader_parameter("flash", 0.35)
			fist.visible = true
			s._lamp(p, GOLD, 11.0, FLY + 0.5, fist)
		if e.has("go"):
			scr.set_shader_parameter("flash", 0.35 * exp(-(now - HIT) * 7.0))
			var from: Vector3 = e["from"]
			# mỗi cõi bị phá lại tiếp thêm lực: nắm đấm lớn dần và nóng dần
			e["pow"] = lerpf(e.get("pow", 0.0), broken / 6.0, 1.0 - exp(-16.0 * dt))
			var power: float = e["pow"]
			var size := lerpf(2.4, 5.4, smoothstep(0.0, 0.16, go)) + 4.4 * power
			var after := now - HIT - FLY
			var grow := size * (1.0 + maxf(after, 0.0) * 0.5)
			var tip := s.ground(from + flat * reach) + Vector3(0, 4.4 + 0.02 * size, 0)
			fist.transform = Transform3D(Basis.looking_at(flat, Vector3.UP).scaled(Vector3.ONE * grow), tip - flat * size * 0.74)
			fist.set_instance_shader_parameter("power", power)
			fist.set_instance_shader_parameter("fade", smoothstep(0.0, 0.05, go) * (1.0 - smoothstep(0.02, 0.30, after)))
			lit.position = s.ground(tip - flat * size * 0.5) + Vector3(0, 0.12, 0)
			lit.set_instance_shader_parameter("fade", (0.32 + 0.30 * power) * smoothstep(0.0, 0.1, go) * (1.0 - smoothstep(0.0, 0.5, after)))
			var hue: Vector3 = Vector3(1.0, 0.66, 0.28)
			if broken > 0:
				hue = hue.lerp(Vector3(REALM[broken - 1].r, REALM[broken - 1].g, REALM[broken - 1].b), 0.40)
			lit.set_instance_shader_parameter("tint", hue)
			tail.visible = true
			var long := minf(size * 1.15, (reach + 1.0) / 2.4)
			tail.transform = Transform3D(Basis(side * size, -flat * maxf(long, 0.1), Vector3.UP * size), fist.position + flat * size * 0.02 + Vector3(0, 0.02 * size, 0))
			tail.set_instance_shader_parameter("fade", smoothstep(0.06, 0.32, go) * (1.0 - smoothstep(0.0, 0.40, after)))
			if go < 1.0:
				s._danger(e, tip, flat, 44.0, HALF)
				for j in 2:
					s.bit(4, tip - flat * size * randf_range(0.2, 1.0) + s._ball(size * 0.35), -flat * randf_range(2.0, 9.0) + s._ball(2.0), 0.7, 0.30, 0.03, GOLD, 1.0)
				s.bit(1, s.ground(tip - flat * size * 0.6) + side * randf_range(-3.0, 3.0) + Vector3(0, 0.4, 0), side * randf_range(-9.0, 9.0) + Vector3(0, 2.5, 0), 1.6, 1.6, 4.5, Color(0.62, 0.56, 0.48, 0.7), 2.4)
				for d in th._in_lane(by, from, flat, reach + 1.2, HALF):
					if not e["hit"].has(d):
						e["hit"].append(d)
						if s._strike(d, by, &"luan_hoi", 98.0, (flat + Vector3(0, 0.35, 0)).normalized(), true) and d is Player:
							(d as Player).toss(0.7)
			elif not e.has("boom"):
				e["boom"] = true
				e.erase("danger")
				_six_burst(by, from, flat, far, HALF, scr))
	s._danger(s0, by.aim(), st0["flat"], 44.0, HALF)


## Một cõi vỡ: mảnh tranh văng theo hình nón, sóng xung kích trên mặt cửa, bụi và gió ép xuống sân.
func _break_realm(at: Vector3, flat: Vector3, side: Vector3, i: int, wide: float) -> void:
	var c: Color = REALM[i]
	var hue := Vector3(c.r, c.g, c.b)
	var b := s._face(-flat)
	arena.sound("no", at, 0.75 + 0.1 * i)
	arena.sound("kiem_tran", at, 1.5 + 0.1 * i)
	arena._quake(at, 0.9 + 0.12 * i)
	s._lamp(at, c, 6.5, 0.4)
	var bits := s._node(g["manh"], m["manh"], at)
	bits.basis = b * Basis.from_scale(Vector3.ONE * wide)
	bits.custom_aabb = AABB(Vector3.ONE * -14.0, Vector3.ONE * 28.0)
	bits.sorting_offset = 20.0
	bits.set_instance_shader_parameter("kind", float(i))
	bits.set_instance_shader_parameter("power", 1.0 + 0.07 * i)
	s._add(null, [bits], 1.6, func(x: Dictionary, _d: float) -> void: bits.set_instance_shader_parameter("t", x["t"]))
	var q := QuadMesh.new()
	q.size = Vector2.ONE * (21.0 + i)
	var wave := s._node(q, m["song"], at)
	wave.basis = b
	wave.sorting_offset = 24.0
	wave.set_instance_shader_parameter("tint", hue)
	s._add(null, [wave], 0.55, func(x: Dictionary, _d: float) -> void: wave.set_instance_shader_parameter("age", x["t"] / 0.55))
	for j in 10:
		var x := randf() * TAU
		var o := side * sin(x) + Vector3.UP * cos(x)
		s.bit(4, at + o * 3.6, o * randf_range(5.0, 14.0) + flat * randf_range(4.0, 18.0), 0.8, 0.30, 0.03, c, 1.8)
	var g0 := s.ground(at)
	for j in 6:
		var sg := 1.0 if j % 2 == 0 else -1.0
		s.bit(1, g0 + side * sg * 2.0 + Vector3(0, 0.4, 0), side * sg * randf_range(5.0, 11.0) + Vector3(0, randf_range(1.0, 3.0), 0), 1.3, 1.4, 4.0, Color(0.66, 0.60, 0.52, 0.75), 2.6)


## Phá xong cõi thứ sáu: không gian ở cuối đường vỡ toác, lực của sáu cõi nổ ra một lượt.
func _six_burst(by: Player, from: Vector3, flat: Vector3, far: float, half: float, scr: ShaderMaterial) -> void:
	var at := s.ground(from + flat * far)
	var eye := at + Vector3(0, 4.6, 0)
	var b := s._face(-flat)
	a._slam(by, &"luan_hoi", at, 5.0, 0.0, 2.4)
	s._linger(by, &"luan_hoi", from, half, 2.2, 5.0, flat, far + 2.0)
	s._wave(by, &"luan_hoi", from, 8.0, 40.0, flat, far)
	arena.sound("no", at, 0.5)
	arena.sound("chuong", at, 0.45)
	s._lamp(eye, Color(1.0, 0.86, 0.62), 12.0, 0.9)
	s._add(null, [], 0.5, func(x: Dictionary, _d: float) -> void: scr.set_shader_parameter("flash", 0.75 * exp(-x["t"] * 9.0)))
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 27.0
	var rift := s._node(q, m["vo_khong"], eye)
	rift.basis = b
	rift.sorting_offset = 8.0
	s._add(null, [rift], 1.5, func(x: Dictionary, _d: float) -> void: rift.set_instance_shader_parameter("age", x["t"] / 1.5))
	var sun := (m["loe_vang"] as ShaderMaterial).duplicate() as ShaderMaterial
	var glow := s._node(q, sun, eye - flat * 0.5)
	glow.sorting_offset = 34.0
	s._add(null, [glow], 0.8, func(x: Dictionary, _d: float) -> void: sun.set_shader_parameter("age", clampf(x["t"] / 0.8, 0.0, 1.0)))
	for k in 2:                    # mảnh của cả sáu cõi bắn ra hai lớp
		var bits := s._node(g["manh"], m["manh"], eye)
		bits.basis = b * Basis(Vector3.BACK, 1.3 * k) * Basis.from_scale(Vector3.ONE * (2.0 + 0.8 * k))
		bits.custom_aabb = AABB(Vector3.ONE * -14.0, Vector3.ONE * 28.0)
		bits.sorting_offset = 22.0
		bits.set_instance_shader_parameter("kind", -1.0)
		bits.set_instance_shader_parameter("power", 1.15 - 0.5 * k)
		s._add(null, [bits], 1.6, func(x: Dictionary, _d: float) -> void: bits.set_instance_shader_parameter("t", x["t"]))
	for k in 3:
		var w := s._node(q, m["song"], eye)
		w.basis = b * Basis.from_scale(Vector3.ONE * (1.0 + 0.25 * k))
		w.sorting_offset = 24.0
		w.visible = false
		w.set_instance_shader_parameter("tint", [Vector3(1.0, 0.76, 0.36), Vector3(0.62, 0.42, 0.95), Vector3(0.95, 0.34, 0.14)][k])
		s._add(null, [w], 0.7 + 0.10 * k, func(x: Dictionary, _d: float) -> void:
			w.visible = x["t"] >= 0.10 * k
			w.set_instance_shader_parameter("age", clampf((x["t"] - 0.10 * k) / 0.7, 0.0, 1.0)))
	var scar := th._lane(from + flat * 2.0, flat, far - 2.0, half * 1.2, m["khe_vang"])
	s._add(null, [scar], 5.0, func(x: Dictionary, _d: float) -> void: scar.set_instance_shader_parameter("age", 0.8 + x["t"]))
	for j in 50:
		var o := s._ball(1.0).normalized()
		s.bit(4, eye + o, o * randf_range(7.0, 20.0) + Vector3(0, 2, 0), 1.1, 0.55, 0.04, GOLD if j % 3 else REALM[j % 6], 1.6)


# ---------- Tam Thế Thân ----------

func _ghost(mat: Material, size: float) -> Hero:
	var h := Hero.new()
	s.add_child(h)
	h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	h.scale = Vector3.ONE * size
	for c in h.cloth:
		c.material_override = mat
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.set_instance_shader_parameter("fade", 0.0)
	h.sword.material_override = mat
	return h


func _wave_cut(at: Vector3, way: Vector3, roll: float, size: float, c: Color, speed: float, life: float, wait := 0.0) -> void:
	var n := s._node(arena._crescent(), m["luoi"], at)
	n.set_instance_shader_parameter("tint", Vector3(c.r, c.g, c.b))
	n.visible = false
	var b := s._face(way) * Basis(Vector3.FORWARD, roll)
	s._add(null, [n], life + wait, func(e: Dictionary, _dt: float) -> void:
		var k: float = (e["t"] - wait) / life
		n.visible = k > 0.0
		n.transform = Transform3D(b.scaled(Vector3.ONE * size * (0.75 + 0.35 * k)), at + way * speed * maxf(e["t"] - wait, 0.0))
		n.set_instance_shader_parameter("fade", smoothstep(0.0, 0.1, k) * (1.0 - smoothstep(0.55, 1.0, k)) * 1.5))


## Hai tấm gương thời gian mở ra, thân quá khứ và thân tương lai bước ra, ba đời cùng chém một người.
func _three_lives(by: Player, dir: Vector3, t: Node3D) -> void:
	const RUSH := [1.02, 1.34]
	const HIT := [1.30, 1.62, 2.30]
	const DMG := [26.0, 32.0, 52.0]
	const BIG := [3.0, 4.1]
	const LEAD := [0.55, 0.35, 1.0] # khóa chỗ đánh trước mỗi nhát, nhát cuối nặng nhất nên báo sớm nhất
	const R := 5.6
	const LIFE := 3.6
	const TINT := [Color(1.0, 0.62, 0.26), Color(0.55, 0.82, 1.0)]
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	var side := a._right(flat)
	_root(by, "Bat_An", 1.1, 2.55)
	arena.gloom(LIFE)
	arena.sound("chuong", by.aim(), 1.4)
	arena.sound("kiem_tran", by.aim(), 0.5)
	if by == arena.me:
		by.rig.gaze(2.6, 1.7, 0.13)
	var nodes: Array = []
	_dusk_still(nodes, LIFE)
	var home := by.global_position
	var mirrors: Array[MeshInstance3D] = []
	var selves: Array[Hero] = []
	var from: Array[Vector3] = []
	for i in 2:
		var sg := -1.0 if i == 0 else 1.0
		var q := QuadMesh.new()
		q.size = Vector2.ONE * [9.5, 12.5][i]
		var c := s.ground(home + side * sg * [8.0, 9.6][i] + flat * 8.0)
		from.append(c)
		var g0 := s._node(q, m[["g_xua", "g_sau"][i]], c + Vector3(0, [3.9, 5.1][i], 0))
		g0.basis = s._face(-flat).rotated(Vector3.UP, -0.34 * sg)
		g0.set_instance_shader_parameter("fade", 0.0)
		g0.sorting_offset = -25.0
		mirrors.append(g0)
		var h := _ghost(m[["xua", "sau"][i]], BIG[i])
		h.position = c
		h.rotation.y = atan2(-flat.x, -flat.z)
		selves.append(h)
	var dq := QuadMesh.new()
	dq.size = Vector2.ONE * 15.0
	var dial := s._node(dq, m["g_dat"], home + Vector3(0, 0.12, 0))
	dial.basis = Basis(Vector3.RIGHT, -PI / 2.0)
	var hq := QuadMesh.new()
	hq.size = Vector2.ONE * 7.5
	var halo := s._node(hq, m["hq_sau"], from[1])
	nodes.append_array(mirrors)
	nodes.append_array(selves)
	nodes.append_array([dial, halo])
	var st0 := {"at": at}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < HIT[2]:
			e["t"] = LIFE
			return
		if now < HIT[2]:
			_look(by, u._flat((st0["at"] as Vector3) - by.global_position))
		# bám theo địch tới sát từng nhát
		var next := 0 if now < HIT[0] else (1 if now < HIT[1] else 2)
		if now < HIT[2] and is_instance_valid(t) and t.alive() and now < HIT[next] - LEAD[next]:
			var to: Vector3 = t.global_position - home
			st0["at"] = s.ground(home + Vector3(to.x, 0, to.z).limit_length(25.0))
		var goal: Vector3 = st0["at"]
		if now < HIT[2]:
			s._danger(e, goal, Vector3.UP, 0.0, R)
		dial.set_instance_shader_parameter("fade", smoothstep(0.0, 0.4, now) * (1.0 - smoothstep(LIFE - 0.8, LIFE, now)) * 0.8)
		for i in 2:
			var sg := -1.0 if i == 0 else 1.0
			var h := selves[i]
			mirrors[i].scale = Vector3.ONE * maxf(smoothstep(0.05, 0.45, now), 0.01)
			mirrors[i].set_instance_shader_parameter("fade", smoothstep(0.05, 0.35, now) * (1.0 - smoothstep(1.5, 2.0, now)))
			mirrors[i].set_instance_shader_parameter("wave", exp(-absf(now - 0.65) * 5.0))
			var fade := smoothstep(0.35, 0.75, now) * (1.0 - smoothstep(LIFE - 0.8, LIFE - 0.05, now))
			for c in h.cloth:
				c.set_instance_shader_parameter("fade", fade)
			h.sword.visible = fade > 0.4
			# bước ra khỏi gương, rồi áp sát địch từ hai phía
			var step := smoothstep(0.35, 0.95, now)
			var out_ := from[i] - (flat * 3.4 + side * sg * 1.2) * step
			var near: Vector3 = goal - flat.rotated(Vector3.UP, sg * -0.95) * [5.0, 6.4][i]
			var run := smoothstep(RUSH[i] - 0.05, HIT[i] - 0.06, now)
			var pos := s.ground(out_.lerp(near, run))
			var vel := (pos - h.position) / maxf(dt, 0.001)
			h.position = pos
			var to := u._flat(goal - pos) if now > RUSH[i] - 0.12 else -flat
			h.rotation.y = lerp_angle(h.rotation.y, atan2(to.x, to.z), 1.0 - exp(-16.0 * dt))
			h.drive(vel.limit_length(7.5) if run < 0.98 else Vector3.ZERO, true, dt)
			if run > 0.0 and run < 1.0:
				s.bit(4, pos + Vector3(0, randf_range(0.5, 1.6) * BIG[i], 0) + s._ball(1.0), s._ball(1.5), 0.6, 0.6, 0.05, TINT[i], 0.8)
			if randf() < dt * 22.0 * fade:
				s.bit(4 if i == 1 else 0, pos + Vector3(randf_range(-0.4, 0.4), randf_range(0.1, 1.8), randf_range(-0.3, 0.3)) * BIG[i], Vector3(0, 1.4, 0) + s._ball(0.8), 1.2, 0.34, 0.05, TINT[i], 0.3)
			if i == 1:
				halo.transform = Transform3D(s._face(-Vector3(sin(h.rotation.y), 0, cos(h.rotation.y))) * Basis(Vector3.BACK, now * 0.5), pos + Vector3(0, 1.52 * BIG[1], 0) - Vector3(sin(h.rotation.y), 0, cos(h.rotation.y)) * 0.8)
				halo.set_instance_shader_parameter("fade", fade * 0.75 * (1.0 - smoothstep(RUSH[1] - 0.1, HIT[1] - 0.1, now)))
			for j: int in [i, 2]:
				if now >= HIT[j] - 0.30 and not e.has("w%d%d" % [i, j]):
					e["w%d%d" % [i, j]] = true
					h.slash(1 if j == 2 else 0, false)
					arena.sound("dash", pos, 0.6)
		for j in 3:
			var early: float = maxf(LEAD[j], 0.55) if j < 2 else HIT[2] - HIT[1]
			if now >= HIT[j] - early and not e.has("m%d" % j):
				e["m%d" % j] = true
				if j == 2:
					by.hero.stop_full()
				a.warn(by, goal, R, early)
			if j == 2 and now >= HIT[2] - 0.28 and not e.has("me"):
				e["me"] = true
				by.hero.slash(1, false)
			if now >= HIT[j] and not e.has("h%d" % j):
				e["h%d" % j] = true
				if j == 2:
					e.erase("danger")
				_life_hit(by, j, goal, flat, selves, R, DMG[j], TINT))
	s._danger(s0, at, Vector3.UP, 0.0, R)


## Trời ngả sang đêm sao, thời gian như đứng lại.
func _dusk_still(nodes: Array, long: float) -> void:
	var scr := a._screen(nodes)
	s._add(null, [], long, func(e: Dictionary, _dt: float) -> void:
		scr.set_shader_parameter("stars", 0.92 * smoothstep(0.0, 0.5, e["t"]) * (1.0 - smoothstep(long - 0.6, long, e["t"]))))


func _life_hit(by: Player, j: int, at: Vector3, flat: Vector3, selves: Array[Hero], r: float, dmg: float, tint: Array) -> void:
	var c := at + Vector3(0, 1.6, 0)
	var who := [[selves[0].position, tint[0]], [selves[1].position, tint[1]], [by.global_position, Color(1.0, 0.96, 0.86)]]
	arena.sound("sword", at, [0.9, 0.7, 0.5][j])
	arena._quake(at, [1.0, 1.3, 2.4][j])
	for i in 3:
		if i == j or j == 2:
			var way := u._flat(at - (who[i][0] as Vector3))
			var size: float = [6.0, 7.5, 6.5][i] * (1.25 if j == 2 else 1.0)
			_wave_cut(c + Vector3(0, 1.2, 0) - way * 6.0, way, [0.7, -0.7, PI * 0.5][i], size, who[i][1], 26.0, 0.50)
			for k in 16:
				s.bit(4, c + s._ball(1.5), way * randf_range(4.0, 16.0) + s._ball(6.0), 0.8, 0.46, 0.04, who[i][1], 1.6)
	if j == 2:
		arena.sound("giang", at, 0.8)
		arena.sound("chuong", at, 0.7)
		s._linger(by, &"tam_the", at, r, 1.3, 4.0)
		s._wave(by, &"tam_the", at, 11.0, 26.0)
		a._slam(by, &"tam_the", at, r, 0.0, 2.0, Color(0.85, 0.88, 1.0))
		var q := QuadMesh.new()
		q.size = Vector2.ONE * r * 3.2
		var dial := s._node(q, m["g_dat"], at + Vector3(0, 0.2, 0))
		dial.basis = Basis(Vector3.RIGHT, -PI / 2.0)
		s._add(null, [dial], 1.4, func(e: Dictionary, _dt: float) -> void: dial.set_instance_shader_parameter("fade", 1.4 * (1.0 - smoothstep(0.4, 1.4, e["t"]))))
	else:
		s._dust(at, r * 0.5, 8)
		arena._ring(c, flat, 6.0, 0.35, j == 1)
	for d in a.inside(by, at, r, 7.0):
		if s._strike(d, by, &"tam_the", dmg, (d.global_position - at + flat * 0.5 + Vector3(0, 0.4, 0)).normalized(), true) and d is Player:
			(d as Player).slow(0.8)


# ---------- Phiên Thiên Ấn ----------

func _seal_mesh() -> void:
	var st := a._st()
	const JADE := Color(0.0, 0, 0)
	const TRIM := Color(0.25, 0, 0)
	const ROCK := Color(0.5, 0, 0)
	const FACE := Color(0.75, 0, 0)
	# thân ấn: từng đai vuông chồng lên nhau [nửa cạnh dưới, cao dưới, nửa cạnh trên, cao trên, chất]
	for k: Array in [[0.94, 0.00, 1.0, 0.05, TRIM], [1.0, 0.05, 1.0, 0.10, TRIM], [0.965, 0.10, 0.965, 0.62, JADE], [1.0, 0.62, 1.0, 0.68, TRIM], [1.0, 0.68, 0.90, 0.74, TRIM], [0.86, 0.74, 0.86, 0.84, JADE], [0.92, 0.84, 0.92, 0.88, TRIM]]:
		st.set_color(k[4])
		for f in 4:
			var out_ := Vector3(sin(f * PI / 2.0), 0, cos(f * PI / 2.0))
			var x := Vector3(out_.z, 0, -out_.x)
			var p := [(out_ - x) * k[0] + Vector3(0, k[1], 0), (out_ + x) * k[0] + Vector3(0, k[1], 0), (out_ + x) * k[2] + Vector3(0, k[3], 0), (out_ - x) * k[2] + Vector3(0, k[3], 0)]
			var n := (out_ * (float(k[3]) - float(k[1])) + Vector3(0, float(k[0]) - float(k[2]), 0)).normalized()
			for q: int in [0, 1, 2, 0, 2, 3]:
				st.set_normal(n)
				st.set_uv([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)][q])
				st.add_vertex(p[q])
	for k: Array in [[1.0, 0.10, 0.965, -1.0], [0.965, 0.62, 1.0, 1.0], [0.92, 0.88, 0.0, -1.0], [0.92, 0.84, 0.86, 1.0]]:        # mặt nằm của các bậc
		st.set_color(TRIM)
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_normal(Vector3(0, -k[3], 0))
			st.set_uv(q)
			st.add_vertex(Vector3(q.x * k[0], k[1], q.y * k[0]))
	# mặt khắc chữ
	st.set_color(FACE)
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_normal(Vector3.DOWN)
		st.set_uv(Vector2(0.5 + q.x * 0.5, 0.5 + q.y * 0.5))        # mặt ấn khắc ngược, in xuống đất thì đọc xuôi
		st.add_vertex(Vector3(q.x * 0.94, 0.0, q.y * 0.94))
	# núm ấn là cả một dãy núi
	var f := FastNoiseLite.new()
	f.seed = 21
	f.frequency = 1.25
	f.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	f.fractal_octaves = 4
	const N := 64
	var tall := func(x: float, z: float) -> float:
		var far := maxf(absf(x), absf(z))
		var e := 1.0 - smoothstep(0.55, 1.0, far)
		var foot := smoothstep(0.70, 0.98, far + f.get_noise_2d(x * 0.9 + 9.0, z * 0.9) * 0.15)      # đá chân núi tràn qua nẹp vàng từng quãng
		var r := Vector2(x + 0.08, z - 0.05).length()
		var peak := exp(-r * r * 7.0) * 1.05 + exp(-Vector2(x - 0.42, z + 0.30).length_squared() * 16.0) * 0.62 + exp(-Vector2(x + 0.46, z - 0.32).length_squared() * 18.0) * 0.55 + exp(-Vector2(x + 0.30, z + 0.48).length_squared() * 22.0) * 0.42
		return lerpf(0.90 + 0.05 * (f.get_noise_2d(x * 3.0, z * 3.0) + 0.6), 0.70, foot) + e * (0.05 + peak * (0.62 + 0.55 * (f.get_noise_2d(x, z) * 0.5 + 0.5)) + 0.13 * (f.get_noise_2d(x * 2.6 + 5.0, z * 2.6) * 0.5 + 0.5))
	var hs := PackedFloat32Array()
	for i in N + 1:
		for j in N + 1:
			hs.append(tall.call(i / float(N) * 2.0 - 1.0, j / float(N) * 2.0 - 1.0))
	st.set_color(ROCK)
	for i in N:
		for j in N:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var x := ((i + q.x) / float(N) * 2.0 - 1.0) * 0.985
				var z := ((j + q.y) / float(N) * 2.0 - 1.0) * 0.985
				var a0 := i + q.x
				var b0 := j + q.y
				var h := hs[a0 * (N + 1) + b0]
				var dx := hs[mini(a0 + 1, N) * (N + 1) + b0] - hs[maxi(a0 - 1, 0) * (N + 1) + b0]
				var dz := hs[a0 * (N + 1) + mini(b0 + 1, N)] - hs[a0 * (N + 1) + maxi(b0 - 1, 0)]
				st.set_normal(Vector3(-dx, 0.05625, -dz).normalized())
				st.set_uv(Vector2(x, z))
				st.add_vertex(Vector3(x, h, z))
	st.index()
	g["an"] = st.commit()


## Một chùm mây khối: put(i, rng) trả về [chỗ, cỡ, sức bật, độ đặc].
func _puffs(n: int, seed_: int, box: float, mat: ShaderMaterial, put: Callable) -> MultiMeshInstance3D:
	mat.set_shader_parameter("may_a", load("res://assets/env/may/may_a.png"))
	mat.set_shader_parameter("may_b", load("res://assets/env/may/may_b.png"))
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = n
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var r: Array = put.call(i, rng)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * r[1]), r[0]))
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(rng.randf(), r[2], r[3], r[4] if r.size() > 4 else 0.0))
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3.ONE * -box, Vector3.ONE * box * 2.0)
	return m


## Ấn ngọc từ tay bay lên, lớn bằng quả núi, lật úp mặt chữ xuống, khựng lại dồn lực rồi nện sập.
func _great_seal(by: Player, dir: Vector3, t: Node3D) -> void:
	const FULL := 0.74
	const FLIP := 1.12
	const DROP := 1.42             # khựng ba phần mười giây trên không
	const HIT := 1.57
	const LOCK := 0.40             # từ đây ấn khóa chỗ rơi, đủ thời gian chạy và lướt ra khỏi bóng ấn
	const SIZE := 8.4
	const HIGH := 15.0
	const R := 8.0
	const LIFE := 5.2
	var at := s._spot(by, dir, t, 24.0)
	var flat := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	_root(by, "Gio_Kiem", 1.3, HIT + 0.1)
	arena.gloom(LIFE)
	arena.sound("sam", by.aim(), 0.8)
	arena.sound("chuong", by.aim(), 0.9)
	if by == arena.me:
		by.rig.gaze(HIT + 0.55, 2.55, 0.27, -4.6, 16.0, 2.6)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.74)
	scr.set_shader_parameter("dome", 1.0)
	scr.set_shader_parameter("flash_tint", Vector3(0.95, 0.50, 0.22))
	var seal := s._node(g["an"], m["an"], by.hero.hand())
	seal.sorting_offset = 4.0
	seal.scale = Vector3.ONE * 0.1
	# mây lượn lưng chừng núi, đi theo ấn
	var mist_mat := th._mat("may_khoi", {"sky": Vector3(0.80, 0.86, 0.90), "low": Vector3(0.20, 0.23, 0.25), "mist": 0.55})
	var mist := _puffs(22, 5, 2.6, mist_mat, func(i: int, rng: RandomNumberGenerator) -> Array:
		var x := TAU * i / 22.0 + rng.randf_range(-0.2, 0.2)
		var far := rng.randf_range(0.50, 0.92)
		return [Vector3(sin(x) * far, lerpf(1.42, 1.00, (far - 0.50) / 0.42) + rng.randf_range(-0.05, 0.10), cos(x) * far), rng.randf_range(0.46, 0.86), 0.0, rng.randf_range(0.30, 0.62), float(i % 3 == 0)])
	seal.add_child(mist)
	mist.sorting_offset = 5.0
	# vòng mây giông tít trên cao, hở ở giữa cho ấn hiện ra
	var ring_mat := th._mat("may_khoi", {"sky": Vector3(0.12, 0.155, 0.20), "low": Vector3(0.030, 0.038, 0.050), "lamp_r": 24.0, "fade": 0.0})
	var ring := _puffs(84, 9, 90.0, ring_mat, func(i: int, rng: RandomNumberGenerator) -> Array:
		var k := 1.0 - i / 84.0
		var x := i * 2.399 + k * 2.0
		return [Vector3(sin(x), 0, cos(x)) * lerpf(17.0, 74.0, k) + Vector3(0, rng.randf_range(-3.0, 3.0) + k * 5.0, 0), rng.randf_range(17.0, 27.0) * lerpf(0.9, 1.8, k), 0.0, 0.95, float(i % 5 < 2)])
	s.add_child(ring)
	ring.sorting_offset = -120.0
	var beam := s._node(a.g["cot"], m["cot_troi"], at)
	beam.set_instance_shader_parameter("fade", 0.0)
	nodes.append_array([seal, ring, beam])
	var st0 := {"at": at, "yaw": atan2(-flat.x, -flat.z)}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < HIT - 0.3:
			e["t"] = LIFE
			return
		if now < HIT:
			_look(by, u._flat((st0["at"] as Vector3) - by.global_position))
		if now < LOCK:
			if is_instance_valid(t) and t.alive():
				var to: Vector3 = t.global_position - by.global_position
				st0["at"] = s.ground(by.global_position + Vector3(to.x, 0, to.z).limit_length(26.0))
			var f2 := u._flat((st0["at"] as Vector3) - by.global_position + flat * 0.01)
			st0["yaw"] = atan2(-f2.x, -f2.z)             # chữ in xuống đất quay đúng chiều người ra chiêu đọc
		var goal: Vector3 = st0["at"]
		var yaw: float = st0["yaw"]
		if now < HIT:
			s._danger(e, goal, Vector3.UP, 0.0, R)
		var gone := 1.0 - smoothstep(LIFE - 1.2, LIFE - 0.2, now)
		ring.position = goal + Vector3(0, HIGH + 34.0, 0)
		ring.rotation.y = -now * 0.16
		ring_mat.set_shader_parameter("fade", smoothstep(0.0, 0.5, now) * gone)
		# bay lên và lớn dần
		var rise := smoothstep(0.12, FULL, now)
		var press := smoothstep(FLIP - 0.05, DROP - 0.06, now)              # nhấc lên một nhịp để dồn lực
		var up := goal + Vector3(0, HIGH + 1.8 * press, 0)
		var hand := by.hero.hand() + Vector3(0, 0.5, 0)
		var size := lerpf(0.16, SIZE, pow(rise, 1.7))
		var turn := smoothstep(FULL - 0.08, FLIP, now)
		var fall := pow(clampf((now - DROP) / (HIT - DROP), 0.0, 1.0), 2.6)
		var pos := hand.lerp(up, rise) + Vector3(0, sin(rise * PI) * 4.0, 0)
		pos = pos.lerp(goal - Vector3(0, 0.55, 0), fall)
		var shake := s._ball(0.16) * press * (1.0 - fall)
		var jolt := 0.030 * exp(-maxf(now - HIT, 0.0) * 9.0) * sin((now - HIT) * 46.0) if now > HIT else 0.0
		# mặt chữ lúc đầu ngửa lên trời, xoay quanh trục ngang nửa vòng cho úp xuống; tâm xoay ở giữa thân ấn
		var spin := Basis(Vector3.UP, yaw + (1.0 - rise) * 6.0 + 0.62 * (1.0 - smoothstep(FULL, DROP, now))) * Basis(Vector3.RIGHT, PI * (1.0 - turn) + jolt)
		var mid := Vector3(0, 0.55 * size, 0)
		seal.transform = Transform3D(spin * Basis.from_scale(Vector3.ONE * size), pos + mid - spin * mid + shake)
		mist.rotation.y = now * 0.35
		mist_mat.set_shader_parameter("fade", smoothstep(FULL - 0.2, FLIP, now) * (1.0 - smoothstep(HIT + 0.55, HIT + 1.05, now)))
		var hot := smoothstep(FULL, DROP, now) * (1.0 - 0.7 * smoothstep(HIT + 0.2, HIT + 1.2, now))
		seal.set_instance_shader_parameter("hot", hot)
		seal.set_instance_shader_parameter("fade", 1.0 - smoothstep(HIT + 0.62, HIT + 1.35, now))
		seal.visible = now < HIT + 1.35
		var belly := press * (1.0 - fall)
		beam.transform = Transform3D(Basis.from_scale(Vector3(R * 0.80, maxf(pos.y - goal.y, 0.5), R * 0.80)), goal)
		beam.set_instance_shader_parameter("fade", 0.50 * belly)
		ring_mat.set_shader_parameter("lamp", pos + Vector3(0, SIZE, 0))
		ring_mat.set_shader_parameter("lamp_c", Vector3(0.60, 0.95, 0.72) * 0.9 * smoothstep(0.3, FULL, now) * (1.0 - fall))
		# ánh lửa: dưới bụng ấn lúc dồn lực, rồi hắt lên từ lòng đất
		var after := maxf(now - HIT, 0.0)
		var burst := exp(-after * 5.0) if now >= HIT else 0.0
		if now < HIT:
			arena.ember(pos - Vector3(0, 2.0, 0), 5.0 * press, 30.0, Color(1.0, 0.56, 0.24))
			scr.set_shader_parameter("fire", Vector4(goal.x, goal.y + 2.0, goal.z, 9.0))
			scr.set_shader_parameter("fire_k", 0.65 * belly)
		else:
			scr.set_shader_parameter("fire", Vector4(goal.x, goal.y + 1.0, goal.z, 9.5))
			scr.set_shader_parameter("fire_k", (0.9 * burst + 1.25 * exp(-after * 0.40)) * gone)
			arena.ember(goal + Vector3(0, 3.4, 0), (2.2 * burst + 2.6 * exp(-after * 0.42)) * gone * randf_range(0.94, 1.04), 34.0)
		scr.set_shader_parameter("flash", 0.34 * burst + 0.05 * belly)
		if now > FULL - 0.1 and now < DROP and randf() < dt * 46.0:
			s.bit(4, pos + s._ball(SIZE * 1.1), Vector3(0, -3.0, 0) + s._ball(1.0), 1.2, 0.5, 0.05, Color(0.55, 1.0, 0.76), 0.2)
		if now > FLIP and now < DROP + 0.05:                                # khí ép xuống sân, bụi bị đẩy dạt ra
			for j in 2:
				var x := randf() * TAU
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(1, goal + o * R * randf_range(0.5, 1.0) + Vector3(0, 0.3, 0), o * randf_range(8.0, 15.0), 0.9, 0.8, 3.0, Color(0.70, 0.62, 0.52, 0.45), 2.4)
		if now >= FULL and not e.has("turn"):
			e["turn"] = true
			arena.sound("gam", up, 0.5)
			arena._quake(by.global_position, 0.7)
		if now >= LOCK and not e.has("mark"):
			e["mark"] = true
			var w := s._patch(goal, R * 1.42, m["dau"], HIT - now, 0.09)
			w.set_instance_shader_parameter("hue", _hue(by, Vector3(1.0, 0.56, 0.22)))
			w.set_instance_shader_parameter("turn", yaw)
			var long: float = HIT - now
			s._add(null, [], long, func(x: Dictionary, _d: float) -> void:
				if is_instance_valid(w):
					w.set_instance_shader_parameter("warn", clampf(x["t"] / long, 0.01, 1.0)))
		if now >= DROP and not e.has("fall"):
			e["fall"] = true
			by.hero.full("Nen", 0.56 / (HIT - now) * 0.7)
			arena.sound("palm", up, 0.45)
		if now >= HIT and not e.has("done"):
			e["done"] = true
			e.erase("danger")
			s._linger(by, &"phien_thien", goal, R, 4.5, 5.0)
			a._slam(by, &"phien_thien", goal, R, 96.0, 3.0, Color(1.0, 0.60, 0.30))
			s._wave(by, &"phien_thien", goal, 17.0, 42.0)
			_quake_land(goal, yaw, R, SIZE)
		if now >= HIT + 0.55 and not e.has("see"):
			e["see"] = true
			if by == arena.me:
				by.rig.gaze(2.3, 2.6, -0.46, 0.0, 8.0, 5.0)         # ấn tan, máy quay nâng lên cho đọc dấu ấn
		if now > HIT + 0.62 and now < HIT + 1.3:
			for j in 2:
				s.bit(4, goal + Vector3(randf_range(-1, 1), randf_range(0.0, 1.7), randf_range(-1, 1)) * SIZE, Vector3(0, randf_range(2.0, 6.0), 0) + s._ball(1.5), 1.4, 0.55, 0.05, Color(0.60, 1.0, 0.78), 0.3),
		func() -> void: arena.ember(Vector3.ZERO, 0.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


## Địa mạch sập: sân nứt toác, phiến đá bật dựng quanh chân ấn, sóng bụi quét rạp, đá vụn văng.
func _quake_land(goal: Vector3, yaw: float, r: float, size: float) -> void:
	arena.sound("chuong", goal, 0.45)
	arena.sound("no", goal, 0.6)
	arena.sound("no", goal, 0.38)
	var d := goal.distance_to(arena.me.global_position) if arena.me != null else 99.0
	if d < 45.0:
		arena.me.rig.shake(3.4 * (1.0 - d / 60.0))          # máy đang lùi xa nên rung tính theo chỗ đứng, không theo chỗ đặt máy
	arena._ring(goal + Vector3(0, 0.8, 0), Vector3.UP, r * 6.4, 0.55)
	arena._ring(goal + Vector3(0, 1.6, 0), Vector3.UP, r * 4.2, 0.85)
	var p := s._patch(goal, r * 1.42, m["dau"], 6.5, 0.11)
	p.set_instance_shader_parameter("turn", yaw)
	p.sorting_offset = 1.0
	s._add(null, [], 6.4, func(x: Dictionary, _d: float) -> void:
		if is_instance_valid(p):
			p.set_instance_shader_parameter("age", x["t"]))
	var wide := r * 2.75
	var c := s._patch(goal, wide, m["nut_dia"], 6.5, 0.13)
	c.set_instance_shader_parameter("turn", yaw)
	c.set_instance_shader_parameter("inner", r / wide)
	c.set_instance_shader_parameter("hold", 6.3)
	s._add(null, [], 6.4, func(x: Dictionary, _d: float) -> void:
		if is_instance_valid(c):
			c.set_instance_shader_parameter("age", x["t"]))
	# phiến đá bật dựng, ngả ra ngoài
	const N := 64
	var mm := s._many(s._meshes["da"], s._stone, goal, N, r * 3.0)
	var frame := Basis(Vector3.UP, yaw)
	var put: Array[Transform3D] = []
	for i in N:
		var k := i / float(N) * 4.0
		var q := Vector3(1, 0, fmod(k, 1.0) * 2.0 - 1.0).rotated(Vector3.UP, floorf(k) * PI / 2.0)
		var outer := i % 3 == 0
		var o := frame * (q * size * (randf_range(1.22, 1.75) if outer else randf_range(1.02, 1.12)))
		var out_ := u._flat(o)
		var b := Basis(out_.cross(Vector3.UP).normalized(), -randf_range(0.35, 1.0)) * Basis(Vector3.UP, atan2(out_.x, out_.z) + randf_range(-0.4, 0.4))
		var w := randf_range(0.7, 1.2) if outer else randf_range(1.1, 2.0)
		var g0 := s.ground(goal + o)
		put.append(Transform3D(b * Basis.from_scale(Vector3(w, randf_range(0.28, 0.5) * w, w * randf_range(0.7, 1.3))), g0 - goal))
	s._add(null, [mm], 6.2, func(e: Dictionary, _d: float) -> void:
		var now: float = e["t"]
		if now > 0.6 and now < 4.8:
			return
		for i in N:
			var x := clampf(now * 11.0 - (0.6 if i % 3 == 0 else 0.0), 0.0, 1.0)
			var y := lerpf(-1.8, 0.12, x) + sin(x * PI) * 0.9 - smoothstep(4.8, 6.2, now) * 2.4
			mm.multimesh.set_instance_transform(i, put[i].translated(Vector3(0, y, 0))))
	s._debris(goal, r * 1.15, 46)
	s._debris(goal, r * 1.7, 22)
	# bụi khối cuộn ra bốn phía, phía trong hắt ánh lửa
	var mat := th._mat("may_khoi", {"sky": Vector3(0.40, 0.355, 0.30), "low": Vector3(0.070, 0.060, 0.052), "lamp": goal + Vector3(0, 0.6, 0), "lamp_r": 11.0, "reach": 15.0, "rise": 0.7, "grow": 1.0})
	var dust := _puffs(120, randi(), 60.0, mat, func(i: int, rng: RandomNumberGenerator) -> Array:
		var x := TAU * i * 0.382 + rng.randf_range(-0.05, 0.05)
		return [Vector3(sin(x), 0, cos(x)) * r * rng.randf_range(0.95, 1.15) + Vector3(0, rng.randf_range(0.0, 0.7), 0), rng.randf_range(3.0, 5.4), rng.randf_range(0.40, 1.0), rng.randf_range(0.70, 1.0), float(i % 4 == 0)])
	s.add_child(dust)
	dust.position = goal
	dust.sorting_offset = 8.0
	s._add(null, [dust], 2.15, func(e: Dictionary, _d: float) -> void:
		var now: float = e["t"]
		mat.set_shader_parameter("age", now)
		mat.set_shader_parameter("fade", smoothstep(0.0, 0.05, now) * (1.0 - smoothstep(0.45, 2.1, now)))
		mat.set_shader_parameter("lamp_c", Vector3(1.0, 0.40, 0.13) * (2.6 * exp(-now * 2.2) + 0.5)))
	for j in 44:
		var x := TAU * j / 44.0
		var o := Vector3(sin(x), 0, cos(x))
		s.bit(4, goal + o * r + Vector3(0, 0.4, 0), o * randf_range(4.0, 14.0) + Vector3(0, randf_range(5.0, 15.0), 0), randf_range(0.9, 1.7), 0.40, 0.04, Color(1.0, 0.55, 0.20), 1.0, 9.0)



func _dusk(nodes: Array, long: float) -> void:
	th._dusk(nodes, long, 0.76)
