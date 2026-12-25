class_name ThanThong
extends RefCounted
## Đợt chiêu người dùng duyệt ngày 23/12/2026: thần thông cổ, kiếm quyết và pháp thân.

const T := Spells.DOWN_T
var s: Spells
var a: Dao
var u: Ults
var arena: Arena
var m := {}                        # vật liệu
var g := {}                        # khối


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	u = sp.ults
	arena = sp.arena
	for k: Array in [["vien", "than_vang", {}], ["ao", "tay_ao", {}], ["voi", "voi_rong", {}], ["voi_ngoai", "voi_rong", {"layer": 1.0}], ["mua", "mua", {}], ["gap", "dat_gap", {}], ["hao", "than_hao", {}],
			["nut_vang", "vet_dat", {"vang": 1.0}], ["nut_xanh", "vet_dat", {"vang": 1.0, "chay": Vector3(0.26, 0.66, 1.0), "nong": Vector3(0.45, 0.80, 1.0)}], ["kiem_van", "kiem_van", {}],
			["cot_kiem", "cot", {"tint": Color(0.30, 0.64, 1.0)}], ["hut", "hut", {}], ["sap", "sap", {}], ["cum", "may_cum", {}], ["may_tim", "may_xoay", {"tint": Color(0.36, 0.24, 0.72)}],
			["anh", "tan_anh", {}], ["tran_co", "tran_co", {}], ["tran_no", "tran_co", {"back": 1.0}], ["gon", "gon", {}], ["chan", "dau_chan", {}], ["luot", "vet_luot", {}],
			["set", "loe", {"tint": Color(0.50, 0.70, 1.0), "power": 1.8}], ["set_quang", "loe", {"tint": Color(0.24, 0.42, 1.0), "power": 0.42}], ["chop", "loe_sang", {}]]:
		m[k[0]] = _mat(k[1], k[2])
	(m["ao"] as ShaderMaterial).set_shader_parameter("weave", load(Arena.ENV + "tex/floral_jacquard_diffuse.jpg"))
	(m["ao"] as ShaderMaterial).set_shader_parameter("weave_n", load(Arena.ENV + "tex/floral_jacquard_nor_gl.jpg"))
	(m["vien"] as ShaderMaterial).next_pass = m["hao"]
	(m["anh"] as ShaderMaterial).set_shader_parameter("tex", load("res://assets/hero/bach_y_mau.png"))
	_sleeve_mesh()
	g["hut"] = _swarm(300)
	var band := QuadMesh.new()          # chia khúc dọc để vệt hút uốn cong theo đường xoáy
	band.size = Vector2.ONE
	band.subdivide_width = 11
	(g["hut"] as MultiMesh).mesh = band
	var put: Array[Transform3D] = []
	var data: Array[Color] = []
	for i in 46:
		var x := randf() * TAU
		var r := 13.0 * sqrt(randf())
		put.append(Transform3D(Basis(), Vector3(sin(x) * r, randf_range(-2.5, 6.0) - r * 0.10, cos(x) * r)))
		data.append(Color(randf(), randf_range(9.0, 17.0), randf(), 0.0))
	g["cum"] = _swarm(46, put, data)
	var rows := []
	for i in 33:
		var v := i / 32.0
		rows.append([0.50 + 1.5 * pow(1.0 - v, 7.0) + 0.5 * v + 1.9 * v * v + 7.2 * pow(v, 5.0), v * 25.0])
	g["voi"] = s._lathe(rows, 40)
	_rain_mesh()
	_river_mesh()
	_thunder_mesh()
	for i in 3:                    # dựng sẵn khối ba pháp thân lúc tải, để ra chiêu không khựng
		var p := PhapThan.make(i, s._noise, s._cells)
		s.add_child(p)
		p.free()


func _mat(shader: String, set_up := {}) -> ShaderMaterial:
	var x := ShaderMaterial.new()
	x.shader = load("res://shaders/%s.gdshader" % shader)
	x.set_shader_parameter("noise", s._noise)
	x.set_shader_parameter("cells", s._cells)
	for p: String in set_up:
		x.set_shader_parameter(p, set_up[p])
	return x


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"phap_thien": _titan(by)
		&"tu_ly": _sleeve(by, dir, t)
		&"suc_dia": _step(by, dir, t)
		&"ho_phong": _storm(by, dir, t)
		&"van_kiem": _river(by, dir, t)
		&"tam_ton": _trinity(by, dir, t)
		&"kiem_loi": _thunder_sword(by, dir, t)


## Trời sập tối bằng màn giông, trả về vật liệu; fade_in/out do hàm này tự lo.
func _dusk(nodes: Array, long: float, deep := 0.8) -> ShaderMaterial:
	var scr := a._screen(nodes)
	s._add(null, [], long, func(e: Dictionary, _dt: float) -> void:
		scr.set_shader_parameter("storm", deep * smoothstep(0.0, 0.5, e["t"]) * (1.0 - smoothstep(long - 0.7, long, e["t"]))))
	return scr


# ---------- Pháp Thiên Tượng Địa ----------

const TITAN_LIFE := 10.0
const AWE := 15.0                  # uy áp: địch trong tầm này nặng chân, đang bay thì rơi xuống

## Chính mình lớn vọt lên, giậm một cú báo hiệu; sau đó nút đánh thường là nện và giậm (xem Player._smash).
func _titan(by: Player) -> void:
	const GROW := 0.95
	const R := 9.0
	if by.flying:
		by._land()
	by.hero.stop_act()
	by.hero.full("Bat_An", 1.7)
	by._lunge = Vector3.ZERO
	by._lunge_t = GROW + 0.45
	if by == arena.me:
		s.tally = {}
		arena.hint.emit("Đánh: nện và giậm  ·  Lướt: húc văng  ·  Nhảy: giậm trời")
	arena.gloom(GROW + TITAN_LIFE)
	arena.sound("sam", by.aim())
	arena.sound("chuong", by.aim(), 0.7)
	a.warn(by, by.global_position, R, GROW + 0.62)
	var cloud := s._node(s._meshes["may"], s._mats["may"], by.global_position + Vector3(0, 27.0, 0))
	cloud.scale = Vector3(1.7, 1.0, 1.7)
	var beam := s._node(a.g["cot"], a.m["cot"], by.global_position)
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 15.0
	var nodes: Array = []
	var scr := a._screen(nodes)
	scr.set_shader_parameter("cast", Vector3(0.66, 0.57, 0.48))
	scr.set_shader_parameter("far_tint", Vector3(0.105, 0.085, 0.070))
	var halo := s._node(q, u._m["hao"], by.global_position)
	var skin: ShaderMaterial = m["vien"].duplicate()
	var aura: ShaderMaterial = m["hao"].duplicate()
	skin.next_pass = aura
	var skel := by.hero.skel
	var head := skel.find_bone("Head")
	var chest := skel.find_bone("spine_03")
	var tail: Vector3 = skel.get_bone_global_rest(chest).affine_inverse() * Vector3(0, 1.22, -0.15)
	var e0 := {"up": false, "foot": false, "out": 0.0}
	var long := GROW + TITAN_LIFE + 0.6
	nodes.append_array([cloud, beam, halo])
	var s0 := s._add(by, nodes, long, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var p := by.global_position
		var k := (by.big - 1.0) / (Player.TITAN - 1.0)
		cloud.position = p + Vector3(0, 27.0, 0)
		cloud.rotation.y = -now * 0.35
		cloud.set_instance_shader_parameter("fade", smoothstep(0.0, 0.5, now) * (1.0 - smoothstep(GROW + 1.4, GROW + 2.4, now)))
		# trời sẫm xuống lúc hóa thân, sau đó chỉ còn hơi tối để kim quang vẫn nổi
		scr.set_shader_parameter("storm", smoothstep(0.0, 0.45, now) * lerpf(0.78, 0.52, smoothstep(GROW + 1.2, GROW + 2.6, now)) * (1.0 - smoothstep(long - 1.4, long - 0.5, now)))
		beam.transform = Transform3D(Basis.from_scale(Vector3(1.8 + 5.4 * k, 30.0, 1.8 + 5.4 * k)), p)
		beam.set_instance_shader_parameter("fade", 0.62 * smoothstep(0.15, 0.6, now) * (1.0 - smoothstep(GROW - 0.35, GROW + 0.35, now)))
		var back := Vector3(sin(by.face), 0, cos(by.face))
		halo.visible = k > 0.3
		halo.transform = Transform3D(s._face(back) * Basis(Vector3.BACK, now * 0.3), skel.to_global(skel.get_bone_global_pose(head).origin) - back * 2.6)
		var top: Vector3 = skel.get_bone_global_pose(head) * Vector3(0, 0.10, 0)
		skin.set_shader_parameter("head", top)
		aura.set_shader_parameter("head", top)
		var low: Vector3 = skel.get_bone_global_pose(chest) * tail
		skin.set_shader_parameter("nape", low)
		aura.set_shader_parameter("nape", low)
		halo.set_instance_shader_parameter("fade", smoothstep(0.3, 1.0, k) * 0.85)
		for c in by.hero.cloth:
			c.material_overlay = skin if k > 0.02 else null
			c.set_instance_shader_parameter("glow", smoothstep(0.0, 0.4, k) * (0.72 + 0.6 * (1.0 - smoothstep(GROW + 0.4, GROW + 1.6, now))))
		if by.dead or (e0["up"] and by.titan_t <= 0.0 and k <= 0.0):
			e["t"] = long
			return
		if now >= GROW - 0.35 and not e0["up"]:
			e0["up"] = true
			by.titan_t = TITAN_LIFE + 0.35
			by.guard(130.0, TITAN_LIFE)
			arena.sound("gam", p, 0.75)
			s._dust(p, 2.0, 14)
			arena._quake(p, 0.9)
		if now >= GROW + 0.23 and not e0["foot"]:
			if not e.has("lift"):
				e["lift"] = true
				by.hero.full("Giam", 1.25)
				by._aim_t = 0.0
			if now >= GROW + 0.23 + 0.39:
				e0["foot"] = true
				e.erase("danger")
				_impact(by, p + back * 2.0, R, 50.0, 1.5)
				s._wave(by, &"phap_thien", p, 17.0, 34.0)
				by.cd[&"attack"] = 0.1
			else:
				s._danger(e, p, Vector3.UP, 0.0, R)
		if k > 0.9:
			_awe(by)
		e0["out"] += dt * 26.0 * k
		while e0["out"] > 1.0:
			e0["out"] -= 1.0
			var x := randf() * TAU
			# mây quấn ngang thân, tàn vàng bốc lên
			if randf() < 0.3:
				s.bit(1, p + Vector3(sin(x) * 4.6, randf_range(4.6, 7.4), cos(x) * 4.6), Vector3(cos(x), 0.05, -sin(x)) * 3.0, 1.8, 2.0, 4.4, Color(0.86, 0.80, 0.70, 0.36), 0.4)
			else:
				s.bit(4, p + Vector3(sin(x) * 3.4, randf_range(0.2, 13.0), cos(x) * 3.4), Vector3(0, randf_range(2.0, 6.0), 0), 1.1, 0.34, 0.03, Color(1.0, 0.78, 0.38, 1.0), 0.3), func() -> void:
		if is_instance_valid(by):
			by.titan_t = 0.0
			for c in by.hero.cloth:
				c.material_overlay = null)
	s._danger(s0, by.global_position, Vector3.UP, 0.0, R)


