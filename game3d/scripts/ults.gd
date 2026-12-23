class_name Ults
extends RefCounted
## Năm tuyệt kỹ lớn: rồng, phượng, hắc động, pháp tướng, bảo tháp. Dùng chung đồ nghề của Spells.

const T := Spells.DOWN_T
var s: Spells
var arena: Arena
var _m := {}                       # vật liệu
var _g := {}                       # khối


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	for k: Array in [["cau", "hac_dong", 0], ["dia", "hac_dong", 1], ["dat", "hac_dong", 2], ["quy", "hac_dong", 3], ["tuong", "phap_tuong", 0], ["hao", "hao_quang", 0], ["chem", "slash", 0]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/%s.gdshader" % k[1])
		m.set_shader_parameter("noise", s._noise)
		if k[1] == "hac_dong":
			m.set_shader_parameter("kind", float(k[2]))
		_m[k[0]] = m
	(_m["chem"] as ShaderMaterial).set_shader_parameter("tint", Color(1.0, 0.66, 0.24))
	(_m["chem"] as ShaderMaterial).set_shader_parameter("tail", 4.0)
	(_m["chem"] as ShaderMaterial).set_shader_parameter("power", 2.2)
	(_m["tuong"] as ShaderMaterial).set_shader_parameter("tex", load("res://assets/hero/bach_y_mau.png"))
	for k: Array in [["may_tim", Color(0.55, 0.22, 1.0)], ["may_lam", Color(0.35, 0.85, 0.95)], ["may_do", Color(1.0, 0.42, 0.14)]]:
		var m: ShaderMaterial = s._mats["may"].duplicate()
		m.set_shader_parameter("tint", k[1])
		_m[k[0]] = m
	var v := StandardMaterial3D.new()
	v.vertex_color_use_as_albedo = true
	v.roughness = 0.42
	v.metallic = 0.12
	v.metallic_specular = 0.6
	v.rim_enabled = true
	v.rim = 0.5
	var e := v.duplicate()
	e.emission_enabled = true
	e.emission = Color(1.0, 0.72, 0.20)
	e.emission_energy_multiplier = 2.2
	_m["mat"] = e
	var g: ShaderMaterial = s._mats["vang"].duplicate()
	g.set_shader_parameter("power", 0.16)
	_m["vang"] = g
	_ghost_mesh()
	ThanhLong.warm()
	PhuongHoang.warm()
	_phoenix_mesh()
	_tower_mesh()


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"thanh_long": _dragon(by, dir, t)
		&"phuong_hoang": _phoenix(by, dir, t)
		&"cuu_u": _hole(by, dir, t)
		&"kim_than": _avatar(by, dir, t)
		&"bao_thap": _tower(by, dir, t)


# ---------- đồ nghề dựng khối ----------

## Nối các vành bầu dục [z, y, rộng, cao] dọc trục Z.
func _sect(st: SurfaceTool, rows: Array, n: int, c: Color, smooth := true, x := 0.0) -> void:
	st.set_color(c)
	st.set_smooth_group(0 if smooth else -1)
	for r in rows.size() - 1:
		for i in n:
			var q: Array[Vector3] = []
			for k: Array in [[r, i], [r + 1, i], [r + 1, i + 1], [r, i + 1]]:
				var a: float = TAU * k[1] / n
				var w: Array = rows[k[0]]
				q.append(Vector3(x + sin(a) * w[2], w[1] + cos(a) * w[3], w[0]))
			for j: int in [0, 2, 1, 0, 3, 2]:
				st.add_vertex(q[j])


## Đường cong mềm qua các điểm.
func _curve(p: Array[Vector3]) -> Curve3D:
	var c := Curve3D.new()
	c.bake_interval = 0.3
	for i in p.size():
		var d := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]) / 6.0
		c.add_point(p[i], -d, d)
	return c


func _flat(dir: Vector3) -> Vector3:
	return Vector3(dir.x, 0, dir.z).normalized()


## Tay quỷ: cẳng tay gầy, năm ngón xòe cong như vuốt. Ngửa về phía -Z.
func _ghost_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var b := s._tube(st, PackedVector3Array([Vector3(0.10, -1.7, 0.10), Vector3(0.02, -0.9, 0.06), Vector3(0, -0.25, 0), Vector3(0, 0.0, 0), Vector3(0, 0.22, -0.02), Vector3(0, 0.44, -0.02), Vector3(0, 0.52, -0.02)]), PackedFloat32Array([0.20, 0.13, 0.095, 0.13, 0.21, 0.20, 0.05]), 0, 9)
	for i in 5:
		var x := (i - 1.5) * 0.115 if i < 4 else -0.17
		var k := [0.86, 1.05, 1.0, 0.78, 0.72][i] as float
		var o := Vector3(x, 0.42 if i < 4 else 0.10, -0.02)
		var out := Vector3((i - 1.5) * 0.26, 1.0, 0).normalized() if i < 4 else Vector3(-0.95, 0.55, 0).normalized()
		b = s._tube(st, PackedVector3Array([o, o + out * 0.24 * k, o + out * 0.27 * k + Vector3(0, 0, -0.03), o + out * 0.48 * k + Vector3(0, 0, -0.12), o + out * 0.66 * k + Vector3(0, 0, -0.32), o + out * 0.70 * k + Vector3(0, 0, -0.56)]), PackedFloat32Array([0.062, 0.048, 0.058, 0.045, 0.034, 0.003]), b, 6)
	_g["quy"] = st.commit()


# ---------- Thanh Long Phá Thiên ----------

## Rồng dài mấy chục mét lượn trong mây giông, thò đầu xuống nhìn thẳng vào địch, gầm, rồi bổ nhào húc xuyên qua.
const HOVER := 1.45
const ROAR := 1.55
const LOCK := 2.05
const DIVE := 2.62
const HIT := 2.95
const DONE := 5.3


func _dragon_path(at: Vector3, o: Vector3, f: Vector3, side: Vector3) -> Array[Vector3]:
	var p: Array[Vector3] = []
	# từ mây cao cuộn hai vòng sau lưng địch rồi thò đầu xuống: [ngang, cao, lùi]
	for v: Array in [[-46, 60, 60], [-44, 50, 55], [-40, 42, 48], [-30, 33, 38], [-19, 26, 32], [-4, 28, 27], [9, 24.5, 22], [15, 15.5, 23], [7, 7.0, 24], [-7, 6.2, 22.5], [-15.5, 12.5, 20], [-11.5, 20.5, 17.5], [-2, 21.5, 17], [3, 17, 16.5], [1, 13.6, 15.5], [0, 11.0, 12.5]]:
		p.append(o + side * v[0] + Vector3(0, v[1], 0) - f * v[2])          # 15: chỗ dừng nhìn xuống
	p.append(o - f * 9.0 + Vector3(0, 8.6, 0))
	p.append(at - f * 3.8 + Vector3(0, 4.6, 0))
	p.append(at + Vector3(0, 1.9, 0))                         # 18: chỗ húc
	p.append(at + f * 4.5 + side * 2.5 + Vector3(0, 2.6, 0))
	p.append(at + f * 9.0 + side * 10.0 + Vector3(0, 6.5, 0))
	p.append(at + f * 11.0 + side * 20.0 + Vector3(0, 15.0, 0))
	p.append(at + f * 4.0 + side * 27.0 + Vector3(0, 27.0, 0))
	p.append(at - f * 8.0 + side * 24.0 + Vector3(0, 42.0, 0))
	p.append(at - f * 10.0 + side * 20.0 + Vector3(0, 90.0, 0))
	return p


