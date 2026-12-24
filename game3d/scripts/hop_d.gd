class_name HopD
extends HopGoc
## Hợp kỹ, tập bốn: lò sen lửa, sông luân hồi, ngục mắt trời, Phật tọa sen, tay áo tinh không.


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"dinh_lien": _furnace(by, dir, t)
		&"luc_hoang": _soul_river(by, dir, t)
		&"nhan_nguc": _eye_prison(by, dir, t)
		&"toa_lien": _lotus_god(by, dir, t)
		&"tay_sao": _star_sleeve(by, dir, t)


## Kéo mọi người trong vòng về tâm.
func _pull(by: Player, at: Vector3, r: float, high: float, force: float) -> void:
	for d in a.inside(by, at, r, high):
		if d is Player:
			var way: Vector3 = at - d.global_position
			(d as Player).drag(Vector3(way.x, 0, way.z).limit_length(1.0) * force)


# ---------- Đỉnh Luyện Hỏa Liên: Vạn Tượng Lô Đỉnh + Tam Sắc Hỏa Liên ----------

## Lò đan bằng cả tòa nhà úp xuống nhốt địch, sen lửa nở ngay trong lòng lò, thổi bay cả lò lên trời.
func _furnace(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"dinh_lien"
	const R := 9.2
	const BIG := 3.0
	const DROP := 1.30
	const HIT := 3.05
	const FIRE := [Color(1.0, 0.40, 0.12), Color(0.24, 0.78, 1.0), Color(1.0, 0.86, 0.42)]
	var c := stage(by, dir, t, {"life": 5.7, "back": 2.3, "tilt": 0.18, "cloud": u._m["may_do"], "lift": 60.0,
		"deep": Vector3(0.036, 0.016, 0.012), "mist": Vector3(0.21, 0.105, 0.070), "shine": Vector3(1.0, 0.56, 0.28), "cast": Vector3(0.62, 0.50, 0.46)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var pot := s._node(a.g["lo"], mat("lo_dan", "lo_dan"), at, true)
	var feet := s._node(a.g["chan_lo"], mat("lo_chan", "lo_dan", {"plain": 1.0}), at, true)
	var blooms: Array[MeshInstance3D] = []
	for i in 3:
		var b := s._node(a.g["sen"], mat("sen_%d" % i, "sen", {"mono": 0.85, "one": [Color(1.0, 0.34, 0.08), Color(0.16, 0.62, 1.0), Color(1.0, 0.82, 0.36)][i]}), at)
		b.extra_cull_margin = 24.0
		b.visible = false
		b.sorting_offset = -float(i)
		blooms.append(b)
	var core := flare("long_lo", 46.0, at + Vector3(0, 5, 0), Vector3(1.0, 0.50, 0.16), Vector3(1.0, 0.95, 0.80))
	core.visible = false
	core.sorting_offset = 40.0
	c["nodes"].append_array([pot, feet, core])
	c["nodes"].append_array(blooms)
	a.warn(by, at, R, DROP)
	var o0 := {"tick": DROP + 0.25, "in": []}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var fall := pow(clampf((now - DROP + 0.22) / 0.22, 0.0, 1.0), 2.2)
		var heat := smoothstep(DROP + 0.4, HIT, now)
		var up := maxf(now - HIT, 0.0)
		var size := BIG * smoothstep(0.10, 0.75, now) * (1.0 - smoothstep(0.9, 1.5, up))
		var y := lerpf(12.5 + 1.0 * sin(now * 3.0) + 5.0 * smoothstep(DROP - 0.45, DROP - 0.22, now), 0.0, fall) + 62.0 * up - 9.0 * up * up
		var shake := s._ball(0.30 * heat * heat) * float(now > DROP and now < HIT)
		pot.transform = Transform3D((Basis(side, -1.9 * up) * Basis(Vector3.UP, 0.5 * minf(now, DROP) + 5.0 * up)).scaled(Vector3.ONE * maxf(size, 0.01)), at + Vector3(0, y, 0) + shake - f * (9.0 * up + 7.0 * (1.0 - fall)))
		feet.transform = pot.transform
		var me_in: bool = (o0["in"] as Array).has(arena.me)
		for n: MeshInstance3D in [pot, feet]:
			n.set_instance_shader_parameter("see", 0.75 if me_in and now < HIT else 0.0)
			n.set_instance_shader_parameter("heat", heat)
		glow(c, at + Vector3(0, 4, 0), 28.0, (0.15 + 0.55 * heat) * float(now > DROP and now < HIT) * show + 1.25 * exp(-up * 1.2) * float(now > HIT), Color(1.0, 0.54, 0.22))
		flash(c, 0.35 * exp(-absf(now - DROP) * 9.0) + 0.8 * exp(-absf(now - HIT) * 7.0), Color(1.0, 0.82, 0.58))
		once(e, "hien", 0.15, func() -> void: arena.sound("chuong", at + Vector3(0, 20, 0), 0.4))
		if now < DROP:
			for i in 2:
				var x := randf() * TAU
				s.bit(0, at + Vector3(sin(x) * 10.0, y, cos(x) * 10.0) - f * 7.0, Vector3(0, -3.0, 0), 0.7, 2.6, 0.6, Color(1, 1, 1, 0.8), 0.6)
		once(e, "up", DROP, func() -> void:
			arena.sound("chuong", at, 0.35)
			a._slam(by, ID, at, R, 26.0 * k0, 2.4, Color(1.0, 0.62, 0.24))
			o0["in"] = a.inside(by, at, R, 9.0))
		# trong lò: lửa rỉ ra quanh miệng, người bên trong bị nung và bị hút vào giữa
		if now > DROP and now < HIT:
			_pull(by, at, R + 0.6, 10.0, 4.6)
			for i in 6:
				var x := randf() * TAU
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(0, at + o * R * 1.04 + Vector3(0, 0.4, 0), o * (2.0 + 5.0 * heat) + Vector3(0, 3.0 + 4.0 * heat, 0), 0.7, 2.0 + 1.2 * heat, 0.5, Color(1, 1, 1, 0.9), 0.8)
				s.bit(4, at + o * R * 1.05 + Vector3(0, 0.4, 0), o * randf_range(2.0, 7.0) + Vector3(0, randf_range(4.0, 15.0) * (0.4 + heat), 0), 1.0, 0.6, 0.04, FIRE[i % 3], 0.6)
			if now > o0["tick"] and now < HIT - 0.2:
				o0["tick"] += 0.38
				arena.sound("lua", at, 0.7)
				for d in a.inside(by, at, R, 9.0):
					if s._strike(d, by, ID, 7.0 * k0, Vector3.ZERO, false, true):
						s.ignite(d, by)
		once(e, "rung", HIT - 0.75, func() -> void:
			arena.sound("gio", at, 0.45)
			arena._quake(at, 1.4))
		# ba lớp sen nở tung
		core.visible = now > HIT - 0.12 and now < HIT + 0.9
		(core.material_override as ShaderMaterial).set_shader_parameter("age", clampf((now - HIT + 0.12) / 1.02, 0.0, 1.0))
		for i in 3:
			var k := clampf((now - HIT + 0.05 - i * 0.09) / 0.50, 0.0, 1.0)
			var b := 1.0 - pow(1.0 - k, 3.0)
			var n := blooms[i]
			n.visible = k > 0.0
			n.transform = Transform3D(Basis(Vector3.UP, i * 0.5 + now * (0.35 if i % 2 == 0 else -0.35)).scaled(Vector3.ONE * lerpf(1.0, [11.5, 8.6, 5.6][i], b)), at + Vector3(0, [0.2, 0.9, 1.7][i], 0))
			n.set_instance_shader_parameter("open", lerpf(0.0, [0.92, 0.66, 0.40][i], b) + 0.04 * sin(now * 3.0 + i))
			n.set_instance_shader_parameter("fade", 1.0 - smoothstep(HIT + 1.35, HIT + 2.2, now))
		if now > HIT and now < HIT + 1.7:
			for i in 4:
				var x := randf() * TAU
				s.bit(4, at + Vector3(sin(x), 0.1, cos(x)) * randf_range(1.0, 11.0), Vector3(0, randf_range(4.0, 14.0), 0) + s._ball(2.0), 1.4, 0.7, 0.04, FIRE[i % 3], 0.4)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "no", HIT, func() -> void:
			e.erase("danger")
			arena.sound("no", at, 0.35)
			arena.sound("chuong", at + Vector3(0, 14, 0), 0.8)
			arena._quake(at, 3.0)
			for i in 3:
				var x := TAU * i / 3.0
				s._boom(at + Vector3(sin(x) * 5.0, 2.0, cos(x) * 5.0), by, Vector3.UP, 0.0)
			for i in 60:
				s.bit(4, at + Vector3(0, 2, 0), s._ball(1.0).normalized() * randf_range(12.0, 34.0) + Vector3(0, 8, 0), 1.3, 1.0, 0.05, FIRE[i % 3], 1.3, 6.0)
			for d in a.inside(by, at, R, 12.0):
				if s._strike(d, by, ID, 52.0 * k0, Vector3.UP, true):
					s.ignite(d, by)
					if d is Player:
						(d as Player).toss(0.7))
		once(e, "end", HIT + 0.28, func() -> void: finish(c, ID, at, R * 0.8, 76.0, 20.0, 46.0, Color(1.0, 0.62, 0.28), s._mats["sem"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Lục Đạo Hoàng Tuyền: Hoàng Tuyền Nhất Kiếm + Luân Hồi Quyền ----------

## Một nét mực hóa sông Vong Xuyên vắt ngang trời, sáu cổng luân hồi mở dọc sông, kéo hồn địch qua từng cõi.
func _soul_river(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"luc_hoang"
	const R := 9.0
	const OPEN := 1.45
	const STEP := 0.27
	const HIT := 3.45
	const PALE := Color(0.72, 0.66, 1.0)
	var c := stage(by, dir, t, {"life": 5.8, "back": 2.4, "tilt": 0.21, "cloud": u._m["may_tim"], "lift": 70.0,
		"deep": Vector3(0.016, 0.014, 0.026), "mist": Vector3(0.110, 0.100, 0.150), "shine": Vector3(0.62, 0.56, 0.86), "cast": Vector3(0.52, 0.50, 0.60)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var qy := s.quyet
	var mid := at - f * 24.0 + Vector3(0, 20.0, 0)
	if not flares.has("coi"):
		var q := QuadMesh.new()
		q.size = Vector2.ONE * 16.0
		flares["coi"] = q
	var river := s._node(tile, mat("vong_xuyen", "vong_xuyen"), mid - f * 3.0)
	river.basis = s._face(f).scaled(Vector3(58.0, 20.0, 1.0))
	river.sorting_offset = -50.0
	var pour := s._node(a.g["cot"], mat("thac_mac", "cot", {"tint": Color(0.52, 0.40, 1.0), "speed": 3.4}), at)
	pour.extra_cull_margin = 60.0
	c["nodes"].append_array([river, pour])
	# sáu cổng nằm trên khúc uốn của sông
	var seats: Array[Vector3] = []
	var gates: Array[MeshInstance3D] = []
	for i in 6:
		var x := (i - 2.5) / 2.5
		seats.append(mid + side * x * 31.0 + Vector3(0, 7.5 * sin(x * 2.6) * 0.6 + 3.0 * (1.0 - x * x) - 1.0, 0))
		var d := s._node(flares["coi"], qy.m["dao"], seats[i])
		d.set_instance_shader_parameter("kind", float(i))
		d.set_instance_shader_parameter("fade", 0.0)
		d.sorting_offset = 5.0
		gates.append(d)
	c["nodes"].append_array(gates)
	const N := 16
	var souls := s._many(a.g["quy"], a.m["quy"], mid, N, 70.0)
	souls.sorting_offset = 12.0
	c["nodes"].append(souls)
	a.warn(by, at, R, OPEN)
	var o0 := {"n": 0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var gone := smoothstep(HIT + 0.7, HIT + 1.8, now)
		c["scr"].set_shader_parameter("ink", 0.30 * show * (1.0 - smoothstep(HIT, HIT + 0.5, now)))
		river.set_instance_shader_parameter("head", smoothstep(0.15, 0.95, now))
		river.set_instance_shader_parameter("fade", 1.0 - gone)
		river.set_instance_shader_parameter("rage", smoothstep(OPEN, HIT, now))
		glow(c, at + Vector3(0, 5, 0), 26.0, 0.30 * smoothstep(OPEN, HIT, now) * float(now < HIT) * show + 0.95 * exp(-maxf(now - HIT, 0.0) * 1.6) * float(now > HIT), Color(0.62, 0.50, 1.0))
		flash(c, 0.5 * exp(-absf(now - 0.5) * 12.0) + 0.85 * exp(-absf(now - HIT) * 8.0), Color(0.86, 0.82, 1.0))
		once(e, "net", 0.18, func() -> void:
			arena.sound("rut_kiem", by.aim(), 0.5)
			arena.sound("nuoc", mid, 0.4)
			by.hero.slash(2, false))
		for i in 6:
			var born := smoothstep(0.55 + 0.11 * i, 0.95 + 0.11 * i, now)
			var hit := OPEN + STEP * i
			var press := smoothstep(hit - 0.22, hit, now)
			var g := gates[i]
			g.visible = born > 0.0 and now < hit
			g.basis = s._face(f) * Basis(Vector3.BACK, 0.12 * sin(now * 1.6 + i)) * Basis.from_scale(Vector3.ONE * (0.4 + 0.6 * born) * (1.0 + 0.14 * press))
			g.set_instance_shader_parameter("fade", born)
			g.set_instance_shader_parameter("strain", press)
		while o0["n"] < 6 and now > OPEN + STEP * o0["n"]:
			var i: int = o0["n"]
			o0["n"] += 1
			qy._break_realm(seats[i], f, side, i, 2.3)
			_realm_bolt(seats[i], at, qy.REALM[i])
			for d in a.inside(by, at, R, 12.0):
				if s._strike(d, by, ID, 15.0 * k0, Vector3.UP, false, i % 2 == 1) and d is Player:
					(d as Player).slow(0.35)
		# hồn ma trôi theo sông rồi lao xuống
		for i in N:
			var run := fmod(now * 0.32 + i * 0.618, 1.0)
			var x := lerpf(-1.25, 1.25, run)
			var p := mid + side * x * 31.0 + Vector3(0, 4.5 * sin(x * 2.6) + 3.0 * (1.0 - x * x) + 3.4 * sin(i * 2.1), 0) + f * (3.0 + 2.0 * sin(i * 3.7))
			var way := side + Vector3(0, 0.25 * cos(x * 2.6), 0)
			var dive := smoothstep(HIT - 0.65 + 0.02 * i, HIT - 0.02, now)
			var goal := at + Vector3(sin(i * 2.4), 0.6, cos(i * 2.4)) * 3.0
			if dive > 0.0:
				way = (goal - p).normalized()
			var big := 2.7 * smoothstep(0.6, 1.2, now) * smoothstep(0.0, 0.12, run) * smoothstep(1.0, 0.88, run) * (1.0 - smoothstep(HIT - 0.03, HIT + 0.05, now))
			souls.multimesh.set_instance_transform(i, Transform3D(Basis.looking_at(way.normalized(), Vector3.UP).scaled(Vector3.ONE * maxf(big, 0.001)), p.lerp(goal, dive * dive) - mid))
		if now > T and now < HIT:
			_pull(by, at, R, 10.0, 3.8)
			for i in 3:
				var p := floor_at(at, 1.0, R)
				s.bit(1 if i == 0 else 4, p, Vector3(0, randf_range(3.0, 9.0), 0) + (at - p) * 0.3, 1.0, 1.0 if i else 2.4, 0.06 if i else 5.0, PALE if i else Color(0.05, 0.04, 0.08, 0.7), 0.4)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
		# cả dòng sông đổ xuống
		var spill := smoothstep(HIT - 0.16, HIT, now) * (1.0 - smoothstep(HIT + 0.45, HIT + 1.15, now))
		var top := mid + Vector3(0, 3, 0)
		pour.visible = spill > 0.0
		pour.transform = Transform3D(Basis(side * 6.0, top - at, side.cross(top - at).normalized() * 6.0), at)
		pour.set_instance_shader_parameter("fade", spill * 1.3)
		once(e, "end", HIT, func() -> void:
			e.erase("danger")
			arena.sound("nuoc_vo", at, 0.4)
			arena.sound("ma", at, 0.5)
			arena._quake(at, 2.8)
			for i in 44:
				var x := randf() * TAU
				var z := Vector3(sin(x), 0, cos(x))
				s.bit(1 if i % 2 else 4, at + z * 2.0 + Vector3(0, 0.6, 0), z * randf_range(8.0, 24.0) + Vector3(0, randf_range(0.5, 9.0), 0), 1.4, 2.2 if i % 2 else 0.9, 7.0 if i % 2 else 0.05, Color(0.10, 0.08, 0.17, 0.85) if i % 2 else PALE, 2.0)
			finish(c, ID, at, R * 0.8, 92.0, 20.0, 46.0, PALE, th.m["nut_xanh"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


## Tia sáng từ cõi vừa vỡ quật xuống chỗ địch.
func _realm_bolt(from: Vector3, at: Vector3, tint: Color) -> void:
	var ray := s._node(a.g["cot"], mat("coi_%s" % tint.to_html(), "cot", {"tint": tint, "speed": 3.0}), at)
	ray.extra_cull_margin = 50.0
	var way := from - at
	var x := way.cross(Vector3.UP).normalized()
	s._add(null, [ray], 0.42, func(q: Dictionary, _d: float) -> void:
		var k: float = 1.0 - q["t"] / 0.42
		ray.transform = Transform3D(Basis(x * 1.9 * k, way, x.cross(way).normalized() * 1.9 * k), at)
		ray.set_instance_shader_parameter("fade", 1.4 * k))
	arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 15.0, 0.45, tint.b > tint.r)


# ---------- Thiên Nhãn Trấn Ngục: Trấn Yêu Bảo Tháp + Thiên Nhãn Thẩm Phán ----------

## Tháp chín tầng nhốt địch, mắt trời mở trên đỉnh tháp, tia phán xét xuyên thủng cả chín tầng.
func _eye_prison(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"nhan_nguc"
	const R := 9.0
	const BIG := 1.32
	const DROP := 1.25
	const LOOK := 1.70
	const BEAM := 2.75
	const HIT := 3.20
	const GOLD := Color(1.0, 0.76, 0.34)
	var c := stage(by, dir, t, {"life": 5.7, "back": 2.7, "tilt": 0.27, "cloud": a.m["may_mau"], "lift": 70.0,
		"deep": Vector3(0.026, 0.020, 0.020), "mist": Vector3(0.165, 0.130, 0.095), "shine": Vector3(1.0, 0.76, 0.44), "cast": Vector3(0.58, 0.52, 0.48)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var tower := s._node(u._g["thap"], null, at, true)
	tower.material_overlay = u._m["vang"]
	if not _mats.has("den"):                    # cửa sổ sáng đèn dầu chứ không trắng bệch
		var lamp := StandardMaterial3D.new()
		lamp.albedo_color = Color(0.30, 0.12, 0.03)
		lamp.emission_enabled = true
		lamp.emission = Color(1.0, 0.42, 0.10)
		lamp.emission_energy_multiplier = 0.65
		_mats["den"] = lamp
	tower.set_surface_override_material(3, _mats["den"])
	var eye_at := at + Vector3(0, 21.5, 0) - f * 3.0
	var eye := s._node(tile, a.m["nhan"], eye_at)
	eye.sorting_offset = 10.0
	var halo := s._node(tile, mat("hao_nhan", "hao_quang", {"tint": Color(1.0, 0.72, 0.32)}), eye_at - f * 1.0)
	halo.sorting_offset = -20.0
	var beam := s._node(a.g["cot"], a.m["cot"], at)
	var core := s._node(a.g["cot"], a.m["cot_trang"], at)
	for n: MeshInstance3D in [beam, core]:
		n.extra_cull_margin = 40.0
		n.sorting_offset = 30.0
	c["nodes"].append_array([tower, eye, halo, beam, core])
	a.warn(by, at, R, DROP)
	var o0 := {"tick": DROP + 0.35, "floor": 0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var fall := pow(clampf((now - DROP + 0.2) / 0.2, 0.0, 1.0), 2.0)
		var out := smoothstep(HIT + 0.9, HIT + 1.9, now)
		var grow := smoothstep(0.10, 0.85, now)
		var shake := s._ball(0.16) * smoothstep(BEAM - 0.2, BEAM + 0.1, now) * float(now < HIT + 0.2)
		tower.transform = Transform3D(Basis(Vector3.UP, (1.0 - grow) * 6.0 + out * 3.0).scaled(Vector3.ONE * BIG * maxf(grow * (1.0 - out), 0.01)), at + Vector3(0, 20.0 * (1.0 - fall) + 22.0 * out * out, 0) + shake)
		var open := smoothstep(LOOK, LOOK + 0.55, now) * (1.0 - smoothstep(HIT + 0.7, HIT + 1.1, now))
		var blaze := smoothstep(BEAM - 0.08, BEAM + 0.10, now) * (1.0 - smoothstep(HIT + 0.35, HIT + 0.85, now))
		eye.transform = Transform3D(s._face((a._eye_at() - eye_at).normalized()).scaled(Vector3.ONE * (10.5 + 0.7 * blaze)), eye_at)
		eye.set_instance_shader_parameter("open", open * (0.95 + 0.05 * sin(now * 9.0)))
		eye.set_instance_shader_parameter("gaze", Vector2(0.0, lerpf(0.4, -1.0, smoothstep(LOOK + 0.45, BEAM - 0.25, now))))
		halo.transform = Transform3D(s._face((a._eye_at() - eye_at).normalized()) * Basis(Vector3.BACK, now * 0.3) * Basis.from_scale(Vector3.ONE * 16.5), eye_at - f * 1.0)
		halo.set_instance_shader_parameter("fade", open * (0.55 + 0.6 * blaze))
		var foot := at
		var way := eye_at - foot
		var x := way.cross(f).normalized()
		for k: Array in [[beam, 3.6, 1.5], [core, 1.6, 1.5]]:
			var n: MeshInstance3D = k[0]
			n.visible = blaze > 0.0
			var w: float = k[1] * (0.35 + 0.65 * blaze) * randf_range(0.94, 1.06)
			n.transform = Transform3D(Basis(x * w, way, x.cross(way).normalized() * w), foot)
			n.set_instance_shader_parameter("fade", blaze * k[2])
		glow(c, at + Vector3(0, 12, 0), 34.0, (0.30 * open + 0.6 * blaze) * show, Color(1.0, 0.72, 0.34))
		flash(c, 0.35 * exp(-absf(now - DROP) * 9.0) + 0.35 * exp(-absf(now - BEAM) * 9.0) + 0.8 * exp(-absf(now - HIT) * 8.0), Color(1.0, 0.88, 0.62))
		once(e, "sa", DROP, func() -> void:
			arena.sound("chuong", at, 0.45)
			arena._ring(at + Vector3(0, 0.35, 0), Vector3.UP, R * 3.0, 0.7)
			a._slam(by, ID, at, R, 28.0 * k0, 2.4, GOLD))
		once(e, "mo", LOOK, func() -> void:
			arena.sound("chuong", eye_at, 0.3)
			arena.sound("gam", eye_at, 0.4))
		if now > DROP and now < HIT:
			_pull(by, at, R, 9.0, 4.2)
			for i in 2:
				s.bit(4, floor_at(at, 5.5, R) + Vector3(0, 0.2, 0), Vector3(0, randf_range(5.0, 13.0), 0), 1.2, 0.5, 0.04, GOLD, 0.3)
			if now > o0["tick"] and now < BEAM:
				o0["tick"] += 0.45
				arena.sound("chuong", at, 1.2)
				arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, R * 2.1, 0.5)
				for d in a.inside(by, at, R, 9.0):
					if s._strike(d, by, ID, 8.0 * k0, Vector3.DOWN, false, true) and d is Player:
						(d as Player).slow(0.5)
		# tia xuyên từng tầng một, từ nóc xuống nền
		while o0["floor"] < 9 and now > BEAM + 0.04 * o0["floor"]:
			var i: int = o0["floor"]
			o0["floor"] += 1
			var p := at + Vector3(0, lerpf(14.5, 1.5, i / 8.0), 0)
			var w := lerpf(2.4, 5.2, i / 8.0)
			arena.sound("no", p, 1.4 - 0.08 * i)
			arena._ring(p, Vector3.UP, w * 4.4, 0.5)
			for j in 14:
				var z := TAU * j / 14.0 + i
				var o := side * sin(z) + f * cos(z)
				s.bit(4, p + o * w, o * randf_range(10.0, 22.0) + Vector3(0, randf_range(-1.0, 4.0), 0), 0.9, 0.9, 0.05, GOLD, 1.6, 6.0)
				if j % 4 == 0:
					s.bit(1, p + o * w, o * 7.0, 0.9, 1.4, 4.0, Color(0.70, 0.58, 0.42, 0.7), 1.8)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "xuyen", BEAM + 0.30, func() -> void:
			for d in a.inside(by, at, R, 10.0):
				if s._strike(d, by, ID, 48.0 * k0, Vector3.DOWN, true) and d is Player:
					(d as Player).press_down(0.6))
		once(e, "end", HIT, func() -> void:
			e.erase("danger")
			finish(c, ID, at, R * 0.8, 78.0, 20.0, 46.0, GOLD, th.m["nut_vang"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Kim Thân Tọa Liên: Kim Thân Pháp Tướng + Liên Đài Phổ Độ ----------

## Kim thân ngồi trên đài sen khổng lồ, che chở và hồi máu cho người gọi, rồi giáng đúng một chưởng.
func _lotus_god(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"toa_lien"
	const R := 9.5
	const BIG := 20.0
	const HIT := 3.10
	const STAY := 6.0
	const GOLD := Color(1.0, 0.80, 0.40)
	var c := stage(by, dir, t, {"life": 6.4, "back": 2.4, "tilt": 0.22, "cloud": a.m["may_mau"], "lift": 70.0,
		"deep": Vector3(0.034, 0.024, 0.018), "mist": Vector3(0.215, 0.160, 0.100), "shine": Vector3(1.0, 0.80, 0.48), "cast": Vector3(0.68, 0.60, 0.52)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var me_at := s.ground(by.global_position)
	var home := s.ground(at - f * 32.0)
	home.y = minf(home.y, 4.0)
	var god := PhapThan.make(PhapThan.PHAT, s._noise, s._cells)
	s.add_child(god)
	god.scale = Vector3.ONE * BIG
	god.rotation.y = atan2(f.x, f.z)
	god.play("Niem", 0.5, 0.0)
	god.show_up(0.0)
	god.gild(0.9)
	var gold := mat("sen_kim", "sen", {"mono": 0.92, "one": Color(1.0, 0.70, 0.26)})
	var pink := mat("sen_hong", "sen", {"mono": 0.80, "one": Color(1.0, 0.50, 0.42)})
	var seat: Array[MeshInstance3D] = []
	for i in 2:
		var n := s._node(a.g["sen"], [pink, gold][i], home)
		n.extra_cull_margin = 30.0
		n.sorting_offset = 6.0 + i
		seat.append(n)
	var halo := s._node(tile, mat("hao_phat", "hao_quang", {"tint": Color(1.0, 0.74, 0.32)}), home)
	halo.sorting_offset = -30.0
	if not _mats.has("tay_phat_sen"):
		mat("tay_phat_sen", "tuong", {"mark": 1, "vein": 0.0, "grain": 0.03, "gloss_skin": 0.12, "skin_a": Vector3(0.50, 0.285, 0.055), "skin_b": Vector3(0.80, 0.52, 0.130), "cloth_a": Vector3(0.10, 0.012, 0.010), "cloth_b": Vector3(0.52, 0.11, 0.045), "hair_a": Vector3(0.10, 0.035, 0.015), "hair_b": Vector3(0.46, 0.18, 0.07), "rim_c": Vector3(1.0, 0.74, 0.34), "fire": Vector3(1.0, 0.62, 0.20)})
	var skin: ShaderMaterial = _mats["tay_phat_sen"]
	skin.set_shader_parameter("moon", Vector3(0, 0.70, 0) + f * 0.50)
	var hand := s._node(load("res://assets/skill/ban_tay_phat.res"), skin, at)
	hand.extra_cull_margin = 40.0
	hand.visible = false
	# đài sen nhỏ dưới chân người gọi
	var mine := s._node(a.g["sen"], gold, me_at)
	mine.extra_cull_margin = 6.0
	mine.set_instance_shader_parameter("hole", 0.75)
	c["nodes"].append_array([god, halo, hand, mine])
	c["nodes"].append_array(seat)
	a.warn(by, at, R, HIT)
	var o0 := {"tick": 1.2}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var rise := smoothstep(0.10, 1.10, now)
		var gone := smoothstep(HIT + 1.7, HIT + 2.8, now)
		var bob := 0.5 * sin(now * 1.3)
		god.position = home + Vector3(0, lerpf(-13.0, 2.6, rise) + bob + 8.0 * gone, 0)
		god.show_up(smoothstep(0.15, 0.75, now) * (1.0 - gone), 0.6 * exp(-absf(now - HIT) * 3.0))
		halo.transform = Transform3D(s._face(f) * Basis(Vector3.BACK, now * 0.22) * Basis.from_scale(Vector3.ONE * BIG * 1.25), god.position + Vector3(0, BIG * 1.45, 0) - f * BIG * 0.4)
		halo.set_instance_shader_parameter("fade", rise * (1.0 - gone) * (0.8 + 0.5 * exp(-absf(now - HIT) * 3.0)))
		for i in 2:
			seat[i].transform = Transform3D(Basis(Vector3.UP, 0.3 * i + now * (0.10 if i else -0.10)).scaled(Vector3.ONE * maxf([20.0, 14.5][i] * rise, 0.01)), home + Vector3(0, [-0.6, 0.8][i] + bob + 8.0 * gone, 0))
			seat[i].set_instance_shader_parameter("open", lerpf(0.0, [0.94, 0.70][i], smoothstep(0.30, 1.35, now)) + 0.02 * sin(now * 2.0 + i))
			seat[i].set_instance_shader_parameter("fade", rise * (1.0 - gone))
		glow(c, home + Vector3(0, 14, 0) if now < HIT else at + Vector3(0, 3, 0), 38.0, 0.40 * rise * show * float(now < HIT) + 1.0 * exp(-maxf(now - HIT, 0.0) * 1.5) * float(now > HIT), Color(1.0, 0.76, 0.38))
		flash(c, 0.85 * exp(-absf(now - HIT) * 8.0), Color(1.0, 0.90, 0.66))
		once(e, "tung", 0.2, func() -> void:
			arena.sound("chuong", home, 0.35)
			arena.sound("ngoc", me_at, 0.6))
		# mưa cánh sen vàng
		if randf() < dt * 50.0 * show:
			s.bit(3, at + s._ball(20.0) * Vector3(1, 0, 1) + Vector3(0, 18, 0), Vector3(randf_range(-1.0, 1.0), -4.0, randf_range(-1.0, 1.0)), 3.2, 0.7, 0.4, Color(1.0, 0.78, 0.44, 1.0), 0.2)
		# che chở người gọi: khiên, hồi máu, gỡ khống chế
		var safe := smoothstep(0.2, 0.7, now) * (1.0 - smoothstep(STAY - 0.5, STAY, now))
		var own := s.ground(by.global_position)
		mine.transform = Transform3D(Basis(Vector3.UP, now * 0.4).scaled(Vector3.ONE * maxf(1.15 * safe, 0.01)), own - Vector3(0, 0.1, 0))
		mine.set_instance_shader_parameter("open", smoothstep(0.35, 1.0, now))
		mine.set_instance_shader_parameter("fade", safe)
		mine.visible = not by.dead
		once(e, "khien", 0.5, func() -> void:
			if not by.dead:
				by.guard(80.0, STAY - 0.5))
		if not by.dead and now > 0.5 and now < STAY:
			by.hp = minf(by.hp + 14.0 * dt, Player.MAX_HP)
			by.cleanse()
			if randf() < 0.5:
				s.bit(4, own + s._ball(1.4) * Vector3(1, 0, 1) + Vector3(0, 0.2, 0), Vector3(0, randf_range(1.5, 3.0), 0), 1.1, 0.24, 0.03, Color(1.0, 0.84, 0.48, 1.0), 0.2)
		# một chưởng: tay vàng từ sau lưng kim thân vươn qua đầu rồi úp xuống
		var come := smoothstep(1.55, 2.45, now)
		var shut := pow(clampf((now - HIT + 0.32) / 0.32, 0.0, 1.0), 2.4)
		hand.visible = come > 0.0 and now < HIT + 1.7
		var b := s._face(-f) * Basis(Vector3.RIGHT, lerpf(-0.10, PI * 0.38, shut))
		var p := (at - f * 12.0 + side * 17.0 + Vector3(0, lerpf(46.0, 20.0, come), 0)).lerp(at - f * 3.5 + Vector3(0, 23.0, 0), shut)
		p.y = lerpf(p.y, at.y + 5.5, smoothstep(HIT - 0.12, HIT, now)) + 16.0 * smoothstep(HIT + 0.8, HIT + 1.7, now)
		hand.transform = Transform3D(b.scaled(Vector3.ONE * 12.5), p)
		hand.set_instance_shader_parameter("fade", come * (1.0 - smoothstep(HIT + 0.8, HIT + 1.6, now)))
		hand.set_instance_shader_parameter("power", smoothstep(2.0, HIT, now))
		once(e, "gio_tay", 1.6, func() -> void: arena.sound("chuong", hand.position, 0.5))
		if now > o0["tick"] and now < HIT - 0.3:
			o0["tick"] += 0.45
			arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, R * 2.1, 0.5)
			for d in a.inside(by, at, R, 10.0):
				if s._strike(d, by, ID, 8.0 * k0, Vector3.DOWN, false, true) and d is Player:
					(d as Player).slow(0.5)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "chuong", HIT, func() -> void:
			e.erase("danger")
			arena.sound("palm", at, 0.35)
			arena._quake(at, 3.2)
			for i in 40:
				var x := randf() * TAU
				var z := Vector3(sin(x), 0, cos(x))
				s.bit(1 if i % 2 else 4, at + z * 3.0 + Vector3(0, 0.6, 0), z * randf_range(9.0, 26.0) + Vector3(0, randf_range(0.5, 8.0), 0), 1.5, 2.2 if i % 2 else 1.0, 7.0 if i % 2 else 0.05, Color(0.80, 0.68, 0.48, 0.8) if i % 2 else GOLD, 2.0)
			for d in a.inside(by, at, R, 12.0):
				if s._strike(d, by, ID, 72.0 * k0, Vector3.DOWN, true) and d is Player:
					(d as Player).press_down(0.9))
		once(e, "end", HIT + 0.22, func() -> void: finish(c, ID, at, R * 0.8, 74.0, 20.0, 46.0, GOLD, th.m["nut_vang"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Tụ Lý Tinh Không: Tụ Lý Càn Khôn + Vạn Tinh Triều Bái ----------

## Tay áo hút địch vào vũ trụ bên trong, vạn sao từ bốn phía hội tụ thành một tinh hạch rồi bắn xuống.
func _star_sleeve(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"tay_sao"
	const R := 9.5
	const OPEN := 0.85
	const SNAP := 2.05
	const HIT := 3.60
	const BLUE := Color(0.56, 0.76, 1.0)
	var c := stage(by, dir, t, {"life": 5.9, "back": 2.4, "tilt": 0.22, "clear": true, "lift": -500.0,
		"deep": Vector3(0.012, 0.014, 0.034), "mist": Vector3(0.080, 0.090, 0.170), "shine": Vector3(0.50, 0.60, 0.95), "cast": Vector3(0.54, 0.58, 0.78)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var flat: Vector3 = -f
	var k0: float = c["k"]
	by.hero.full("Gio_Kiem", 1.0)
	var scr: ShaderMaterial = c["scr"]
	# tay áo thò ra từ mây, miệng chúi xuống địch
	var turn := Basis.looking_at(flat.rotated(Vector3.UP, -0.98), Vector3.UP) * Basis(Vector3.RIGHT, 0.46)
	var mouth := at + Vector3(0, 13.5, 0) + flat * 3.0
	var from := mouth - turn * Vector3(0, -7.0, 34.0)
	var axis_in := turn * Vector3(0, 0.12, 1.0).normalized()
	var cloth := s._node(th.g["ao"], th.m["ao"], from)
	cloth.extra_cull_margin = 10.0
	cloth.sorting_offset = -40.0
	var root := from + axis_in * 5.0
	var bank := th._swarm_node(th.g["cum"], th.m["cum"], root, 40.0)
	bank.sorting_offset = -20.0
	var hut: ShaderMaterial = th.m["hut"].duplicate()
	var flow := th._swarm_node(th.g["hut"], hut, at, 40.0)
	hut.set_shader_parameter("base", at)
	hut.set_shader_parameter("mouth", mouth + turn * Vector3(0, 1.5, -3.0))
	hut.set_shader_parameter("wide", R)
	scr.set_shader_parameter("pull_at", Vector4(mouth.x, mouth.y, mouth.z, 15.0))
	var sea := s._node(tile, mat("bien_sao", "bien_sao"), at - f * 70.0 + Vector3(0, 46.0, 0))
	sea.basis = s._face(f).scaled(Vector3(135.0, 67.0, 1.0))
	sea.sorting_offset = -100.0
	var hub := at + Vector3(0, 20.0, 0) - f * 5.0
	var heart := s._node(ball, a.m["sao"], hub)
	heart.sorting_offset = 20.0
	var shine := flare("tinh_hach", 40.0, hub, Vector3(0.36, 0.62, 1.0), Vector3(0.96, 0.99, 1.0), 0.0)
	shine.sorting_offset = 24.0
	var pop := flare("nuot_sao", 70.0, mouth, Vector3(0.40, 0.60, 1.0), Vector3(0.95, 0.98, 1.0))
	pop.visible = false
	pop.sorting_offset = 40.0
	var ray := s._node(a.g["cot"], mat("cot_sao", "cot", {"tint": BLUE, "speed": 3.0}), at)
	var pith := s._node(a.g["cot"], a.m["cot_trang"], at)
	c["nodes"].append_array([cloth, bank, flow, sea, heart, shine, pop, ray, pith])
	# vạn sao kéo đuôi đổ về một điểm
	const N := 72
	var tail: ShaderMaterial = s._mats["duoi"].duplicate()
	tail.set_shader_parameter("tint", BLUE)
	var rain := s._many(s._meshes["duoi"], tail, hub, N, 90.0)
	rain.sorting_offset = 10.0
	c["nodes"].append(rain)
	var sky: Array[Dictionary] = []
	for i in N:
		var x := i * 2.399
		var z := 1.0 - 1.15 * (i + 0.5) / N                    # nửa vòm trời phía trên
		var o := (side * sin(x) * sqrt(1.0 - z * z) + f * (cos(x) * sqrt(1.0 - z * z) * 0.45 - 0.35) + Vector3.UP * maxf(z, -0.1)).normalized()
		sky.append({"o": o, "r": randf_range(34.0, 62.0), "t": randf_range(0.0, 0.75), "w": randf_range(0.5, 1.2)})
	a.warn(by, at, R, SNAP)
	var o0 := {"tick": OPEN + 0.25, "run": 0.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now, 0.10)
		var inner := smoothstep(SNAP - 0.10, SNAP + 0.15, now)             # đã ở trong tay áo
		var gone := smoothstep(HIT + 1.1, HIT + 2.0, now)
		scr.set_shader_parameter("stars", show * lerpf(0.82, 0.96, inner))
		sea.set_instance_shader_parameter("fade", show * lerpf(0.25, 1.0, inner))
		sea.set_instance_shader_parameter("swirl", 1.6 * smoothstep(SNAP, HIT, now))
		# ---- hút ----
		var on := smoothstep(OPEN - 0.2, OPEN + 0.2, now) * (1.0 - smoothstep(SNAP - 0.05, SNAP + 0.12, now))
		var force := on * (1.0 + 0.8 * smoothstep(SNAP - 0.8, SNAP - 0.1, now))
		o0["run"] += dt * (0.35 + 1.4 * force)
		var open := lerpf(0.10, 1.0, smoothstep(0.40, OPEN + 0.1, now)) * (1.0 - smoothstep(SNAP - 0.16, SNAP + 0.04, now))
		var sink := 27.0 * (1.0 - smoothstep(0.08, OPEN, now)) + 36.0 * pow(smoothstep(SNAP + 0.06, SNAP + 0.5, now), 1.3)
		cloth.transform = Transform3D(turn * Basis(Vector3.BACK, sin(now * 1.3) * 0.05), from - axis_in * sink)
		cloth.set_instance_shader_parameter("sink", sink)
		cloth.set_instance_shader_parameter("open", open)
		cloth.set_instance_shader_parameter("pull", minf(force, 1.6))
		cloth.set_instance_shader_parameter("fade", 1.0 - smoothstep(SNAP + 0.25, SNAP + 0.48, now))
		cloth.visible = now > 0.10 and now < SNAP + 0.5
		bank.set_instance_shader_parameter("fade", show * (1.0 - smoothstep(SNAP, SNAP + 0.5, now)))
		hut.set_shader_parameter("run", o0["run"])
		hut.set_shader_parameter("pull", force)
		scr.set_shader_parameter("pull_k", minf(force * 0.55, 1.0))
		pop.visible = now > SNAP - 0.08 and now < SNAP + 0.75
		(pop.material_override as ShaderMaterial).set_shader_parameter("age", clampf((now - SNAP + 0.08) / 0.83, 0.0, 1.0))
		once(e, "hut", OPEN, func() -> void:
			arena.sound("gio", mouth, 0.5)
			arena.sound("ma", mouth, 0.6)
			arena._quake(at, 0.9))
		if now > OPEN and now < HIT:
			_pull(by, at, R, 14.0, 5.0 if now < SNAP else 2.6)
		if on > 0.3:
			for i in 3:
				var p := floor_at(at, 3.0, R * 1.1) + Vector3(0, 0.3, 0)
				s.bit(4 if i else 1, p, (mouth - p) / 0.8, 0.8, 0.4 if i else 0.8, 0.05 if i else 2.4, BLUE if i else Color(0.55, 0.60, 0.74, 0.55), 0.1)
		if now > o0["tick"] and now < HIT - 0.25:
			o0["tick"] += 0.42
			for d in a.inside(by, at, R, 14.0):
				s._strike(d, by, ID, 6.0 * k0, Vector3.UP, false, true)
		once(e, "that", SNAP, func() -> void:
			arena.sound("palm", mouth, 0.5)
			arena.sound("giang", at, 0.6)
			arena._quake(at, 2.0)
			a.warn(by, at, R, HIT - SNAP)
			for d in a.inside(by, at, R, 16.0):
				if s._strike(d, by, ID, 30.0 * k0, f, true) and d is Player:
					(d as Player).slow(1.0))
		# ---- vạn sao hội tụ ----
		var near := smoothstep(SNAP + 0.1, HIT - 0.1, now)
		for i in N:
			var q := sky[i]
			var k := clampf((now - SNAP - 0.05 - q["t"]) / 0.68, 0.0, 1.0)
			var far: float = lerpf(q["r"], 1.0, k * k)
			var w: Vector3 = (q["o"] as Vector3).rotated(f, 0.9 * (1.0 - k))        # đường bay hơi cong
			var big: float = q["w"] * smoothstep(0.0, 0.15, k) * (1.0 - smoothstep(0.93, 1.0, k))
			rain.multimesh.set_instance_transform(i, Transform3D(s._face(-w).scaled(Vector3(8.0, 8.0, 15.0) * maxf(big, 0.0001)), w * far))
		var size := 3.4 * near * (1.0 + 0.06 * sin(now * 31.0)) * (1.0 - smoothstep(HIT + 0.05, HIT + 0.35, now))
		heart.scale = Vector3.ONE * maxf(size, 0.001)
		shine.visible = near > 0.02 and now < HIT + 0.5
		(shine.material_override as ShaderMaterial).set_shader_parameter("age", lerpf(0.02, 0.32, near) + 0.6 * smoothstep(HIT, HIT + 0.5, now))
		once(e, "sao_bay", SNAP + 0.12, func() -> void:
			arena.sound("ngoc", hub, 0.4)
			arena.sound("kiem_tran", hub, 0.5))
		# ---- cột sáng ----
		var lit := smoothstep(HIT - 0.08, HIT + 0.02, now) * (1.0 - smoothstep(HIT + 0.55, HIT + 1.05, now))
		var way := hub - at
		var bx := side
		for x: Array in [[ray, 6.2], [pith, 3.1]]:
			var n: MeshInstance3D = x[0]
			n.visible = lit > 0.0
			var wd: float = x[1] * (0.3 + 0.7 * lit) * randf_range(0.95, 1.05)
			n.transform = Transform3D(Basis(bx * wd, way, bx.cross(way).normalized() * wd), at)
			n.set_instance_shader_parameter("fade", 1.4 * lit)
		glow(c, hub if now < HIT else at + Vector3(0, 4, 0), 34.0, 0.6 * near * float(now < HIT) * show + 1.2 * exp(-maxf(now - HIT, 0.0) * 1.4) * float(now > HIT), Color(0.50, 0.72, 1.0))
		flash(c, 0.14 * exp(-absf(now - SNAP) * 9.0) + 0.14 * exp(-absf(now - HIT) * 8.0), Color(0.70, 0.84, 1.0))
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "end", HIT, func() -> void:
			e.erase("danger")
			arena._quake(at, 3.0)
			for i in 50:
				var x := randf() * TAU
				var z := Vector3(sin(x), 0, cos(x))
				s.bit(4, at + z * 2.0 + Vector3(0, 0.5, 0), z * randf_range(8.0, 28.0) + Vector3(0, randf_range(1.0, 12.0), 0), 1.3, 1.0, 0.05, BLUE, 1.6, 7.0)
			finish(c, ID, at, R * 0.8, 118.0, 20.0, 46.0, BLUE, th.m["nut_xanh"]))
		if gone >= 1.0:
			sea.visible = false)
	s._danger(s0, at, Vector3.UP, 0.0, R)