## Uy áp của thân khổng lồ: kẻ đứng gần nặng chân, kẻ đang ngự kiếm bị ép rơi.
func _awe(by: Player) -> void:
	for d in a.inside(by, by.global_position, AWE, 30.0):
		if d is Player:
			(d as Player).slow(0.25)
			if (d as Player).flying:
				(d as Player)._land()
				(d as Player).velocity.y = -14.0


## Một cú nện hoặc giậm. Tay vươn tới 13 mét, có địch trong tầm vươn thì rơi đúng chỗ địch đứng.
func smash(by: Player, flat: Vector3, foot: bool, t: Node3D = null) -> void:
	var o := flat * (3.0 if foot else 7.5)
	if t != null:
		var to := t.global_position - by.global_position
		to.y = 0.0
		if to.length() < 13.0 and (to.length() < 4.0 or to.normalized().dot(flat) > 0.2):
			o = to
	_impact(by, by.global_position + o, 7.0 if foot else 6.0, 20.0 if foot else 24.0, 1.1)
	by.hero.hitstop(0.05)


## Mỗi bước chân cũng là một cú giậm nhỏ.
func stomp(by: Player, at: Vector3) -> void:
	for d in a.inside(by, at, 4.6, 4.0):
		var to: Vector3 = d.global_position - at
		s._strike(d, by, &"phap_thien", 7.0, (to + Vector3(0, 0.4, 0)).normalized())


## Húc: ai nằm trên đường lao đều văng, mỗi người một lần.
func ram(by: Player, hit: Array) -> void:
	for d in a.inside(by, by.global_position, 5.2, 12.0):
		if hit.has(d):
			continue
		hit.append(d)
		var to: Vector3 = d.global_position - by.global_position
		if s._strike(d, by, &"phap_thien", 26.0, (to + by._dash_dir * 3.0 + Vector3(0, 0.5, 0)).normalized(), true) and d is Player:
			(d as Player).toss(0.6)


## Thân khổng lồ đánh xuống đất: nứt, đá văng, bụi cuộn, địch bị đè khuỵu.
func _impact(by: Player, at: Vector3, r: float, dmg: float, shake: float) -> void:
	at = s.ground(at)
	arena.sound("giang", at, randf_range(0.95, 1.1))
	arena._quake(at, shake)
	s._lamp(at + Vector3(0, 1.2, 0), Color(1.0, 0.76, 0.42), 4.0, 0.4)
	arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, r * 2.7, 0.5)
	s._patch(at, r * 1.35, m["nut_vang"], 5.0)
	s._linger(by, &"phap_thien", at, r, 1.6, 3.0)
	s._dust(at, r * 0.7, int(8 + r))
	s._debris(at, r * 0.5, int(8 + r * 1.6))
	for d in a.inside(by, at, r, 7.0):
		var to: Vector3 = d.global_position - at
		if s._strike(d, by, &"phap_thien", dmg, (to + Vector3(0, 0.6, 0)).normalized(), true) and d is Player:
			(d as Player).toss(0.55)


# ---------- Tụ Lý Càn Khôn ----------

const RIM := 8.6                   # nửa bề ngang miệng tay áo

func _sleeve_mesh() -> void:
	const NA := 160
	const NU := 56
	var st := a._st()
	var p := [Vector3(0, 0, 0), Vector3(0, 3.0, 13.0), Vector3(0, 1.5, 25.0), Vector3(0, -7.0, 34.0)]
	var at := func(v: float) -> Vector3: return (p[0] as Vector3).bezier_interpolate(p[1], p[2], p[3], v)
	for i in NU + 1:
		var v := i / float(NU)
		var c: Vector3 = at.call(v)
		var d: Vector3 = ((at.call(minf(v + 0.01, 1.0)) as Vector3) - (at.call(maxf(v - 0.01, 0.0)) as Vector3)).normalized()
		var x := Vector3.RIGHT
		var y := d.cross(x).normalized()
		var w := lerpf(2.4, RIM * 0.80, pow(v, 1.5))
		var h := lerpf(2.4, RIM * 0.92, pow(v, 1.5))
		for j in NA + 1:
			var r := TAU * j / NA
			# nếp gấp sâu dần về phía miệng, vài nếp lớn xen nếp nhỏ
			var soft := 1.0 - 0.75 * smoothstep(0.72, 1.0, v)   # gần mép chỉ còn nếp lớn, đường viền mềm
			var f := 0.55 * sin(r * 4.0 + v * 5.0 + sin(r * 2.0 + 0.7) * 1.8) + 0.28 * soft * sin(r * 9.0 - v * 4.0 + sin(r * 3.0) * 1.2) + 0.17 * soft * soft * sin(r * 21.0 + v * 6.0)
			# nếp dồn ngang ở khuỷu
			f = lerpf(f, 0.6 * sin(v * 46.0 + sin(r * 2.0) * 2.4) + 0.4 * f, 0.55 * smoothstep(0.05, 0.25, v) * (1.0 - smoothstep(0.35, 0.62, v)))
			var o := (x * cos(r) * w + y * sin(r) * h) * (1.0 + (0.070 * smoothstep(0.05, 0.9, v) + 0.035) * f)
			# vạt dưới trễ xuống như túi vải rồi vát về phía miệng
			var low := maxf(o.dot(Vector3.DOWN), 0.0) / maxf(h, 0.1)
			o += Vector3.DOWN * low * low * 5.2 * smoothstep(0.30, 0.95, v) + Vector3.BACK * low * 2.2 * smoothstep(0.6, 1.0, v)
			st.set_color(Color(smoothstep(-0.95, 0.75, f), 0, 0))
			st.set_uv(Vector2(j / float(NA), v))
			st.set_uv2(Vector2(c.y, c.z))
			st.add_vertex(c + o)
	for i in NU:
		for j in NA:
			var o := i * (NA + 1) + j
			for k: int in [o, o + NA + 1, o + NA + 2, o, o + NA + 2, o + 1]:
				st.add_index(k)
	st.generate_normals()
	st.generate_tangents()
	g["ao"] = st.commit()


## Bầy tấm nhỏ dùng chung cho các hiệu ứng tự tính quỹ đạo trong shader.
func _swarm(n: int, put: Array[Transform3D] = [], data: Array[Color] = []) -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, put[i] if i < put.size() else Transform3D())
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, data[i] if i < data.size() else Color(randf(), randf(), randf(), randf()))
	return mm


func _swarm_node(mm: MultiMesh, mat: Material, at: Vector3, r: float) -> MultiMeshInstance3D:
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3.ONE * -r, Vector3.ONE * r * 2.0)
	n.position = at
	s.add_child(n)
	return n


