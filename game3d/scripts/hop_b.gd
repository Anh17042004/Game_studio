class_name HopB
extends HopGoc
## Hợp kỹ, tập hai: thời gian, quỷ giới, tam tôn.

var emperor: Mesh = load("res://assets/skill/quy_de_than.res")
var claw: Mesh = load("res://assets/skill/ban_tay_vuot.res")
var palm: Mesh = load("res://assets/skill/ban_tay_phat.res")


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"van_co": _ages(by, dir, t)
		&"quy_trieu": _emperor(by, dir, t)
		&"hop_chuong": _palms(by, dir, t)


# ---------- Vạn Cổ Nhất Sát: Quang Âm Ngưng Đọng + Tam Thế Thân ----------

## Thời gian đứng lại, ba đời khổng lồ lần lượt lướt qua chém. Vết chém treo giữa trời, thời gian chảy lại thì nổ cùng lúc.
func _ages(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"van_co"
	const R := 11.0
	const STOP := 1.70                 # thời gian đứng
	const CUT := [2.05, 2.50, 2.95]
	const GO := 3.65                   # thời gian chảy lại
	const BIG := [11.0, 13.0, 16.0]
	const TINT := [Color(1.0, 0.60, 0.24), Color(0.45, 0.78, 1.0), Color(1.0, 0.96, 0.84)]
	var c := stage(by, dir, t, {"life": GO + 1.9, "back": 2.1, "tilt": 0.17, "cloud": a.m["may_gio"], "lift": 50.0,
		"deep": Vector3(0.012, 0.018, 0.032), "mist": Vector3(0.09, 0.13, 0.20), "shine": Vector3(0.60, 0.74, 0.95), "cast": Vector3(0.46, 0.52, 0.66)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var sky := s._node(tile, a.m["gio"], at - f * 30.0 + Vector3(0, 21.0, 0))
	sky.basis = s._face(f).scaled(Vector3.ONE * 21.0)
	sky.sorting_offset = -30.0
	var floor_ := {"n": s._patch(at, R + 3.0, a.m["gio"], GO + 0.9, 0.10)}
	c["nodes"].append(sky)
	var now_mat := mat("nay", "tam_the", {"kind": 1.0, "tex": load("res://assets/hero/bach_y_mau.png")})
	var who: Array[Hero] = []
	var from: Array[Vector3] = [at - side * 21.0 - f * 15.0, at + side * 22.0 - f * 15.0, at - f * 27.0]
	var to: Array[Vector3] = [at + side * 19.0 - f * 9.0, at - side * 19.0 - f * 10.0, at - f * 11.0]
	for i in 3:
		var h := s.quyet._ghost([s.quyet.m["xua"], s.quyet.m["sau"], now_mat][i], BIG[i])
		h.position = s.ground(from[i])
		h.rotation.y = atan2(-f.x, -f.z)
		who.append(h)
		c["nodes"].append(h)
	# bụi thời gian lơ lửng rồi đứng yên giữa không trung
	var hang: Array[Vector3] = []
	for i in 70:
		var x := randf() * TAU
		hang.append(Vector3(sin(x), 0, cos(x)) * sqrt(randf()) * 17.0 + Vector3(0, randf_range(0.5, 14.0), 0))
	var motes := s._many(s._meshes["da"], a.m["sao"], at, 70, 26.0)
	c["nodes"].append(motes)
	var cuts: Array[Dictionary] = []
	for j in 21:
		var i := j / 7
		var first := j % 7 == 0
		var n := s._node(arena._crescent(), s.quyet.m["luoi"], at)
		n.set_instance_shader_parameter("tint", Vector3(TINT[i].r, TINT[i].g, TINT[i].b))
		n.set_instance_shader_parameter("fade", 0.0)
		var turn: float = [0.5, -0.6, 0.0][i] + (0.0 if first else randf_range(-1.3, 1.3))
		var way := side.rotated(f, turn) * (1.0 if i != 1 else -1.0)
		var b := Basis(f.cross(-way).normalized(), f, -way).orthonormalized()
		var size := (13.0 if first else randf_range(4.5, 8.5))
		var p := at + Vector3(0, 6.0 if first else randf_range(1.5, 11.0), 0) + (Vector3.ZERO if first else side * randf_range(-8.0, 8.0) + f * randf_range(-4.0, 4.0))
		n.transform = Transform3D(b.scaled(Vector3.ONE * size), p - way * size * 0.2)
		cuts.append({"n": n, "b": b, "size": size, "p": n.position, "i": i, "at": CUT[i] + (0.0 if first else (j % 7) * 0.035), "way": way})
		c["nodes"].append(n)
	a.warn(by, at, R, STOP)
	var zone := {"at": at, "r": R + 2.0, "by": by, "on": false}
	a.lags.append(zone)
	var o0 := {"clock": 0.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var still := smoothstep(STOP - 0.12, STOP, now) * (1.0 - smoothstep(GO, GO + 0.15, now))
		c["scr"].set_shader_parameter("still", still * 0.80)
		flash(c, 0.6 * exp(-absf(now - STOP) * 12.0) + 0.9 * exp(-absf(now - GO) * 9.0) + 0.25 * (exp(-absf(now - CUT[0]) * 16.0) + exp(-absf(now - CUT[1]) * 16.0) + exp(-absf(now - CUT[2]) * 16.0)), Color(0.80, 0.90, 1.0))
		glow(c, at + Vector3(0, 5, 0), 26.0, 0.9 * exp(-maxf(now - GO, 0.0) * 2.0) * float(now > GO), Color(0.70, 0.85, 1.0))
		# kim quay vùn vụt, khựng lại, rồi quay bù
		o0["clock"] += dt * (lerpf(2.0, 11.0, smoothstep(0.2, 1.3, now)) * (1.0 - smoothstep(STOP - 0.35, STOP, now)) + (16.0 * exp(-maxf(now - GO, 0.0) * 2.0) if now > GO else 0.0))
		for n: Variant in [sky, floor_["n"]]:
			if is_instance_valid(n):
				n.set_instance_shader_parameter("turn", o0["clock"])
				n.set_instance_shader_parameter("fade", show * (0.85 + 0.5 * exp(-absf(now - STOP) * 6.0)))
		var drift := minf(now, STOP) + maxf(now - GO, 0.0) * 3.0
		for i in 70:
			var p := hang[i] + Vector3(sin(i * 1.7 + drift), drift * 0.9, cos(i * 2.3 + drift)) * 0.8
			motes.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(i + drift * 2.0, i * 2.0, 0)).scaled(Vector3.ONE * maxf(show * (0.07 + 0.09 * fmod(i * 0.37, 1.0)), 0.001)), p))
		once(e, "a", 0.05, func() -> void:
			arena.sound("khac", at, 0.8)
			arena.sound("chuong", at, 0.6))
		if now < STOP:
			s._danger(e, at, Vector3.UP, 0.0, R)
		zone["on"] = now >= STOP and now < GO
		if zone["on"]:
			for d in a.inside(by, at, R, 14.0):
				if d is Player:
					(d as Player).freeze(0.2)
				elif d is YeuThu:
					(d as YeuThu).freeze(0.2)
		once(e, "stop", STOP, func() -> void:
			e.erase("danger")
			arena.sound("khac", at, 0.5)
			arena._ring(at + Vector3(0, 1, 0), Vector3.UP, 46.0, 0.8, true))
		# ba đời: hiện ra từ mặt đồng hồ, lướt qua, để lại vết chém
		for i in 3:
			var h := who[i]
			var fade := smoothstep(0.35 + i * 0.25, 0.95 + i * 0.25, now) * (1.0 - smoothstep(GO + 0.2, GO + 1.0, now))
			for x in h.cloth:
				x.set_instance_shader_parameter("fade", fade)
			h.sword.visible = fade > 0.4
			var run := smoothstep(CUT[i] - 0.22, CUT[i] + 0.10, now)
			var pos := s.ground(from[i].lerp(to[i], run))
			var vel := (pos - h.position) / maxf(dt, 0.001)
			h.position = pos
			var look := u._flat(to[i] - from[i]) if now > CUT[i] - 0.35 and now < CUT[i] + 0.3 else f
			h.rotation.y = lerp_angle(h.rotation.y, atan2(look.x, look.z), 1.0 - exp(-14.0 * dt))
			h.drive(vel.limit_length(7.0) if run > 0.02 and run < 0.98 else Vector3.ZERO, true, dt)
			if run > 0.0 and run < 1.0:
				for j in 3:
					s.bit(4, pos + Vector3(0, randf_range(0.3, 1.7) * BIG[i], 0) + s._ball(3.0), s._ball(1.0), 1.0, 1.6, 0.1, TINT[i], 0.8)
			once(e, "ra%d" % i, CUT[i] - 0.30, func() -> void:
				h.slash([0, 1, 2][i], false)
				arena.sound("dash", pos, 0.5))
			once(e, "chem%d" % i, CUT[i], func() -> void:
				arena.sound("sword", at, [0.7, 0.55, 0.4][i])
				arena._quake(at, 0.9 + 0.5 * i))
		for q in cuts:
			var age: float = now - q["at"]
			var n: MeshInstance3D = q["n"]
			var burst := smoothstep(GO, GO + 0.08, now)
			var die := 1.0 - smoothstep(GO + 0.1, GO + 0.55, now)
			n.visible = age > 0.0 and die > 0.0
			if n.visible:
				n.set_instance_shader_parameter("fade", (0.26 + 1.3 * exp(-age * 7.0) + 0.06 * sin(now * 9.0 + q["size"]) + 0.55 * burst) * die)
				n.transform = Transform3D((q["b"] as Basis).scaled(Vector3.ONE * q["size"] * (0.8 + 0.2 * smoothstep(0.0, 0.1, age) + 0.7 * smoothstep(GO, GO + 0.5, now))), q["p"] + (q["way"] as Vector3) * 9.0 * maxf(now - GO, 0.0))
		once(e, "go", GO, func() -> void:
			zone["on"] = false
			arena.sound("khac", at, 0.7)
			arena.sound("re", at, 0.4)
			for q in cuts:
				for j in 4:
					s.bit(4, q["p"] + s._ball(q["size"] * 0.5), (q["way"] as Vector3) * randf_range(4.0, 18.0) + s._ball(5.0), 0.9, 0.7, 0.04, TINT[q["i"]], 1.4)
			for d in a.inside(by, at, R, 14.0):
				if s._strike(d, by, ID, 108.0 * k0, (d.global_position - at + Vector3(0, 0.6, 0)).normalized(), true) and d is Player:
					(d as Player).press_down(0.6))
		for i in 3:
			once(e, "cot%d" % i, GO + 0.06 * i, func() -> void: pillar(s.ground(at + side * [-6.0, 6.0, 0.0][i] - f * 2.0), 1.0, 22.0, 0.8, TINT[i]))
		once(e, "end", GO + 0.22, func() -> void: finish(c, ID, at, R * 0.75, 76.0, 18.0, 46.0, Color(0.72, 0.86, 1.0), th.m["nut_xanh"])), func() -> void: a.lags.erase(zone))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Quỷ Đế Lâm Triều: Vạn Quỷ Dạ Hành + Vĩnh Dạ Giáng Lâm ----------

