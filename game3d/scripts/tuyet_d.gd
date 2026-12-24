class_name TuyetD
extends RefCounted
## Năm tuyệt kỹ đợt bốn: Thân Ngoại Hóa Thân, Hỗn Nguyên Kim Đấu, Tam Đầu Lục Tí, Kiếm Ti Thiên La, Túy Tiên Chú.

const T := Spells.DOWN_T
const GOLD := Color(1.0, 0.76, 0.34)
const JADE := Color(0.66, 0.90, 1.0)

var s: Spells
var a: Dao
var arena: Arena
var th: ThanThong
var u: Ults
var m := {}
var g := {}


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	arena = sp.arena
	th = sp.than
	u = sp.ults
	m["ti"] = th._mat("kim_quang", {"tint": Color(0.50, 0.82, 1.0), "flow": 10.0})
	m["ruou"] = th._mat("kim_quang", {"tint": Color(1.0, 0.72, 0.36), "flow": 14.0})
	m["dau"] = th._mat("kim_dau")
	m["hut"] = th._mat("cot", {"tint": Color(1.0, 0.72, 0.36), "speed": -1.6})
	m["ho_lo"] = th._mat("ho_lo_tien")
	m["lua"] = th._mat("cot_lua", {"tint": Color(1.0, 0.92, 0.70)})
	m["kiem"] = th._mat("than_binh", {"tex": load("res://assets/hero/bach_y_mau.png")})
	for i in 3:
		m["than%d" % i] = th._mat("than_binh", {"tex": load("res://assets/hero/bach_y_mau.png"), "low": 0.56, "hue": [Vector3(1.0, 1.0, 1.0), Vector3(1.0, 0.66, 0.50), Vector3(0.80, 0.94, 0.92)][i]})
	_bowl_mesh()


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"than_ngoai": _clones(by, dir, t)
		&"kim_dau": _bowl(by, dir, t)
		&"tam_dau": _six_arms(by)
		&"kiem_ti": _threads(by, dir, t)
		&"tuy_tien": _drunk(by, dir, t)


## Chậu vàng miệng ngửa, rộng 1 (bán kính), cao 0.8; mặt trong là lòng chậu.
func _bowl_mesh() -> void:
	var st := a._st()
	const N := 48
	var rows := [[0.0, 0.0, 0.0], [0.42, 0.0, 0.0], [0.46, 0.05, 0.0], [0.44, 0.10, 0.0], [0.62, 0.20, 0.0], [0.78, 0.36, 0.0], [0.88, 0.54, 0.0], [0.93, 0.70, 0.0], [1.02, 0.74, 0.0], [1.04, 0.80, 0.0], [0.96, 0.82, 0.0], [0.90, 0.78, 0.0],
		[0.89, 0.77, 1.0], [0.84, 0.56, 1.0], [0.74, 0.38, 1.0], [0.56, 0.22, 1.0], [0.30, 0.13, 1.0], [0.0, 0.11, 1.0]]
	for i in rows.size():
		for k in N + 1:
			var x := TAU * k / N
			st.set_color(Color(rows[i][2], 0, 0))
			st.set_uv(Vector2(float(k) / N, i / float(rows.size() - 1)))
			st.add_vertex(Vector3(sin(x) * rows[i][0], rows[i][1], cos(x) * rows[i][0]))
	for i in rows.size() - 1:
		for k in N:
			var o := i * (N + 1) + k
			for j: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(j)
	st.generate_normals()
	g["dau"] = st.commit()


func _shade(h: Hero, fade: float, key := "fade") -> void:
	for c in h.cloth:
		c.set_instance_shader_parameter(key, fade)
	h.sword.set_instance_shader_parameter(key, fade)


func _body(mat: Material, size: float) -> Hero:
	var h := s.quyet._ghost(mat, size)
	for x in h._arcs:
		x.visible = false
	return h


# ---------- Thân Ngoại Hóa Thân ----------