## Trên trời thò xuống một ống tay áo lớn như ngọn núi, miệng chúi xuống địch; bên trong là tinh không, hút mọi thứ vào.
func _sleeve(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 9.0
	const SUCK := 2.9
	const SNAP := T + SUCK
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	s._omen(by, at, R, SUCK + 1.4, a.m["may_trang"], 9.0)
	if by == arena.me:
		by.rig.gaze(T + SUCK + 0.6, 1.75, 0.10)
	by.hero.full("Gio_Kiem", 1.0)
	var nodes: Array = []
	var scr := _dusk(nodes, SNAP + 1.7, 0.72)
	scr.set_shader_parameter("cast", Vector3(0.50, 0.54, 0.74))
	var cloth := s._node(g["ao"], m["ao"], at)
	cloth.extra_cull_margin = 10.0
	cloth.sorting_offset = -40.0
	var wind := s._node(a.g["gio_xoay"], a.m.get("gio_hut", null), at)
	if wind.material_override == null:
		a.m["gio_hut"] = _mat("gio_xoay")
		wind.material_override = a.m["gio_hut"]
	nodes.append_array([cloth, wind])
	# cánh tay vươn ra từ mây ở một bên, miệng tay áo chúi xuống địch và hơi quay về phía người ra chiêu
	var turn := Basis.looking_at(flat.rotated(Vector3.UP, -0.98), Vector3.UP) * Basis(Vector3.RIGHT, 0.46)
	var mouth := at + Vector3(0, 13.5, 0) + flat * 3.0
	var from := mouth - turn * Vector3(0, -7.0, 34.0)
	# khối mây giông trùm kín chỗ cánh tay thò ra, giữa mây là một xoáy tím đen
	var axis_in := turn * Vector3(0, 0.12, 1.0).normalized()
	var root := from + axis_in * 5.0
	var bank := _swarm_node(g["cum"], m["cum"], root, 40.0)
	bank.sorting_offset = -20.0
	var hole := s._node(s._meshes["may"], m["may_tim"], root + axis_in * 2.0)
	hole.basis = Basis(Quaternion(Vector3.DOWN, axis_in)).scaled(Vector3.ONE * 0.95)
	hole.sorting_offset = -30.0
	var hut: ShaderMaterial = m["hut"].duplicate()
	var flow := _swarm_node(g["hut"], hut, at, 40.0)
	hut.set_shader_parameter("base", at)
	hut.set_shader_parameter("mouth", mouth + turn * Vector3(0, 1.5, -3.0))
	hut.set_shader_parameter("wide", R)
	var qs := QuadMesh.new()
	qs.size = Vector2.ONE
	var crush := s._node(qs, m["sap"], mouth)
	crush.scale = Vector3.ONE * 26.0
	crush.visible = false
	nodes.append_array([bank, hole, flow, crush])
	scr.set_shader_parameter("pull_at", Vector4(mouth.x, mouth.y, mouth.z, 15.0))
	var stones := s._many(s._meshes["da"], s._stone, at, 44, 24.0)
	nodes.append(stones)
	var seed_a: Array[float] = []
	for i in 44:
		seed_a.append(randf())
	var e0 := {"tick": 0, "out": 0.0, "run": 0.0}
	var s0 := s._add(by, nodes, SNAP + 1.7, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var on := smoothstep(T - 0.25, T + 0.35, now) * (1.0 - smoothstep(SNAP - 0.05, SNAP + 0.15, now))
		# giật mạnh lúc mở hút, rồi tăng dần tới đỉnh ngay trước khi thắt miệng
		var force := on * (0.95 + 0.85 * exp(-pow((now - T - 0.12) * 4.0, 2.0)) + 0.75 * smoothstep(SNAP - 1.1, SNAP - 0.1, now))
		e0["run"] += dt * (0.35 + 1.25 * force)
		var open := 0.10 + 0.90 * smoothstep(0.55, T + 0.12, now)
		if now > SNAP - 0.18:
			open = lerpf(1.0, 0.0, smoothstep(SNAP - 0.18, SNAP + 0.04, now))
		# thò dần ra khỏi mây, đánh xong rụt cả cánh tay vào lại trong mây
		var sink := 27.0 * (1.0 - smoothstep(0.10, T - 0.05, now)) + 36.0 * pow(smoothstep(SNAP + 0.10, SNAP + 0.62, now), 1.3)
		var kick := 1.6 * exp(-pow((now - T - 0.1) * 7.0, 2.0)) - 1.3 * exp(-pow((now - SNAP - 0.03) * 8.0, 2.0))
		cloth.transform = Transform3D(turn * Basis(Vector3.BACK, sin(now * 1.3) * 0.05), from - axis_in * (sink - kick))
		cloth.set_instance_shader_parameter("sink", sink)
		cloth.set_instance_shader_parameter("open", open)
		cloth.set_instance_shader_parameter("pull", minf(force, 1.6))
		cloth.set_instance_shader_parameter("fade", 1.0 - smoothstep(SNAP + 0.40, SNAP + 0.62, now))
		cloth.visible = now > 0.12 and now < SNAP + 0.64
		var sky := smoothstep(0.0, 0.45, now) * (1.0 - smoothstep(SNAP + 1.05, SNAP + 1.65, now))
		bank.set_instance_shader_parameter("fade", sky)
		bank.set_instance_shader_parameter("flash", 0.8 * exp(-pow((now - SNAP - 0.05) * 7.0, 2.0)))
		hole.set_instance_shader_parameter("fade", sky)
		hole.basis = Basis(axis_in, now * 0.5) * Basis(Quaternion(Vector3.DOWN, axis_in)).scaled(Vector3.ONE * 0.95)
		hut.set_shader_parameter("run", e0["run"])
		hut.set_shader_parameter("pull", force)
		scr.set_shader_parameter("pull_k", minf(force * 0.62, 1.0))
		crush.visible = now > SNAP - 0.30 and now < SNAP + 0.24
		crush.set_instance_shader_parameter("age", clampf((now - SNAP + 0.30) / 0.54, 0.0, 1.0))
		var axis := mouth - at
		wind.visible = on > 0.0
		wind.transform = Transform3D((Basis(Quaternion(Vector3.UP, axis.normalized())) * Basis(Vector3.UP, now * 5.0)).scaled_local(Vector3(R * 0.62, axis.length() + 1.5, R * 0.62)), at)
		(wind.material_override as ShaderMaterial).set_shader_parameter("fade", on * 0.9)
		for i in 44:
			var k := fmod(e0["run"] * (0.55 + 0.35 * seed_a[i]) + seed_a[i] * 7.0, 1.0)
			var x := seed_a[i] * 40.0 + k * 9.0
			var r := lerpf(R * 0.95, 0.8, k)
			var o := Vector3(sin(x) * r, 0.1, cos(x) * r).lerp(axis + Vector3(sin(x), 0, cos(x)) * 0.8, k * k)
			stones.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(x, x * 1.7, 0)).scaled(Vector3.ONE * maxf((0.18 + 0.62 * seed_a[i]) * on * (1.0 - k * 0.6), 0.001)), o))
		if now < T:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if now < SNAP:
			if not e.has("howl"):
				e["howl"] = true
				arena.sound("gio", mouth, 0.55)
				arena.sound("ma", mouth, 0.6)
				arena._quake(at, 0.7)
			s._danger(e, at, Vector3.UP, 0.0, R)
			e0["out"] += dt * 95.0
			while e0["out"] > 1.0:
				e0["out"] -= 1.0
				var x := randf() * TAU
				var p := s.ground(at + Vector3(sin(x), 0, cos(x)) * randf_range(3.0, R * 1.15)) + Vector3(0, 0.3, 0)
				var v := (mouth - p) / 0.8 + Vector3(cos(x), 0, -sin(x)) * 7.0
				match randi() % 5:
					0: s.bit(1, p, v * 0.8, 0.9, 0.7, 2.0, Color(0.55, 0.58, 0.66, 0.55), 0.2)
					1: s.bit(3, p, v, 0.8, 0.30, 0.10, Color(0.42, 0.62, 0.28, 1.0), 0.1)
					_: s.bit(4, p, v, 0.8, 0.20, 0.05, Color(0.66, 0.78, 1.0, 1.0), 0.1)
			for d in a.inside(by, at, R, 14.0):
				if d is Player:
					var to: Vector3 = mouth - (d as Player).aim()
					var out := Vector2(to.x, to.z).length()
					var pull := Vector3(to.x, 0, to.z).normalized() * lerpf(5.8, 3.2, clampf(out / R, 0.0, 1.0))
					if out < 3.0:
						pull = Vector3(to.x, 0, to.z) * 1.6 + Vector3(0, 6.5 if to.y > 1.5 else 0.0, 0)
					(d as Player).drag(pull)
			# nuốt chiêu đang bay của người khác
			for x: Dictionary in arena._shots:
				if x["by"] != by and (x["node"] as Node3D).position.distance_to(at + Vector3(0, 2, 0)) < R:
					x["dir"] = (mouth - (x["node"] as Node3D).position).normalized()
					x["target"] = null
					x["t"] = maxf(x["t"], x["life"] - 0.25)
			for x: Dictionary in s._live:
				if x["by"] != by and x.has("danger") and x["danger"][2] > 0.0 and (x["danger"][0] as Vector3).distance_to(at + Vector3(0, 1.5, 0)) < R * 0.8:
					x["life"] = 0.0
					for i in 8:
						s.bit(4, x["danger"][0], (mouth - x["danger"][0]) / 0.7 + s._ball(3.0), 0.7, 0.26, 0.05, Color(0.80, 0.88, 1.0, 1.0), 0.1)
			if now > T + 0.3 + e0["tick"] * 0.42:
				e0["tick"] += 1
				for d in a.inside(by, at, R, 14.0):
					s._strike(d, by, &"tu_ly", 6.0, Vector3.UP, false, true)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			arena.sound("palm", mouth, 0.5)
			arena.sound("giang", at, 0.85)
			scr.set_shader_parameter("flash", 0.9)
			s._lamp(mouth, Color(0.70, 0.80, 1.0), 6.0, 0.5)
			arena._ring(mouth, (mouth - by.aim()).normalized(), RIM * 3.0, 0.5, true)
			arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, R * 2.2, 0.6, true)
			arena._quake(at, 1.3)
			s._dust(at, 3.0, 14)
			for i in 40:
				s.bit(4, mouth + s._ball(2.0), s._ball(1.0).normalized() * randf_range(5.0, 16.0), 1.0, 0.36, 0.04, Color(0.72, 0.82, 1.0, 1.0), 1.4)
			s._linger(by, &"tu_ly", at, 5.5, 0.9, 5.0, Vector3.ZERO, 0.0, 9.0)
			s._wave(by, &"tu_ly", at, 14.0, 32.0)
			for d in a.inside(by, at, 5.5, 16.0):
				if s._strike(d, by, &"tu_ly", 48.0, -flat, true) and d is Player:
					(d as Player).toss(0.7)
		scr.set_shader_parameter("flash", 0.9 * exp(-(now - SNAP) * 9.0)))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Súc Địa Thành Thốn ----------

## Đất co lại: trận đồ giật vào tâm dưới chân, người biến mất, tàn ảnh nối suốt đường đi, hiện ra sau lưng địch rồi chém.
func _step(by: Player, dir: Vector3, t: Node3D) -> void:
	const FAR := 14.0
	const R := 3.8
	const GO := 0.14                # đất co, chưa đi
	const WAIT := 0.21              # tới nơi rồi mới chém
	const LIFE := 1.15
	var from := by.global_position
	var foe := {"at": t}                   # giữ trong bảng: mục tiêu biến mất giữa chừng thì hàm bên dưới không báo lỗi
	var aim := func() -> Array:
		var flat := u._flat(dir)
		var to := from + flat * FAR
		if is_instance_valid(foe["at"]) and foe["at"].global_position.distance_to(from) < 18.0:
			flat = u._flat(foe["at"].global_position - from)
			to = foe["at"].global_position + flat * 1.9
		# không xuyên vật cản: dừng ngay trước mặt đá
		var w := s._wall(from + Vector3(0, 1.2, 0), to + Vector3(0, 1.2, 0))
		if not w.is_empty():
			to = (w["position"] as Vector3) - flat * 0.9
		return [s.ground(to), flat]
	var first: Array = aim.call()
	var flat0: Vector3 = first[1]
	by._lunge = Vector3.ZERO
	by._lunge_t = GO + 0.02
	by.face = atan2(flat0.x, flat0.z)
	arena.sound("kiem_tran", from, 1.7)
	s._patch(from, 3.6, m["tran_co"], GO + 0.10, 0.09)
	var nodes: Array = []
	var fold := s._node(_fold_mesh(from, first[0], flat0), m["gap"], from)
	var qs := QuadMesh.new()
	qs.size = Vector2.ONE
	var warp0 := s._node(qs, m["gon"], from + Vector3(0, 1.1, 0))
	warp0.scale = Vector3.ONE * 6.5
	warp0.set_instance_shader_parameter("inward", 1.0)
	var warp1 := s._node(qs, m["gon"], from)
	warp1.scale = Vector3.ONE * 8.0
	warp1.visible = false
	nodes.append_array([fold, warp0, warp1])
	a.warn(by, first[0], R, GO + WAIT)
	var e0 := {"to": first[0]}
	var ghosts: Array[Hero] = []
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		fold.set_instance_shader_parameter("age", clampf(now / 0.95, 0.0, 1.0))
		warp0.set_instance_shader_parameter("age", clampf(now / (GO + 0.06), 0.0, 1.0))
		warp0.visible = now < GO + 0.06
		warp1.set_instance_shader_parameter("age", clampf((now - GO) / 0.5, 0.0, 1.0))
		if now < GO:
			s._danger(e, e0["to"], Vector3.UP, 0.0, R)
			return
		if by.dead and not e.has("gone"):
			e["t"] = LIFE
			return
		if not e.has("gone"):
			e["gone"] = true
			var got: Array = aim.call()
			var to: Vector3 = got[0]
			var flat: Vector3 = got[1]
			e0["to"] = to
			_blink(by, from, to, flat, foe["at"] if is_instance_valid(foe["at"]) else null, ghosts, e["nodes"])
			warp1.position = to + Vector3(0, 1.1, 0)
			warp1.visible = true
			s._danger(e, to, Vector3.UP, 0.0, R)
		for i in ghosts.size():
			var h := ghosts[i]
			var k := clampf((now - GO - 0.03 * i) / (0.50 + 0.13 * i), 0.0, 1.0)
			h.drive(flat0 * 7.8, true, dt)
			h.position += flat0 * dt * 1.6
			for c in h.cloth:
				c.set_instance_shader_parameter("fade", (1.0 - k) * (0.95 if k > 0.0 else 0.0))
		if now >= GO + WAIT and not e.has("go"):
			e["go"] = true
			e.erase("danger")
			var to: Vector3 = e0["to"]
			arena.sound("strike", to, 1.15)
			arena.sound("gio", to, 1.5)
			arena._quake(to, 0.45)
			# vòng sóng gió mảnh, vài sợi gió dạt ra, không khói bụi
			arena._ring(to + Vector3(0, 0.75, 0), Vector3.UP, R * 3.4, 0.32, true)
			arena._ring(to + Vector3(0, 0.20, 0), Vector3.UP, R * 2.4, 0.42)
			for i in 26:
				var x := TAU * i / 26.0
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(4, to + o * 0.9 + Vector3(0, randf_range(0.3, 1.0), 0), o * randf_range(9.0, 15.0) + Vector3(cos(x), 0, -sin(x)) * 4.0, 0.34, 0.24, 0.02, Color(0.62, 0.88, 1.0, 1.0) if i % 2 else Color(1.0, 0.84, 0.50, 1.0), 3.4)
			for d in a.inside(by, to, R, 3.0):
				if s._strike(d, by, &"suc_dia", 34.0, (d.global_position - to + Vector3(0, 0.4, 0)).normalized(), true) and d is Player:
					(d as Player).slow(1.2))
	s._danger(s0, first[0], Vector3.UP, 0.0, R)