## Đêm phủ kín, đoàn quỷ rạp mình, Quỷ Đế cao bằng núi trồi lên sau rặng cây và giáng tay xuống.
func _emperor(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"quy_trieu"
	const R := 10.0
	const BIG := 13.0
	const HAND := 8.5
	const RAISE := 1.75
	const HIT := 3.05
	const SURGE := HIT + 0.62
	const N := 56
	var c := stage(by, dir, t, {"life": 6.0, "back": 2.2, "tilt": 0.22, "cloud": u._m["may_tim"], "lift": 60.0,
		"deep": Vector3(0.010, 0.008, 0.020), "mist": Vector3(0.075, 0.055, 0.135), "shine": Vector3(0.42, 0.34, 0.78), "cast": Vector3(0.40, 0.38, 0.56)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var skin := mat("quy_de", "tuong", {"fire": Vector3(0.42, 0.16, 1.0), "rim_c": Vector3(0.95, 0.82, 1.75), "skin_a": Vector3(0.085, 0.095, 0.125), "skin_b": Vector3(0.42, 0.47, 0.54), "hair_a": Vector3(0.050, 0.046, 0.070), "hair_b": Vector3(0.50, 0.48, 0.62), "cloth_b": Vector3(0.34, 0.085, 0.20), "grain": 0.8})
	skin.set_shader_parameter("moon", Vector3(0, 0.62, 0) - f * 0.62 + side * 0.30)
	var king := s._node(emperor, skin, at)
	var hand := s._node(claw, skin, at)
	king.extra_cull_margin = 40.0
	var gate := s._node(tile, u._m["dia"], at)
	gate.sorting_offset = -30.0
	c["nodes"].append(gate)
	hand.extra_cull_margin = 40.0
	var seat := s.ground(at - f * 40.0)
	seat.y = minf(seat.y, 4.0)
	var army := s._many(a.g["quy"], a.m["quy"], at, N, 40.0)
	c["nodes"].append_array([king, hand, army])
	a.warn(by, at, R, HIT)
	var o0 := {"out": 0.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now, 0.96)
		var gone := smoothstep(c["life"] - 1.3, c["life"] - 0.2, now)
		var rise := smoothstep(0.35, 1.85, now)
		var heat := 0.25 + 0.75 * smoothstep(RAISE, RAISE + 0.5, now) * (1.0 - smoothstep(HIT + 0.8, HIT + 1.8, now))
		c["scr"].set_shader_parameter("night", 0.12 * show * (1.0 - smoothstep(HIT - 0.3, HIT, now)))
		var lean := smoothstep(HIT - 0.55, HIT, now) * (1.0 - 0.5 * smoothstep(HIT + 0.7, HIT + 1.6, now))
		var sway := sin(now * 1.3) * 0.02
		king.transform = Transform3D((s._face(-f) * Basis(Vector3.RIGHT, 0.10 + 0.20 * lean) * Basis(Vector3.BACK, sway)).scaled(Vector3.ONE * BIG), seat + Vector3(0, lerpf(-22.0, 26.0, rise) - 3.0 * lean, 0) + f * 5.0 * lean + s._ball(0.10 * (1.0 - rise) + 0.25 * exp(-absf(now - HIT) * 5.0)))
		king.set_instance_shader_parameter("fade", smoothstep(0.1, 1.0, now) * (1.0 - gone))
		gate.transform = Transform3D((s._face(f) * Basis(Vector3.BACK, now * 0.5)).scaled(Vector3.ONE * (34.0 * rise + 0.1)), seat - f * 14.0 + Vector3(0, 27.0, 0))
		gate.set_instance_shader_parameter("fade", 0.55 * rise * (1.0 - gone))
		king.set_instance_shader_parameter("power", heat)
		# tay: giơ cao lòng bàn tay về phía người xem, rồi úp xuống
		var lift := smoothstep(RAISE - 0.75, RAISE, now)
		var back := 0.14 * smoothstep(RAISE, HIT - 0.45, now)
		var slam := pow(clampf((now - (HIT - 0.42)) / 0.42, 0.0, 1.0), 2.4)
		var drag := smoothstep(HIT + 0.75, HIT + 1.7, now)
		var tilt := lerpf(-back, PI * 0.39, slam) - 0.4 * drag
		var high := seat + side * 16.0 + f * 13.0 + Vector3(0, lerpf(-16.0, 23.0, lift), 0)
		var low := at + Vector3(0, 4.4, 0) - f * 4.5
		var p := high.lerp(low, slam) + Vector3(0, 7.0 * sin(slam * PI), 0) + (Vector3(0, 12.0, 0) - f * 16.0) * drag
		hand.transform = Transform3D((s._face(-f) * Basis(Vector3.RIGHT, tilt) * Basis(Vector3.BACK, 0.20 * (1.0 - slam))).scaled(Vector3.ONE * HAND), p)
		hand.set_instance_shader_parameter("fade", smoothstep(0.7, 1.3, now) * (1.0 - smoothstep(HIT + 0.9, HIT + 1.7, now)))
		hand.set_instance_shader_parameter("power", heat)
		# đoàn quỷ đứng hai bên, rạp xuống khi Quỷ Đế hiện, rồi ùa vào
		var bow := smoothstep(1.15, 1.75, now) * (1.0 - smoothstep(HIT, HIT + 0.2, now))
		var rush := clampf((now - HIT - 0.12) / (SURGE - HIT - 0.12), 0.0, 1.0)
		for i in N:
			var sg := -1.0 if i % 2 == 0 else 1.0
			var row := i / 8
			var col := (i % 8) / 2
			var home := at + side * sg * (5.5 + col * 3.1 + 0.5 * sin(i * 3.1)) + f * (7.0 - row * 4.2)
			var y := 1.0 + 0.7 * sin(now * 2.2 + i * 1.9)
			var g := s.ground(home.lerp(at, rush * rush)) + Vector3(0, lerpf(y, 0.35, bow) - 4.0 * (1.0 - smoothstep(0.35 + row * 0.07, 0.9 + row * 0.07, now)), 0)
			var face := u._flat(at - home + side * 0.01) if rush > 0.0 else -f
			var big := 1.75 * show * (1.0 - smoothstep(0.85, 1.0, rush))
			army.multimesh.set_instance_transform(i, Transform3D((s._face(face) * Basis(Vector3.RIGHT, -0.85 * bow)).scaled(Vector3.ONE * maxf(big, 0.001)), g - at))
		glow(c, at + Vector3(0, 5, 0), 30.0, 0.22 * heat * show + 0.9 * exp(-maxf(now - HIT, 0.0) * 2.0) * float(now > HIT), Color(0.45, 0.22, 1.0))
		flash(c, 0.8 * exp(-absf(now - HIT) * 9.0) + 0.7 * exp(-absf(now - SURGE) * 9.0), Color(0.60, 0.42, 1.0))
		if now < SURGE:
			s._danger(e, at, Vector3.UP, 0.0, R)
		once(e, "ma", 0.10, func() -> void:
			arena.sound("ma", at, 0.6)
			arena.sound("sam", seat, 0.6))
		once(e, "gam", 1.1, func() -> void:
			arena.sound("gam", seat + Vector3(0, 20, 0), 0.4)
			arena._quake(at, 1.6))
		once(e, "giang", HIT - 0.42, func() -> void: arena.sound("gio", at, 0.5))
		o0["out"] += dt * 60.0 * show * (1.0 - gone)
		while o0["out"] > 1.0:
			o0["out"] -= 1.0
			var z := seat + side * randf_range(-34.0, 34.0) + f * randf_range(8.0, 20.0)
			if randf() < 0.45:
				s.bit(1, s.ground(z) + Vector3(0, randf_range(1.0, 7.0), 0), side * randf_range(-2.0, 2.0), 3.0, 12.0, 22.0, Color(0.13, 0.10, 0.24, 0.62), 0.2)
			else:
				s.bit(4, floor_at(at, 2.0, 18.0) + Vector3(0, 0.4, 0), Vector3(0, randf_range(1.5, 4.0), 0) + s._ball(0.8), 1.6, 0.34, 0.03, Color(0.45, 0.95, 0.80, 1.0) if randf() < 0.5 else Color(0.58, 0.30, 1.0, 1.0), 0.3)
		if now > RAISE and now < HIT and not a.inside(by, at, R, 14.0).is_empty():
			for d in a.inside(by, at, R, 14.0):
				if d is Player:
					(d as Player).slow(0.25)
		once(e, "hit", HIT, func() -> void:
			arena.sound("giang", at, 0.4)
			arena._quake(at, 3.2)
			s._patch(at, R * 1.2, u._m["dat"], 4.0, 0.06)
			s._debris(at, R * 0.6, 26)
			arena._ring(at + Vector3(0, 0.6, 0), Vector3.UP, 44.0, 0.8, true)
			for j in 46:
				var x := randf() * TAU
				var z := Vector3(sin(x), 0, cos(x))
				s.bit(1, at + z * 4.0 + Vector3(0, 0.6, 0), z * randf_range(9.0, 22.0) + Vector3(0, randf_range(0.5, 5.0), 0), 1.7, 2.6, 8.5, Color(0.22, 0.17, 0.34, 0.85), 2.2)
			for d in a.inside(by, at, R, 12.0):
				if s._strike(d, by, ID, 104.0 * k0, Vector3.DOWN, true) and d is Player:
					(d as Player).press_down(0.9)
					(d as Player).blind_t = 0.8)
		once(e, "end", SURGE, func() -> void:
			e.erase("danger")
			arena.sound("ma", at, 0.8)
			finish(c, ID, at, R * 0.75, 76.0, 18.0, 46.0, Color(0.60, 0.36, 1.0), th.m["nut_xanh"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Tam Tôn Hợp Chưởng: Cự Chưởng Trấn Thiên + Tam Tôn Lâm Phàm ----------

## Tay Tiên và tay Ma từ hai phía trời ép vào nhau, tay Phật từ trên úp xuống.
func _palms(by: Player, dir: Vector3, t: Node3D) -> void:
	const ID := &"hop_chuong"
	const R := 9.0
	const BIG := 9.5
	const CLAP := 2.75
	const HIT := 3.25
	const TINT := [Color(0.45, 0.80, 1.0), Color(1.0, 0.26, 0.10), Color(1.0, 0.76, 0.32)]
	var c := stage(by, dir, t, {"life": 5.6, "back": 2.3, "tilt": 0.20, "cloud": a.m["may_gio"], "lift": 60.0,
		"deep": Vector3(0.022, 0.020, 0.026), "mist": Vector3(0.17, 0.14, 0.14), "shine": Vector3(0.95, 0.74, 0.46), "cast": Vector3(0.54, 0.50, 0.52)})
	var at: Vector3 = c["at"]
	var f: Vector3 = c["f"]
	var side: Vector3 = c["side"]
	var k0: float = c["k"]
	var skins: Array[ShaderMaterial] = [
		mat("tay_tien", "tuong", {"mark": 2, "vein": 0.0, "gloss_skin": 0.7, "skin_a": Vector3(0.10, 0.20, 0.27), "skin_b": Vector3(0.55, 0.74, 0.80), "rim_c": Vector3(0.45, 0.80, 1.0), "fire": Vector3(0.30, 0.75, 1.0), "cloth_a": Vector3(0.10, 0.16, 0.24), "cloth_b": Vector3(0.62, 0.76, 0.88), "eye": Vector3(0.4, 0.9, 1.0), "hair_a": Vector3(0.10, 0.25, 0.30), "hair_b": Vector3(0.55, 0.85, 0.85), "grain": 0.18}),
		mat("tay_ma", "tuong", {"mark": 3, "vein": 1.0, "skin_a": Vector3(0.035, 0.022, 0.026), "skin_b": Vector3(0.24, 0.16, 0.16), "rim_c": Vector3(1.0, 0.22, 0.12), "fire": Vector3(1.0, 0.20, 0.04), "cloth_a": Vector3(0.018, 0.006, 0.008), "cloth_b": Vector3(0.20, 0.030, 0.030)}),
		mat("tay_phat", "tuong", {"mark": 1, "vein": 0.0, "gloss_skin": 1.0, "skin_a": Vector3(0.44, 0.215, 0.050), "skin_b": Vector3(1.30, 0.86, 0.32), "rim_c": Vector3(1.0, 0.74, 0.34), "fire": Vector3(1.0, 0.62, 0.20), "cloth_a": Vector3(0.10, 0.012, 0.010), "cloth_b": Vector3(0.52, 0.11, 0.045), "eye": Vector3(1.0, 0.35, 0.12), "hair_a": Vector3(0.10, 0.035, 0.015), "hair_b": Vector3(0.46, 0.18, 0.07), "grain": 0.18})]
	var hands: Array[MeshInstance3D] = []
	for i in 3:
		skins[i].set_shader_parameter("moon", Vector3(0, 0.70, 0) - f * 0.55)
		hands.append(s._node([palm, claw, palm][i], skins[i], at))
		hands[i].extra_cull_margin = 40.0
		c["nodes"].append(hands[i])
	var hub := at + Vector3(0, 9.0, 0)
	var seed_ := s._node(ball, a.m["loi_vang"], hub)
	c["nodes"].append(seed_)
	a.warn(by, at, R, HIT)
	var o0 := {"tick": T, "out": 0.0}
	var s0 := s._add(by, c["nodes"], c["life"], func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := dusk(c, now)
		var gone := smoothstep(HIT + 1.0, HIT + 1.9, now)
		var press := smoothstep(1.35, CLAP - 0.25, now) * 0.22 + 0.78 * pow(clampf((now - CLAP + 0.25) / 0.25, 0.0, 1.0), 2.0)
		var shut := pow(clampf((now - HIT + 0.35) / 0.35, 0.0, 1.0), 2.4)
		var charge := smoothstep(0.9, 1.8, now)
		for i in 3:
			var come := 1.0 - pow(1.0 - clampf((now - 0.15 - i * 0.18) / 0.95, 0.0, 1.0), 3.0)
			var b: Basis
			var p: Vector3
			if i < 2:
				# hai tay hai bên, lòng bàn tay hướng vào giữa, hơi ngửa về phía người xem
				var sg := -1.0 if i == 0 else 1.0
				var in_ := (-side * sg + f * lerpf(0.75, 0.0, press)).normalized()
				b = s._face(-in_) * Basis(Vector3.BACK, 0.22 * sg * (1.0 - press))
				p = at + side * sg * lerpf(20.0, 1.7, press) - f * lerpf(9.0, 0.0, press) + Vector3(0, lerpf(46.0, lerpf(12.0, 10.5, press), come), 0)
				p += side * sg * 26.0 * (1.0 - come)
				p += side * sg * 1.6 * smoothstep(HIT + 0.05, HIT + 0.5, now) + Vector3(0, 16.0 * gone, 0)
			else:
				# tay Phật từ trong mây hạ xuống, lòng bàn tay hướng ra trước rồi úp xuống
				b = s._face(-f) * Basis(Vector3.RIGHT, lerpf(-0.10, PI * 0.38, shut))
				p = (at - f * 21.0 + Vector3(0, lerpf(62.0, 25.0, come), 0)).lerp(at - f * 3.0 + Vector3(0, 23.0, 0), shut)
				p.y = lerpf(p.y, at.y + 5.0, smoothstep(HIT - 0.12, HIT, now)) + 22.0 * gone
			p += s._ball(0.22 * charge * (1.0 - gone))
			var big := BIG * (1.18 if i == 2 else 1.0)
			hands[i].transform = Transform3D(b.scaled(Vector3.ONE * big), p)
			hands[i].set_instance_shader_parameter("fade", come * (1.0 - gone) if i == 2 else come * (1.0 - smoothstep(CLAP + 0.10, HIT - 0.02, now)))
			hands[i].set_instance_shader_parameter("power", charge * (0.75 + 0.25 * sin(now * 9.0 + i)))
			once(e, "den%d" % i, 0.55 + i * 0.18, func() -> void:
				arena.sound("chuong", p, [0.9, 0.45, 0.6][i])
				arena._quake(at, 0.8))
			if charge > 0.1 and now < HIT:
				for j in 2:
					var o := p + b.z * big * 0.3 + s._ball(big * 0.35)
					s.bit(4, o, (hub - o) * randf_range(0.7, 1.3), 0.8, 0.7, 0.06, TINT[i], 0.4)
		seed_.scale = Vector3.ONE * maxf(1.6 * charge * (1.0 - smoothstep(CLAP - 0.05, CLAP, now)) * (1.0 + 0.12 * sin(now * 20.0)), 0.001)
		glow(c, hub, 28.0, 0.35 * charge * float(now < HIT) + 1.0 * exp(-maxf(now - HIT, 0.0) * 1.8) * float(now > HIT), Color(1.0, 0.72, 0.36))
		flash(c, 0.45 * exp(-absf(now - CLAP) * 10.0) + 0.9 * exp(-absf(now - HIT) * 8.0), Color(1.0, 0.86, 0.60))
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			if now > T:
				for d in a.inside(by, at, R, 12.0):
					if d is Player:
						var way: Vector3 = at - d.global_position
						(d as Player).drag(Vector3(way.x, 0, way.z).limit_length(1.0) * 3.6)
		if now > o0["tick"] and now < CLAP - 0.2:
			o0["tick"] += 0.45
			for d in a.inside(by, at, R, 12.0):
				s._strike(d, by, ID, 8.0 * k0, Vector3.UP, false, true)
		once(e, "clap", CLAP, func() -> void:
			arena.sound("no", hub, 0.6)
			arena.sound("chuong", hub, 0.35)
			arena._quake(at, 2.4)
			arena._ring(hub, side, 40.0, 0.7, false)
			arena._ring(hub, f, 34.0, 0.6, true)
			for j in 50:
				var x := randf() * TAU
				s.bit(4, hub, (f * sin(x) + Vector3.UP * cos(x)) * randf_range(10.0, 30.0) + side * randf_range(-3.0, 3.0), 0.9, 0.9, 0.05, TINT[j % 3], 1.6)
			for d in a.inside(by, at, R * 0.8, 14.0):
				if s._strike(d, by, ID, 62.0 * k0, Vector3.UP, true) and d is Player:
					(d as Player).bind(0.4))
		once(e, "end", HIT, func() -> void:
			e.erase("danger")
			for j in 40:
				var x := randf() * TAU
				var z := Vector3(sin(x), 0, cos(x))
				s.bit(1, at + z * 3.0 + Vector3(0, 0.6, 0), z * randf_range(9.0, 24.0) + Vector3(0, randf_range(0.5, 5.0), 0), 1.7, 2.4, 8.0, Color(0.72, 0.62, 0.48, 0.85), 2.2)
			finish(c, ID, at, R, 92.0, 20.0, 46.0, TINT[2], th.m["nut_vang"])))
	s._danger(s0, at, Vector3.UP, 0.0, R)