## Tám hóa thân vây quanh địch, lần lượt lướt xuyên qua mà chém, rồi nhập làm một pháp thân khổng lồ bổ xuống.
func _clones(by: Player, dir: Vector3, t: Node3D) -> void:
	const N := 8
	const RING := 8.5
	const GO := 0.95
	const STEP := 0.19
	const DASH := 0.22
	const MERGE := 2.65
	const HIT := 3.45
	const LIFE := 4.9
	const BIG := 9.5
	const R := 5.8
	var at := s._spot(by, dir, t, 24.0)
	var f := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	arena.gloom(LIFE)
	arena.sound("gio", by.aim(), 1.2)
	arena.sound("ngoc", by.aim(), 0.8)
	if by == arena.me:
		by.rig.gaze(HIT + 0.7, 2.1, 0.0)
	by.hero.full("Gio_Kiem", 1.1)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.66)
	scr.set_shader_parameter("flash_tint", Vector3(0.66, 0.88, 1.0))
	var men: Array = []
	for i in N:
		men.append({"body": null, "trail": s.phap_b._strip(m["ti"]), "x": TAU * i / N})
		nodes.append(men[i]["trail"])
	var st0 := {"at": at, "cut": 0, "god": null}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < GO:
			e["t"] = LIFE
			return
		var c: Vector3 = st0["at"]
		if now < HIT - 0.55 and is_instance_valid(t) and t.alive():
			var to: Vector3 = t.global_position - c
			to.y = 0.0
			c += to.limit_length((30.0 if now < 0.4 else 3.0) * dt)
			c = s.ground(by.global_position + Vector3(c.x - by.global_position.x, 0, c.z - by.global_position.z).limit_length(26.0))
			st0["at"] = c
		var made := false
		for i in N:
			var x: Dictionary = men[i]
			if x["body"] == null:
				if made or now < 0.10 + 0.05 * i:
					continue
				made = true
				x["body"] = _body(th.m["anh"], 1.7)
				_shade(x["body"], 1.0, "cold")
				(e["nodes"] as Array).append(x["body"])
			var h: Hero = x["body"]
			var o := Vector3(sin(x["x"]), 0, cos(x["x"]))
			var hit := GO + STEP * i
			var k := smoothstep(0.0, 1.0, clampf((now - hit) / DASH, 0.0, 1.0))
			# từ người ra chiêu tỏa ra vòng vây, rồi lướt xuyên tâm sang bờ bên kia
			var spread := smoothstep(0.10 + 0.05 * i, 0.55 + 0.05 * i, now)
			var p := by.global_position.lerp(c + o * RING, spread) if now < hit else c + o * RING * (1.0 - 2.0 * k)
			var lift := 0.0
			var out := 1.0
			if now > MERGE:                  # bay vút lên, nhập vào pháp thân
				var w := smoothstep(MERGE, MERGE + 0.42, now)
				p = p.lerp(c - f * 5.0, w)
				lift = 11.0 * w
				out = 1.0 - smoothstep(0.55, 1.0, w)
			p = s.ground(p) + Vector3(0, lift, 0)
			var look := -o
			h.transform = Transform3D(Basis(Vector3.UP, atan2(look.x, look.z)).scaled(Vector3.ONE * 1.7), p)
			if now >= hit - 0.10 and not x.has("swing"):
				x["swing"] = true
				h.slash(i % 3, true)
			h.drive(look * (16.0 if k > 0.0 and k < 1.0 else 0.0), lift < 0.1, dt)
			_shade(h, smoothstep(0.10 + 0.05 * i, 0.40 + 0.05 * i, now) * out)
			var tr: MeshInstance3D = x["trail"]
			tr.visible = now >= hit and now < hit + 0.6
			if tr.visible:
				var y := Vector3(0, 1.7, 0)
				s.phap_b._band(tr, PackedVector3Array([p + y, p.lerp(c + o * RING, 0.33) + y, p.lerp(c + o * RING, 0.66) + y, s.ground(c + o * RING) + y]), PackedFloat32Array([1.1, 0.9, 0.5, 0.0]))
				tr.set_instance_shader_parameter("fade", 1.0 - smoothstep(0.1, 0.6, now - hit))
			if k >= 0.5 and i >= int(st0["cut"]):
				st0["cut"] = i + 1
				arena.sound("sword", c, 1.0 + 0.05 * i)
				s.quyet._wave_cut(c + Vector3(0, 1.2, 0) - look * 1.5, look, randf_range(-0.8, 0.8), 6.4, JADE, 14.0, 0.30)
				for d in a.inside(by, c, 3.0, 5.0):
					s._strike(d, by, &"than_ngoai", 8.0, look, false, true)
					for j in 6:
						s.bit(4, d.aim(), look * 6.0 + s._ball(4.0), 0.5, 0.26, 0.03, Color(JADE, 1.0), 1.4)
		# pháp thân do tám hóa thân nhập lại
		if now > MERGE:
			if st0["god"] == null:
				var big := _body(th.m["anh"], BIG)
				_shade(big, 1.0, "cold")
				(e["nodes"] as Array).append(big)
				st0["god"] = big
				big.full("Gio_Kiem", 1.5)
				arena.sound("chuong", c, 0.5)
				a.warn(by, c, R, HIT - MERGE)
			var god: Hero = st0["god"]
			var w := smoothstep(MERGE + 0.15, MERGE + 0.55, now)
			god.transform = Transform3D(Basis(Vector3.UP, atan2(f.x, f.z)).scaled(Vector3.ONE * BIG), s.ground(c - f * 6.6) + Vector3(0, -0.8 + 2.0 * w * (1.0 - smoothstep(HIT - 0.12, HIT, now)), 0))
			if now >= HIT - 0.16 and not e.has("chop"):
				e["chop"] = true
				god.slash(2, false)
			god.drive(Vector3.ZERO, true, dt)
			_shade(god, 0.95 * w * (1.0 - smoothstep(HIT + 0.45, LIFE - 0.1, now)))
		if now < HIT:
			s._danger(e, c, Vector3.UP, 0.0, R if now > MERGE - 0.2 else 3.4)
			return
		scr.set_shader_parameter("flash", 0.30 * exp(-(now - HIT) * 6.0))
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("sword", c, 0.4)
		arena.sound("giang", c, 0.8)
		arena._quake(c, 1.5)
		for i in 3:
			s.quyet._wave_cut(c - f * 4.0 + Vector3(0, 4.0, 0), f, PI * 0.5 + 0.10 * (i - 1), 15.0 - 2.0 * i, JADE, 20.0, 0.55, 0.03 * i)
		arena._ring(c + Vector3(0, 0.4, 0), Vector3.UP, R * 3.2, 0.55)
		s._lamp(c + Vector3(0, 3, 0), JADE, 6.0, 0.6)
		s._patch(c, R * 1.3, s._mats["nut"], 5.0)
		s._dust(c, R * 0.8, 18)
		s._debris(c, R * 0.6, 20)
		s._crush(by, &"than_ngoai", c, R, 62.0)
		s._wave(by, &"than_ngoai", c, 12.0, 16.0)
		s._linger(by, &"than_ngoai", c, R * 0.6, 1.0, 4.0))
	s._danger(s0, at, Vector3.UP, 0.0, 3.4)