## Khoảnh khắc bước qua: đặt tàn ảnh dọc đường, vệt lướt, hai dấu chân, rồi hiện người ở đầu kia.
func _blink(by: Player, from: Vector3, to: Vector3, flat: Vector3, t: Node3D, ghosts: Array[Hero], nodes: Array) -> void:
	var way := to - from
	var side := a._right(flat)
	arena.sound("dash", from, 0.6)
	arena.sound("dash", to, 1.2)
	for i in 3:
		var h := Hero.new()
		s.add_child(h)
		h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		h.position = s.ground(from + way * [0.0, 0.32, 0.64][i])
		h.rotation.y = atan2(flat.x, flat.z)
		h.sword.visible = false
		for c in h.cloth:
			c.material_override = m["anh"]
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c.set_instance_shader_parameter("cold", i * 0.5)
			c.set_instance_shader_parameter("fade", 0.0)
		h.tree.advance(0.22 * i)
		ghosts.append(h)
		nodes.append(h)
	# hai tấm bắt chéo nên nhìn từ đâu cũng thấy vệt
	var long := Vector2(way.x, way.z).length()
	var streaks: Array = []
	for up: Vector3 in [Vector3.UP, side]:
		var q := QuadMesh.new()
		q.size = Vector2(long, 2.1 if up == Vector3.UP else 1.5)
		var n := s._node(q, m["luot"], from + way * 0.5 + Vector3(0, 1.05, 0))
		var x := way.normalized()
		n.basis = Basis(x, up, x.cross(up).normalized())
		streaks.append(n)
	s._add(null, streaks, 0.55, func(e: Dictionary, _dt: float) -> void:
		for n: MeshInstance3D in streaks:
			n.set_instance_shader_parameter("age", e["t"] / 0.55))
	var feet: Array = []
	for i in 2:
		var q := QuadMesh.new()
		q.size = Vector2(1.5, 1.5)
		var n := s._node(q, m["chan"], (from if i == 0 else to) + Vector3(0, 0.10, 0))
		n.basis = Basis(side, flat, side.cross(flat))
		n.set_instance_shader_parameter("cold", float(i))
		feet.append(n)
	s._add(null, feet, 1.3, func(e: Dictionary, _dt: float) -> void:
		for n: MeshInstance3D in feet:
			n.set_instance_shader_parameter("age", e["t"] / 1.3))
	s._patch(to, 2.6, m["tran_no"], 0.42, 0.10)
	by.global_position = to + Vector3(0, 0.05, 0)
	by.velocity = Vector3.ZERO
	by.reset_physics_interpolation()
	if is_instance_valid(t) and t.global_position.distance_to(to) < 4.0:
		by.face = atan2(-flat.x, -flat.z)
		by._aim_dir = -flat
		by._aim_t = 0.5
	by.hero.slash(1, false)
	if by == arena.me:
		by.rig._fov = 104.0


## Dải đất dưới đường đi, chia khúc dày để nếp gấp nhô lên được.
func _fold_mesh(from: Vector3, to: Vector3, flat: Vector3) -> ArrayMesh:
	var way := to - from
	way.y = 0.0
	var n := maxi(int(way.length() * 6.0), 6)
	var st := a._st()
	var side := a._right(flat)
	for i in n + 1:
		for j in 7:
			var v := i / float(n)
			var p := from + way * v + side * (j / 3.0 - 1.0) * 1.3
			st.set_uv(Vector2(j / 6.0, v))
			st.set_uv2(Vector2(way.length(), 0))
			st.set_normal(Vector3.UP)
			st.add_vertex(s.ground(p) + Vector3(0, 0.08, 0) - from)
	for i in n:
		for j in 6:
			var o := i * 7 + j
			for k: int in [o, o + 7, o + 8, o, o + 8, o + 1]:
				st.add_index(k)
	return st.commit()


# ---------- Hô Phong Hoán Vũ ----------

## Tia sét lớn: thân chính, nhánh chẻ hai tầng, cả cây được bọc một lớp quầng xanh, chân lóe sáng.
func _sky_bolt(from: Vector3, to: Vector3) -> void:
	var way := to - from
	var long := way.length()
	var lines: Array = [[a._jag(Vector3.ZERO, way, 19, long * 0.050), 0.21, 0.85]]
	for i in 7:
		var main: PackedVector3Array = lines[0][0]
		var k := randi_range(2, 13)
		var end := main[k] + way * randf_range(0.16, 0.36) + s._ball(1.0) * Vector3(1, 0.25, 1) * long * 0.34
		var twig := a._jag(main[k], end, 9, long * 0.028)
		lines.append([twig, 0.095, 0.05])
		if i < 5:
			var q := randi_range(3, 6)
			lines.append([a._jag(twig[q], twig[q] + (end - main[k]) * 0.55 + s._ball(1.0) * long * 0.11, 6, long * 0.018), 0.045, 0.03])
	var nodes: Array = []
	for coat in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var base := 0
		for l: Array in lines:
			var pts: PackedVector3Array = l[0]
			var rad := PackedFloat32Array()
			for i in pts.size():
				rad.append(l[1] * lerpf(1.0, l[2], i / float(pts.size() - 1)) * (1.0 if coat == 0 else 4.6))
			base = s._tube(st, pts, rad, base, 6 if coat == 0 else 9)
		nodes.append(s._node(st.commit(), m["set"] if coat == 0 else m["set_quang"], from))
	var q2 := QuadMesh.new()
	q2.size = Vector2.ONE * 11.0
	var glare_mat: ShaderMaterial = m["chop"].duplicate()
	glare_mat.set_shader_parameter("ring", 0.0)
	nodes.append(s._node(q2, glare_mat, to + Vector3(0, 0.8, 0)))
	for n: MeshInstance3D in nodes:
		n.sorting_offset = 30.0      # sáng xuyên qua màn nước của cột lốc
	s._add(null, nodes, 0.46, func(e: Dictionary, _dt: float) -> void:
		var x: float = e["t"]
		var on := 1.0 if x < 0.12 else (0.30 if x < 0.18 else (0.85 if x < 0.26 else 0.85 * (0.46 - x) / 0.20))
		for i in 2:
			(nodes[i] as MeshInstance3D).set_instance_shader_parameter("fade", on)
		glare_mat.set_shader_parameter("age", x / 0.46))
	for i in 22:
		s.bit(4, to + Vector3(0, 0.3, 0), (s._ball(1.0) + Vector3(0, 0.8, 0)).normalized() * randf_range(5.0, 13.0), 0.6, 0.22, 0.02, Color(0.72, 0.86, 1.0, 1.0), 1.6, 12.0)


func _rain_mesh() -> void:
	const N := 1700
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	g["mua"] = _swarm(N)