func _dragon(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 4.7
	var at := s._spot(by, dir, t, 21.0)
	var flat := _flat(dir)
	if t != null:
		flat = _flat(t.global_position - by.global_position)
	s._omen(by, at, 0.0, 4.0, _m["may_lam"], 32.0)
	if by == arena.me:
		by.rig.gaze(DONE - 1.0, 1.85, 0.10)
	# của mình thì rồng ở phía sau địch nhìn về mình; của địch thì rồng ở sau lưng nó
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var origin := at
	var c := _curve(_dragon_path(at, origin, f, side))
	var rong := ThanhLong.new(s._noise)
	s.add_child(rong)
	rong.fade(0.0, 0.0)
	rong.moon(Vector3(0, 0.62, 0) - f * 0.78)
	var nodes: Array = [rong]
	var scr: ShaderMaterial = s.dao._screen(nodes)
	scr.set_shader_parameter("far_tint", Vector3(0.070, 0.090, 0.100))
	var sky := _moon(origin, f, nodes)
	var veil := _veil(origin, f, side, nodes)
	var m := {"c": c, "at": at, "stop": c.get_closest_offset(c.get_point_position(15)), "hit": c.get_closest_offset(c.get_point_position(18)), "flash": 0.0, "bolt": 0, "down": false, "locked": false, "out": 0.0}
	arena.sound("rong", at + Vector3(0, 14, 0), 0.8)
	s._add(by, nodes, DONE, func(e: Dictionary, dt: float) -> void:
		var u: float = e["t"]
		var gone := smoothstep(DONE - 0.85, DONE - 0.1, u)
		var calm := smoothstep(HOVER - 0.5, HOVER + 0.1, u) * (1.0 - smoothstep(DIVE - 0.05, DIVE + 0.12, u))
		var charge := smoothstep(LOCK - 0.1, DIVE, u) * (1.0 - smoothstep(HIT + 0.3, HIT + 1.4, u))
		rong.fade(smoothstep(0.05, 0.75, u) * (1.0 - gone), 0.25 + 0.75 * charge + 0.6 * m["flash"])
		scr.set_shader_parameter("storm", 0.92 * smoothstep(0.0, 0.6, u) * (1.0 - smoothstep(DONE - 0.9, DONE - 0.1, u)))
		if m["bolt"] < 5 and u > [0.30, 0.80, ROAR, HIT, 3.9][m["bolt"]]:
			var x: float = [-1.0, 0.9, -0.7, 0.8, -0.5][m["bolt"]]
			m["bolt"] += 1
			m["flash"] = 1.0
			var far: Vector3 = s.ground(m["at"] - f * 26.0 + side * x * randf_range(16.0, 26.0))
			s.dao.bolt(far + Vector3(randf_range(-6, 6), 36, 0), far, 0.42, s.dao.m["sao"], 0.40, 5)
			arena.sound("loi", far, 0.8)
		m["flash"] = maxf(m["flash"] - dt * 3.2, 0.0)
		scr.set_shader_parameter("flash", m["flash"])
		sky.set_shader_parameter("fade", smoothstep(0.0, 0.7, u) * (1.0 - smoothstep(DONE - 0.8, DONE - 0.05, u)))
		sky.set_shader_parameter("flash", m["flash"])
		veil.set_shader_parameter("fade", smoothstep(0.2, 1.2, u) * (1.0 - smoothstep(DONE - 1.0, DONE - 0.2, u)))
		veil.set_shader_parameter("flash", m["flash"])
		# thanh lôi mảnh chạy dọc thân
		if u > 0.7 and u < DIVE and u > e.get("arc", 0.0):
			e["arc"] = u + randf_range(0.07, 0.16)
			var j := randi_range(2, 24)
			var o := s._ball(1.0).normalized() * 2.9
			s.dao.bolt(rong.pts[j] + o, rong.pts[j + randi_range(2, 4)] + s._ball(1.0).normalized() * 2.9, 0.07, s.dao.m["sao"], randf_range(0.12, 0.22), 2)
		# chốt chỗ bổ xuống: từ lúc vòng vàng hiện ra mà chạy là thoát
		if u >= LOCK and not m["locked"]:
			m["locked"] = true
			if is_instance_valid(t) and t.alive() and (t.global_position - by.global_position).length() < 30.0:
				m["at"] = s.ground(t.global_position)
			m["c"] = _curve(_dragon_path(m["at"], origin, f, side))
			m["hit"] = (m["c"] as Curve3D).get_closest_offset((m["c"] as Curve3D).get_point_position(18))
			s.dao.warn(by, m["at"], R, HIT - u)
			arena.sound("gio", rong.maw, 0.7)
		var line: Curve3D = m["c"]
		var stop: float = m["stop"]
		var hit_at: float = m["hit"]
		var h := 0.0
		if u < HOVER:
			h = lerpf(stop - 96.0, stop, 1.0 - pow(1.0 - u / HOVER, 1.9))
		elif u < DIVE:
			# rụt đầu lấy đà ngay trước khi bổ
			h = stop - 3.2 * smoothstep(LOCK + 0.1, DIVE, u)
		elif u < HIT:
			h = lerpf(stop - 3.2, hit_at, pow((u - DIVE) / (HIT - DIVE), 2.0))
		else:
			h = hit_at + (u - HIT) * 50.0
		for i in ThanhLong.N:
			var w := h - i * ThanhLong.LONG / (ThanhLong.N - 1)
			rong.pts[i] = line.sample_baked(maxf(w, 0.0), true) + Vector3(0, -minf(w, 0.0), 0)
		# lúc dừng, thân vẫn cuộn sóng từ đầu về đuôi
		for i in ThanhLong.N:
			var k := calm * lerpf(0.35, 1.0, smoothstep(0.0, 6.0, i)) + 0.35 * (1.0 - calm) * smoothstep(3.0, 9.0, i)
			rong.pts[i] += (side * sin(i * 0.62 - u * 3.4) * 1.5 + Vector3(0, cos(i * 0.50 - u * 2.7) * 1.1, 0)) * k
		var run := (rong.pts[0] - rong.pts[1]).normalized()
		# nhìn thẳng mặt kẻ đối diện, đầu lắc chậm
		var stare := (f + Vector3(0, -0.40, 0) + side * 0.16 * sin(u * 2.3)).normalized()
		var look := run.slerp(stare, 0.85 * calm).normalized() if run.dot(stare) > -0.95 else run
		# lúc mới hiện thì liếc ngang cho thấy cả mặt, rồi mới quay thẳng xuống
		look = (look + side * 0.85 * calm * (1.0 - smoothstep(ROAR + 0.15, LOCK + 0.1, u))).normalized()
		var open := 0.18 + 0.82 * smoothstep(ROAR - 0.10, ROAR + 0.06, u) * (1.0 - smoothstep(ROAR + 0.42, LOCK + 0.05, u))
		open = maxf(open, 0.95 * smoothstep(DIVE - 0.25, DIVE + 0.1, u) * (1.0 - smoothstep(HIT, HIT + 0.08, u)))
		rong.lay(side, look, open * (1.0 + 0.05 * sin(u * 55.0)), u)
		if u < 4.2:
			for q in rong.eyes:
				s.bit(4, q + s._ball(0.2), -look * 1.5 + Vector3(0, randf_range(0.5, 2.5), 0) + s._ball(0.8), randf_range(0.18, 0.38), 0.42, 0.06, Color(1.0, 0.70, 0.24, 0.55), 0.6)
		if u > ROAR and not e.has("roar"):
			e["roar"] = true
			arena.sound("rong", rong.maw, 0.62)
			arena.sound("gam", rong.maw, 0.55)
			arena._quake(at, 2.0)
			for i in 34:
				var a := TAU * i / 34.0
				var o := Vector3(sin(a), 0, cos(a))
				s.bit(1, s.ground(at + o * 2.0) + Vector3(0, 0.6, 0), o * randf_range(12.0, 18.0) + Vector3(0, 1.0, 0), 1.2, 1.6, 4.8, Color(0.60, 0.68, 0.70, 0.7), 1.8)
			for d in s.dao.inside(by, at, 14.0, 20.0):
				if d is Player:
					(d as Player).slow(0.5)
		if u > ROAR and u < ROAR + 0.38:
			if u > e.get("wave", 0.0):
				e["wave"] = u + 0.10
				arena._ring(rong.maw + look * 1.5, look, 20.0, 0.7, true)
			for i in 3:
				s.bit(1, rong.maw, (look + s._ball(0.45)).normalized() * randf_range(18.0, 28.0), 0.7, 0.9, 4.8, Color(0.75, 0.95, 0.98, 0.40), 1.6)
		# sét tụ vào họng trước khi bổ
		if u > LOCK and u < DIVE + 0.1:
			for i in 3:
				var o := s._ball(6.0)
				s.bit(4, rong.maw + o, -o * 2.8, 0.34, 0.50, 0.06, Color(0.50, 0.95, 1.0, 1.0), 0.0)
			if randf() < dt * 14.0:
				s.dao.bolt(rong.maw + s._ball(9.0) + Vector3(0, 5, 0), rong.maw, 0.09, s.dao.m["sao"], 0.16, 1)
		m["out"] += dt * 46.0
		while m["out"] > 1.0 and gone < 0.5:
			m["out"] -= 1.0
			var k := randi() % 28
			if randf() < 0.6:
				s.bit(1, rong.pts[k] + s._ball(3.0), s._ball(1.5) + Vector3(0, 0.5, 0), 1.3, 2.4, 5.0, Color(0.42, 0.55, 0.62, 0.42), 0.8)
			else:
				s.bit(4, rong.pts[k] + s._ball(2.6), s._ball(2.0), 0.8, 0.42, 0.05, Color(0.45, 0.95, 1.0, 0.9), 0.5)
		if m["locked"] and not m["down"]:
			s._danger(e, m["at"], Vector3.UP, 0.0, R)
		if u >= HIT and not m["down"]:
			m["down"] = true
			e.erase("danger")
			var p: Vector3 = m["at"]
			arena.sound("giang", p)
			arena.sound("loi", p, 0.9)
			arena._quake(p, 2.4)
			s._lamp(p + Vector3(0, 2, 0), Color(0.45, 0.90, 1.0), 5.0, 0.7)
			arena._ring(p + Vector3(0, 0.35, 0), Vector3.UP, 22.0, 0.65, true)
			arena._ring(p + Vector3(0, 1.2, 0), Vector3.UP, 13.0, 0.45, true)
			s._patch(p, 8.0, s._mats["nut"], 4.5)
			s._dust(p, 7.0, 26)
			s._debris(p, 4.5, 24)
			for i in 5:
				var o := s._ball(1.0)
				s.dao.bolt(p + Vector3(0, 1.0, 0), s.ground(p + Vector3(o.x, 0, o.z).normalized() * randf_range(5.0, 9.0)), 0.12, s.dao.m["sao"], 0.28, 2)
			s._crush(by, &"thanh_long", p, R, 85.0)
			for d in s._others(by):
				if (d.global_position - p).length() < R:
					e["hit"].append(d)
		if u > HIT and u < HIT + 1.2:
			# thân lướt qua: ai đứng trên đường thì bị húc văng
			for d in s._others(by):
				if not e["hit"].has(d) and d.aim().distance_to(rong.pts[0]) < 3.4:
					e["hit"].append(d)
					if s._strike(d, by, &"thanh_long", 55.0, run, true) and d is Player:
						(d as Player).toss(0.6))


## Mảng trời trăng mờ sau mây, dựng sau lưng rồng cho dáng đen nổi lên.
func _moon(o: Vector3, f: Vector3, nodes: Array) -> ShaderMaterial:
	var a := ShaderMaterial.new()
	a.shader = load("res://shaders/troi_trang.gdshader")
	a.set_shader_parameter("noise", s._noise)
	var q := QuadMesh.new()
	q.size = Vector2(230, 120)
	var n := s._node(q, a, o - f * 72.0 + Vector3(0, 34, 0))
	n.basis = Basis.looking_at(-f)
	n.sorting_offset = -400.0
	nodes.append(n)
	return a


## Mây bão vắt ngang thân: vài dải mềm, có dải trước có dải sau, chừa mặt linh thú ra.
func _veil(o: Vector3, f: Vector3, side: Vector3, nodes: Array) -> ShaderMaterial:
	var a := ShaderMaterial.new()
	a.shader = load("res://shaders/may_vat.gdshader")
	a.set_shader_parameter("noise", s._noise)
	# [ngang, cao, lùi, rộng, dày]
	for v: Array in [[-13, 8.5, 17, 30, 9], [14, 10.5, 18, 30, 9], [-9, 22.0, 20, 32, 9], [11, 25.0, 21, 30, 9], [3, 3.6, 19, 46, 9], [-19, 16.0, 26, 34, 12], [18, 18.0, 27, 34, 12]]:
		var q := QuadMesh.new()
		q.size = Vector2(v[3], v[4])
		var n := s._node(q, a, o + side * v[0] + Vector3(0, v[1], 0) - f * v[2])
		n.basis = Basis.looking_at(-f)
		nodes.append(n)
	return a


# ---------- Phượng Hoàng Niết Bàn ----------

func _phoenix_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2(0.4, 0.4))
	_sect(st, [[1.25, 0.0, 0.10, 0.08], [0.7, 0.0, 0.30, 0.26], [0.1, 0.0, 0.42, 0.38], [-0.5, 0.06, 0.34, 0.33], [-1.0, 0.26, 0.17, 0.19], [-1.45, 0.52, 0.12, 0.13], [-1.72, 0.66, 0.155, 0.150], [-1.95, 0.66, 0.10, 0.09], [-2.30, 0.55, 0.004, 0.004]], 12, Color(0, 0, 0))
	st.generate_normals()
	var m := st.commit()
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for side: float in [-1.0, 1.0]:
		st.set_color(Color(0.5, 0, 0))
		for i in 25:
			for j in 9:
				var u := i / 24.0
				var v := j / 8.0
				st.set_uv(Vector2(u, v))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(side * (0.22 + u * 4.6), 0.12 * sin(v * PI), -0.65 - 0.5 * sin(u * PI) + v * (2.5 - 0.7 * u) + u * u * 1.5))
		for i in 24:
			for j in 8:
				var o := base + i * 9 + j
				for k: int in [o, o + 9, o + 10, o, o + 10, o + 1]:
					st.add_index(k)
		base += 25 * 9
	# mào và bảy dải đuôi
	for r in 10:
		var crest := r >= 7
		var a := (r - 3) * 0.17 if not crest else (r - 8) * 0.30
		st.set_color(Color(1.0, r / 10.0, 0))
		for j in 15:
			for i in 2:
				var v := j / 14.0
				var long := (6.4 - absf(a) * 3.0) if not crest else 1.0
				var wide := (0.16 + 0.26 * v) if not crest else 0.08
				var c := Vector3(sin(a) * v * long, -0.3 * v, 1.0 + cos(a) * v * long) if not crest else Vector3(sin(a) * v * 0.6, 0.76 + v * 0.7, -1.62 + v * 0.75)
				st.set_uv(Vector2(i, v))
				st.set_normal(Vector3.UP)
				st.add_vertex(c + Vector3(cos(a), 0, -sin(a)) * wide * (i * 2.0 - 1.0))
		for j in 14:
			var o := base + j * 2
			for k: int in [o, o + 1, o + 3, o, o + 3, o + 2]:
				st.add_index(k)
		base += 30
	st.commit(m)
	_g["phuong"] = m