# ---------- Hỗn Nguyên Kim Đấu ----------

## Chậu vàng úp ngược giữa trời hút địch về, chụp xuống nhốt lại và khóa chiêu, rồi lật lên nổ tung.
func _bowl(by: Player, dir: Vector3, t: Node3D) -> void:
	const DROP := 1.75
	const BOOM := 3.75
	const LIFE := 5.2
	const R := 6.0
	const PULL := 13.0
	const TICK := 0.4
	var at := s._spot(by, dir, t, 24.0)
	s._omen(by, at, 0.0, LIFE - T, a.m["may_gio"], 6.0)
	arena.sound("chuong", at, 0.4)
	if by == arena.me:
		by.rig.gaze(BOOM + 0.7, 2.2, 0.07)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, DROP)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.72)
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.78, 0.38))
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.70, 0.30))
	var pot := s._node(g["dau"], m["dau"], at, true)
	pot.extra_cull_margin = 12.0
	var cone := s._node(a.g["cot"], m["hut"], at)
	var wind := s._node(a.g["gio_xoay"], m["hut"], at)
	nodes.append_array([pot, cone, wind])
	var st0 := {"tick": DROP + 0.3}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < DROP - 0.3:
			e["t"] = LIFE
			return
		var show := smoothstep(0.05, 0.55, now)
		var fall := pow(clampf((now - DROP + 0.22) / 0.22, 0.0, 1.0), 2.2)
		var after := maxf(now - DROP, 0.0)
		var boom := maxf(now - BOOM, 0.0)
		var up := smoothstep(0.0, 0.5, boom)
		var high := lerpf(lerpf(20.0, 13.5, smoothstep(0.0, 1.0, now)), 6.3, fall) + 9.0 * up
		var jolt := s._ball(0.10) * (exp(-after * 5.0) * float(now > DROP) + 0.8 * smoothstep(BOOM - 0.7, BOOM, now) * float(boom <= 0.0))
		# úp ngược: miệng chậu quay xuống
		var roll := PI + 0.10 * sin(now * 3.0) * (1.0 - fall) - 2.6 * up
		pot.transform = Transform3D(Basis(a._right(u._flat(at - by.global_position + Vector3(0.01, 0, 0))), roll) * Basis(Vector3.UP, now * (1.8 + 2.0 * up)) * Basis.from_scale(Vector3(R * 1.16, 8.0, R * 1.16)), at + Vector3(0, high, 0) + jolt)
		pot.set_instance_shader_parameter("fade", show * (1.0 - smoothstep(0.55, LIFE - BOOM - 0.1, boom)))
		pot.set_instance_shader_parameter("hot", 0.25 + 0.6 * smoothstep(0.4, DROP, now) * (1.0 - fall) + 1.3 * smoothstep(BOOM - 1.2, BOOM, now) * (1.0 - up))
		var suck := smoothstep(0.35, 0.8, now) * (1.0 - fall)
		cone.transform = Transform3D(Basis.from_scale(Vector3(R * 0.95, maxf(high - 6.5, 0.1), R * 0.95)), at)
		cone.set_instance_shader_parameter("fade", 0.35 * suck)
		wind.transform = Transform3D(Basis(Vector3.UP, now * 6.0) * Basis.from_scale(Vector3(R * 0.55, maxf(high - 6.0, 0.1), R * 0.55)), at)
		wind.set_instance_shader_parameter("fade", 0.45 * suck)
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 6.0, at.z, 13.0))
		scr.set_shader_parameter("fire_k", 0.35 * show * (1.0 - up))
		scr.set_shader_parameter("flash", 0.18 * exp(-after * 6.0) * float(now > DROP) + 0.32 * exp(-boom * 6.0) * float(boom > 0.0))
		if now < DROP:
			s._danger(e, at, Vector3.UP, 0.0, R)
			if now > 0.45:
				for d in a.inside(by, at, PULL, 14.0):
					if d is Player:
						var to: Vector3 = at - d.global_position
						to.y = 0.0
						if to.length() > 1.0:
							(d as Player).drag(to.normalized() * lerpf(4.0, 2.2, to.length() / PULL))
				for j in 3:
					var x := randf() * TAU
					var o := Vector3(sin(x), 0, cos(x))
					s.bit(4 if j > 0 else 1, s.ground(at + o * randf_range(3.0, PULL)) + Vector3(0, 0.4, 0), -o * 7.0 + Vector3(0, 9.0, 0), 1.0, 0.35 if j > 0 else 0.8, 0.05 if j > 0 else 2.0, Color(1.0, 0.82, 0.46, 1.0 if j > 0 else 0.35), 0.2)
			return
		if not e.has("shut"):
			e["shut"] = true
			arena.sound("chuong", at, 0.32)
			arena.sound("giang", at, 0.8)
			arena._quake(at, 1.3)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, R * 2.8, 0.5, true)
			s._dust(at, R, 20)
			s._patch(at, R * 1.3, s._mats["nut"], 5.0)
			s._crush(by, &"kim_dau", at, R, 34.0)
			for d in a.inside(by, at, R, 9.0):
				if d is Player:
					(d as Player).mute(3.5)
		if boom <= 0.0:
			# trong chậu: không bước ra được, chiêu thức bị khóa, linh lực bị mài
			for d in a.inside(by, at, R + 0.6, 9.0):
				if d is Player:
					var to: Vector3 = at - d.global_position
					to.y = 0.0
					if to.length() > R - 1.6:
						(d as Player).drag(to.normalized() * 6.5)
			if now >= st0["tick"]:
				st0["tick"] += TICK
				arena.sound("chuong", at, randf_range(1.4, 1.8))
				for d in a.inside(by, at, R, 9.0):
					s._strike(d, by, &"kim_dau", 7.0, Vector3.ZERO, false, true)
			return
		if e.has("go"):
			return
		e["go"] = true
		arena.sound("no", at, 0.6)
		arena.sound("chuong", at, 0.6)
		arena._quake(at, 1.5)
		for i in 4:
			arena._ring(at + Vector3(0, 0.4 + 0.9 * i, 0), Vector3.UP, R * (3.0 - 0.4 * i), 0.5 + 0.06 * i, i % 2 == 0)
		s._lamp(at + Vector3(0, 3, 0), GOLD, 6.0, 0.7)
		for j in 80:
			var x := randf() * TAU
			s.bit(4, at + Vector3(0, 0.8, 0), Vector3(sin(x) * randf_range(3, 12), randf_range(5.0, 19.0), cos(x) * randf_range(3, 12)), 1.3, 0.55, 0.05, Color(1.0, 0.82, 0.42, 1.0), 1.0)
		s._crush(by, &"kim_dau", at, R, 48.0)
		s._wave(by, &"kim_dau", at, 13.0, 14.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Tam Đầu Lục Tí ----------

## Pháp tướng ba đầu sáu tay hiện sau lưng chín giây: tự chém kẻ đứng gần, mình đánh thường thì pháp tướng chém theo, nhanh gấp ba.
func _six_arms(by: Player) -> void:
	const LIFE := 9.0
	const RISE := 0.75
	const SIZE := 3.7
	const REACH := 9.0
	const SLOW := 1.05               # tự chém
	const QUICK := 0.30              # đánh theo tay người
	var at := by.global_position
	arena.gloom(2.4)
	arena.sound("gam", at, 0.7)
	arena.sound("chuong", at, 0.5)
	if by == arena.me:
		by.rig.gaze(1.9, 2.4, 0.05)
	by.hero.full("Gio_Kiem", 1.1)
	var nodes: Array = []
	th._dusk(nodes, 2.6, 0.60)
	var halo := s._node(a.g["tam"], th._mat("hao_quang", {"tint": GOLD}), at)
	halo.extra_cull_margin = 20.0
	nodes.append(halo)
	var hold: Array[float] = []        # lần cuối từng thân giơ kiếm thủ thế
	var st0 := {"body": [], "next": RISE + 0.35, "n": 0, "combo": 0.0, "dir": Vector3(sin(by.face), 0, cos(by.face)), "p": at}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead:
			e["t"] = LIFE
			return
		var body: Array = st0["body"]
		if body.size() < 3 and now > 0.08 * (body.size() + 1):
			var h := _body(m["than%d" % body.size()], SIZE)
			(e["nodes"] as Array).append(h)
			h.sword.visible = true
			h.sword.material_override = m["kiem"]
			h.sword.scale = Vector3.ONE * 1.5
			body.append(h)
			hold.append(-9.0)
		var foe: Node3D = null
		var best := REACH
		for d: Node3D in s._others(by):
			var far := Vector2(d.global_position.x - by.global_position.x, d.global_position.z - by.global_position.z).length()
			if far < best:
				best = far
				foe = d
		var want := Vector3(sin(by.face), 0, cos(by.face))
		if foe != null:
			want = u._flat(foe.global_position - by.global_position + st0["dir"] * 0.01)
		var way: Vector3 = st0["dir"]
		if want.dot(way) > -0.95:
			way = (way + (want - way) * (1.0 - exp(-8.0 * dt))).normalized()
		else:
			way = want
		st0["dir"] = way
		var up := smoothstep(0.15, RISE, now)
		var out := 1.0 - smoothstep(LIFE - 0.7, LIFE - 0.05, now)
		var p: Vector3 = st0["p"]
		p = p.lerp(by.global_position - way * 0.7, 1.0 - exp(-10.0 * dt))
		st0["p"] = p
		var base := p + Vector3(0, 2.3 - 0.56 * SIZE - 2.0 * (1.0 - up) + 0.15 * sin(now * 2.0), 0)
		if by == arena.me and not by.flying:
			by.rig.far = lerpf(1.0, 2.1, up * out)
		for i in body.size():
			var h: Hero = body[i]
			var yaw: float = atan2(way.x, way.z) + [0.0, 1.15, -1.15][i]
			var x := Basis(Vector3.UP, yaw)
			h.transform = Transform3D(x.scaled(Vector3.ONE * SIZE), base + x * Vector3(0, 0, 0.10 * SIZE * float(i > 0)))
			if now - hold[i] > 2.2:
				hold[i] = now + 0.25 * i
				h.full("Gio_Kiem", 0.45)
			h.drive(Vector3.ZERO, true, dt)
			_shade(h, up * out)
			_shade(h, 0.10 + 0.5 * exp(-now * 2.0) + 0.5 * exp(-(now - e.get("bang", -9.0)) * 7.0), "power")
		var c := base + Vector3(0, 1.55 * SIZE, 0) - way * 1.3
		halo.transform = Transform3D(Basis.looking_at(way) * Basis(Vector3.BACK, now * 0.5) * Basis.from_scale(Vector3.ONE * SIZE * 0.72 * up), c)
		halo.set_instance_shader_parameter("fade", 0.75 * up * out)
		if randf() < 0.6:
			s.bit(4, p + Vector3(randf_range(-2.0, 2.0), randf_range(2.5, 6.0), 0) + way * randf_range(0.0, 2.0), Vector3(0, 2.2, 0), 0.9, 0.30, 0.04, Color(1.0, 0.80, 0.42, 1.0), 0.5)
		if now > RISE and not e.has("land"):
			e["land"] = true
			e.erase("danger")
			arena.sound("giang", by.global_position, 1.0)
			arena._quake(by.global_position, 1.0)
			arena._ring(by.global_position + Vector3(0, 0.3, 0), Vector3.UP, REACH * 2.0, 0.5, true)
			s._dust(by.global_position, 3.0, 12)
			s._patch(by.global_position, 4.5, s._mats["nut"], 4.0)
			for d in a.inside(by, by.global_position, 7.0, 6.0):
				s._strike(d, by, &"tam_dau", 26.0, u._flat(d.global_position - by.global_position + way * 0.01) + Vector3(0, 0.4, 0), true)
		if now < RISE:
			return
		# người vừa vung kiếm thì sáu tay chém theo ngay
		if by._combo_t > float(st0["combo"]) + 0.2 and now > RISE + 0.2:
			st0["next"] = minf(st0["next"], now + 0.05)
			st0["fast"] = 2
		st0["combo"] = by._combo_t
		if now >= st0["next"] and foe != null and now < LIFE - 0.6:
			var n: int = st0["n"]
			st0["n"] = n + 1
			var left: int = st0.get("fast", 0)
			st0["fast"] = maxi(left - 1, 0)
			st0["next"] = now + (QUICK if left > 0 else SLOW)
			e["bang"] = now
			var h: Hero = body[n % 3]
			h.slash(n % 3, false)
			hold[n % 3] = now - 1.5
			var goal := foe.global_position
			arena.sound("sword", goal, 0.55 + 0.1 * (n % 3))
			s.quyet._wave_cut(p + way * 2.0 + Vector3(0, 2.8, 0), (way * 5.0 + Vector3(0, -1.4, 0)).normalized(), [1.2, -0.6, 0.35][n % 3], 8.0, GOLD, 16.0, 0.34)
			s._dust(goal, 1.2, 4)
			arena._quake(goal, 0.25)
			for d in a.inside(by, goal, 2.6, 6.0):
				s._strike(d, by, &"tam_dau", 11.5 if left <= 0 else 8.0, way, false, true)
				for j in 6:
					s.bit(4, d.aim(), way * 5.0 + s._ball(4.0), 0.5, 0.28, 0.03, Color(1.0, 0.82, 0.42, 1.0), 1.4), func() -> void:
		if by == arena.me and not by.flying:
			by.rig.far = 1.0)
	s._danger(s0, at, Vector3.UP, 0.0, 7.0)