## Mưa phủ cả sân, ba vòi rồng quét vòng quanh địch, sét đánh theo.
func _storm(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 11.0
	const STAY := 5.2
	const LIFE := T + STAY + 1.0
	var at := s._spot(by, dir, t, 22.0)
	s._omen(by, at, R, STAY + 0.6, a.m["may_gio"], 8.0)
	arena.soak(LIFE)
	if by == arena.me:
		by.rig.gaze(T + 3.2, 1.5, 0.05)
	by.hero.full("Gio_Kiem", 0.95)
	var nodes: Array = []
	var scr := _dusk(nodes, LIFE, 0.92)
	var rain := MultiMeshInstance3D.new()
	rain.multimesh = g["mua"]
	rain.material_override = m["mua"]
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	s.add_child(rain)
	nodes.append(rain)
	var spouts: Array[MeshInstance3D] = []
	for i in 6:
		var n := s._node(g["voi"], m["voi"] if i % 2 == 0 else m["voi_ngoai"], at)
		n.set_instance_shader_parameter("seed", (i / 2) * 0.37)
		n.set_instance_shader_parameter("turn", [1.0, -0.72, 1.35][i / 2])
		n.set_instance_shader_parameter("bend", [0.8, 1.35, 1.1][i / 2])
		n.set_instance_shader_parameter("strands", [2.0, 3.0, 1.0][i / 2])
		n.extra_cull_margin = 5.0
		spouts.append(n)
	nodes.append_array(spouts)
	var foot := [at, at, at]
	var e0 := {"tick": [0.0, 0.0, 0.0], "wet": 0.0, "bolt": T + 0.5, "at": at, "flash": 0.0, "beat": 0.0, "out": 0.0, "to": t}
	arena.sound("nuoc", at, 0.6)
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var on := smoothstep(0.15, 0.9, now) * (1.0 - smoothstep(LIFE - 0.9, LIFE, now))
		(m["mua"] as ShaderMaterial).set_shader_parameter("fade", on)
		# chớp cực ngắn, lóe lại một nhịp yếu hơn như sét thật
		e0["beat"] = maxf(e0["beat"] - dt, 0.0)
		var b: float = e0["beat"]
		e0["flash"] = 1.0 if b > 0.24 else (0.25 if b > 0.17 else (0.65 if b > 0.11 else b * 3.0))
		scr.set_shader_parameter("flash", e0["flash"] * 1.35)
		(a.m["may_gio"] as ShaderMaterial).set_shader_parameter("flash", e0["flash"])
		(m["mua"] as ShaderMaterial).set_shader_parameter("flash", e0["flash"])
		arena.shine(e0["flash"])
		var cols := PackedVector4Array([Vector4(e0["at"].x, e0["at"].z, 0.8, e0["flash"] * 2.2)])
		for i in 3:
			var born := smoothstep(T - 0.45 + i * 0.16, T + 0.35 + i * 0.16, now) * (1.0 - smoothstep(LIFE - 1.1, LIFE - 0.2, now))
			var x := TAU * i / 3.0 + now * 1.15
			var r := lerpf(R * 0.72, 2.2, 0.5 + 0.5 * sin(now * 1.35 + i * 0.5))
			var p := s.ground(at + Vector3(sin(x), 0, cos(x)) * r)
			foot[i] = p
			for k in 2:
				var n := spouts[i * 2 + k]
				var fat: float = (1.0 if k == 0 else 1.5) * [1.22, 0.72, 0.94][i] * lerpf(0.25, 1.0, born)
				n.transform = Transform3D(Basis.from_scale(Vector3(fat, [1.0, 0.94, 1.05][i], fat)), p + Vector3(0, (1.0 - born) * 12.0, 0))
				n.set_instance_shader_parameter("fade", born)
				n.set_instance_shader_parameter("flash", e0["flash"])
			cols.append(Vector4(p.x, p.z, [2.6, 1.6, 2.1][i], born * (0.34 + 0.5 * e0["flash"])))
			if i == 2:
				arena.mirror(cols)
			if born < 0.7 or now < T:
				continue
			# chân vòi rồng tung nước và hất người
			e0["out"] += dt * 22.0
			while e0["out"] > 1.0:
				e0["out"] -= 1.0
				var y := randf() * TAU
				var o := Vector3(sin(y), 0, cos(y))
				s.bit(2, p + o * 1.5 + Vector3(0, 0.3, 0), Vector3(cos(y), 0, -sin(y)) * 6.0 + o * 3.0 + Vector3(0, randf_range(2.0, 6.0), 0), 0.8, 0.5, 0.2, Color(0.75, 0.88, 0.96, 0.9), 1.0, 9.0)
				if randf() < 0.35:
					s.bit(1, p + o * 1.8 + Vector3(0, 0.5, 0), o * 4.0 + Vector3(0, 1.2, 0), 1.2, 1.2, 3.4, Color(0.56, 0.64, 0.72, 0.55), 1.6)
			for d in a.inside(by, p, 5.0, 14.0):
				if d is Player:
					var to: Vector3 = p - d.global_position
					(d as Player).drag(Vector3(to.x, 0, to.z).normalized() * 3.4)
			if now > e0["tick"][i]:
				e0["tick"][i] = now + 0.55
				for d in a.inside(by, p, 2.7, 14.0):
					if s._strike(d, by, &"ho_phong", 12.0, (d.global_position - p + Vector3(0, 0.8, 0)).normalized()) and d is Player:
						(d as Player).slow(0.8)
		if now < T:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("go"):
			e["go"] = true
			arena.sound("gio", at, 0.6)
			arena.sound("nuoc_vo", at, 0.7)
			arena._quake(at, 0.9)
		s._danger(e, at, Vector3.UP, 0.0, R * 0.7)
		if now > e0["wet"]:
			e0["wet"] = now + 0.5
			for d in a.inside(by, at, R, 14.0):
				if s._strike(d, by, &"ho_phong", 3.0, Vector3.DOWN, false, true) and d is Player:
					(d as Player).slow(0.7)
		if now > e0["bolt"] and now < T + STAY - 0.3:
			e0["bolt"] = now + 1.05
			var x := randf() * TAU
			var p := s.ground(at + Vector3(sin(x), 0, cos(x)) * randf_range(1.0, 6.0))
			e0["near"] = not e0.get("near", false) and randf() < 0.8     # không bám cùng một người hai tia liền
			if e0["near"] and is_instance_valid(e0["to"]) and e0["to"].alive():
				p = s.ground(e0["to"].global_position)
			a.warn(by, p, 2.2, 0.38)
			s._add(by, [], 0.45, func(q: Dictionary, _d: float) -> void:
				if q["t"] < 0.38 or q.has("go"):
					return
				q["go"] = true
				e0["beat"] = 0.36
				e0["at"] = p
				_sky_bolt(p + Vector3(randf_range(-4, 4), 23.0, randf_range(-4, 4)), p)
				arena.sound("loi", p, 1.1)
				arena._quake(p, 0.6)
				s._lamp(p + Vector3(0, 1.5, 0), Color(0.62, 0.78, 1.0), 11.0, 0.34)
				s._patch(p, 2.0, s._mats["sem"], 4.0)
				for d in a.inside(by, p, 2.2, 14.0):
					s._strike(d, by, &"ho_phong", 18.0, Vector3.DOWN, true)), func() -> void:
		(a.m["may_gio"] as ShaderMaterial).set_shader_parameter("flash", 0.0)
		(m["mua"] as ShaderMaterial).set_shader_parameter("flash", 0.0)
		arena.shine(0.0)
		arena.mirror(PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Vạn Kiếm Triều Tông ----------

const SWORDS := 560

func _river_mesh() -> void:
	var st := a._st()
	Sword._loft(st, [[0.098, 0.0175, 0.0056], [0.30, 0.0160, 0.0052], [0.76, 0.0148, 0.0042], [0.86, 0.0105, 0.0032], [Sword.LEN, 0.0008, 0.0006]], 4, Color(0.80, 0.86, 0.92))
	Sword._loft(st, [[0.078, 0.013, 0.0095], [0.085, 0.038, 0.0075], [0.094, 0.036, 0.0068], [0.106, 0.013, 0.0080]], 6, Color(0.78, 0.60, 0.28))
	Sword._loft(st, [[-0.112, 0.005, 0.005], [-0.103, 0.0120, 0.0105], [-0.088, 0.0120, 0.0105], [-0.080, 0.008, 0.008]], 6, Color(0.78, 0.60, 0.28))
	Sword._loft(st, [[-0.084, 0.0092, 0.0084], [0.080, 0.0108, 0.0092]], 6, Color(0.13, 0.15, 0.24))
	st.generate_normals()
	var line := a._st()
	for k: Array in [[-1, 0.9, 0, 0], [1, 0.9, 1, 0], [1, -1.6, 1, 1], [-1, 0.9, 0, 0], [1, -1.6, 1, 1], [-1, -1.6, 0, 1]]:
		line.set_uv(Vector2(k[2], k[3]))
		line.add_vertex(Vector3(k[0], k[1], 0))
	for k: Array in [["kiem", st.commit()], ["vet", line.commit()]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true          # không bật thì màu đỉnh bị nhân sai ở bộ vẽ Compatibility
		mm.use_custom_data = true
		mm.mesh = k[1]
		mm.instance_count = SWORDS
		g[k[0]] = mm
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in SWORDS:
		var c := Color(minf((i + rng.randf()) / SWORDS, 0.995), rng.randf(), rng.randf(), rng.randf())
		if i == SWORDS - 1:
			c = Color(1.0, 0.5, 0.0, 0.5)      # kiếm vương: đứng giữa vầng, cắm sau cùng
		for k: String in ["kiem", "vet"]:
			(g[k] as MultiMesh).set_instance_transform(i, Transform3D())
			(g[k] as MultiMesh).set_instance_color(i, Color.WHITE)
			(g[k] as MultiMesh).set_instance_custom_data(i, c)


## Kiếm mọc từ đất, kết vòng trên trời, đổ thành sông uốn qua sân, vọt lên trời rồi xòe nón trút xuống thành rừng kiếm; kiếm vương cắm chốt giữa.
func _river(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 9.0
	const FLOW := 46.0                # mét mỗi giây
	const TAIL := 40.0                # dòng dài bao nhiêu mét
	const LAND := 9.0                 # bán kính rừng kiếm
	var at := s._spot(by, dir, t, 24.0)
	var home := by.global_position
	var flat := u._flat(at - home + u._flat(dir) * 0.01)
	var side := a._right(flat)
	s._omen(by, at, R, 5.2, a.m["may_gio"], 9.0)
	if by == arena.me:
		by.rig.gaze(T + 4.6, 2.0, 0.13)
	by.hero.full("Gio_Kiem", 0.9)
	arena.sound("kiem_tran", by.aim(), 0.7)
	var nodes: Array = []
	var scr := _dusk(nodes, T + 6.2, 0.72)
	# các chốt của dòng sông: vòng kiếm, đổ xuống, ba khúc uốn sát đất, vọt lên trời, cắm xuống tâm
	var wheel := home + flat * 11.0 + Vector3(0, 11.0, 0)
	var knots: Array[Vector3] = [wheel, wheel + flat * 2.5 + side * 3.0 + Vector3(0, 1.5, 0)]
	for k: Array in [[-9.0, 9.0, 3.2], [-5.5, 2.0, 1.5], [-3.0, -7.0, 1.6], [0.5, -7.0, 1.6], [1.5, 1.0, 1.4], [2.5, 8.0, 1.6], [6.0, 7.5, 1.8], [7.0, -1.0, 2.0], [9.0, -9.0, 5.0], [5.0, -12.0, 11.0], [-2.0, -7.0, 16.5], [-1.0, -0.5, 18.5], [0.0, 0.0, 12.0], [0.0, 0.0, 0.2]]:
		knots.append(s.ground(at + flat * k[0] + side * k[1]) + Vector3(0, k[2], 0))
	var fine: Array[Vector3] = []
	for i in knots.size() - 1:
		for j in 14:
			fine.append(knots[i].cubic_interpolate(knots[i + 1], knots[maxi(i - 1, 0)], knots[mini(i + 2, knots.size() - 1)], j / 14.0))
	fine.append(knots[-1])
	var long := 0.0
	for i in fine.size() - 1:
		long += fine[i].distance_to(fine[i + 1])
	var split := 0.0
	for i in (knots.size() - 3) * 14:
		split += fine[i].distance_to(fine[i + 1]) / long
	var land := PackedFloat32Array()
	for i in 25:
		var x := at.x + (i / 5 - 2) * LAND * 0.5
		var z := at.z + (i % 5 - 2) * LAND * 0.5
		land.append(arena.height(x, z) - at.y)
	var path := PackedVector3Array()
	var run := 0.0
	var seg := 0
	for i in 64:
		var want := long * i / 63.0
		while seg < fine.size() - 2 and run + fine[seg].distance_to(fine[seg + 1]) < want:
			run += fine[seg].distance_to(fine[seg + 1])
			seg += 1
		path.append(fine[seg].lerp(fine[seg + 1], clampf((want - run) / maxf(fine[seg].distance_to(fine[seg + 1]), 0.001), 0.0, 1.0)) - at)
	var on := func(x: float) -> Vector3:
		var f := clampf(x, 0.0, 1.0) * 62.999
		return at + path[int(f)].lerp(path[int(f) + 1], fmod(f, 1.0))
	var mats: Array[ShaderMaterial] = []
	for k: Array in [["kiem", "kiem_song"], ["vet", "kiem_vet"]]:
		var n := MultiMeshInstance3D.new()
		n.multimesh = g[k[0]]
		var x := ShaderMaterial.new()
		x.shader = load("res://shaders/%s.gdshader" % k[1])
		x.set_shader_parameter("noise", s._noise)
		x.set_shader_parameter("path", path)
		x.set_shader_parameter("tail", TAIL / long)
		x.set_shader_parameter("split", split)
		x.set_shader_parameter("secs", long / FLOW)
		x.set_shader_parameter("land", land)
		x.set_shader_parameter("land_r", LAND)
		x.set_shader_parameter("fwd", flat)
		x.set_shader_parameter("wheel", wheel - at)
		x.set_shader_parameter("wx", side)
		x.set_shader_parameter("wy", (Vector3.UP - flat * 0.25).normalized())
		x.set_shader_parameter("home", home - at)
		n.material_override = x
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-45, -5, -45), Vector3(90, 40, 90))
		n.position = at
		s.add_child(n)
		nodes.append(n)
		mats.append(x)
	var disc := QuadMesh.new()
	disc.size = Vector2.ONE * 19.2
	var core := s._node(disc, m["kiem_van"], wheel)
	core.basis = Basis(side, (Vector3.UP - flat * 0.25).normalized(), side.cross((Vector3.UP - flat * 0.25).normalized()))
	core.sorting_offset = -10.0
	# lúc kết liễu: một cột kiếm khí lớn giữa sân, quanh nó nhiều cột nhỏ mọc theo chỗ kiếm cắm
	var pillar := s._node(a.g["cot"], m["cot_kiem"], at)
	var small := MultiMeshInstance3D.new()
	var beams := MultiMesh.new()
	beams.transform_format = MultiMesh.TRANSFORM_3D
	beams.mesh = a.g["cot"]
	beams.instance_count = 15
	for i in 15:
		var x := i * 2.399 + randf() * 0.4
		var r := 2.4 + 6.2 * sqrt((i + 0.5) / 15.0)
		var w := randf_range(0.16, 0.42)
		beams.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(w, randf_range(5.0, 12.0), w)), Vector3(sin(x) * r, arena.height(at.x + sin(x) * r, at.z + cos(x) * r) - at.y, cos(x) * r)))
	small.multimesh = beams
	small.material_override = m["cot_kiem"]
	small.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	small.position = at
	s.add_child(small)
	pillar.visible = false
	small.visible = false
	nodes.append_array([core, pillar, small])
	var start := T - 0.25
	var dive := start + long / FLOW               # lúc mũi dòng cắm xuống
	var done := dive + TAIL / FLOW                # lúc thanh cuối tới nơi
	var e0 := {"tick": 0.0, "out": 0.0, "crack": 0.0, "hum": 0.0}
	var s0 := s._add(by, nodes, done + 2.1, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var head := maxf(now - start, 0.0) * FLOW / long
		var gone := smoothstep(done + 1.35, done + 2.05, now)
		core.visible = now < T + 0.9
		core.set_instance_shader_parameter("fade", smoothstep(0.45, 0.95, now) * (1.0 - smoothstep(T + 0.15, T + 0.85, now)))
		core.set_instance_shader_parameter("suck", smoothstep(0.6, T, now))
		for x in mats:
			x.set_shader_parameter("born", clampf(now / 0.85, 0.0, 1.0))
			x.set_shader_parameter("head", head)
			x.set_shader_parameter("spin", now * 2.6)
			x.set_shader_parameter("fade", 1.0 - gone)
			x.set_shader_parameter("ping", exp(-maxf(now - done, 0.0) * 2.6) if now >= done else 0.0)
		if now < T:
			s._danger(e, at, Vector3.UP, 0.0, R)
			if randf() < 0.10:
				s._dust(home + flat * randf_range(3.0, 10.0) + side * randf_range(-7.0, 7.0), 0.6, 1)
			return
		if not e.has("go"):
			e["go"] = true
			arena.sound("gio", wheel, 0.9)
			arena.sound("sword", wheel, 0.55)
			arena._quake(at, 0.7)
		if now < dive:
			var p: Vector3 = on.call(head)
			s._danger(e, p, ((on.call(head + 0.02) as Vector3) - p).normalized(), FLOW, 3.0)
			if now > e0["hum"]:
				e0["hum"] = now + 0.22
				arena.sound("sword", p, randf_range(0.8, 1.25))
				arena._quake(p, 0.35)
			var low := s.ground(p)
			if p.y - low.y < 3.4:
				if now > e0["crack"]:
					e0["crack"] = now + 0.09
					s._patch(low, 2.4, s._mats["nut"], 3.5)
					s._dust(low, 1.8, 2)
				for i in 3:
					s.bit(4, low + s._ball(1.8), Vector3(0, randf_range(3.0, 8.0), 0) + s._ball(3.0), 0.6, 0.28, 0.03, Color(0.55, 0.85, 1.0, 1.0), 0.6)
		elif not e.has("dive"):
			e["dive"] = true
			s._danger(e, at, Vector3.UP, 0.0, LAND)
			arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, 20.0, 0.8, true)
			s._lamp(at + Vector3(0, 2.0, 0), Color(0.60, 0.82, 1.0), 7.0, done - dive + 0.4)
			s._patch(at, LAND * 1.9, m["nut_xanh"], 5.5)
		if now >= dive and now < done:
			# mưa kiếm: tâm cắm trước, vành cắm lan dần ra rìa
			var wave := LAND * sqrt(clampf((now - dive) / (done - dive), 0.02, 1.0))
			e0["out"] += dt * 70.0
			while e0["out"] > 1.0:
				e0["out"] -= 1.0
				var x := randf() * TAU
				var p := s.ground(at + Vector3(sin(x), 0, cos(x)) * wave * randf_range(0.75, 1.05))
				s.bit(4, p + Vector3(0, 0.2, 0), Vector3(sin(x) * 4.0, randf_range(3.0, 10.0), cos(x) * 4.0), 0.7, 0.30, 0.03, Color(0.62, 0.88, 1.0, 1.0), 1.2)
			if now > e0["crack"]:
				e0["crack"] = now + 0.11
				var x := randf() * TAU
				var p := s.ground(at + Vector3(sin(x), 0, cos(x)) * wave * 0.9)
				arena.sound("strike", p, randf_range(0.9, 1.3))
				arena._quake(at, 0.8)
				s._dust(p, 1.4, 3)
				s._debris(p, 1.2, 3)
		if now >= done and not e.has("fin"):
			e["fin"] = true
			e.erase("danger")
			arena.sound("giang", at, 1.0)
			arena.sound("kiem_tran", at, 0.5)
			# kiếm vương cắm chốt: cột kiếm khí bùng lên trời, sóng xung kích quét khỏi sân
			arena._quake(at, 2.0)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 38.0, 0.9, true)
			arena._ring(at + Vector3(0, 1.2, 0), Vector3.UP, 22.0, 0.55, true)
			s._lamp(at + Vector3(0, 3.0, 0), Color(0.55, 0.80, 1.0), 12.0, 0.8)
			for i in 26:
				var x := TAU * i / 26.0 + randf() * 0.2
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(1, s.ground(at + o * 7.5) + Vector3(0, 0.5, 0), o * randf_range(9.0, 14.0) + Vector3(0, 1.4, 0), 1.1, 1.4, 4.2, Color(0.50, 0.55, 0.62, 0.5), 1.7)
			for i in 34:
				s.bit(4, at + s._ball(1.2) + Vector3(0, 0.6, 0), s._ball(1.0) * 9.0 + Vector3(0, randf_range(8.0, 20.0), 0), 1.0, 0.42, 0.03, Color(0.66, 0.90, 1.0, 1.0), 1.0)
			s._debris(at, 5.0, 24)
			scr.set_shader_parameter("flash", 0.6)
			s._crush(by, &"van_kiem", at, LAND, 62.0)
			s._wave(by, &"van_kiem", at, 17.0, 40.0)
			s._linger(by, &"van_kiem", at, LAND * 1.2, 3.2, 4.0)
		elif e.has("fin"):
			var u := now - done
			scr.set_shader_parameter("flash", 0.6 * exp(-u * 7.0))
			pillar.visible = u < 1.0
			small.visible = u < 1.3
			var w := 2.7 * (1.0 - exp(-u * 16.0)) * (1.0 - 0.6 * smoothstep(0.25, 1.0, u))
			pillar.scale = Vector3(w, 34.0, w)
			pillar.set_instance_shader_parameter("fade", 0.62 * (1.0 - smoothstep(0.35, 1.0, u)))
			small.scale = Vector3(1.0, 0.2 + 0.8 * smoothstep(0.0, 0.22, u), 1.0)
			small.set_instance_shader_parameter("fade", smoothstep(0.02, 0.12, u) * (1.0 - smoothstep(0.55, 1.3, u)))
			if gone > 0.0 and randf() < 0.8:
				s.bit(4, s.ground(at + s._ball(LAND) * Vector3(1, 0, 1)) + Vector3(0, randf_range(0.3, 1.8), 0), Vector3(0, randf_range(1.5, 4.0), 0), 0.9, 0.24, 0.02, Color(0.60, 0.86, 1.0, 1.0), 0.4)
		# dòng kiếm chạm ai thì cứa người đó
		if now > e0["tick"] and now < done:
			e0["tick"] = now + 0.20
			for d in s._others(by):
				var q: Vector3 = d.global_position + Vector3(0, 1.1, 0)
				var x := minf(head, 1.0)
				while x > maxf(head - TAIL / long, 0.0):
					var p: Vector3 = on.call(x)
					if p.distance_to(q) < 3.1:
						s._strike(d, by, &"van_kiem", 8.0, ((on.call(x + 0.02) as Vector3) - p + Vector3(0, 0.01, 0)).normalized(), false, true)
						if d is Player:
							(d as Player).slow(0.4)
						break
					x -= 2.2 / long)
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Tam Tôn Trấn Thế ----------