const P_BURST := 1.20            # bung cánh, cất tiếng hót
const P_LOCK := 2.05             # chốt chỗ lao xuống
const P_DIVE := 2.88
const P_HIT := 3.35
const P_BORN := 3.80             # niết bàn: vươn lên từ biển lửa
const P_DONE := 6.10


## Cột lửa dựng lên sau lưng địch, phượng bung cánh che trời, lao xuống hóa biển lửa rồi tái sinh.
func _phoenix(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 6.0
	const BIG := 3.9
	var at := s._spot(by, dir, t, 22.0)
	var flat := _flat(dir)
	if t != null:
		flat = _flat(t.global_position - by.global_position)
	s._omen(by, at, 0.0, 4.6, _m["may_do"], 32.0)
	if by == arena.me:
		by.rig.gaze(P_DONE - 1.0, 1.75, 0.09)
	# của mình thì phượng ở phía sau địch, quay mặt về mình; của địch thì ở sau lưng nó
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var nest := s.ground(at - f * 13.0)
	var top := nest + Vector3(0, 12.6, 0)
	var chim := PhuongHoang.new(s._noise)
	s.add_child(chim)
	chim.fade(0.0)
	chim.moon(Vector3(0, 0.55, 0) - f * 0.80)
	var nodes: Array = [chim]
	var scr: ShaderMaterial = s.dao._screen(nodes)
	scr.set_shader_parameter("far_tint", Vector3(0.095, 0.042, 0.038))
	scr.set_shader_parameter("cast", Vector3(0.62, 0.46, 0.43))
	var sky := _moon(at, f, nodes)
	sky.set_shader_parameter("deep", Vector3(0.040, 0.018, 0.026))
	sky.set_shader_parameter("mist", Vector3(0.235, 0.092, 0.078))
	sky.set_shader_parameter("shine", Vector3(0.62, 0.29, 0.16))
	var veil := _veil(at, f, side, nodes)
	veil.set_shader_parameter("low", Vector3(0.105, 0.045, 0.045))
	veil.set_shader_parameter("high", Vector3(0.42, 0.19, 0.14))
	veil.set_shader_parameter("shine", Vector3(0.95, 0.46, 0.20))
	# ba lớp cột lửa lồng nhau
	var fire := ShaderMaterial.new()
	fire.shader = load("res://shaders/cot_lua.gdshader")
	fire.set_shader_parameter("noise", s._noise)
	var cols: Array[MeshInstance3D] = []
	for i in 3:
		cols.append(s._node(s.dao.g["gio_xoay"], fire, nest))
		cols[i].extra_cull_margin = 30.0
		cols[i].set_instance_shader_parameter("turn", i * 0.37)
		nodes.append(cols[i])
	arena.sound("lua", nest, 0.7)
	var m := {"at": at, "from": top, "locked": false, "down": false, "born": false, "out": 0.0, "tick": 0.0, "flash": 0.0, "ph": 0.0, "new": true, "last": top}
	s._add(by, nodes, P_DONE, func(e: Dictionary, dt: float) -> void:
		var u: float = e["t"]
		var spot: Vector3 = m["at"]
		var done := smoothstep(P_DONE - 1.0, P_DONE - 0.1, u)
		scr.set_shader_parameter("storm", 0.92 * smoothstep(0.0, 0.6, u) * (1.0 - done))
		sky.set_shader_parameter("fade", smoothstep(0.0, 0.7, u) * (1.0 - done))
		veil.set_shader_parameter("fade", 0.8 * smoothstep(0.3, 1.2, u) * (1.0 - done))
		m["flash"] = maxf(m["flash"] - dt * 2.6, 0.0)
		for x: ShaderMaterial in [sky, veil]:
			x.set_shader_parameter("flash", 0.5 * m["flash"])
		# cột lửa: lần đầu gọi phượng, lần sau là niết bàn
		var c1 := smoothstep(0.05, 0.55, u) * (1.0 - smoothstep(P_BURST - 0.05, P_BURST + 0.55, u))
		var c2 := smoothstep(P_HIT, P_HIT + 0.25, u) * (1.0 - smoothstep(P_BORN + 0.5, P_BORN + 1.5, u))
		fire.set_shader_parameter("fade", maxf(c1, c2))
		for i in 3:
			var wide: float = [2.6, 3.9, 5.4][i] * (0.55 + 0.45 * maxf(c1, c2)) * (1.0 + 0.5 * smoothstep(P_BURST - 0.1, P_BURST + 0.4, u) * float(u < P_HIT))
			var tall: float = [21.0, 16.0, 9.0][i] * (smoothstep(0.0, 0.7, u) if u < P_HIT else smoothstep(P_HIT - 0.05, P_HIT + 0.35, u))
			cols[i].transform = Transform3D(Basis(Vector3.UP, u * [2.6, -1.9, 3.4][i]).scaled(Vector3(wide, maxf(tall, 0.1), wide)), nest if u < P_HIT - 0.1 else spot)
		if maxf(c1, c2) > 0.1 and randf() < dt * 60.0:
			var o := s._ball(3.0)
			var root: Vector3 = nest if u < P_HIT - 0.1 else spot
			s.bit(4, root + Vector3(o.x, randf_range(0.5, 9.0), o.z), Vector3(o.z, randf_range(5.0, 11.0), -o.x), randf_range(0.7, 1.3), 0.30, 0.04, Color(1.0, 0.60, 0.20, 1.0), 0.6, -1.0)
		# chốt chỗ: từ lúc vòng vàng hiện ra mà chạy là thoát
		if u >= P_LOCK and not m["locked"]:
			m["locked"] = true
			if is_instance_valid(t) and t.alive() and (t.global_position - by.global_position).length() < 30.0:
				m["at"] = s.ground(t.global_position)
				spot = m["at"]
			s.dao.warn(by, spot, R, P_HIT - u)
			arena.sound("gio", chim.global_position, 0.75)
		if m["locked"] and not m["down"]:
			s._danger(e, spot, Vector3.UP, 0.0, R)
		# ---- thân phượng ----
		var pos: Vector3
		var look: Vector3
		var tilt := 0.0                 # ngửa thân: 0 bay ngang, 1 đứng khoe ức
		var pose := {}
		var show := 1.0
		var heat := 0.20
		var rate := 6.0
		if u < P_DIVE:
			var rise := smoothstep(0.40, P_BURST + 0.35, u)
			var burst := smoothstep(P_BURST - 0.12, P_BURST + 0.22, u)
			var draw := smoothstep(P_LOCK + 0.15, P_DIVE, u)
			pos = nest.lerp(top, rise) + Vector3(0, 0.55 * sin(u * 2.4) + 1.1 * draw, 0) - f * 2.0 * draw + side * sin(u * 1.3) * 0.7
			look = f
			tilt = lerpf(1.25, 0.95, burst) - 0.10 * draw
			show = smoothstep(0.42, 0.95, u)
			var cry := smoothstep(P_BURST - 0.05, P_BURST + 0.12, u) * (1.0 - smoothstep(P_BURST + 0.75, P_LOCK, u))
			heat = 0.15 + 0.75 * exp(-absf(u - P_BURST - 0.15) * 2.6) + 0.55 * draw
			rate = lerpf(4.6, 3.6, draw)
			pose = {"lift": lerpf(1.05, 0.40, burst) + 0.42 * draw, "fold": 1.0 - burst, "beat": 0.62 * burst * (1.0 - 0.7 * draw), "bend": lerpf(0.55, 0.70, burst) + 0.35 * draw, "nod": -0.20 * cry - 0.22 + 0.30 * draw + 0.05 * sin(u * 3.0), "turn": 0.55 * sin(u * 1.5 + 0.6) * (1.0 - draw), "open": maxf(cry, 0.75 * draw), "tuck": 0.35 + 0.12 * sin(u * 2.0), "sway": 0.75 * sin(u * 1.1 + 0.4)}
			m["from"] = pos
			m["last"] = pos
		elif u < P_HIT:
			# cụp cánh lao xuống như sao băng
			var k := clampf((u - P_DIVE) / (P_HIT - P_DIVE), 0.0, 1.0)
			var a: Vector3 = m["from"]
			var b: Vector3 = spot + Vector3(0, 1.2, 0)
			var mid := a.lerp(b, 0.42) + Vector3(0, 5.0, 0)
			var q := k * k * (1.6 - 0.6 * k)
			pos = a.lerp(mid, q).lerp(mid.lerp(b, q), q)
			var way := (pos - (m["last"] as Vector3)).normalized() if k > 0.02 else (mid - a).normalized()
			m["last"] = pos
			look = f.slerp(way, smoothstep(0.0, 0.30, k)).normalized() if f.dot(way) > -0.95 else way
			tilt = 0.95 * (1.0 - smoothstep(0.0, 0.30, k))
			heat = 1.1
			rate = 2.0
			pose = {"lift": lerpf(0.75, 0.30, k), "fold": 0.62 * smoothstep(0.0, 0.35, k), "beat": 0.1, "reach": smoothstep(0.0, 0.35, k), "bend": 0.9 * (1.0 - smoothstep(0.0, 0.3, k)), "open": 0.9, "tuck": smoothstep(0.0, 0.4, k)}
		else:
			# niết bàn: vươn thẳng từ lửa, dang cánh rồi tan thành tàn vàng
			var k := smoothstep(P_BORN, P_BORN + 1.7, u)
			pos = spot + Vector3(0, 1.0 + 15.0 * k, 0) - f * 5.0 * k
			look = f
			var wide := smoothstep(P_BORN + 0.25, P_BORN + 0.75, u)
			tilt = lerpf(1.35, 1.0, wide)
			show = smoothstep(P_BORN, P_BORN + 0.40, u) * (1.0 - smoothstep(P_DONE - 1.0, P_DONE - 0.15, u))
			heat = 0.55 + 0.5 * exp(-absf(u - P_BORN - 0.6) * 2.5)
			rate = 5.2
			pose = {"lift": lerpf(1.10, 0.45, wide), "fold": 1.0 - wide, "beat": 0.7 * wide, "bend": 0.35, "nod": -0.25, "open": 0.5 * wide, "tuck": 0.5, "sway": -0.5}
		m["ph"] += dt * rate
		pose["ph"] = m["ph"]
		chim.visible = u < P_HIT or u > P_BORN
		chim.fade(show, heat)
		chim.pose(pose)
		var fresh: bool = m["new"] or (u >= P_BORN and not m["born"])
		chim.transform = Transform3D((s._face(look) * Basis(Vector3.RIGHT, tilt)).scaled(Vector3.ONE * BIG), pos)
		chim.drag(minf(dt, 0.05), side * sin(u * 1.7) * 2.4 - f * 1.4, fresh, smoothstep(P_BURST - 0.25, P_BURST + 0.6, u) if u < P_DIVE else (0.0 if u < P_HIT else -0.8), spot.y + 0.6)
		m["new"] = false
		# tàn lửa rơi từ rìa cánh và đuôi, kéo thành vệt khi bay nhanh
		if chim.visible and show > 0.3:
			m["out"] += dt * (95.0 if u < P_DIVE else 170.0)
			while m["out"] > 1.0:
				m["out"] -= 1.0
				var tip: Vector3 = chim.transform * (chim.hands[randi() % 2] as Vector3)
				var q := pos.lerp(tip, randf_range(0.25, 1.0)) + s._ball(1.2) if randf() < 0.55 else chim.pts[randi() % PhuongHoang.N] + s._ball(1.0)
				if randf() < (0.22 if u < P_DIVE else 0.55):
					s.bit(0, q, Vector3(0, 0.8, 0) - f * 1.0 + s._ball(0.8), randf_range(0.35, 0.7), 0.9, 0.25, Color(1, 1, 1, 0.55), 0.5)
				else:
					s.bit(4, q, s._ball(1.6) + Vector3(0, -0.6, 0), randf_range(0.8, 1.7), randf_range(0.14, 0.30), 0.03, Color(1.0, 0.58, 0.18, 1.0), 0.8, 1.2)
		# ---- tiếng hót: sóng lửa tỏa vòng ----
		if u > P_BURST and not e.has("cry"):
			e["cry"] = true
			m["flash"] = 1.0
			arena.sound("phuong", pos, 0.80)
			arena.sound("no", pos, 0.8)
			arena._quake(at, 2.0)
			s._lamp(pos, Color(1.0, 0.50, 0.16), 6.0, 1.2, chim)
			for i in 40:
				var a := TAU * i / 40.0
				var o := side * sin(a) + Vector3.UP * cos(a)
				s.bit(0, pos + o * 3.0, o * randf_range(13.0, 22.0) + f * 3.0, randf_range(0.5, 0.9), 2.4, 0.5, Color(1, 1, 1, 0.8), 1.6)
			for d in s.dao.inside(by, at, 14.0, 20.0):
				if d is Player:
					(d as Player).slow(0.6)
		if u > P_BURST and u < P_BURST + 0.45 and u > e.get("wave", 0.0):
			e["wave"] = u + 0.13
			arena._ring(chim.transform * chim.maw - f * 9.0, f, 30.0, 0.8)   # sau lưng, để vòng lửa làm nền chứ không che mặt
		if u > P_LOCK and u < P_DIVE:
			# hút lửa về thân trước khi lao
			for i in 3:
				var o := s._ball(1.0).normalized() * randf_range(7.0, 12.0)
				s.bit(4 if i else 0, pos + o, -o * 2.6, 0.36, 0.55 if i else 1.4, 0.06, Color(1.0, 0.66, 0.24, 1.0), 0.0)
		# ---- giáng xuống ----
		if u >= P_HIT and not m["down"]:
			m["down"] = true
			m["flash"] = 1.0
			e.erase("danger")
			for o: Vector3 in [Vector3.ZERO, side * 2.6, -side * 2.6]:
				s._boom(spot + Vector3(0, 2.8, 0) + o, by, Vector3.UP, 0.0)   # đủ cao để không thêm vết sém riêng
			arena.sound("giang", spot)
			arena._quake(spot, 2.4)
			arena._ring(spot + Vector3(0, 0.35, 0), Vector3.UP, R * 3.4, 0.7)
			arena._ring(spot + Vector3(0, 1.2, 0), Vector3.UP, R * 2.0, 0.5)
			s._patch(spot, R, s._mats["sem"], 4.6)
			s._debris(spot, 4.0, 14)
			for i in 34:
				var a := TAU * i / 34.0
				s.bit(0, spot + Vector3(sin(a), 0.4, cos(a)) * 1.5, Vector3(sin(a), 0.25, cos(a)) * randf_range(9.0, 15.0), randf_range(0.5, 0.8), 2.2, 0.8, Color(1, 1, 1, 0.9), 1.8)
			s._crush(by, &"phuong_hoang", spot, R, 78.0)
			for d in s._others(by):
				if (d.global_position - spot).length() < R:
					s.ignite(d, by)
		if u >= P_BORN and not m["born"]:
			m["born"] = true
			arena.sound("phuong", spot, 1.0)
			arena.sound("lua", spot, 0.8)
			arena._ring(spot + Vector3(0, 0.5, 0), Vector3.UP, R * 2.4, 0.8)
			s._lamp(spot + Vector3(0, 4, 0), Color(1.0, 0.60, 0.22), 5.0, 1.4, chim)
			by.hp = minf(by.hp + 45.0, Player.MAX_HP)
			for i in 16:
				var from := spot + s._ball(3.0) + Vector3(0, 1.5, 0)
				s.bit(4, from, (by.aim() - from) / 0.9, 0.9, 0.34, 0.08, Color(1.0, 0.72, 0.28, 1.0), 0.0)
		if m["down"] and u < P_HIT + 2.6:
			# biển lửa còn cháy trên đất
			for i in 2:
				var a := randf() * TAU
				var g := s.ground(spot + Vector3(sin(a), 0, cos(a)) * sqrt(randf()) * R * 0.92)
				s.bit(0, g + Vector3(0, 0.3, 0), Vector3(0, randf_range(1.5, 3.2), 0) + s._ball(0.4), randf_range(0.45, 0.8), 1.3, 0.5, Color(1, 1, 1, 0.8), 0.5)
			m["tick"] += dt
			if m["tick"] > 0.5:
				m["tick"] -= 0.5
				for d in s._others(by):
					var to: Vector3 = d.global_position - spot
					if Vector2(to.x, to.z).length() < R and to.y < 2.5:
						s._strike(d, by, &"phuong_hoang", 5.0, Vector3.ZERO, false, true))


# ---------- Cửu U Thôn Thiên ----------

func _hole(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 8.0
	const STAY := 2.5
	var at := s._spot(by, dir, t, 21.0)
	var mid := at + Vector3(0, 4.0, 0)
	s._omen(by, at, R, STAY + 0.4, _m["may_tim"])
	arena.sound("ma", mid)
	var sp := SphereMesh.new()
	sp.radius = 1.0
	sp.height = 2.0
	sp.radial_segments = 36
	sp.rings = 18
	var ball := s._node(sp, _m["cau"], mid)
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	var disk := s._node(q, _m["dia"], mid)
	var halo := s._node(q, _m["dia"], mid)
	var land := s._patch(at, R * 1.05, _m["dat"], T + STAY + 0.4, 0.08)
	const N := 14
	var hands := s._many(_g["quy"], _m["quy"], at, N, R + 2.0)
	var put: Array[Vector3] = []
	for i in N:
		var a := i * 2.4
		var o := Vector3(sin(a), 0, cos(a)) * lerpf(2.2, R * 0.92, sqrt((i + 0.5) / N))
		o.y = arena.height(at.x + o.x, at.z + o.z) - at.y
		put.append(o)
	var m := {"tick": 0.0, "out": 0.0, "end": false}
	var s0 := s._add(by, [ball, disk, halo, hands], T + STAY + 0.4, func(e: Dictionary, dt: float) -> void:
		var u: float = e["t"]
		var now := u - T
		var k := smoothstep(0.25, T, u) * (1.0 - smoothstep(STAY - 0.12, STAY, now))
		if is_instance_valid(e["land"]):
			(e["land"] as MeshInstance3D).set_instance_shader_parameter("fade", smoothstep(0.2, T, u) * (1.0 - smoothstep(STAY, STAY + 0.4, now)))
		ball.scale = Vector3.ONE * maxf(k * 1.75 * (1.0 + 0.03 * sin(u * 23.0)), 0.01)
		var size := maxf(k * 6.4, 0.01)
		disk.transform = Transform3D((Basis(Vector3(1, 0, 0.35).normalized(), -PI / 2.0 + 0.30) * Basis(Vector3.BACK, u * 0.6)).scaled(Vector3.ONE * size), mid)
		var eye := arena.rig.cam.global_position if arena.rig.cam.is_inside_tree() else mid + Vector3.BACK
		halo.transform = Transform3D(s._face((mid - eye).normalized() if mid.distance_to(eye) > 0.1 else Vector3.FORWARD).scaled(Vector3.ONE * maxf(k * 4.3, 0.01)), mid)
		halo.set_instance_shader_parameter("fade", 0.8)
		for i in N:
			var up := smoothstep(T - 0.35 + i * 0.02, T + 0.1 + i * 0.02, u) * (1.0 - smoothstep(STAY - 0.3, STAY, now))
			var o := put[i]
			var lean := Basis(Vector3(o.z, 0, -o.x).normalized(), -0.35 + 0.16 * sin(u * 4.0 + i))
			var face := s._face(Vector3(-o.x, 0, -o.z).normalized())
			hands.multimesh.set_instance_transform(i, Transform3D((lean * face).scaled(Vector3.ONE * (1.9 + 0.6 * (i % 3))), o + Vector3(0, lerpf(-3.6, 1.5, up), 0)))
		hands.visible = u > T - 0.35 and now < STAY
		if now < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		m["out"] += dt * 95.0 * k
		while m["out"] > 1.0:
			m["out"] -= 1.0
			var a := randf() * TAU
			var r := randf_range(4.0, R + 1.0)
			var from := at + Vector3(sin(a) * r, randf_range(0.2, 3.0), cos(a) * r)
			var into := (mid - from) * 1.5 + Vector3(cos(a), 0, -sin(a)) * 5.0
			s.bit(4, from, into, 0.65, 0.22, 0.05, Color(0.62, 0.30, 1.0, 1.0), 0.0)
			if randf() < 0.35:
				s.bit(1, from, into * 0.8, 0.75, 1.3, 0.5, Color(0.10, 0.05, 0.15, 0.55), 0.0)
		m["tick"] -= dt
		var tick: bool = m["tick"] <= 0.0 and now < STAY - 0.2
		if tick:
			m["tick"] = 0.4
		var burst: bool = now >= STAY and not m["end"]
		for d in s._others(by):
			var to: Vector3 = at - d.global_position
			var flat := Vector3(to.x, 0, to.z)
			if flat.length() > R or absf(to.y) > 12.0:
				continue
			if burst:
				if s._strike(d, by, &"cuu_u", 50.0, -flat.normalized() + Vector3(0, 0.3, 0), true) and d is Player:
					(d as Player).toss(0.6)
			elif now < STAY:
				if d is Player:
					(d as Player).drag(flat.normalized() * minf(flat.length() * 3.0, 6.0) + flat.normalized().cross(Vector3.UP) * 1.5)
				if tick and s._strike(d, by, &"cuu_u", 8.0, Vector3.ZERO, false, true) and d is Player:
					(d as Player).slow(0.6)
		if burst:
			m["end"] = true
			arena.sound("giang", mid, 0.8)
			arena._quake(at, 1.3)
			s._lamp(mid, Color(0.62, 0.30, 1.0), 6.0, 0.5)
			arena._ring(mid, Vector3.UP, 20.0, 0.5, true)
			arena._ring(mid, (eye - mid).normalized() if eye.distance_to(mid) > 0.1 else Vector3.BACK, 17.0, 0.45, true)
			s._dust(at, 5.0, 16)
			for i in 40:
				var v := s._ball(1.0).normalized()
				s.bit(4, mid, v * randf_range(8.0, 20.0), randf_range(0.5, 0.9), 0.35, 0.04, Color(0.68, 0.36, 1.0, 1.0), 2.5)
			for i in 10:
				s.bit(1, mid + s._ball(1.0), s._ball(6.0), 1.3, 1.5, 4.5, Color(0.12, 0.06, 0.18, 0.65), 2.5))
	s0["land"] = land
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Kim Thân Pháp Tướng ----------

func _avatar(by: Player, dir: Vector3, t: Node3D) -> void:
	const BIG := 5.0                 # cao gần 9 mét
	const LONG := 28.0
	const WIDE := 3.6
	var flat := _flat(dir)
	if t != null:
		flat = _flat(t.global_position - by.global_position)
	var at := by.global_position
	s._omen(by, at + flat * 6.0, 0.0, 1.5, s._mats["may"])
	if by == arena.me:
		by.rig.gaze(T + 1.2, 1.7)
	arena.sound("chuong", at, 0.75)
	for i in 4:
		var g := s.ground(at + flat * (5.0 + i * 6.0))
		var mark := s._patch(g, WIDE, s._mats["bao"], T, 0.07)
		mark.set_instance_shader_parameter("hue", Vector3(1.0, 0.72, 0.32) if by == arena.me else Vector3(1.0, 0.16, 0.10))
	var god := Hero.new()
	god.scale = Vector3.ONE * BIG
	god.rotation.y = atan2(flat.x, flat.z)
	god.position = s.ground(at + flat * 3.0 - flat.cross(Vector3.UP).normalized() * 3.4)
	s.add_child(god)
	god.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for c in god.cloth:
		c.material_override = _m["tuong"]
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	god.sword.material_override = s._steel()
	god.sword.material_overlay = s._mats["cu_kiem"]
	god.sword.scale *= Vector3(1.9, 1.75, 1.9)
	for a in god._arcs:
		a.material_override = _m["chem"]
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 11.0
	var halo := s._node(q, _m["hao"], god.position)
	s._lamp(at + Vector3(0, 5, 0) - flat, Color(1.0, 0.78, 0.40), 3.0, T + 0.8)
	var wave := s._node(arena._crescent(), _m["chem"], at)
	wave.visible = false
	var m := {"cut": false, "gone": 0.0, "mark": 0.0, "roar": false, "out": 0.0}
	var from := at + Vector3(0, 1.2, 0)
	var s0 := s._add(by, [god, halo, wave], T + 1.6, func(e: Dictionary, dt: float) -> void:
		var u: float = e["t"]
		var k := smoothstep(0.05, 0.55, u) * (1.0 - smoothstep(T + 0.75, T + 1.45, u))
		for c in god.cloth:
			c.set_instance_shader_parameter("fade", k)
		god.sword.transparency = 1.0 - k
		god.sword.set_instance_shader_parameter("fade", k)
		god.drive(Vector3.ZERO, true, dt)
		god.position.y = arena.height(god.position.x, god.position.z) - 1.2 * (1.0 - k)
		halo.transform = Transform3D(s._face(flat).rotated(Vector3.UP, 0.0), god.position + Vector3(0, 1.45 * BIG, 0) - flat * 1.6)
		halo.set_instance_shader_parameter("fade", k)
		m["out"] += dt * 50.0
		while m["out"] > 1.0 and k > 0.3:
			m["out"] -= 1.0
			s.bit(4, god.position + Vector3(randf_range(-3, 3), randf_range(0.0, 9.0), randf_range(-3, 3)), Vector3(0, randf_range(1.0, 3.0), 0), 1.1, 0.24, 0.04, Color(1.0, 0.80, 0.42, 0.9), 0.2)
		if u > T - 0.24 and not m["roar"]:
			m["roar"] = true
			god.slash(2, false)
		if u < T:
			s._danger(e, at + flat * 9.0, Vector3.UP, 0.0, 8.0)
			return
		if not m["cut"]:
			m["cut"] = true
			arena.sound("giang", at, 1.25)
			arena.sound("sword", at, 0.5)
			arena._quake(at, 1.4)
			by.hero.hitstop(0.12)
		var before: float = m["gone"]
		m["gone"] = minf(before + 40.0 * dt, LONG)
		var now: float = m["gone"]
		var pos := from + flat * now
		pos.y = maxf(arena.height(pos.x, pos.z), at.y) + 3.6
		wave.visible = now < LONG
		wave.transform = Transform3D((s._face(flat) * Basis(Vector3.BACK, PI / 2.0 + 0.12)).scaled(Vector3.ONE * 5.2), pos)
		wave.set_instance_shader_parameter("fade", 1.0 - smoothstep(LONG * 0.75, LONG, now))
		if now - m["mark"] > 3.2:
			m["mark"] = now
			var g := s.ground(pos)
			s._patch(g, 3.4, s._mats["nut"], 5.0)
			s._dust(g, 2.6, 9)
			s._debris(g, 2.0, 7)
		s._danger(e, pos, flat, 40.0, WIDE)
		for d in s._others(by):
			if e["hit"].has(d):
				continue
			var to: Vector3 = d.global_position - at
			var along := to.dot(flat)
			if along > before - 1.0 and along <= now + 1.0 and absf(to.dot(flat.cross(Vector3.UP))) < WIDE and absf(d.global_position.y - (pos.y - 3.6)) < 8.0:
				e["hit"].append(d)
				if s._strike(d, by, &"kim_than", 95.0, flat, true) and d is Player:
					(d as Player).press_down(0.9))
	s._danger(s0, at + flat * 9.0, Vector3.UP, 0.0, 8.0)


# ---------- Trấn Yêu Bảo Tháp ----------

## Khối tám cạnh từ các vành [bán kính, cao].
func _oct(st: SurfaceTool, rows: Array, c: Color) -> void:
	st.set_color(c)
	st.set_smooth_group(-1)
	for r in rows.size() - 1:
		for i in 8:
			var q: Array[Vector3] = []
			for k: Array in [[r, i], [r + 1, i], [r + 1, i + 1], [r, i + 1]]:
				var a: float = TAU * (k[1] + 0.5) / 8.0
				q.append(Vector3(sin(a) * rows[k[0]][0], rows[k[0]][1], cos(a) * rows[k[0]][0]))
			for j: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(q[j])


func _tower_mesh() -> void:
	var wall := SurfaceTool.new()
	var roof := SurfaceTool.new()
	var gold := SurfaceTool.new()
	var lit := SurfaceTool.new()
	for st: SurfaceTool in [wall, roof, gold, lit]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_oct(wall, [[3.5, 0.0], [3.5, 0.35], [3.2, 0.35], [3.2, 0.6]], Color.WHITE)
	var y := 0.6
	for f in 9:
		var r := 2.55 * (1.0 - 0.078 * f)
		var h := 1.02 * (1.0 - 0.045 * f)
		_oct(wall, [[r, y], [r, y + h]], Color.WHITE)
		_oct(gold, [[r * 1.03, y], [r * 1.05, y + 0.05], [r * 1.03, y + 0.10]], Color.WHITE)
		for i in 8:
			# cửa sổ sáng đèn trên từng mặt, cột vàng ở từng góc
			var a := TAU * i / 8.0
			var n := Vector3(sin(a), 0, cos(a))
			var x := Vector3(cos(a), 0, -sin(a))
			var c := n * (r * cos(PI / 8.0) + 0.015) + Vector3(0, y + h * 0.48, 0)
			var w := r * 0.19
			var v := h * 0.30
			for j: Array in [[-1, -1], [-1, 1], [1, 1], [-1, -1], [1, 1], [1, -1]]:
				lit.add_vertex(c + x * w * j[0] + Vector3(0, v * j[1], 0))
			var p := Vector3(sin(a + PI / 8.0), 0, cos(a + PI / 8.0)) * r
			for e in 4:
				var b0 := TAU * e / 4.0
				var b1 := TAU * (e + 1) / 4.0
				var o0 := p + Vector3(sin(b0), 0, cos(b0)) * 0.075
				var o1 := p + Vector3(sin(b1), 0, cos(b1)) * 0.075
				for z: Array in [[o0, 0.0], [o0, h], [o1, h], [o0, 0.0], [o1, h], [o1, 0.0]]:
					gold.add_vertex(z[0] + Vector3(0, y + z[1], 0))
		y += h
		var next := 2.55 * (1.0 - 0.078 * (f + 1))
		_oct(roof, [[r * 0.98, y - 0.10], [r * 1.52, y + 0.02], [r * 1.54, y + 0.09], [r * 1.24, y + 0.16], [next * 1.02, y + 0.36]], Color.WHITE)
		_oct(gold, [[r * 1.525, y + 0.0], [r * 1.565, y + 0.05], [r * 1.53, y + 0.11]], Color.WHITE)
		y += 0.30
	_oct(roof, [[0.95, y], [0.5, y + 0.45], [0.16, y + 0.9]], Color.WHITE)
	_oct(gold, [[0.16, y + 0.85], [0.34, y + 1.05], [0.30, y + 1.25], [0.10, y + 1.35], [0.22, y + 1.55], [0.08, y + 1.75], [0.14, y + 1.9], [0.01, y + 2.7]], Color.WHITE)
	var m := ArrayMesh.new()
	var g := StandardMaterial3D.new()
	g.albedo_color = Color(0.80, 0.56, 0.20)
	g.metallic = 0.55
	g.roughness = 0.36
	g.emission_enabled = true
	g.emission = Color(1.0, 0.62, 0.20)
	g.emission_energy_multiplier = 0.25
	var l := StandardMaterial3D.new()
	l.albedo_color = Color(0.9, 0.55, 0.2)
	l.emission_enabled = true
	l.emission = Color(1.0, 0.62, 0.24)
	l.emission_energy_multiplier = 1.6
	var red := s._solid("oak_wood_planks", 0.7, Color(1.0, 0.34, 0.24))
	red.roughness = 0.62
	for k: Array in [[wall, red], [roof, s._solid("grey_roof_tiles", 0.55, Color(0.62, 0.95, 0.86))], [gold, g], [lit, l]]:
		(k[0] as SurfaceTool).generate_normals()
		(k[0] as SurfaceTool).commit(m)
		m.surface_set_material(m.get_surface_count() - 1, k[1])
	_g["thap"] = m


func _tower(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 7.0
	const STAY := 2.9
	const BIG := 1.12
	var at := s._spot(by, dir, t, 22.0)
	s._omen(by, at, R, STAY, s._mats["may"])
	var tower := s._node(_g["thap"], null, at + Vector3(0, 30, 0), true)
	tower.material_overlay = _m["vang"]
	var q := QuadMesh.new()
	q.size = Vector2.ONE * R * 2.1
	var seal := s._node(q, _m["hao"], at + Vector3(0, 0.15, 0))
	seal.visible = false
	var m := {"down": false, "tick": 0, "out": 0.0}
	var s0 := s._add(by, [tower, seal], T + STAY, func(e: Dictionary, dt: float) -> void:
		var u: float = e["t"]
		var after := u - T
		# lúc đầu chỉ là tháp nhỏ xoay trên tay áo mây, lớn dần rồi giáng xuống
		var grow := smoothstep(0.15, 0.95, u)
		var y := lerpf(13.0, 9.0, grow)
		if u > T - 0.18:
			var k := clampf((u - T + 0.18) / 0.18, 0.0, 1.0)
			y = 9.0 * (1.0 - k * k)
		var out := smoothstep(STAY - 0.6, STAY, after)
		y += out * 14.0
		tower.transform = Transform3D(Basis(Vector3.UP, (1.0 - grow) * 7.0 + out * 4.0).scaled(Vector3.ONE * BIG * maxf(grow * (1.0 - out), 0.01)), at + Vector3(0, y + sin(maxf(after, 0.0) * 50.0) * 0.05 * exp(-maxf(after, 0.0) * 6.0), 0))
		if after < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		seal.visible = true
		seal.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0) * Basis(Vector3.BACK, u * 0.5), at + Vector3(0, 0.18, 0))
		seal.set_instance_shader_parameter("fade", smoothstep(0.0, 0.2, after) * (1.0 - out) * 1.2)
		m["out"] += dt * 40.0
		while m["out"] > 1.0 and out <= 0.0:
			m["out"] -= 1.0
			var a := randf() * TAU
			s.bit(4, s.ground(at + Vector3(sin(a), 0, cos(a)) * randf_range(3.5, R)) + Vector3(0, 0.2, 0), Vector3(0, randf_range(3.0, 7.0), 0), 0.9, 0.22, 0.04, Color(1.0, 0.76, 0.34, 1.0), 0.3)
		if not m["down"]:
			m["down"] = true
			arena.sound("giang", at, 0.9)
			arena.sound("chuong", at + Vector3.UP, 0.8)
			arena._quake(at, 1.5)
			s._lamp(at + Vector3(0, 3.0, 0), Color(1.0, 0.74, 0.38), 5.0, 0.8)
			arena._ring(at + Vector3(0, 0.35, 0), Vector3.UP, R * 3.1, 0.7)
			s._patch(at, R * 1.3, s._mats["nut"], 6.0)
			s._dust(at, R * 0.9, 26)
			s._debris(at, R * 0.7, 24)
			s._crush(by, &"bao_thap", at, R, 74.0)
		# phù văn trấn áp: ai còn trong vòng thì bị đánh thêm và chậm lại
		if m["tick"] < 3 and after > 0.7 + m["tick"] * 0.6:
			m["tick"] += 1
			arena.sound("chuong", at, 1.3)
			arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, R * 2.1, 0.5)
			for d in s._others(by):
				var to: Vector3 = d.global_position - at
				if Vector2(to.x, to.z).length() < R and to.y < 9.0:
					if s._strike(d, by, &"bao_thap", 12.0, Vector3.DOWN) and d is Player:
						(d as Player).slow(1.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)
