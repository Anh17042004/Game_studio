class_name HopC
extends HopGoc
## Hợp kỹ, tập ba: thiên môn, tinh hải, băng hổ, sơn hà ấn.

var spike: ArrayMesh


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"pha_mon": _break_gate(by, dir, t)
		&"do_hai": _star_sea(by, dir, t)
		&"ho_huyen": _ice_tiger(by, dir, t)
		&"son_an": _mountain_seal(by, dir, t)


# ---------- Lôi Kiếm Phá Thiên Môn: Lôi Đình Vạn Quân Kiếm + Nhất Kiếm Khai Thiên ----------

## Lưỡi kiếm sét chém toác trời, cổng trời mở ra trong vết chém, sét từ cổng đổ xuống chạy dọc đường kiếm.
func _break_gate(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"pha_mon"
	const CUT := 1.35
	const HIT := 1.55
	const POUR := 2.65
	const DONE := 3.35
	const FAR := 38.0
	const HALF := 4.6
	const BLUE := Color(0.55, 0.78, 1.0)
	const GOLD := Color(1.0, 0.78, 0.40)
	var c := stage(by, dir, t, {"life": 5.4, "back": 2.2, "tilt": 0.24, "cloud": a.m["may_gio"], "lift": 70.0,
		"deep": Vector3(0.014, 0.018, 0.036), "mist": Vector3(0.095, 0.115, 0.21), "shine": Vector3(0.55, 0.62, 0.95), "cast": Vector3(0.46, 0.50, 0.68)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var flat: Vector3 = c["flat"]
	if by.flying:
		by._land()
	by.hero.stop_act()
	by.hero.full("Dan_Loi", 1.0)
	var qy := s.quyet
	const BIG := 1.75
	var seat := at - f * 62.0 + Vector3(0, 21.0, 0)
	var stand := Basis(Vector3.UP, atan2(f.x, f.z)).scaled(Vector3.ONE * BIG)
	var sky := s._node(tile, mat("long_cua", "long_cua"), seat - f * 1.5 + Vector3(0, 9.4 * BIG, 0))
	sky.basis = s._face(f).scaled(Vector3(7.8 * BIG, 9.4 * BIG, 1))
	sky.sorting_offset = -61.0
	var halo := s._node(tile, qy.m["troi"], seat - f * 14.0 + Vector3(0, 17, 0))
	halo.basis = s._face(f).scaled(Vector3(80, 66, 1))
	halo.sorting_offset = -90.0
	c["nodes"].append(halo)
	var ray := s._node(a.g["cot"], qy.m["cot_troi"], at)
	ray.extra_cull_margin = 80.0
	c["nodes"].append(ray)
	var gate := s._node(qy.g["cong"], qy.m["cong"], seat)
	gate.basis = stand
	gate.sorting_offset = -60.0
	c["nodes"].append_array([sky, gate])
	var doors: Array[MeshInstance3D] = []
	for i in 2:
		var d := s._node(qy.g["canh"], qy.m["cong"], seat)
		d.sorting_offset = -59.0
		doors.append(d)
		c["nodes"].append(d)
	var blade := s._node(th.g["loi"], th.m["loi"], by.global_position)
	blade.custom_aabb = AABB(Vector3(-4, -0.1, -4), Vector3(8, 1.3, 8))
	blade.set_instance_shader_parameter("grow", 1.0)
	c["nodes"].append(blade)
	var rift := s._node(tile, mat("khe_troi", "khe_troi"), seat + f * 3.0)
	rift.sorting_offset = -40.0
	c["nodes"].append(rift)
	var door := seat + Vector3(0, 9.0 * BIG, 0)
	var from := s.ground(by.global_position)
	var o0 := {"n": 0, "arc": 0.0, "row": 0, "flash": 0.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		o0["flash"] = maxf(o0["flash"] - dt * 5.0, 0.0)
		# kiếm sét dài dần theo từng tia, rồi bổ thẳng xuống
		var hand := by.hero.hand()
		var k := pow(clampf((now - CUT + 0.06) / (HIT - CUT + 0.06), 0.0, 1.0), 2.0)
		var way := th._swing(k, flat, a._right(flat))
		var sd := a._right(flat)
		var wide := sd.lerp(way.cross(sd).normalized(), smoothstep(0.0, 0.7, k))
		wide = (wide - way * wide.dot(way)).normalized()
		var long := 52.0 * smoothstep(0.15, 1.05, now)
		blade.transform = Transform3D(Basis(wide * 2.4, way * maxf(long, 0.01), wide.cross(way) * 2.4), hand + way * 0.5)
		blade.set_instance_shader_parameter("hot", maxf(o0["flash"], 1.0 - absf(now - HIT) * 5.0))
		blade.set_instance_shader_parameter("fade", smoothstep(0.1, 0.3, now) * (1.0 - smoothstep(HIT + 0.10, HIT + 0.40, now)))
		if o0["n"] < 9 and now > 0.20 + 0.10 * o0["n"]:
			o0["n"] += 1
			o0["flash"] = 0.6
			var tip: Vector3 = hand + way * 52.0 * o0["n"] / 9.0
			a.bolt(tip + Vector3(0, 40, 0) + s._ball(22.0) * Vector3(1, 0.1, 1), tip, 0.34, a.m["sao"], 0.30, 4)
			arena.sound("sam" if o0["n"] % 3 == 0 else "no", tip, 0.9)
			arena._quake(from, 0.4)
		o0["arc"] -= dt
		if o0["arc"] <= 0.0 and now > 0.3:
			o0["arc"] = 0.06
			if now < HIT:
				var z := hand + way * long * randf()
				a.bolt(z + s._ball(3.0), z + way * long * 0.2 + s._ball(4.0), 0.14, a.m["sao"], 0.13, 1)
			elif now > POUR - 0.7 and now < DONE + 0.6:
				var z := door + side * randf_range(-10.0, 10.0) + Vector3(0, randf_range(-8.0, 8.0), 0)
				a.bolt(z, z + s._ball(1.0).normalized() * randf_range(8.0, 18.0), 0.22, a.m["loi_vang"] if randf() < 0.5 else a.m["sao"], 0.16, 2)
		# trời bị chém: vệt sáng dọc nở ngang thành cổng trời
		var slit := smoothstep(CUT - 0.10, CUT + 0.05, now)
		var open := smoothstep(HIT, HIT + 0.65, now)
		var gone := 1.0 - smoothstep(c["life"] - 1.1, c["life"] - 0.2, now)
		rift.visible = slit > 0.0 and now < HIT + 1.0
		rift.transform = Transform3D(s._face(f).scaled(Vector3(46.0, 58.0, 1.0)), seat + f * 15.0 + Vector3(0, 33.0, 0))
		rift.set_instance_shader_parameter("run", slit)
		rift.set_instance_shader_parameter("wide", 0.10 * smoothstep(HIT - 0.05, HIT + 0.15, now) + 0.9 * open)
		rift.set_instance_shader_parameter("fade", 1.0 - smoothstep(HIT + 0.22, HIT + 0.62, now))
		# luồng sáng nối từ lòng cổng xuống chỗ địch đứng
		var shaft := smoothstep(POUR - 0.10, POUR + 0.12, now) * (1.0 - smoothstep(DONE + 0.35, DONE + 0.95, now))
		ray.visible = shaft > 0.0
		var lean := door - at
		var bx := side
		ray.transform = Transform3D(Basis(bx * 4.6, lean, bx.cross(lean).normalized() * 4.6), at)
		ray.set_instance_shader_parameter("fade", shaft * 0.85)
		var see := smoothstep(HIT + 0.05, HIT + 0.45, now) * gone
		var swing := smoothstep(HIT + 0.35, POUR - 0.10, now)
		var glow_ := swing * (0.9 + 0.9 * exp(-absf(now - POUR) * 2.0))
		gate.visible = see > 0.0
		gate.set_instance_shader_parameter("fade", see)
		gate.set_instance_shader_parameter("glow", glow_)
		sky.set_instance_shader_parameter("fade", see)
		sky.set_instance_shader_parameter("glow", glow_)
		halo.set_instance_shader_parameter("fade", see)
		halo.set_instance_shader_parameter("glow", glow_)
		for i in 2:
			var sg := -1.0 if i == 0 else 1.0
			var hinge := seat + side * sg * 7.7 * BIG
			var ang := swing * 1.75
			var leaf := (-side * sg * cos(ang) - f * sin(ang)).normalized()
			doors[i].transform = Transform3D(Basis(-leaf, Vector3.UP, -leaf.cross(Vector3.UP)).scaled(Vector3.ONE * BIG), hinge + leaf * 7.7 * BIG)
			doors[i].visible = see > 0.0
			doors[i].set_instance_shader_parameter("fade", see)
			doors[i].set_instance_shader_parameter("glow", glow_ * 0.4)
		glow(c, at + Vector3(0, 6, 0), 34.0, 0.35 * swing * show + 0.8 * exp(-maxf(now - POUR, 0.0) * 1.4) * float(now > POUR), GOLD.lerp(BLUE, 0.35))
		flash(c, maxf(o0["flash"] * 0.6, 0.8 * exp(-absf(now - HIT) * 9.0) + 0.7 * exp(-absf(now - DONE) * 9.0)), Color(0.78, 0.86, 1.0))
		if now < DONE:
			s._danger(e, at, Vector3.UP, 0.0, HALF + 2.0)
		once(e, "lane", 0.75, func() -> void:
			var w := th._lane(from, flat, FAR, HALF, th.m["khe_loi"])
			w.set_instance_shader_parameter("hue", Vector3(0.45, 0.75, 1.0) if by == arena.me else Vector3(1.0, 0.16, 0.10))
			s._add(null, [w], POUR - 0.75, func(x: Dictionary, _d: float) -> void: w.set_instance_shader_parameter("warn", clampf(x["t"] / (HIT - 0.75), 0.01, 1.0))))
		once(e, "cut", HIT, func() -> void:
			arena.sound("sword", at, 0.4)
			arena.sound("sam", at, 0.5)
			arena._quake(at, 2.2)
			for i in 40:
				var p := s.ground(from + flat * randf_range(2.0, FAR))
				var sg := 1.0 if i % 2 == 0 else -1.0
				s.bit(1 if i % 3 else 4, p + Vector3(0, 0.4, 0), side * sg * randf_range(4.0, 14.0) + Vector3(0, randf_range(1.0, 6.0), 0), 1.2, 1.6 if i % 3 else 0.6, 5.0 if i % 3 else 0.05, Color(0.62, 0.64, 0.72, 0.7) if i % 3 else BLUE, 2.2)
			for d in th._in_lane(by, from, flat, FAR, HALF, 12.0):
				if s._strike(d, by, ID, 32.0 * k0, flat, true) and d is Player:
					(d as Player).bind(0.5))
		once(e, "gate", HIT + 0.30, func() -> void:
			arena.sound("chuong", seat, 0.4)
			arena.sound("gam", seat, 0.5))
		# sét từ lòng cổng đổ xuống, bước dọc đường kiếm từ xa về gần
		while o0["row"] < 9 and now > POUR + 0.07 * o0["row"]:
			var i: int = o0["row"]
			o0["row"] += 1
			var p := s.ground(from + flat * lerpf(FAR, 5.0, i / 8.0))
			for j in 2:
				a.bolt(door + s._ball(5.0), p + side * randf_range(-HALF, HALF) * 0.7, 0.55, a.m["loi_vang"] if j else a.m["sao"], 0.42, 3)
			pillar(p, 1.5, 20.0, 0.75, GOLD if i % 2 else BLUE)
			s._patch(p, 5.0, th.m["nut_xanh"], 3.6)
			s._debris(p, 2.0, 4)
			arena.sound("no", p, 0.7 + 0.05 * i)
			arena._quake(p, 0.9)
		once(e, "pour", POUR + 0.25, func() -> void:
			for d in th._in_lane(by, from, flat, FAR, HALF, 14.0):
				if s._strike(d, by, ID, 72.0 * k0, Vector3.DOWN, true) and d is Player:
					(d as Player).slow(0.8)
			s._linger(by, ID, from, HALF, 1.6, 5.0, flat, FAR))
		once(e, "end", DONE, func() -> void:
			e.erase("danger")
			for j in 5:
				a.bolt(door + s._ball(7.0), at + s._ball(3.0) * Vector3(1, 0, 1), 0.7, a.m["loi_vang"] if j % 2 else a.m["sao"], 0.5, 4)
			finish(c, ID, at, 7.5, 78.0, 18.0, 46.0, Color(0.70, 0.82, 1.0), th.m["nut_vang"], 0.0)))
	s._danger(s0, at, Vector3.UP, 0.0, HALF + 2.0)


# ---------- Côn Bằng Độ Tinh Hải: Côn Bằng Phù Dao + Tinh Hà Trụy Địa ----------

## Trời hóa biển sao, Côn vọt lên hóa Bằng, mỗi nhịp cánh quạt xuống một trận mưa sao.
func _star_sea(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"do_hai"
	const R := 11.0
	const LEAP := 0.30
	const TURN := 1.75
	const BEAT := 2.45
	const STEP := 0.56
	const DONE := BEAT + STEP * 3.0 + 0.55
	const FISH := 5.0
	const BIRD := 5.0
	var c := stage(by, dir, t, {"life": DONE + 1.6, "back": 2.2, "tilt": 0.20, "clear": true, "lift": -500.0,
		"deep": Vector3(0.006, 0.012, 0.034), "mist": Vector3(0.040, 0.070, 0.17), "shine": Vector3(0.36, 0.52, 0.95), "cast": Vector3(0.40, 0.48, 0.70)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var home := s.ground(at - f * 34.0)
	home.y = minf(home.y, 4.0)
	var top := home + Vector3(0, 25.0, 0)
	var con := CaCon.new(s._noise)
	var bang := DaiBang.new(s._noise)
	var shine := Vector3(0, 0.62, 0) - f * 0.70 + side * 0.30
	for x: Node3D in [con, bang]:
		s.add_child(x)
		c["nodes"].append(x)
	con.fade(0.0)
	con.moon(shine)
	con.fill(3.4)
	bang.fade(0.0)
	bang.moon(shine)
	bang.fill(4.4)
	bang.visible = false
	var star := flare("no_sao", 84.0, top, Vector3(0.36, 0.60, 1.0), Vector3(0.95, 0.98, 1.0))
	star.sorting_offset = 60.0
	star.visible = false
	var sea := s._node(tile, mat("bien_sao", "bien_sao"), home - f * 45.0 + Vector3(0, 46.0, 0))
	sea.basis = s._face(f).scaled(Vector3(135.0, 67.0, 1.0))
	sea.sorting_offset = -100.0
	c["nodes"].append_array([star, sea])
	var tail: ShaderMaterial = s._mats["duoi"].duplicate()
	tail.set_shader_parameter("tint", Color(0.42, 0.62, 1.0))
	a.warn(by, at, R, BEAT)
	var o0 := {"ph": 0.0, "n": 0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now, 0.10)
		c["scr"].set_shader_parameter("stars", 0.96 * show)
		var gone := smoothstep(c["life"] - 0.9, c["life"] - 0.1, now)
		var pop := exp(-absf(now - TURN) * 5.0)
		sea.set_instance_shader_parameter("fade", show)
		sea.set_instance_shader_parameter("swirl", smoothstep(TURN - 0.6, DONE, now))
		glow(c, top, 40.0, 0.9 * pop + 0.3 * show, Color(0.40, 0.62, 1.0))
		flash(c, 0.22 * exp(-absf(now - TURN) * 8.0) + 0.25 * exp(-absf(now - DONE) * 8.0), Color(0.70, 0.84, 1.0))
		# biển sao dâng ở chân trời
		for i in 2:
			if randf() < dt * 60.0 * show:
				var p := home + side * randf_range(-46.0, 46.0) + f * randf_range(-6.0, 16.0)
				if i:
					s.bit(4, s.ground(p) + Vector3(0, randf_range(0.0, 7.0), 0), side * randf_range(1.0, 4.0) + Vector3(0, randf_range(0.5, 2.5), 0), 2.2, 0.8, 0.05, Color(0.60, 0.80, 1.0, 1.0), 0.2)
				else:
					s.bit(1, s.ground(p) + Vector3(0, randf_range(0.5, 5.0), 0), side * randf_range(1.0, 4.0), 2.6, 10.0, 18.0, Color(0.12, 0.20, 0.44, 0.55), 0.2)
		# ---- Côn ----
		var k := clampf((now - LEAP) / (TURN - LEAP + 0.10), 0.0, 1.0)
		var ease := 1.0 - pow(1.0 - k, 1.55)
		var x := lerpf(-1.42, 0.04, ease)
		if now < TURN + 0.30:
			var pos := home + side * (sin(x) * 36.0) + Vector3(0, cos(x) * 40.0 - 15.0, 0)
			var way := (side * cos(x) * 36.0 - Vector3.UP * sin(x) * 40.0 + f * lerpf(6.0, 22.0, ease)).normalized()
			con.transform = Transform3D(Basis.looking_at(way, (Vector3.UP + f * 0.55).normalized()).scaled(Vector3.ONE * FISH), pos)
			o0["ph"] += dt * lerpf(6.5, 3.0, ease)
			con.pose({"ph": o0["ph"], "swim": lerpf(1.1, 0.55, ease), "arch": lerpf(0.2, 0.85, ease), "open": 0.10 + 0.75 * smoothstep(0.9, 1.3, now), "row": lerpf(-0.5, 0.75, ease), "sweep": lerpf(0.9, 0.1, ease), "bank": -0.35 * ease})
			con.fade(smoothstep(LEAP, LEAP + 0.30, now) * (1.0 - smoothstep(TURN - 0.02, TURN + 0.26, now)))
			con.power(0.5 + 0.35 * smoothstep(0.8, 1.4, now) + 1.2 * smoothstep(TURN - 0.40, TURN, now))
			if now > LEAP and k < 1.0:
				for i in 5:
					var p: Vector3 = con.transform * (con.tips[randi() % 4] * randf_range(0.3, 1.0))
					s.bit(4, p + s._ball(1.5), -way * 5.0 + s._ball(2.0), randf_range(0.9, 1.6), 0.9, 0.05, Color(0.66, 0.86, 1.0, 1.0), 0.6, 3.0)
		else:
			con.visible = false
		star.visible = now > TURN - 0.05 and now < TURN + 0.75
		(star.material_override as ShaderMaterial).set_shader_parameter("age", clampf((now - TURN + 0.05) / 0.8, 0.0, 1.0))
		once(e, "nhay", LEAP, func() -> void:
			arena.sound("nuoc_vo", home, 0.45)
			arena.sound("phuong", home, 0.30)
			arena._quake(at, 1.6))
		once(e, "hoa", TURN, func() -> void:
			arena.sound("no", top, 0.5)
			arena._quake(at, 2.2)
			for i in 3:
				arena._ring(top - f * 5.0, f, 60.0 + 22.0 * i, 0.8 + 0.2 * i, true)
			for i in 60:
				var z := randf() * TAU
				var o := side * sin(z) + Vector3.UP * cos(z)
				s.bit(4, top + o * 4.0, o * randf_range(16.0, 44.0), 1.2, 1.2, 0.05, Color(0.70, 0.88, 1.0, 1.0), 1.5))
		# ---- Bằng ----
		var last := BEAT + STEP * 3.0
		if now > TURN - 0.02:
			var spread := smoothstep(TURN + 0.02, TURN + 0.45, now)
			var glide := smoothstep(last + 0.45, c["life"], now)
			var gale := smoothstep(BEAT - 0.40, BEAT - 0.12, now) * (1.0 - smoothstep(last + 0.25, last + 0.5, now))
			var cry := smoothstep(TURN + 0.30, TURN + 0.42, now) * (1.0 - smoothstep(BEAT - 0.05, BEAT + 0.2, now))
			var ph := PI + TAU * (now - BEAT) / STEP if gale > 0.0 else PI + sin(now * 2.0) * 0.6
			var p2 := top + Vector3(0, sin(now * 2.2) - 1.4 * gale * sin(ph) + 12.0 * glide, 0) + f * (6.0 * spread + 42.0 * glide * glide)
			bang.visible = true
			bang.transform = Transform3D((s._face(f) * Basis(Vector3.UP, 0.14 * sin(now * 1.3)) * Basis(Vector3.RIGHT, lerpf(lerpf(1.15, 0.80, spread), 0.02, glide))).scaled(Vector3.ONE * BIRD * lerpf(0.62, 1.0, smoothstep(TURN, TURN + 0.4, now))), p2)
			bang.pose({"ph": ph, "beat": 0.72 * gale, "fold": 1.0 - spread, "lift": lerpf(0.9, 0.34, spread) - 0.22 * glide, "bend": 1.30 * (1.0 - glide), "nod": -0.10 + 0.16 * cry, "turn": 0.30 * sin(now * 1.7) * (1.0 - glide), "open": maxf(cry, 0.30 * gale), "tuck": lerpf(0.10, 1.0, glide), "row": 0.30 * gale * maxf(-cos(ph), 0.0), "fan": 0.25 * (1.0 - glide)})
			bang.fade(smoothstep(TURN - 0.02, TURN + 0.28, now) * (1.0 - gone))
			bang.power(0.35 + 0.9 * pop + 0.45 * cry + 0.45 * gale * maxf(-cos(ph), 0.0))
			for i in 2:
				var tip: Vector3 = bang.transform * bang.hands[i]
				s.bit(4, tip + s._ball(2.0), -f * 2.0 + s._ball(1.5), 1.0, 0.9, 0.05, Color(0.62, 0.84, 1.0, 1.0), 0.5)
			once(e, "keu", TURN + 0.40, func() -> void: arena.sound("phuong", p2, 0.5))
			# mỗi nhịp cánh hất xuống một chùm sao
			while o0["n"] < 4 and now > BEAT + STEP * o0["n"] - 0.12:
				var beat: int = o0["n"]
				o0["n"] += 1
				arena.sound("gio", p2, 0.7)
				for i in 9:
					var goal := floor_at(at, 0.0, R) if i else s.ground(at + s._ball(1.5) * Vector3(1, 0, 1))
					var from := p2 + side * randf_range(-24.0, 24.0) + Vector3(0, randf_range(-3.0, 5.0), 0)
					_star(from, goal, 0.30 + 0.035 * i, tail)
				var idle := func(_x: Dictionary, _d: float) -> void: pass
				var land := func() -> void:
					arena.sound("giang", at, 0.9 + 0.1 * beat)
					arena._quake(at, 1.3)
					for d in a.inside(by, at, R, 14.0):
						if s._strike(d, by, ID, 25.0 * k0, Vector3.DOWN) and d is Player:
							(d as Player).slow(0.4)
				s._add(null, [], 0.45, idle, land)
		if now < DONE:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "sao_to", DONE - 0.42, func() -> void: _star(top + Vector3(0, 6, 0), at, 0.42, tail, 5.0))
		once(e, "end", DONE, func() -> void:
			e.erase("danger")
			finish(c, ID, at, R * 0.75, 78.0, 19.0, 46.0, Color(0.55, 0.76, 1.0), th.m["nut_xanh"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


## Một ngôi sao rơi, chỉ để nhìn.
func _star(from: Vector3, goal: Vector3, life: float, tail: Material, big := 1.0) -> void:
	var way := (goal - from).normalized()
	var core := flare("sao_to" if big > 1.5 else "sao_nho", 26.0 if big > 1.5 else 8.5, from, Vector3(0.36, 0.62, 1.0), Vector3(0.96, 0.99, 1.0), 0.0)
	core.sorting_offset = 20.0
	(core.material_override as ShaderMaterial).set_shader_parameter("age", 0.22)
	var trail := s._node(s._meshes["duoi"], tail, from)
	trail.extra_cull_margin = 20.0
	s._add(null, [core, trail], life, func(x: Dictionary, _d: float) -> void:
		var pos := from.lerp(goal, pow(x["t"] / life, 1.3))
		core.transform = Transform3D(Basis.IDENTITY, pos)
		trail.transform = Transform3D(s._face(way).scaled(Vector3(6.0, 6.0, 11.0) * sqrt(big)), pos), func() -> void:
		arena._ring(goal + Vector3(0, 0.3, 0), Vector3.UP, 7.0 * big, 0.4, true)
		for i in 5:
			s.bit(4, goal, s._ball(1.0).normalized() * randf_range(5.0, 13.0) + Vector3(0, 6, 0), 0.8, 0.45, 0.03, Color(0.60, 0.80, 1.0, 1.0), 1.4, 9.0))


# ---------- Hổ Khiếu Huyền Minh: Bạch Hổ Liệt Không + Huyền Vũ Trấn Hải ----------

## Huyền Vũ giậm chân gọi sóng khóa chân, sóng đông thành rừng băng, Bạch Hổ từ mây nhảy xuống đập nát.
func _ice_tiger(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"ho_huyen"
	const R := 10.0
	const STOMP := 1.30
	const ICE := 2.05
	const HIT := 3.20
	const N := 64
	const ICE_C := Color(0.62, 0.88, 1.0)
	var c := stage(by, dir, t, {"life": 5.8, "back": 2.2, "tilt": 0.17, "cloud": a.m["may_trang"], "lift": 60.0,
		"deep": Vector3(0.018, 0.030, 0.046), "mist": Vector3(0.12, 0.18, 0.235), "shine": Vector3(0.60, 0.78, 0.94), "cast": Vector3(0.66, 0.78, 0.92)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	if spike == null:
		spike = s._lathe([[0.001, 0.0], [0.30, 0.005], [0.34, 0.25], [0.24, 0.72], [0.001, 1.15]], 6)
	var home := s.ground(at - f * 25.0 - side * 9.0)
	var foot := s.ground(home + f * 10.0)
	var vu := HuyenVu.new(s._noise)
	var ho := BachHo.new(s._noise)
	for x: Node3D in [vu, ho]:
		s.add_child(x)
		c["nodes"].append(x)
	vu.fade(0.0)
	vu.moon(Vector3(0, 0.62, 0) - f * 0.70 + side * 0.35)
	vu.fill(4.2)
	ho.fade(0.0)
	ho.moon(Vector3(0, 0.62, 0) - f * 0.78)
	var wave := s._node(a.g["song"], a.m["song"], foot)
	wave.visible = false
	var field := s._many(spike, mat("bang", "bang"), at, N, 22.0)
	c["nodes"].append_array([wave, field])
	var ice: Array[Dictionary] = []
	for i in N:
		var ring := sqrt((i + 0.5) / N)
		var x := i * 2.399
		var o := Vector3(sin(x), 0, cos(x)) * (2.2 + ring * (R + 1.5))
		var g := s.ground(at + o) - at
		var lean := (Vector3.UP + o.normalized() * randf_range(0.15, 0.55)).normalized()
		ice.append({"p": g - Vector3(0, 0.3, 0), "b": Basis(Quaternion(Vector3.UP, lean)) * Basis(Vector3.UP, i * 1.3), "s": (randf_range(2.6, 5.0) + 3.2 * ring * randf()) * lerpf(1.15, 0.50, smoothstep(-0.5, 0.6, o.normalized().dot(f))), "t": 0.32 * ring})
	a.warn(by, at, R, STOMP + 0.5)
	var to_cat := (f * 0.95 + side * 0.31).normalized()       # hổ quay mặt về người xem, hơi chếch
	const BIG := 9.0
	var stop := at - to_cat * 13.2
	var o0 := {"flash": 0.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var gone := smoothstep(c["life"] - 1.3, c["life"] - 0.3, now)
		o0["flash"] = maxf(o0["flash"] - dt * 3.0, 0.0)
		flash(c, o0["flash"], Color(0.80, 0.93, 1.0))
		glow(c, at + Vector3(0, 4, 0), 26.0, 0.25 * smoothstep(ICE, ICE + 0.4, now) * show + 0.8 * exp(-maxf(now - HIT, 0.0) * 1.8) * float(now > HIT), Color(0.45, 0.80, 1.0))
		# ---- Huyền Vũ ----
		var rise := smoothstep(0.10, 0.95, now)
		var draw := smoothstep(0.80, STOMP - 0.14, now) * (1.0 - smoothstep(STOMP - 0.10, STOMP, now))
		var after := exp(-(now - STOMP) * 4.0) if now > STOMP else 0.0
		var hiss := smoothstep(ICE - 0.35, ICE - 0.10, now) * (1.0 - smoothstep(ICE + 0.5, ICE + 0.9, now))
		vu.fade(smoothstep(0.05, 0.35, now) * (1.0 - smoothstep(HIT + 0.6, HIT + 1.4, now)))
		vu.power(0.5 + 0.5 * draw + 1.0 * after + 0.5 * hiss)
		vu.transform = Transform3D(s._face((f + side * 0.35).normalized()).scaled(Vector3.ONE * 6.4), home + Vector3(0, -21.0 * (1.0 - rise), 0))
		vu.pose({"now": now, "pitch": 0.25 * draw - 0.06 * after, "lift": 0.10 * draw - 0.07 * after, "neck": 0.10 * hiss - 0.12 * after, "reach": 0.4 * after + 0.3 * hiss, "nod": -0.24 * draw - 0.05, "open": maxf(0.65 * draw, 0.22 + 0.6 * hiss), "step": [draw, draw * 0.86], "coil": 0.4, "strike": 0.6 * hiss, "hiss": 0.4 + 0.6 * hiss})
		if now < 1.0:
			for i in 5:
				var x := randf() * TAU
				var o := side * sin(x) * 12.0 + f * cos(x) * 13.0
				s.bit(2, s.ground(home + o * randf_range(0.7, 1.05)) + Vector3(0, 0.2, 0), o.normalized() * 4.0 + Vector3(0, randf_range(7.0, 16.0) * (0.4 + rise), 0), 1.1, 1.4, 3.2, Color(0.55, 0.76, 0.88, 0.65), 0.6, 11.0)
		once(e, "troi", 0.1, func() -> void:
			arena.sound("nuoc", home, 0.5)
			arena.sound("rong", home, 0.45)
			arena._quake(at, 1.0))
		once(e, "giam", STOMP, func() -> void:
			arena.sound("giang", foot, 0.5)
			arena.sound("nuoc_vo", foot, 0.5)
			arena._quake(at, 2.2))
		# ---- sóng tràn qua, khóa chân ----
		var r := 3.0 + maxf(now - STOMP, 0.0) * 38.0
		var hold := smoothstep(ICE - 0.05, ICE + 0.2, now)
		wave.visible = now > STOMP and now < ICE + 0.25
		wave.transform = Transform3D(Basis.from_scale(Vector3(r, 5.2 * (1.0 - smoothstep(20.0, 34.0, r)) + 0.1, r)), foot)
		wave.set_instance_shader_parameter("fade", (1.0 - smoothstep(24.0, 34.0, r)) * (1.0 - hold))
		if wave.visible:
			for i in 6:
				var x := randf() * TAU
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(2, s.ground(foot + o * r) + Vector3(0, randf_range(1.0, 4.0), 0), o * 14.0 + Vector3(0, randf_range(1.0, 4.0), 0), 0.8, 1.0, 2.6, Color(0.70, 0.88, 0.96, 0.7), 1.0, 8.0)
		once(e, "song", STOMP + 0.45, func() -> void:
			s._patch(at, R + 2.0, s._mats["ao"], ICE + 1.9 - now, 0.09)
			for d in a.inside(by, at, R, 6.0):
				if s._strike(d, by, ID, 26.0 * k0, f) and d is Player:
					(d as Player).slow(1.0))
		# ---- đóng băng ----
		once(e, "dong", ICE, func() -> void:
			o0["flash"] = 0.5
			arena.sound("ngoc", at, 0.5)
			arena.sound("kiem_tran", at, 1.3)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, R * 2.6, 0.6, true)
			for d in a.inside(by, at, R, 7.0):
				if s._strike(d, by, ID, 18.0 * k0, Vector3.UP) and d is Player:
					(d as Player).bind(0.55))
		field.visible = now > ICE - 0.1 and now < HIT + 0.02
		if field.visible:
			for i in N:
				var q := ice[i]
				var g := clampf((now - ICE + 0.05 - q["t"]) / 0.16, 0.0, 1.0)
				g = g * (1.0 + 0.25 * sin(g * PI))
				field.multimesh.set_instance_transform(i, Transform3D((q["b"] as Basis).scaled(Vector3(1.0, 1.0, 1.0) * maxf(q["s"] * g, 0.001)), q["p"]))
		if now > ICE and now < HIT + 1.0 and randf() < dt * 40.0:
			s.bit(1, floor_at(at, 1.0, R + 2.0) + Vector3(0, 0.5, 0), s._ball(1.5) * Vector3(1, 0.1, 1), 1.8, 2.6, 5.5, Color(0.66, 0.82, 0.94, 0.34), 0.3)
		# ---- Bạch Hổ từ mây lao xuống ----
		var fall := clampf((now - (HIT - 0.72)) / 0.66, 0.0, 1.0)
		var high := stop - to_cat * 24.0 + Vector3(0, 44.0, 0)
		var pos := high.lerp(stop, fall) + Vector3(0, 9.0 * sin(fall * PI), 0) if fall < 1.0 else s.ground(stop)
		var pitch := 0.55 * (1.0 - smoothstep(0.55, 1.0, fall))
		ho.walk = 0.0
		ho.transform = Transform3D((s._face(to_cat) * Basis(Vector3.RIGHT, -pitch)).scaled(Vector3.ONE * BIG), pos)
		ho.pose(clampf(BachHo.HIT[2] + (now - HIT) * (1.0 if now < HIT else 0.7), BachHo.LOCK[2] + 0.35, BachHo.END - 0.8))
		ho.fade(smoothstep(HIT - 0.80, HIT - 0.45, now) * (1.0 - gone))
		ho.power(1.0 + 0.7 * exp(-absf(now - HIT) * 3.0))
		if fall > 0.0 and fall < 1.0:
			for i in 4:
				s.bit(1 if i < 2 else 4, pos + Vector3(0, 9, 0) + s._ball(9.0), (high - stop).normalized() * 6.0 + s._ball(2.0), 0.9, 4.0 if i < 2 else 0.9, 8.0 if i < 2 else 0.05, Color(0.74, 0.86, 1.0, 0.45) if i < 2 else ICE_C, 0.6)
		once(e, "gam", HIT - 0.72, func() -> void:
			arena.sound("gam", at, 0.5)
			o0["flash"] = 0.35
			a.bolt(high + Vector3(0, 20, 0), stop + Vector3(0, 6, 0) - to_cat * 8.0, 0.5, a.m["sao"], 0.4, 5))
		if now < HIT + 0.35:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "dap", HIT, func() -> void:
			o0["flash"] = 0.9
			arena.sound("giang", at, 0.45)
			arena.sound("re", at, 0.5)
			arena._quake(at, 3.2)
			for q in ice:
				var p: Vector3 = at + q["p"]
				for j in 3:
					s.bit(4 if j else 1, p + Vector3(0, randf_range(0.5, 4.0), 0), (q["p"] as Vector3).normalized() * randf_range(5.0, 18.0) + Vector3(0, randf_range(3.0, 13.0), 0), 1.1, 0.75 if j else 1.6, 0.08 if j else 4.5, ICE_C if j else Color(0.76, 0.90, 1.0, 0.55), 1.2, 9.0)
			_shatter(ice, at)
			a._gouge(at, to_cat, 15.0)
			a._gouge(at, to_cat.rotated(Vector3.UP, 0.7), 11.0)
			for d in a.inside(by, at, R, 9.0):
				if s._strike(d, by, ID, 56.0 * k0, to_cat, true) and d is Player:
					(d as Player).toss(0.6))
		once(e, "end", HIT + 0.35, func() -> void:
			e.erase("danger")
			arena.sound("gam", at, 0.65)
			finish(c, ID, at, R * 0.75, 74.0, 18.0, 46.0, Color(0.62, 0.86, 1.0), th.m["nut_xanh"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


## Rừng băng vỡ thành tảng văng ra rồi rơi xuống.
func _shatter(ice: Array[Dictionary], at: Vector3) -> void:
	var n := ice.size()
	var bits := s._many(spike, mat("bang", "bang"), at, n, 30.0)
	var v: Array[Vector3] = []
	for q in ice:
		v.append(((q["p"] as Vector3) * Vector3(1, 0, 1)).normalized() * randf_range(6.0, 17.0) + Vector3(0, randf_range(6.0, 16.0), 0))
	s._add(null, [bits], 1.5, func(x: Dictionary, _d: float) -> void:
		var k: float = x["t"]
		for i in n:
			var q := ice[i]
			var p: Vector3 = q["p"] + Vector3(0, q["s"] * 0.4, 0) + v[i] * k + Vector3(0, -13.0 * k * k, 0)
			bits.multimesh.set_instance_transform(i, Transform3D(((q["b"] as Basis) * Basis.from_euler(Vector3(k * (3.0 + i % 5), k * (i % 3), 0))).scaled(Vector3.ONE * maxf(q["s"] * 0.55 * (1.0 - smoothstep(0.7, 1.5, k)), 0.001)), p)))


# ---------- Sơn Hà Nhất Ấn: Sơn Hà Đồ Quyển + Phiên Thiên Ấn ----------

## Tranh cuộn mở ngang trời, năm ngọn núi bay ra chồng lên nhau, đúc thành một quả ấn khổng lồ nện xuống.
func _mountain_seal(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"son_an"
	const R := 11.0
	const OUT := 0.85
	const FORGE := 2.15
	const DROP := 2.85
	const HIT := 3.05
	const SIZE := 12.5
	const HIGH := 25.0
	const JADE := Color(0.62, 1.0, 0.76)
	var c := stage(by, dir, t, {"life": 5.8, "back": 2.3, "tilt": 0.23, "cloud": a.m["may_trang"], "lift": 70.0,
		"deep": Vector3(0.020, 0.026, 0.028), "mist": Vector3(0.135, 0.165, 0.160), "shine": Vector3(0.80, 0.90, 0.80), "cast": Vector3(0.52, 0.56, 0.56)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var qy := s.quyet
	var paper := at - f * 30.0 + Vector3(0, 29.0, 0)
	var roll := s._node(a.g["tranh"], a.m["tranh"], paper)
	roll.extra_cull_margin = 30.0
	roll.sorting_offset = -20.0
	c["nodes"].append(roll)
	if not _mats.has("nui_bay"):
		var copy: ShaderMaterial = a.m["nui"].duplicate()
		copy.shader = load("res://shaders/nui_bay.gdshader")
		_mats["nui_bay"] = copy
	var stone: ShaderMaterial = _mats["nui_bay"]
	var peaks: Array[MeshInstance3D] = []
	for i in 5:
		var n := s._node(a.g["nui"], stone, paper)
		n.visible = false
		peaks.append(n)
		c["nodes"].append(n)
	var seal := s._node(qy.g["an"], qy.m["an"], at)
	seal.visible = false
	seal.extra_cull_margin = 20.0
	var pop := flare("duc", 64.0, at, Vector3(0.40, 0.95, 0.60), Vector3(1.0, 1.0, 0.90))
	pop.visible = false
	pop.sorting_offset = 60.0
	c["nodes"].append_array([seal, pop])
	var hub := at + Vector3(0, 21.0, 0) - f * 17.0
	var yaw := atan2(f.x, f.z)
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		roll.transform = Transform3D((s._face(-f) * Basis(Vector3.RIGHT, 0.10)).scaled(Vector3(2.0, 2.3, 2.0)), paper)
		roll.set_instance_shader_parameter("open", smoothstep(0.10, 0.85, now) * (1.0 - smoothstep(FORGE + 0.1, FORGE + 0.8, now)))
		once(e, "mo", 0.1, func() -> void:
			arena.sound("re", paper, 0.4)
			arena.sound("chuong", paper, 0.7))
		# năm ngọn núi rời tranh, lượn thành vòng rồi chồng vào giữa
		for i in 5:
			var go := clampf((now - OUT - i * 0.12) / 0.55, 0.0, 1.0)
			var pack := smoothstep(FORGE - 0.50, FORGE, now)
			var n := peaks[i]
			n.visible = go > 0.0 and now < FORGE + 0.04
			if not n.visible:
				continue
			var x := TAU * i / 5.0 + now * 1.4
			var orbit := hub + (side * sin(x) * 23.0 + f * cos(x) * 9.0) + Vector3(0, -7.0 + 5.0 * sin(x * 1.0 + 0.8) + 1.5 * sin(now * 2.0 + i), 0)
			var start := paper + side * (i - 2.0) * 13.0 + f * 1.0
			var stack := hub + Vector3(0, -11.0 + i * 3.6, 0)
			n.set_instance_shader_parameter("hot", smoothstep(FORGE - 0.28, FORGE, now))
			var p := start.lerp(orbit, 1.0 - pow(1.0 - go, 2.0)).lerp(stack, pack * pack)
			var big := lerpf(0.25, 2.5, go) * lerpf(1.0, 0.75 - 0.08 * i, pack)
			n.transform = Transform3D(Basis(Vector3.UP, i * 2.1 + now * 0.8 + pack * 6.0).scaled(Vector3.ONE * big), p)
			if randf() < 0.7:
				s.bit(1, p + s._ball(4.0) + Vector3(0, 2, 0), s._ball(1.2), 1.0, 3.0, 6.5, Color(0.12, 0.14, 0.15, 0.55) if go < 1.0 else Color(0.62, 0.70, 0.68, 0.40), 0.6)
			once(e, "nui%d" % i, OUT + i * 0.12, func() -> void:
				arena.sound("giang", start, 1.0 - 0.08 * i)
				arena._quake(at, 0.7))
		pop.visible = now > FORGE - 0.08 and now < FORGE + 0.7
		if pop.visible:
			pop.position = hub - Vector3(0, 3, 0)
			(pop.material_override as ShaderMaterial).set_shader_parameter("age", clampf((now - FORGE + 0.08) / 0.78, 0.0, 1.0))
		once(e, "duc", FORGE, func() -> void:
			arena.sound("chuong", hub, 0.35)
			arena.sound("no", hub, 0.6)
			arena._quake(at, 2.0)
			a.warn(by, at, R, HIT - FORGE)
			arena._ring(hub, f, 60.0, 0.8, false)
			for i in 46:
				s.bit(4, hub + s._ball(6.0), s._ball(1.0).normalized() * randf_range(8.0, 30.0), 1.1, 1.0, 0.05, JADE, 1.4))
		# ấn thành hình, xoay chậm rồi giáng
		var born := smoothstep(FORGE - 0.02, FORGE + 0.22, now)
		var fall := pow(clampf((now - DROP) / (HIT - DROP), 0.0, 1.0), 2.6)
		var size := SIZE * lerpf(0.7, 1.0, born)
		var lift := 2.0 * smoothstep(DROP - 0.35, DROP, now)
		var shake := s._ball(0.25) * smoothstep(FORGE + 0.3, DROP, now) * (1.0 - fall)
		var over := (hub - Vector3(0, 9, 0)).lerp(at + Vector3(0, HIGH - 9.0, 0), smoothstep(FORGE + 0.10, DROP - 0.10, now))
		var pos := (over + Vector3(0, lift, 0)).lerp(at - Vector3(0, 0.7, 0), fall) + shake
		seal.visible = now > FORGE and now < HIT + 1.55
		seal.transform = Transform3D((Basis(Vector3.UP, yaw + 0.9 * (1.0 - smoothstep(FORGE, DROP, now)))).scaled(Vector3.ONE * size), pos)
		seal.set_instance_shader_parameter("hot", smoothstep(FORGE, DROP, now) * (1.0 - 0.7 * smoothstep(HIT + 0.2, HIT + 1.2, now)))
		seal.set_instance_shader_parameter("fade", 1.0 - smoothstep(HIT + 0.85, HIT + 1.5, now))
		glow(c, at + Vector3(0, 4, 0), 30.0, 0.35 * smoothstep(FORGE, DROP, now) * float(now < HIT) * show + 1.0 * exp(-maxf(now - HIT, 0.0) * 1.5) * float(now > HIT), Color(0.60, 1.0, 0.70) if now < HIT else Color(1.0, 0.66, 0.32))
		flash(c, 0.6 * exp(-absf(now - FORGE) * 8.0) + 0.9 * exp(-absf(now - HIT) * 8.0), Color(0.90, 1.0, 0.86))
		if now > FORGE and now < HIT:
			for d in a.inside(by, at, R, 14.0):
				if d is Player:
					(d as Player).slow(0.2)
			for i in 2:
				var x := randf() * TAU
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(1, at + o * R * randf_range(0.5, 1.0) + Vector3(0, 0.3, 0), o * randf_range(8.0, 15.0), 0.9, 1.0, 3.4, Color(0.66, 0.66, 0.58, 0.45), 2.4)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "roi", DROP, func() -> void: arena.sound("palm", hub, 0.4))
		once(e, "dap", HIT, func() -> void:
			qy._quake_land(at, yaw, R, SIZE)
			for d in a.inside(by, at, R, 12.0):
				if s._strike(d, by, ID, 100.0 * k0, Vector3.DOWN, true) and d is Player:
					(d as Player).press_down(0.9))
		once(e, "end", HIT + 0.30, func() -> void:
			e.erase("danger")
			finish(c, ID, at, R * 0.75, 76.0, 20.0, 46.0, Color(1.0, 0.84, 0.50), null))
	)
	s._danger(s0, at, Vector3.UP, 0.0, R)