const TINT := [Color(0.55, 0.86, 1.0), Color(1.0, 0.30, 0.08), Color(1.0, 0.78, 0.36)]

## Pháp thân Tiên, Ma, Phật hiện ra sau lưng địch, quay mặt về phía mình, lần lượt giáng một đấm.
func _trinity(by: Player, dir: Vector3, t: Node3D) -> void:
	const BIG := [27.0, 27.5, 33.0]              # cao 50 tới 62 mét
	const TURN := [0.76, -0.76, 0.0]              # Tiên bên trái, Ma bên phải, Phật chính giữa
	const HIT := [T + 0.25, T + 1.15, T + 2.25]
	const DMG := [30.0, 34.0, 46.0]
	const R := 6.5
	const LIFE := T + 3.8
	var at := s._spot(by, dir, t, 24.0)
	var flat := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	s._omen(by, at, 0.0, 3.0, a.m["may_gio"], 60.0)
	if by == arena.me:
		by.rig.gaze(T + 3.0, 1.75, 0.24)
	by.hero.full("Bat_An", 0.8)
	arena.sound("chuong", at, 0.6)
	var nodes: Array = []
	_dusk(nodes, LIFE, 0.78)
	var gods: Array[PhapThan] = []
	var halos: Array[MeshInstance3D] = []
	var fists: Array[MeshInstance3D] = []
	for i in 3:
		var p := PhapThan.make(i, s._noise, s._cells)
		s.add_child(p)
		var out := flat.rotated(Vector3.UP, TURN[i])
		p.scale = Vector3.ONE * BIG[i]
		p.position = s.ground(at + out * BIG[i] * (2.42 if i < 2 else 2.45))
		p.position.y = minf(p.position.y, [7.0, 7.0, 9.0][i])      # chân chìm sau sườn đồi, trong biển mây
		p.rotation.y = atan2(-out.x, -out.z)
		p.play(["Idle_FoldArms", "Sword_Idle", "Niem"][i], [0.6, 0.45, 0.5][i], 0.0)
		p.show_up(0.0)
		gods.append(p)
		var q := QuadMesh.new()
		q.size = Vector2.ONE * BIG[i] * [1.9, 1.7, 2.7][i]
		var halo := s._node(q, _mat("hao_quang", {"tint": TINT[i]}), p.position + Vector3(0, 1.45 * BIG[i], 0) + out * BIG[i] * 0.42)
		halo.basis = s._face(-out)
		halo.sorting_offset = -30.0
		halo.set_instance_shader_parameter("fade", 0.0)
		halos.append(halo)
		var f := s._node(load("res://assets/hero/nam_dam.res"), PhapThan.material(i, 0 if i == 1 else 2), at)
		f.visible = false
		fists.append(f)
	nodes.append_array(gods)
	nodes.append_array(halos)
	nodes.append_array(fists)
	var spot := [at, at, at]
	var from := [at, at, at]
	var e0 := {"to": t, "out": 0.0}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		for i in 3:
			var p := gods[i]
			var k := smoothstep(0.10 + 0.18 * i, 0.85 + 0.18 * i, now) * (1.0 - smoothstep(LIFE - 0.85, LIFE - 0.05, now))
			var near: float = now - HIT[i]
			p.show_up(k, smoothstep(-0.5, 0.0, near) * (1.0 - smoothstep(0.1, 0.8, near)))
			halos[i].rotate_object_local(Vector3.BACK, dt * [0.5, -0.8, 0.25][i])
			halos[i].set_instance_shader_parameter("fade", k * (0.55 + 0.6 * smoothstep(-0.4, 0.0, near) * (1.0 - smoothstep(0.2, 0.9, near))))
			if not e.has("rise%d" % i) and k > 0.05:
				e["rise%d" % i] = true
				arena.sound(["kiem_tran", "gam", "chuong"][i], p.position + Vector3(0, 8, 0), [0.8, 0.6, 0.5][i])
				arena._quake(p.position, 0.6)
				s._dust(p.position, 9.0, 16)
			# đánh dấu chỗ sắp nện, bám theo địch tới sát lúc ra đòn
			if near > -0.85 and not e.has("mark%d" % i):
				e["mark%d" % i] = true
				if is_instance_valid(e0["to"]) and e0["to"].alive():
					var g: Vector3 = e0["to"].global_position - at
					spot[i] = s.ground(at + Vector3(g.x, 0, g.z).limit_length(6.0))
				a.warn(by, spot[i], R, 0.85)
				var clip := "Dam" if i == 0 else "Giang"
				var hit := 0.42 if i == 0 else 0.56
				p.play(clip, hit / 0.66, 0.12)
			if near > -0.85 and near < 0.0:
				s._danger(e, spot[i], Vector3.UP, 0.0, R)
			# quyền kình to bằng cả căn nhà rời nắm tay lao xuống
			var fly := clampf((near + 0.20) / 0.20, 0.0, 1.0)
			if near > -0.20 and near < 0.75:
				if not fists[i].visible:
					fists[i].visible = true
					from[i] = p.fist()
					arena.sound("palm", from[i], 0.6)
				var goal: Vector3 = spot[i] + Vector3(0, [3.0, 3.1, 3.8][i], 0)
				var way: Vector3 = (goal - from[i]).normalized()
				var size: float = [8.6, 9.0, 11.5][i] * lerpf(0.75, 1.0, fly)
				fists[i].transform = Transform3D(Basis.looking_at(way, Vector3.UP if absf(way.y) < 0.95 else flat).scaled(Vector3.ONE * size), (from[i] as Vector3).lerp(goal, fly * fly))
				fists[i].set_instance_shader_parameter("fade", 1.0 - smoothstep(0.25, 0.72, near))
				fists[i].set_instance_shader_parameter("rage", 1.0)
				for j in 3:
					s.bit(4, fists[i].position + s._ball(size * 0.5), -way * 8.0 + s._ball(3.0), 0.6, 0.9, 0.1, TINT[i], 0.6)
			else:
				fists[i].visible = false
			if near >= 0.0 and not e.has("hit%d" % i):
				e["hit%d" % i] = true
				e.erase("danger")
				_fist_hit(by, i, spot[i], R, DMG[i])
			# mỗi thân một thứ khí riêng
			if k > 0.3 and randf() < dt * 34.0:
				var o: Vector3 = Vector3(randf_range(-0.55, 0.55), randf_range(0.0, 1.9), randf_range(-0.3, 0.3)) * BIG[i]
				match i:
					0: s.bit(4, p.position + o, Vector3(0, 2.4, 0) + s._ball(1.5), 1.6, 0.75, 0.08, Color(0.70, 0.92, 1.0, 1.0), 0.2)
					1: s.bit(1, p.position + o, Vector3(0, 4.6, 0) + s._ball(2.0), 2.0, 4.0, 10.0, Color(0.055, 0.020, 0.028, 0.60), 0.3)
					2: s.bit(4, p.position + o, Vector3(0, 1.8, 0) + s._ball(1.0), 1.8, 0.85, 0.10, Color(1.0, 0.80, 0.40, 1.0), 0.1)
			if i == 1 and k > 0.3 and randf() < dt * 20.0:
				s.bit(0, p.position + Vector3(randf_range(-0.4, 0.4), randf_range(0.1, 0.9), randf_range(-0.2, 0.3)) * BIG[1], Vector3(0, 8.0, 0), 0.9, 2.4, 0.5, Color(1.0, 0.42, 0.10, 0.9), 0.3)
			# biển mây cuộn quanh chân, giấu chỗ thân chạm đồi
			if k > 0.05 and randf() < dt * (60.0 if now < 1.0 else 13.0):
				var front := (at - p.position).normalized()
				var side := front.cross(Vector3.UP).normalized()
				var c: Color = [Color(0.62, 0.74, 0.88, 0.62), Color(0.30, 0.10, 0.10, 0.70), Color(0.80, 0.68, 0.46, 0.60)][i]
				var foot := s.ground(p.position + front * randf_range(6.0, 16.0) + side * randf_range(-0.75, 0.75) * BIG[i])
				s.bit(1, foot + Vector3(0, randf_range(1.0, 6.0), 0), side * randf_range(-2.5, 2.5) + Vector3(0, 0.5, 0), 3.0, 11.0, 19.0, c, 0.2))
	s._danger(s0, at, Vector3.UP, 0.0, R)