# ---------- Kiếm Ti Thiên La ----------

## Mười hai phi kiếm cắm thành vòng, tơ kiếm giăng kín thành lồng trời rồi siết dần vào giữa.
func _threads(by: Player, dir: Vector3, t: Node3D) -> void:
	const N := 12
	const WEB := 1.05                # tơ giăng xong
	const HIT := 3.15                # siết hết
	const LIFE := 4.5
	const R := 8.5
	const TICK := 0.35
	var at := s._spot(by, dir, t, 24.0)
	arena.gloom(LIFE)
	arena.sound("kiem_tran", at, 1.4)
	arena.sound("ngoc", at, 1.6)
	if by == arena.me:
		by.rig.gaze(HIT + 0.8, 2.0, -0.10)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, WEB + 0.4)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.80)
	scr.set_shader_parameter("flash_tint", Vector3(0.60, 0.86, 1.0))
	var blades: Array[MeshInstance3D] = []
	for i in N:
		var n := s._node(s.hop_a.sword, th._mat("than_kiem", {"qi": Vector3(0.62, 0.88, 1.0)}) if i == 0 else blades[0].material_override, at)
		n.extra_cull_margin = 4.0
		blades.append(n)
	nodes.append_array(blades)
	# tơ: 36 sợi, mỗi sợi nối hai điểm trên vòm; vẽ chung trong một lưới
	const LINES := 40
	var web := MeshInstance3D.new()
	web.mesh = ImmediateMesh.new()
	web.material_override = m["ti"]
	web.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	web.custom_aabb = AABB(Vector3.ONE * -400.0, Vector3.ONE * 800.0)
	s.add_child(web)
	nodes.append(web)
	var tie: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in LINES:
		var x := TAU * i / N
		var hop := rng.randi_range(3, 6)
		tie.append([x, 0.05 + 0.9 * rng.randf(), x + TAU * hop / N, 0.05 + 0.9 * rng.randf(), 0.35 + 0.015 * i])
	var st0 := {"tick": WEB + 0.2}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < WEB:
			e["t"] = LIFE
			return
		var shut := pow(smoothstep(WEB + 0.35, HIT, now), 1.4)
		var after := maxf(now - HIT, 0.0)
		var r := lerpf(R, 1.7, shut)
		var tall := lerpf(11.0, 4.0, shut)
		var out := 1.0 - smoothstep(0.05, 0.55, after)
		var spin := now * 0.5 + 2.2 * shut
		for i in N:
			var x := TAU * i / N + spin
			var o := Vector3(sin(x), 0, cos(x))
			var land := smoothstep(0.10 + 0.03 * i, 0.36 + 0.03 * i, now)
			var p := s.ground(at + o * maxf(r, 1.4) * 1.06) + Vector3(0, lerpf(26.0, 2.7 + 0.5 * shut, land * land), 0)
			var tip := (Vector3.DOWN - o * 0.22 * (1.0 - shut) * -1.0).normalized()
			blades[i].transform = Transform3D(Basis.looking_at(tip, o) * HinhDau.AHEAD * Basis.from_scale(Vector3(3.1, 2.2, 3.1)), p)
			blades[i].set_instance_shader_parameter("show", 9.0)
			blades[i].set_instance_shader_parameter("fade", land * out)
			blades[i].set_instance_shader_parameter("hot", 0.3 + 0.8 * shut)
			if land >= 0.98 and not e.has(i):
				e[i] = true
				arena.sound("kiem_tran", p, 1.3 + 0.05 * i)
				s._dust(s.ground(p), 0.6, 2)
		# vẽ tơ
		var im: ImmediateMesh = web.mesh
		im.clear_surfaces()
		if now > 0.4 and out > 0.01:
			var eye := a._eye_at()
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			var gy := arena.height(at.x, at.z)
			for i in LINES:
				var q: Array = tie[i]
				var grow := smoothstep(q[4], q[4] + 0.22, now)
				if grow <= 0.0:
					continue
				var p0 := Vector3(at.x + sin(q[0] + spin) * r, gy + 0.3 + q[1] * tall, at.z + cos(q[0] + spin) * r)
				var p1 := Vector3(at.x + sin(q[2] + spin) * r, gy + 0.3 + q[3] * tall, at.z + cos(q[2] + spin) * r)
				p1 = p0.lerp(p1, grow)
				var side := (p1 - p0).cross(eye - p0).normalized() * (0.10 + 0.07 * shut + 0.04 * sin(now * 20.0 + i))
				for v: Array in [[p0 - side, 0.0, 0.0], [p1 - side, 1.0, 0.0], [p1 + side, 1.0, 1.0], [p0 - side, 0.0, 0.0], [p1 + side, 1.0, 1.0], [p0 + side, 0.0, 1.0]]:
					im.surface_set_uv(Vector2(v[1] * 12.0 + i, v[2]))
					im.surface_add_vertex(v[0])
			im.surface_end()
		web.set_instance_shader_parameter("fade", out * (0.9 + 0.9 * shut))
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, maxf(r, 3.0) + 0.5)
			if now > WEB:
				for d in a.inside(by, at, R + 1.0, 7.0):
					if d is Player:            # chạm mép lồng thì tơ đẩy ngược vào
						var to: Vector3 = at - d.global_position
						to.y = 0.0
						if to.length() > r - 0.8 and to.length() < r + 1.2 and shut > 0.05:
							(d as Player).drag(to.normalized() * 4.6)
							(d as Player).slow(0.25)
				if now >= st0["tick"]:
					st0["tick"] += TICK
					arena.sound("sword", at, 1.9)
					for d in a.inside(by, at, maxf(r, 3.0) + 0.6, 7.0):
						if s._strike(d, by, &"kiem_ti", 8.0, Vector3.ZERO, false, true):
							for j in 5:
								s.bit(4, d.aim(), s._ball(5.0), 0.4, 0.22, 0.02, Color(JADE, 1.0), 1.4)
			return
		scr.set_shader_parameter("flash", 0.30 * exp(-after * 6.0))
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("kiem_tran", at, 0.5)
		arena.sound("sword", at, 0.5)
		arena._quake(at, 1.3)
		for i in 8:                         # tơ đứt tung ra tám phía thành kiếm khí
			var x := TAU * i / 8.0
			var o := Vector3(sin(x), 0, cos(x))
			s.quyet._wave_cut(at + Vector3(0, 1.4, 0), o, PI * 0.5 * float(i % 2) + 0.3, 5.5, JADE, 20.0, 0.45, 0.015 * i)
		for i in 3:
			arena._ring(at + Vector3(0, 0.5 + i, 0), Vector3.UP, 15.0 - 3.0 * i, 0.45)
		s._lamp(at + Vector3(0, 2, 0), JADE, 6.0, 0.5)
		s._patch(at, 5.0, s._mats["nut"], 4.0)
		for j in 60:
			s.bit(4, at + Vector3(0, 1.3, 0), s._ball(17.0), 0.8, 0.40, 0.03, Color(JADE, 1.0), 1.6)
		s._crush(by, &"kiem_ti", at, 5.0, 72.0)
		s._wave(by, &"kiem_ti", at, 11.0, 14.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Túy Tiên Chú ----------

## Uống cạn một hơi, mất một phần máu: hồ lô khổng lồ nghiêng giữa trời, rượu tiên đổ xuống bén lửa cháy cả sân.
func _drunk(by: Player, dir: Vector3, t: Node3D) -> void:
	const POUR := 1.35
	const FIRE := 2.05
	const LIFE := 5.0
	const R := 6.8
	const COST := 0.12
	const TALL := 15.0
	var at := s._spot(by, dir, t, 24.0)
	var f := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	var side := a._right(f)
	if not by is Khach:
		by.hp = maxf(by.hp - by.top * COST, 1.0)
	arena.gloom(LIFE)
	arena.sound("nuoc", by.aim(), 1.7)
	arena.sound("ngoc", by.aim(), 0.5)
	if by == arena.me:
		by.rig.gaze(FIRE + 1.2, 2.3, 0.12)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, FIRE)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.70)
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.62, 0.26))
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.56, 0.18))
	var pot := s._node(s._meshes["ho_lo"], m["ho_lo"], at, true)
	pot.extra_cull_margin = 20.0
	var cord := MeshInstance3D.new()
	cord.mesh = s._meshes["day"]
	cord.material_override = s._red()
	cord.scale = Vector3(1.0, 1.0, 1.0) * 1.0
	pot.add_child(cord)
	var word := Label3D.new()             # chữ Tửu thếp vàng giữa bụng hồ lô
	word.text = "Tửu"
	word.font = Hud.BRUSH
	word.font_size = 160
	word.pixel_size = 0.00095
	word.outline_size = 10
	word.outline_modulate = Color(0.20, 0.05, 0.01)
	word.modulate = Color(1.0, 0.82, 0.42)
	pot.add_child(word)
	nodes.append(pot)
	var falls: Array[MeshInstance3D] = []
	for i in 5:
		falls.append(s.phap_b._strip(m["ruou"]))
	nodes.append_array(falls)
	var flames: Array[MeshInstance3D] = []
	for i in 3:
		var n := s._node(a.g["gio_xoay"], (m["lua"] as ShaderMaterial).duplicate(), at)
		n.set_instance_shader_parameter("turn", i * 0.37)
		flames.append(n)
	nodes.append_array(flames)
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < POUR:
			e["t"] = LIFE
			return
		var show := smoothstep(0.05, 0.55, now)
		var tip := smoothstep(0.55, POUR, now)
		var gone := smoothstep(FIRE + 0.6, FIRE + 1.5, now)
		var neck := at + Vector3(0, 13.0, 0) + f * 1.0
		# hồ lô nghiêng miệng xuống, thân nằm chếch về phía xa để nhìn rõ
		var turn := Basis(side, -lerpf(0.25, 2.25, tip)) * Basis(Vector3.UP, 0.4 * sin(now))
		var size := TALL * lerpf(0.05, 1.0, show) * (1.0 - gone)
		pot.transform = Transform3D(turn.scaled(Vector3.ONE * maxf(size, 0.01)), neck + turn * Vector3(0, -0.98 * size, 0) + Vector3(0, 4.0 * gone, 0) + Vector3(0, 0.25 * sin(now * 2.5), 0))
		pot.set_instance_shader_parameter("hot", flow_hot(now, POUR, FIRE))
		var eye := pot.global_transform.affine_inverse() * a._eye_at()
		var toward := Vector3(eye.x, 0, eye.z).normalized()
		word.transform = Transform3D(Basis(Vector3.UP, atan2(toward.x, toward.z)) * Basis(Vector3.BACK, PI * tip), Vector3(0, 0.27, 0) + toward * 0.375)
		var flow := smoothstep(POUR - 0.15, POUR + 0.25, now)
		var stop := smoothstep(FIRE + 0.5, FIRE + 0.9, now)
		for i in 5:
			falls[i].visible = flow > 0.0 and stop < 1.0
			if not falls[i].visible:
				continue
			var x := TAU * i / 5.0 + now * 2.0
			var foot := s.ground(at + Vector3(sin(x), 0, cos(x)) * 1.7)
			var pts := PackedVector3Array()
			var w := PackedFloat32Array()
			for j in 14:
				var v := j / 13.0
				if v > flow or v < stop:
					continue
				var p := neck.lerp(foot, v)
				p.y = lerpf(neck.y, foot.y, pow(v, 1.35))
				p += side * 0.35 * sin(v * 8.0 - now * 9.0 + i)
				pts.append(p)
				w.append(0.75 + 0.9 * v)
			s.phap_b._band(falls[i], pts, w)
			falls[i].set_instance_shader_parameter("fade", 0.85)
		if flow > 0.4 and now < FIRE + 0.6:
			for j in 4:
				var x := randf() * TAU
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(2, at + Vector3(0, 0.6, 0), o * randf_range(4.0, 10.0) + Vector3(0, randf_range(3.0, 8.0), 0), 0.8, 0.45, 1.0, Color(1.0, 0.84, 0.52, 0.75), 0.8, 13.0)
		var burn := smoothstep(FIRE, FIRE + 0.25, now) * (1.0 - smoothstep(LIFE - 1.3, LIFE - 0.1, now))
		for i in 3:
			var wide: float = [R * 0.92, R * 0.62, R * 0.34][i]
			var tall: float = [4.5, 8.0, 13.0][i]
			flames[i].transform = Transform3D(Basis(Vector3.UP, now * (1.2 + 0.6 * i)) * Basis.from_scale(Vector3(wide, tall * (0.4 + 0.6 * burn), wide)), at)
			(flames[i].material_override as ShaderMaterial).set_shader_parameter("fade", burn * [0.75, 0.85, 1.0][i])
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 3.0, at.z, 15.0))
		scr.set_shader_parameter("fire_k", 0.25 * show * (1.0 - gone) + 0.85 * burn)
		scr.set_shader_parameter("flash", 0.34 * exp(-(now - FIRE) * 5.0) * float(now >= FIRE))
		if now < FIRE:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if burn > 0.3:
			for j in 2:
				var x := randf() * TAU
				s.bit(0, s.ground(at + Vector3(sin(x), 0, cos(x)) * R * sqrt(randf())) + Vector3(0, 0.3, 0), Vector3(0, randf_range(3.0, 6.0), 0), 0.7, 1.1, 0.4, Color(1.0, 0.66, 0.26, 0.8), 0.8)
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("lua", at, 0.6)
		arena.sound("no", at, 0.55)
		arena._quake(at, 1.6)
		for i in 3:
			arena._ring(at + Vector3(0, 0.4 + i, 0), Vector3.UP, R * (3.2 - 0.5 * i), 0.55, i % 2 == 0)
		s._lamp(at + Vector3(0, 3, 0), Color(1.0, 0.62, 0.26), 7.0, 1.2)
		s._patch(at, R * 1.35, s._mats["sem"], 6.0)
		s._debris(at, R * 0.6, 18)
		for j in 40:
			var x := randf() * TAU
			s.bit(0, at + Vector3(0, 0.6, 0), Vector3(sin(x) * randf_range(5, 13), randf_range(2.0, 12.0), cos(x) * randf_range(5, 13)), randf_range(0.6, 1.1), 1.8, 3.4, Color(1.0, 0.60, 0.22, 0.85), 1.8)
		s._crush(by, &"tuy_tien", at, R, 108.0)
		s._wave(by, &"tuy_tien", at, 14.0, 26.0)
		s._linger(by, &"tuy_tien", at, R * 0.9, 2.2, 7.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


## Vỏ hồ lô đỏ lên dần lúc rượu tuôn, tắt khi đã cạn.
static func flow_hot(now: float, from: float, to: float) -> float:
	return smoothstep(from - 0.4, from + 0.2, now) * (1.0 - smoothstep(to + 0.4, to + 1.0, now))
