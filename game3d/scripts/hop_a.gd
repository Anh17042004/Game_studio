class_name HopA
extends HopGoc
## Hợp kỹ, tập một.

var sword: Mesh = load("res://assets/skill/than_kiem_kiem.res")


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"cu_than": _giant(by, dir, t)
		&"quy_khu": _return(by, dir, t)


# ---------- Cự Thần Trảm Thiên: Pháp Thiên Tượng Địa + Thiên Kiếm Giáng Thế ----------

## Pháp thân cao hơn bốn mươi mét đứng dậy giữa trời, với tay vào mây rút ra thanh kiếm dài bằng cả sân, bổ một nhát.
func _giant(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"cu_than"
	const BIG := 42.0
	const GRAB := 1.15                  # tay chạm chuôi kiếm trong mây
	const SWING := 2.62
	const HIT := 3.0
	const HALF := 5.5
	var c := stage(by, dir, t, {"life": 5.6, "back": 2.0, "tilt": 0.25, "cloud": a.m["may_gio"], "lift": 60.0,
		"deep": Vector3(0.030, 0.022, 0.018), "mist": Vector3(0.24, 0.17, 0.10), "shine": Vector3(1.0, 0.72, 0.36), "cast": Vector3(0.60, 0.52, 0.44)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var god := PhapThan.make(PhapThan.TIEN, s._noise, s._cells)
	s.add_child(god)
	god.scale = Vector3.ONE * BIG
	god.position = s.ground(at - f * 66.0)
	god.position.y = minf(god.position.y, 5.0) - 16.0
	god.rotation.y = atan2(f.x, f.z)
	god.play("Sword_Idle", 0.5, 0.0)
	god.show_up(0.0)
	god.gild(0.72)
	var halo := s._node(tile, th._mat("hao_quang", {"tint": Color(1.0, 0.76, 0.36)}), god.position + Vector3(0, 1.5 * BIG, 0) - f * BIG * 0.5)
	halo.basis = s._face(f).scaled(Vector3.ONE * BIG * 1.05)
	halo.sorting_offset = -30.0
	var steel := mat("than_kiem", "than_kiem")
	var blade := s._node(sword, steel, at)
	blade.extra_cull_margin = 80.0
	c["nodes"].append_array([god, halo, blade])
	var foot := s.ground(at - f * 17.0)
	const LANE := 30.0
	var o0 := {"out": 0.0, "len": 23.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var stay := smoothstep(0.10, 0.80, now) * (1.0 - smoothstep(c["life"] - 0.9, c["life"] - 0.1, now))
		var heat := smoothstep(GRAB, GRAB + 0.9, now) * 0.5 + exp(-absf(now - HIT) * 4.0)
		god.show_up(stay, heat)
		halo.rotate_object_local(Vector3.BACK, dt * 0.4)
		halo.set_instance_shader_parameter("fade", stay * (0.5 + 0.7 * heat))
		once(e, "up", 0.12, func() -> void:
			arena.sound("gam", god.position + Vector3(0, 10, 0), 0.5)
			arena.sound("chuong", at, 0.5)
			arena._quake(at, 1.0))
		once(e, "reach", GRAB - 0.55, func() -> void: god.play("Gio_Kiem", 0.9, 0.2))
		once(e, "grab", GRAB, func() -> void:
			arena.sound("rut_kiem", god.position + Vector3(0, 30, 0), 0.4)
			arena.sound("kiem_tran", at, 0.4)
			for i in 4:
				a.bolt(god.fist() + Vector3(0, 60, 0) + s._ball(24.0), god.fist() + Vector3(0, 8.0 * i, 0), 0.5, a.m["sao"], 0.5, 4))
		once(e, "cut", SWING - 0.42, func() -> void:
			god.play("Dan_Loi", 0.42, 0.10)
			god.ap.seek(1.10))
		once(e, "whoosh", SWING, func() -> void: arena.sound("sword", at, 0.35))
		# lưỡi kiếm: chỉ trời, rồi quật xuống cho mũi vượt qua chỗ địch
		var hand := god.fist()
		var k := pow(clampf((now - SWING) / (HIT - SWING), 0.0, 1.0), 2.2)
		var goal := (s.ground(at + f * 1.0) - hand).normalized()
		var start := (Vector3.UP + side * 0.20 - f * 0.18).normalized()
		var way := start.slerp(goal, k)
		var flat_ := side.lerp(f.cross(way).normalized(), 0.0)
		flat_ = (flat_ - way * flat_.dot(way)).normalized()
		# lúc giơ thì khoe bản kiếm, lúc bổ thì xoay lưỡi xuống
		var turn := lerpf(0.0, PI * 0.10, smoothstep(0.0, 0.8, k))
		flat_ = flat_.rotated(way, turn)
		var size: float = o0["len"]
		blade.transform = Transform3D(Basis(flat_, way, flat_.cross(way)).scaled(Vector3.ONE * size), hand + way * size * 0.55)
		blade.visible = now > GRAB - 0.05
		blade.set_instance_shader_parameter("show", lerpf(-1.3, 4.0, smoothstep(GRAB, GRAB + 0.75, now)))
		blade.set_instance_shader_parameter("hot", heat * 0.8)
		blade.set_instance_shader_parameter("fade", 1.0 - smoothstep(HIT + 0.9, HIT + 1.7, now))
		glow(c, at + Vector3(0, 4, 0), 30.0, 0.30 * smoothstep(GRAB, GRAB + 0.8, now) * show + 1.0 * exp(-maxf(now - HIT, 0.0) * 1.8) * float(now > HIT), Color(1.0, 0.58, 0.22))
		flash(c, 0.35 * exp(-absf(now - GRAB) * 7.0) + 0.8 * exp(-absf(now - HIT) * 9.0), Color(1.0, 0.80, 0.48))
		o0["out"] += dt * 55.0 * stay
		while o0["out"] > 1.0:
			o0["out"] -= 1.0
			if now > GRAB and now < HIT:
				var p := hand + way * randf_range(0.1, 3.9) * size
				s.bit(4, p + s._ball(1.5), s._ball(3.0) + Vector3(0, -4, 0), 1.2, 0.9, 0.05, Color(1.0, 0.78, 0.36, 1.0), 0.3)
			var g := s.ground(god.position + f * randf_range(16.0, 30.0) + side * randf_range(-34.0, 34.0))
			if randf() < 0.5:
				s.bit(1, g + Vector3(0, randf_range(1.0, 5.0), 0), side * randf_range(-2.5, 2.5) + Vector3(0, 0.5, 0), 2.8, 13.0, 24.0, Color(0.72, 0.58, 0.40, 0.55), 0.2)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, HALF + 1.5)
		once(e, "lane", HIT - 1.25, func() -> void:
			var w := th._lane(foot, f, LANE, HALF, th.m["khe_loi"])
			w.set_instance_shader_parameter("hue", Vector3(1.0, 0.72, 0.32) if by == arena.me else Vector3(1.0, 0.16, 0.10))
			s._add(null, [w], 1.25, func(x: Dictionary, _d: float) -> void: w.set_instance_shader_parameter("warn", clampf(x["t"] / 1.25, 0.01, 1.0))))
		once(e, "hit", HIT, func() -> void:
			e.erase("danger")
			arena._quake(at, 3.4)
			for i in 6:
				var p := s.ground(foot + f * (3.0 + i * 4.8))
				s._patch(p, 6.5, th.m["nut_vang"], 5.0)
				s._debris(p, 3.0, 7)
				for j in 7:
					var z := side * (1.0 if j % 2 == 0 else -1.0)
					s.bit(1, p + Vector3(0, 0.5, 0), z * randf_range(8.0, 18.0) + Vector3(0, randf_range(1.0, 6.0), 0), 1.8, 2.4, 8.0, Color(0.70, 0.62, 0.50, 0.85), 2.2)
			for d in th._in_lane(by, foot, f, LANE, HALF, 12.0):
				if s._strike(d, by, ID, 96.0 * k0, (d.global_position - at + Vector3(0, 0.6, 0)).normalized(), true) and d is Player:
					(d as Player).press_down(0.9)
			s._linger(by, ID, foot, HALF, 2.2, 5.0, f, LANE)
			s._wave(by, ID, foot, 13.0, 45.0 * k0, f, LANE))
		# vết chém nổ bung lần nữa
		once(e, "burst", HIT + 0.42, func() -> void: finish(c, ID, at, 7.0, 80.0, 16.0, 40.0, Color(1.0, 0.74, 0.34), null, 0.0))
		if now > HIT + 0.42 and now < HIT + 1.0 and not e.has("wall"):
			e["wall"] = true
			for i in 7:
				var p := s.ground(foot + f * (2.0 + i * 4.4))
				var col := s._node(a.g["cot"], a.m["cot"], p)
				s._add(null, [col], 0.9, func(x: Dictionary, _d: float) -> void:
					var z := clampf(x["t"] / 0.9 - i * 0.02, 0.0, 1.0)
					col.scale = Vector3(1.7 * (1.0 - z * 0.5), 15.0 * smoothstep(0.0, 0.2, z) + 0.1, 1.7 * (1.0 - z * 0.5))
					col.set_instance_shader_parameter("fade", 1.6 * (1.0 - z))))
	s._danger(s0, at, Vector3.UP, 0.0, HALF + 1.5)


# ---------- Vạn Kiếm Quy Khư: Vạn Kiếm Triều Tông + Cửu U Thôn Thiên ----------

## Hắc động mở trên trời nuốt sạch vạn kiếm, lặng một nhịp, rồi phun ra thành bão kiếm đen.
func _return(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"quy_khu"
	const R := 11.0
	const EAT := 2.35                  # nuốt xong
	const SPEW := 2.95                 # phun ra
	const DONE := SPEW + 2.15
	var c := stage(by, dir, t, {"life": DONE + 1.6, "back": 2.2, "tilt": 0.15, "cloud": u._m["may_tim"], "lift": 40.0,
		"deep": Vector3(0.012, 0.008, 0.026), "mist": Vector3(0.10, 0.06, 0.20), "shine": Vector3(0.55, 0.34, 1.0), "cast": Vector3(0.48, 0.44, 0.64)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var k0: float = c["k"]
	var mid := at + Vector3(0, 17.0, 0) - f * 5.0
	var core := s._node(ball, u._m["cau"], mid)
	var disk := s._node(tile, u._m["dia"], mid)
	var halo := s._node(tile, u._m["dia"], mid)
	var skin: ShaderMaterial = th._mat("kiem_quy")
	skin.set_shader_parameter("hole", mid - at)
	skin.set_shader_parameter("land_r", R)
	skin.set_shader_parameter("wake", DONE - SPEW)
	var mm := MultiMeshInstance3D.new()
	mm.multimesh = th.g["kiem"]
	mm.material_override = skin
	mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mm.custom_aabb = AABB(Vector3(-45, -5, -45), Vector3(90, 50, 90))
	mm.position = at
	s.add_child(mm)
	var streak: ShaderMaterial = th._mat("kiem_quy_vet")
	streak.set_shader_parameter("hole", mid - at)
	streak.set_shader_parameter("land_r", R)
	var tail: MultiMeshInstance3D = mm.duplicate()
	tail.multimesh = th.g["vet"]
	tail.material_override = streak
	s.add_child(tail)
	var hut: ShaderMaterial = th.m["hut"].duplicate()
	hut.set_shader_parameter("base", at)
	hut.set_shader_parameter("mouth", mid)
	hut.set_shader_parameter("wide", R + 3.0)
	var flow := th._swarm_node(th.g["hut"], hut, at, 40.0)
	var pop := s._node(tile, th.m["sap"], mid)
	pop.scale = Vector3.ONE * 22.0
	c["nodes"].append_array([core, disk, halo, mm, tail, flow, pop])
	a.warn(by, at, R, EAT)
	var o0 := {"tick": T, "rain": 0, "run": 0.0, "hum": 0.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		dusk(c, now, 0.94)
		var out := now - SPEW
		var gone := smoothstep(DONE + 0.7, DONE + 1.5, now)
		for y: ShaderMaterial in [skin, streak]:
			y.set_shader_parameter("suck", clampf((now - 0.25) / (EAT - 0.25), 0.0, 1.0))
			y.set_shader_parameter("storm", maxf(out, 0.0))
			y.set_shader_parameter("fade", 1.0 - gone)
		mm.visible = now < EAT or out > 0.0
		tail.visible = mm.visible
		# hắc động lớn dần theo số kiếm nuốt vào, co lại bằng nắm tay rồi bung
		var eat := smoothstep(0.1, EAT, now)
		var size := lerpf(1.6, 5.4, eat) * smoothstep(0.0, 0.4, now)
		size = lerpf(size, 0.5, smoothstep(EAT, EAT + 0.35, now))
		if out > 0.0:
			size = 4.2 * (1.0 - smoothstep(1.3, 2.0, out)) * (1.0 + 0.4 * exp(-out * 6.0))
		size = maxf(size, 0.01)
		core.scale = Vector3.ONE * size
		disk.transform = Transform3D((Basis(c["side"], 1.18) * s._face(f) * Basis(Vector3.BACK, now * (0.9 + 1.4 * eat))).scaled(Vector3.ONE * size * 3.7), mid)
		var eye := a._eye_at()
		halo.transform = Transform3D(s._face((mid - eye).normalized()).scaled(Vector3.ONE * size * 2.45), mid)
		halo.set_instance_shader_parameter("fade", 0.8)
		var pull := smoothstep(0.4, 1.1, now) * (1.0 - smoothstep(EAT - 0.1, EAT, now))
		o0["run"] += dt * pull * 1.3
		hut.set_shader_parameter("run", o0["run"])
		hut.set_shader_parameter("pull", pull * 1.3)
		c["scr"].set_shader_parameter("pull_at", Vector4(mid.x, mid.y, mid.z, 16.0))
		c["scr"].set_shader_parameter("pull_k", 0.8 * pull)
		pop.visible = now > EAT and now < SPEW + 0.35
		pop.set_instance_shader_parameter("age", clampf((now - EAT) / (SPEW - EAT) * 0.55, 0.0, 0.54) if out < 0.0 else 0.55 + out)
		glow(c, at + Vector3(0, 6, 0), 28.0, 0.30 * eat * float(now < EAT) + (0.55 * exp(-maxf(out, 0.0) * 1.0) if out > 0.0 else 0.0), Color(0.55, 0.26, 1.0))
		flash(c, 0.9 * exp(-absf(out) * 9.0) + 0.6 * exp(-absf(now - DONE) * 8.0), Color(0.62, 0.40, 1.0))
		once(e, "a", 0.3, func() -> void:
			arena.sound("ma", mid, 0.5)
			arena.sound("kiem_tran", at, 0.6))
		if now < DONE:
			s._danger(e, at, Vector3.UP, 0.0, R)
		if now > T and now < EAT:
			for d in a.inside(by, at, R, 14.0):
				if d is Player:
					var to: Vector3 = at - d.global_position
					(d as Player).drag(Vector3(to.x, 0, to.z).limit_length(1.0) * 4.6)
			if now > o0["tick"]:
				o0["tick"] += 0.4
				arena.sound("sword", mid, randf_range(0.6, 0.9))
				for d in a.inside(by, at, R, 14.0):
					s._strike(d, by, ID, 9.0 * k0, Vector3.UP, false, true)
		once(e, "hush", EAT, func() -> void:
			arena.sound("chuong", mid, 0.4)
			a.warn(by, at, R, SPEW - EAT + 0.6))
		once(e, "spew", SPEW, func() -> void:
			arena.sound("no", mid, 0.4)
			arena.sound("re", mid, 0.4)
			arena._quake(at, 2.2)
			arena._ring(mid, f, 46.0, 0.7, true)
			arena._ring(mid, Vector3.UP, 50.0, 0.8, true))
		# bão kiếm trút xuống từ tâm lan ra rìa
		if out > 0.9 and now < DONE:
			var edge := R * sqrt(clampf((out - 0.9) / 1.2, 0.02, 1.0))
			if now > o0["hum"]:
				o0["hum"] = now + 0.09
				var x := randf() * TAU
				var p := s.ground(at + Vector3(sin(x), 0, cos(x)) * edge * randf_range(0.7, 1.0))
				arena.sound("strike", p, randf_range(0.8, 1.2))
				arena._quake(at, 0.7)
				s.bit(1, p + Vector3(0, 0.6, 0), s._ball(3.0) + Vector3(0, 2.5, 0), 1.3, 1.6, 5.0, Color(0.34, 0.24, 0.52, 0.7), 1.6)
				s._debris(p, 1.0, 2)
				for i in 5:
					s.bit(4, p, s._ball(4.0) + Vector3(0, randf_range(4.0, 11.0), 0), 0.8, 0.34, 0.03, Color(0.70, 0.36, 1.0, 1.0), 1.0)
			if out > 0.95 + o0["rain"] * 0.22 and o0["rain"] < 5:
				o0["rain"] += 1
				for d in a.inside(by, at, edge + 1.0, 14.0):
					if s._strike(d, by, ID, 15.0 * k0, Vector3.DOWN) and d is Player:
						(d as Player).slow(0.4)
		once(e, "end", DONE, func() -> void:
			e.erase("danger")
			finish(c, ID, at, R * 0.8, 76.0, 20.0, 46.0, Color(0.66, 0.38, 1.0), th.m["nut_xanh"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)