func _fist_hit(by: Player, i: int, at: Vector3, r: float, dmg: float) -> void:
	var c: Color = TINT[i]
	arena.sound("giang", at, [1.15, 0.95, 0.75][i])
	arena.sound(["sword", "no", "chuong"][i], at, [0.6, 0.8, 0.7][i])
	arena._quake(at, [1.3, 1.6, 2.2][i])
	s._lamp(at + Vector3(0, 2.0, 0), c, 7.0, 0.5)
	arena._ring(at + Vector3(0, 0.35, 0), Vector3.UP, r * 2.8, 0.55, i == 0)
	s._patch(at, r * 1.2, s._mats["nut"], 6.0)
	s._linger(by, &"tam_ton", at, r, 1.3, 4.0)
	s._wave(by, &"tam_ton", at, 13.0, 16.0)
	s._dust(at, r * 0.7, 14)
	s._debris(at, r * 0.5, 14)
	for j in 34:
		var x := randf() * TAU
		var o := Vector3(sin(x), 0, cos(x))
		match i:
			0: s.bit(4, at + o * 1.5 + Vector3(0, 0.4, 0), o * randf_range(6.0, 15.0) + Vector3(0, randf_range(2.0, 9.0), 0), 0.9, 0.45, 0.04, Color(0.70, 0.93, 1.0, 1.0), 1.4)
			1: s.bit(0, at + o * 1.5 + Vector3(0, 0.4, 0), o * randf_range(3.0, 9.0) + Vector3(0, randf_range(3.0, 10.0), 0), 0.8, 1.5, 0.3, Color(1.0, 0.45, 0.12, 0.95), 1.2)
			2: s.bit(4, at + o * 1.5 + Vector3(0, 0.4, 0), o * randf_range(4.0, 13.0) + Vector3(0, randf_range(3.0, 11.0), 0), 1.2, 0.50, 0.04, Color(1.0, 0.84, 0.45, 1.0), 1.2)
	if i == 2:
		# Phật ấn in xuống đất
		var q := QuadMesh.new()
		q.size = Vector2.ONE * r * 3.4
		var seal := s._node(q, _mat("hao_quang", {"tint": c}), at + Vector3(0, 0.18, 0))
		seal.basis = Basis(Vector3.RIGHT, -PI / 2.0)
		s._add(null, [seal], 1.6, func(e: Dictionary, dt: float) -> void:
			seal.rotate_object_local(Vector3.BACK, dt * 0.6)
			seal.set_instance_shader_parameter("fade", 1.3 * (1.0 - smoothstep(0.5, 1.6, e["t"]))))
	for d in a.inside(by, at, r, 8.0):
		var to: Vector3 = d.global_position - at
		if s._strike(d, by, &"tam_ton", dmg, (to + Vector3(0, 0.3, 0)).normalized(), true) and d is Player:
			if i == 2:
				(d as Player).press_down(0.9)
			else:
				(d as Player).slow(0.9)


# ---------- Kiếm Dẫn Cửu Tiêu ----------

const BOLT_LEN := 40.0             # lưỡi kiếm sét dài bao nhiêu mét

func _thunder_mesh() -> void:
	m["loi"] = _mat("kiem_loi")
	m["vet_loi"] = _mat("vet_loi")
	m["khe_loi"] = _mat("khe_loi")
	m["tang_loi"] = _mat("hao_quang", {"tint": Color(0.42, 0.66, 1.0)})
	# lưỡi kiếm bốn mặt, thon dần rồi vót nhọn; trục Y từ 0 tới 1
	var st := a._st()
	# chuôi nhỏ, chắn kiếm mỏng xòe ngang, rồi thân thẳng vót nhọn
	var rows := [Vector2(0.0, 0.14), Vector2(0.026, 0.16), Vector2(0.0265, 1.45), Vector2(0.031, 1.55), Vector2(0.0345, 1.15), Vector2(0.035, 0.74)]
	for i in 51:
		var z := lerpf(0.0355, 1.0, i / 50.0)
		rows.append(Vector2(z, lerpf(0.74, 0.66, z) * (1.0 - pow(maxf((z - 0.80) / 0.20, 0.0), 1.2))))
	for i in 57:
		var v: float = rows[i].x
		var w: float = rows[i].y
		for j in 5:
			var x := [-1.0, 0.0, 1.0, 0.0, -1.0][j] as float
			var z := [0.0, 0.30, 0.0, -0.30, 0.0][j] as float
			st.set_uv(Vector2([0.0, 0.5, 1.0, 0.5, 0.0][j], v))
			st.set_normal(Vector3(x, 0, signf(z)).normalized())
			st.add_vertex(Vector3(x * w, v, z * w))
	for i in 56:
		for j in 4:
			var o := i * 5 + j
			for k: int in [o, o + 5, o + 6, o, o + 6, o + 1]:
				st.add_index(k)
	g["loi"] = st.commit()


## Hướng lưỡi kiếm khi vung: k từ 0 (chỉ trời, hơi ngả phải) tới 1 (nằm dọc mặt đất phía trước).
func _swing(k: float, flat: Vector3, side: Vector3) -> Vector3:
	var x := lerpf(0.62, PI * 0.5, k)
	return (Vector3.UP * cos(x) + flat * sin(x) + side * 0.46 * cos(x)).normalized()


## Dải đất ôm địa hình từ chân tới hết tầm chém.
func _lane(from: Vector3, flat: Vector3, far: float, half: float, mat: Material) -> MeshInstance3D:
	var st := a._st()
	var side := a._right(flat)
	var n := int(far)
	for i in n + 1:
		for j in 7:
			var p := from + flat * (far * i / n) + side * (j / 3.0 - 1.0) * half
			st.set_uv(Vector2(j / 6.0, float(i) / n))
			st.set_normal(Vector3.UP)
			st.add_vertex(s.ground(p) + Vector3(0, 0.09, 0) - from)
	for i in n:
		for j in 6:
			var o := i * 7 + j
			for k: int in [o, o + 7, o + 8, o, o + 8, o + 1]:
				st.add_index(k)
	var strip := s._node(st.commit(), mat, from)
	strip.set_instance_shader_parameter("ratio", far / (half * 2.0))
	return strip


func _in_lane(by: Player, from: Vector3, flat: Vector3, far: float, half: float, high := 7.0) -> Array:
	var side := a._right(flat)
	return s._others(by).filter(func(d: Node3D) -> bool:
		var to := d.global_position - from
		var z := to.dot(flat)
		return z > -1.0 and z < far and absf(to.dot(side)) < half and absf(to.y) < high)


## Giơ kiếm hút chín tầng sét, lưỡi sét dài dần tới tận mây, rồi bổ một nhát dọc mặt đất.
func _thunder_sword(by: Player, dir: Vector3, t: Node3D) -> void:
	const LOCK := 0.92             # từ đây hướng chém không đổi nữa
	const SWING := 1.28
	const HIT := 1.45
	const LIFE := 3.7
	const FAR := 38.0
	const HALF := 3.2
	const C := Color(0.55, 0.78, 1.0)
	if by.flying:
		by._land()
	by.hero.stop_act()
	by.hero.full("Dan_Loi", 1.0)
	by._lunge = Vector3.ZERO
	by._lunge_t = HIT + 0.35
	var aim := {"flat": u._flat((t.global_position - by.global_position) if t != null else dir)}
	var side0 := a._right(aim["flat"])
	s._omen(by, by.global_position + (aim["flat"] as Vector3) * 7.0, 0.0, 1.9, a.m["may_gio"], 34.0)
	if by == arena.me:
		by.rig.gaze(HIT + 0.9, 2.3, 0.33)
	var nodes: Array = []
	var scr := _dusk(nodes, LIFE, 0.86)
	var blade := s._node(g["loi"], m["loi"], by.global_position)
	blade.custom_aabb = AABB(Vector3(-4, -0.1, -4), Vector3(8, 1.3, 8))
	blade.set_instance_shader_parameter("grow", 0.0)
	nodes.append(blade)
	var rings: Array[MeshInstance3D] = []
	for i in 9:
		var q := QuadMesh.new()
		q.size = Vector2.ONE * (7.5 + i * 1.5)
		var r := s._node(q, m["tang_loi"], by.global_position)
		r.basis = Basis(Vector3.RIGHT, -PI / 2.0)
		r.visible = false
		rings.append(r)
	nodes.append_array(rings)
	var o0 := {"n": 0, "arc": 0.0, "len": 0.0, "flash": 0.0, "k": 0.0, "hit": -1, "tick": 0.0}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < HIT:
			e["t"] = LIFE
			return
		var flat: Vector3 = aim["flat"]
		if now < LOCK:
			if is_instance_valid(t) and t.alive():
				flat = u._flat(flat.slerp(u._flat(t.global_position - by.global_position), 1.0 - exp(-9.0 * dt)))
				aim["flat"] = flat
		elif not e.has("lane"):
			e["lane"] = true
			e["from"] = by.global_position
			var w := _lane(by.global_position, flat, FAR, HALF, m["khe_loi"])
			w.set_instance_shader_parameter("hue", Vector3(0.45, 0.75, 1.0) if by == arena.me else Vector3(1.0, 0.16, 0.10))
			s._add(null, [w], HIT - LOCK, func(x: Dictionary, _d: float) -> void:
				w.set_instance_shader_parameter("warn", clampf(x["t"] / (HIT - LOCK), 0.01, 1.0)))
		var side := a._right(flat)
		if now < HIT + 0.3:
			by.face = atan2(flat.x, flat.z)
			by._aim_dir = flat
			by._aim_t = 0.2
		if now < HIT:
			s._danger(e, by.aim(), flat, 64.0, HALF)
		# lưỡi kiếm: dài thêm sau mỗi tia sét, rồi bổ xuống
		var hand := by.hero.hand()
		var k := clampf((now - SWING) / (HIT - SWING), 0.0, 1.0)
		k = k * k
		var way := _swing(k, flat, side)
		o0["len"] = lerpf(o0["len"], BOLT_LEN * float(o0["n"]) / 9.0, 1.0 - exp(-22.0 * dt))
		var turn := smoothstep(0.0, 0.7, k)
		var wide := (side.lerp(way.cross(side).normalized(), turn))
		wide = (wide - way * wide.dot(way)).normalized()
		var fat := 1.0 + 0.45 * k
		blade.transform = Transform3D(Basis(wide * fat, way * maxf(o0["len"], 0.01), wide.cross(way) * fat), hand + way * 0.5)
		blade.set_instance_shader_parameter("grow", 1.0)
		blade.set_instance_shader_parameter("hot", maxf(o0["flash"], 1.0 - absf(now - HIT) * 5.0))
		blade.set_instance_shader_parameter("fade", (1.0 if o0["n"] > 0 else 0.0) * (1.0 - smoothstep(HIT + 0.06, HIT + 0.32, now)))
		o0["flash"] = maxf(o0["flash"] - dt * 6.0, 0.0)
		scr.set_shader_parameter("flash", o0["flash"] * 0.9)
		# chín tia sét của chín tầng trời lần lượt đánh vào mũi kiếm
		if o0["n"] < 9 and now > 0.34 + 0.095 * o0["n"]:
			var i: int = o0["n"]
			o0["n"] = i + 1
			o0["flash"] = 0.55 + 0.05 * i
			var tip := hand + way * (BOLT_LEN * (i + 1) / 9.0)
			var sky := by.global_position + Vector3(0, 62.0, 0) + s._ball(24.0) * Vector3(1, 0.1, 1) + flat * 10.0
			a.bolt(sky, tip, 0.26 + 0.02 * i, a.m["sao"], 0.30, 4)
			a.bolt(tip, hand, 0.11, a.m["sao"], 0.22, 2)
			arena.sound("sam" if i % 3 == 0 else "no", tip, 0.9 + 0.07 * i)
			arena._quake(by.global_position, 0.25 + 0.05 * i)
			s._lamp(by.global_position + Vector3(0, 4, 0), C, 3.0 + 0.4 * i, 0.22)
			for j in 9:
				s.bit(4, hand + way * randf_range(0.0, 8.0), s._ball(9.0), 0.6, 0.34, 0.03, C, 1.2)
			rings[i].visible = true
			rings[i].set_meta("t", now)
		for i in 9:
			if rings[i].visible:
				var old: float = now - float(rings[i].get_meta("t"))
				var pop := 1.0 + 0.7 * exp(-old * 9.0)
				rings[i].position = hand + _swing(0.0, flat, side) * (4.0 + i * 4.6)
				rings[i].basis = Basis(Vector3.RIGHT, -PI / 2.0) * Basis(Vector3.BACK, now * (1.4 if i % 2 == 0 else -1.4)) * Basis.from_scale(Vector3.ONE * pop * (1.0 - smoothstep(SWING - 0.05, HIT, now) * 0.6))
				rings[i].set_instance_shader_parameter("fade", (0.55 + 1.2 * exp(-old * 7.0)) * (1.0 - smoothstep(SWING, HIT, now)))
		# tia điện nhỏ quấn quanh thân kiếm
		o0["arc"] -= dt
		if o0["arc"] <= 0.0 and o0["n"] > 1 and now < HIT + 0.2:
			o0["arc"] = 0.07
			var x := randf_range(0.0, 0.7)
			var root := hand + way * float(o0["len"]) * x
			a.bolt(root + s._ball(1.6), root + way * float(o0["len"]) * 0.28 + s._ball(2.4), 0.10, a.m["sao"], 0.13, 1)
			if now < SWING:
				a.bolt(s.ground(by.global_position + s._ball(5.0) * Vector3(1, 0, 1)), hand, 0.06, a.m["sao"], 0.12, 1)
		if now >= SWING and not e.has("fan"):
			e["fan"] = true
			arena.sound("sword", hand, 0.5)
			var st := a._st()
			for i in 25:
				var d0 := _swing(i / 24.0, flat, side)
				for j in 6:
					st.set_uv(Vector2(i / 24.0, j / 5.0))
					st.set_normal(side)
					st.add_vertex(d0 * (0.5 + (BOLT_LEN) * j / 5.0))
			for i in 24:
				for j in 5:
					var o := i * 6 + j
					for q: int in [o, o + 6, o + 7, o, o + 7, o + 1]:
						st.add_index(q)
			var fan := s._node(st.commit(), m["vet_loi"], hand)
			s._add(null, [fan], 0.62, func(x: Dictionary, _d: float) -> void:
				var z := clampf(x["t"] / (HIT - SWING), 0.0, 1.0)
				fan.set_instance_shader_parameter("head", z * z)
				fan.set_instance_shader_parameter("fade", 1.0 - smoothstep(0.18, 0.62, x["t"])))
		if now >= HIT and not e.has("done"):
			e["done"] = true
			e.erase("danger")
			o0["flash"] = 1.6
			_thunder_hit(by, e["from"], flat, FAR, HALF)
		# khe đất còn điện: ai đứng trong bị giật và chậm chân
		if now >= HIT and now < HIT + 2.2:
			o0["tick"] -= dt
			if o0["tick"] <= 0.0:
				o0["tick"] = 0.1
				var from: Vector3 = e["from"]
				var p := s.ground(from + flat * randf_range(2.0, FAR) + side * randf_range(-1.6, 1.6))
				a.bolt(p, p + Vector3(randf_range(-1.5, 1.5), randf_range(1.5, 4.0), randf_range(-1.5, 1.5)), 0.07, a.m["sao"], 0.16, 1)
				e["beat"] = int(e.get("beat", 0)) + 1
				if e["beat"] % 4 == 0:
					for d in _in_lane(by, from, flat, FAR, HALF, 3.0):
						if d is Player:
							(d as Player).slow(0.5))
	s._danger(s0, by.aim(), aim["flat"], 64.0, HALF)


func _thunder_hit(by: Player, from: Vector3, flat: Vector3, far: float, half: float) -> void:
	const C := Color(0.55, 0.78, 1.0)
	var side := a._right(flat)
	arena.sound("giang", from + flat * 8.0, 0.85)
	arena.sound("sam", from + flat * 14.0, 1.25)
	arena._quake(from + flat * 6.0, 2.4)
	s._lamp(from + flat * 9.0 + Vector3(0, 3, 0), C, 9.0, 0.6)
	var crack := _lane(from + flat * 1.2, flat, far, half * 1.5, m["khe_loi"])
	s._add(null, [crack], 6.0, func(e: Dictionary, _dt: float) -> void: crack.set_instance_shader_parameter("age", e["t"]))
	s._linger(by, &"kiem_loi", from, half, 2.8, 5.0, flat, far)
	s._wave(by, &"kiem_loi", from, 6.5, 28.0, flat, far)
	for d in _in_lane(by, from, flat, far, half):
		if s._strike(d, by, &"kiem_loi", 84.0, (flat + Vector3(0, 0.5, 0)).normalized(), true) and d is Player:
			(d as Player).toss(0.6)
	# sét trời giáng nối đuôi nhau dọc nhát chém
	s._add(by, [], 0.5, func(e: Dictionary, _dt: float) -> void:
		var i: int = e.get("i", 0)
		while i < 9 and e["t"] >= i * 0.04:
			var p := s.ground(from + flat * (6.0 + i * (far - 7.0) / 8.0))
			a.bolt(p + Vector3(randf_range(-7, 7), 52, randf_range(-7, 7)), p, 0.27, a.m["sao"], 0.42, 4)
			arena._ring(p + Vector3(0, 0.3, 0), Vector3.UP, 7.0, 0.4, true)
			s._debris(p, 2.4, 6)
			for j in 7:
				var z := side * (1.0 if j % 2 == 0 else -1.0)
				s.bit(1, p + flat * randf_range(-2, 2) + Vector3(0, 0.4, 0), z * randf_range(5.0, 12.0) + Vector3(0, randf_range(1.0, 5.0), 0), randf_range(1.0, 1.9), 1.8, 5.5, Color(0.50, 0.52, 0.58, 0.85), 2.6)
				s.bit(4, p + s._ball(1.0) + Vector3(0, 1, 0), z * randf_range(3.0, 11.0) + Vector3(0, randf_range(4.0, 14.0), 0), 0.8, 0.40, 0.03, C, 1.2, 9.0)
			i += 1
		e["i"] = i)
