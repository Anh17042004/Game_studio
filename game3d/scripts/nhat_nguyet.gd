class_name NhatNguyet
extends RefCounted
## Đại Nhật Lâm Trần: mặt trời rộng hơn ba mươi mét hạ xuống trước mặt địch.
## Nhật Nguyệt Vô Quang: hợp kỹ với Huyết Nguyệt, trăng máu nuốt mặt trời thành nhật thực.

const T := Spells.DOWN_T
const RIM := 0.30                  # rìa đĩa nằm ở đâu trên tấm quầng sáng (xem quang_nhat.gdshader)

var s: Spells
var a: Dao
var u: Ults
var th: ThanThong
var arena: Arena
var ball := SphereMesh.new()


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	u = sp.ults
	th = sp.than
	arena = sp.arena
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 72
	ball.rings = 36


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"dai_nhat": _sun(by, dir, t)
		&"nhat_thuc": _eclipse(by, dir, t)


## Đặt tấm quầng sáng vừa khít quanh quả cầu nhìn từ camera.
func _halo(n: MeshInstance3D, at: Vector3, r: float) -> void:
	var far := maxf(at.distance_to(a._eye_at()), r * 1.05)
	var seen := r / sqrt(1.0 - pow(r / far, 2.0))          # quả cầu gần mắt trông to hơn bán kính thật
	n.transform = Transform3D(a._to_eye(at).scaled(Vector3.ONE * seen / RIM), at)


func _beam(n: MeshInstance3D, from: Vector3, to: Vector3, r: float) -> void:
	var y := from - to
	var b := s._face(y.normalized()) * Basis(Vector3.RIGHT, -PI / 2.0)
	n.transform = Transform3D(b * Basis.from_scale(Vector3(maxf(r, 0.01), y.length(), maxf(r, 0.01))), to)


## Trời tối có mây cuộn nhuộm màu; trả về [màn phủ, nền trời].
func _sky(at: Vector3, f: Vector3, nodes: Array, deep: Vector3, mist: Vector3, shine: Vector3) -> Array:
	var scr := a._screen(nodes)
	scr.set_shader_parameter("far_tint", mist * 0.62)
	scr.set_shader_parameter("cast", Vector3(0.62, 0.42, 0.34))
	var sky := u._moon(at, f, nodes)
	var q: Node3D = nodes[-1]
	q.scale = Vector3(1.9, 1.6, 1.0)
	q.position += Vector3(0, 16.0, 0) - f * 12.0
	for k: Array in [["deep", deep], ["mist", mist], ["shine", shine]]:
		sky.set_shader_parameter(k[0], k[1])
	return [scr, sky]


# ---------- Đại Nhật Lâm Trần ----------

func _sun(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 11.0
	const STAY := 3.1
	const BIG := 16.0
	const LIFE := T + STAY + 1.5
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	s._omen(by, at, R, STAY + 1.0, u._m["may_do"], 34.0)
	if by == arena.me:
		by.rig.gaze(LIFE - 1.0, 2.2, 0.17)
	var f := -flat if by == arena.me else flat
	var nodes: Array = []
	var sky := _sky(at, f, nodes, Vector3(0.050, 0.014, 0.008), Vector3(0.30, 0.085, 0.030), Vector3(1.0, 0.42, 0.12))
	var scr: ShaderMaterial = sky[0]
	var skin := th._mat("mat_troi")
	var aura := th._mat("quang_nhat")
	var home := s.ground(at) - f * 25.0
	var sun := s._node(ball, skin, home + Vector3(0, 70, 0))
	var halo := s._node(a.g["tam"], aura, sun.position)
	halo.sorting_offset = -20.0
	halo.extra_cull_margin = 200.0
	var beam := s._node(a.g["cot"], a.m["cot"], at)
	var core := s._node(a.g["cot"], a.m["cot_trang"], at)
	nodes.append_array([sun, halo, beam, core])
	arena.sound("lua", at, 0.45)
	arena.sound("sam", at, 0.55)
	var q := {"next": 0.0, "end": false, "out": 0.0, "roar": false}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var after := now - T
		var gone := smoothstep(STAY + 0.35, STAY + 1.35, after)
		var show := smoothstep(0.0, 0.5, now)
		var swell := smoothstep(STAY - 0.75, STAY - 0.05, after) * (1.0 - smoothstep(STAY + 0.1, STAY + 0.9, after))
		# mặt trời từ trong mây hạ xuống, chạm trời rồi còn chìm dần
		var high := lerpf(66.0, 24.5, 1.0 - pow(1.0 - clampf(now / (T + 0.25), 0.0, 1.0), 2.6)) - 2.0 * smoothstep(0.0, STAY, after)
		# cú cuối: cả mặt trời dấn xuống phía địch
		var dive := pow(smoothstep(STAY - 0.35, STAY + 0.03, after), 2.0)
		var mid := home + Vector3(0, high - 3.5 * dive, 0) + f * 7.0 * dive
		var size := BIG * (1.0 + 0.10 * swell - 0.25 * gone)
		sun.transform = Transform3D(Basis.from_scale(Vector3.ONE * size), mid)
		sun.set_instance_shader_parameter("fade", show * (1.0 - gone))
		skin.set_shader_parameter("hot", swell + 0.12 * sin(now * 9.0) * float(after > 0.0))
		aura.set_shader_parameter("hot", swell)
		_halo(halo, mid, size)
		halo.set_instance_shader_parameter("fade", show * (1.0 - gone) * (1.0 + 0.06 * sin(now * 13.0)))
		# trời sập tối rồi bị mặt trời nhuộm đỏ
		var lit := smoothstep(0.35, T + 0.3, now) * (1.0 - gone)
		scr.set_shader_parameter("storm", 0.90 * smoothstep(0.0, 0.4, now) * (1.0 - gone))
		scr.set_shader_parameter("fire", Vector4(at.x - f.x * 6.0, at.y + 3.0, at.z - f.z * 6.0, 26.0))
		scr.set_shader_parameter("fire_k", lit * (0.62 + 0.55 * swell + 0.05 * sin(now * 21.0)))
		(sky[1] as ShaderMaterial).set_shader_parameter("fade", smoothstep(0.0, 0.5, now) * (1.0 - gone))
		arena.dawn((mid - at).normalized(), lit * (1.1 + 0.8 * swell), Color(1.0, 0.52, 0.20))
		# lửa rơi từ mặt trời xuống sân, tàn than bốc ngược lên
		q["out"] += dt * (75.0 if after < STAY else 20.0) * lit
		while q["out"] > 1.0:
			q["out"] -= 1.0
			var x := randf() * TAU
			var g := s.ground(at + Vector3(sin(x), 0, cos(x)) * sqrt(randf()) * R * 1.3)
			match randi() % 4:
				0:
					var from := mid + (s._ball(1.0) * Vector3(1, 0.4, 1) + Vector3(0, -0.8, 0)).normalized() * size * 0.98
					s.bit(4, from, (g - from) / 0.85, 0.85, 0.75, 0.25, Color(1.0, 0.56, 0.16, 1.0), 0.0)
				1: s.bit(0, g + Vector3(0, 0.2, 0), Vector3(0, randf_range(1.6, 3.4), 0), randf_range(0.4, 0.8), 1.2, 0.4, Color(1, 1, 1, 0.75), 0.5)
				_: s.bit(4, g, Vector3(0, randf_range(2.5, 7.0), 0) + s._ball(0.8), 1.3, 0.22, 0.03, Color(1.0, 0.50, 0.14, 1.0), 0.4)
		beam.visible = after > STAY - 0.12 and gone < 1.0
		core.visible = beam.visible
		if beam.visible:
			var k := smoothstep(STAY - 0.12, STAY + 0.02, after) * (1.0 - smoothstep(STAY + 0.35, STAY + 0.95, after))
			_beam(beam, mid, at, 9.5 * (0.5 + 0.5 * k))
			_beam(core, mid, at, 5.5 * k)
			beam.set_instance_shader_parameter("fade", 2.6 * k)
			core.set_instance_shader_parameter("fade", 2.4 * k)
		if after < 0.0:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("mark"):
			e["mark"] = true
			s._patch(at, R * 0.9, th.m["nut_vang"], STAY + 3.5)
			arena.sound("no", at, 0.6)
			arena._quake(at, 1.6)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, R * 2.4, 0.8)
		if after > STAY - 0.75 and not q["roar"]:
			q["roar"] = true
			arena.sound("gam", mid, 0.5)
			a.warn(by, at, R * 0.8, 0.75)
		q["next"] -= dt
		if q["next"] <= 0.0 and after < STAY - 0.3:
			q["next"] += 0.42
			var eye := at + (mid - at) * 0.45
			for d in a.inside(by, at, R, 12.0):
				# bóng râm sau vật cản là chỗ trốn
				if s._wall(eye, d.aim()).is_empty():
					var far := Vector2(d.global_position.x - at.x, d.global_position.z - at.z).length() / R
					if s._strike(d, by, &"dai_nhat", lerpf(13.0, 5.0, far), Vector3.ZERO, false, true):
						s.ignite(d, by)
		if after >= STAY and not q["end"]:
			q["end"] = true
			e.erase("danger")
			for o: Vector3 in [Vector3.ZERO, Vector3(3, 0, 1.5), Vector3(-2.6, 0, 2)]:
				s._boom(at + Vector3(0, 2.8, 0) + o, by, Vector3.UP, 0.0)
			arena._ring(at + Vector3(0, 0.5, 0), Vector3.UP, 34.0, 0.9)
			s._patch(at, R * 0.8, s._mats["sem"], 7.0)
			a._slam(by, &"dai_nhat", at, R * 0.7, 46.0, 2.8, Color(1.0, 0.66, 0.26))
			s._wave(by, &"dai_nhat", at, 17.0, 38.0)
			s._linger(by, &"dai_nhat", at, R * 0.6, 1.8, 4.0), func() -> void:
		arena.dawn(Vector3.UP, 0.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Nhật Nguyệt Vô Quang ----------

const KISS := 2.05                 # trăng che kín mặt trời
const PULL := 2.35                 # tơ máu bắt đầu thiêu
const BREAK := 5.35                # hạt kim cương lóe, vòng lửa giáng xuống
const E_DONE := 7.0

## Mặt trời và trăng máu cùng hiện, trăng trôi vào che kín mặt trời. Trời đất tối đen, chỉ còn vành lửa đỏ;
## tơ máu buộc mọi người trong vùng rồi thiêu. Cuối cùng vành nhật thực giáng xuống thành trụ lửa rỗng.
func _eclipse(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 14.0
	const BLAST := 9.0
	const BIG := 17.0
	const N := 10
	var k0 := s.hop.force
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	s._omen(by, at, 0.0, 5.4, a.m["may_mau"], 36.0)
	a.warn(by, at, R, PULL)
	if by == arena.me:
		by.rig.gaze(E_DONE - 1.0, 2.35, 0.19)
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var nodes: Array = []
	var sky := _sky(at, f, nodes, Vector3(0.022, 0.006, 0.010), Vector3(0.20, 0.040, 0.030), Vector3(0.85, 0.24, 0.12))
	var scr: ShaderMaterial = sky[0]
	var skin := th._mat("mat_troi")
	var red := th._mat("mat_troi", {"nguyet": 1.0})
	var aura := th._mat("quang_nhat")
	var home := s.ground(at) - f * 26.0 + Vector3(0, 25.0, 0)
	var sun := s._node(ball, skin, home)
	var halo := s._node(a.g["tam"], aura, home)
	var moon := s._node(ball, red, home)
	halo.sorting_offset = -20.0
	halo.extra_cull_margin = 200.0
	sun.sorting_offset = 10.0
	moon.sorting_offset = 20.0
	# vành lửa rơi từ nhật thực xuống sân
	var gold := th._mat("quang_nhat", {"thuc": 1.0})
	var crown := s._node(a.g["tam"], gold, at)
	crown.extra_cull_margin = 200.0
	nodes.append(crown)
	var ring := s._node(a.g["cot"], a.m["cot"], at)
	var ring2 := s._node(a.g["cot"], a.m["cot_trang"], at)
	var silk := s._many(a.g["to"], a.m["to_mau"], Vector3.ZERO, N * 2, 200.0)
	silk.custom_aabb = AABB(Vector3.ONE * -200, Vector3.ONE * 400)
	nodes.append_array([sun, halo, moon, ring, ring2, silk])
	arena.sound("lua", at, 0.45)
	arena.sound("ma", at, 0.8)
	var tied: Array[Node3D] = []
	var q := {"kiss": false, "next": PULL + 0.1, "down": false, "warned": false, "out": 0.0, "bound": false}
	s._add(by, nodes, E_DONE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var gone := smoothstep(BREAK + 0.55, E_DONE - 0.1, now)
		var show := smoothstep(0.0, 0.55, now)
		var slide := smoothstep(0.25, KISS, now)
		var full := smoothstep(KISS - 0.35, KISS + 0.05, now)          # che kín tới đâu
		var bead := exp(-absf(now - KISS) * 5.0) * float(now > KISS - 0.5) + 1.6 * smoothstep(BREAK - 0.45, BREAK, now) * (1.0 - smoothstep(BREAK + 0.15, BREAK + 0.9, now))
		var beat := 0.5 + 0.5 * sin(now * 7.5)
		var eye := a._eye_at()
		# ---- hai thiên thể ----
		var mid := home + Vector3(0, 34.0 * pow(1.0 - show, 2.0), 0)
		var size := BIG * (1.0 + 0.04 * full * beat)
		# mặt trời lùi xa hơn mà vẫn to như cũ, để trăng trôi qua phía trước không bị cắt mép
		sun.transform = Transform3D(Basis.from_scale(Vector3.ONE * BIG * 1.4), eye + (mid - eye) * 1.4)
		sun.set_instance_shader_parameter("fade", show * (1.0 - full))
		sun.visible = full < 1.0
		skin.set_shader_parameter("mau", 0.8 * slide)
		_halo(halo, mid, size)
		aura.set_shader_parameter("thuc", full)
		aura.set_shader_parameter("ngoc", minf(bead, 1.6) * (1.0 - gone))
		aura.set_shader_parameter("hot", 0.35 * beat * full + smoothstep(BREAK - 0.6, BREAK, now))
		halo.set_instance_shader_parameter("fade", show * (1.0 - gone))
		# trăng đi trước mặt trời, tính theo mắt nhìn nên luôn che khít
		var way := mid - eye
		var near := 0.84
		var drift := (side * 40.0 + Vector3(0, 7.0, 0)) * (1.0 - slide)
		moon.transform = Transform3D(Basis.from_scale(Vector3.ONE * BIG * near * lerpf(0.90, 1.0, slide) * 1.004), eye + way * near + drift * near)
		moon.set_instance_shader_parameter("fade", show * (1.0 - gone))
		red.set_shader_parameter("dark", full)
		# ---- trời đất ----
		scr.set_shader_parameter("storm", 0.95 * smoothstep(0.0, 0.4, now) * (1.0 - gone))
		scr.set_shader_parameter("red", (0.12 + 0.30 * full) * (1.0 - gone))
		scr.set_shader_parameter("flash", 0.35 * minf(bead, 1.0) * float(now > BREAK - 0.2))
		scr.set_shader_parameter("flash_tint", Vector3(0.80, 0.30, 0.16))
		scr.set_shader_parameter("fire", Vector4(at.x - f.x * 5.0, at.y + 3.0, at.z - f.z * 5.0, 24.0))
		scr.set_shader_parameter("fire_c", Vector3(1.0, lerpf(0.32, 0.075, full), lerpf(0.08, 0.05, full)))
		var burst := smoothstep(BREAK - 0.05, BREAK + 0.05, now) * (1.0 - smoothstep(BREAK + 0.3, BREAK + 1.3, now))
		scr.set_shader_parameter("fire_k", show * (lerpf(0.7, 0.34 + 0.18 * beat, full) + 0.75 * burst) * (1.0 - gone))
		(sky[1] as ShaderMaterial).set_shader_parameter("fade", show * lerpf(1.0, 0.72, full) * (1.0 - gone))
		arena.dawn((mid - at).normalized(), show * (lerpf(1.1, 0.30, full) + 1.0 * burst) * (1.0 - gone), Color(1.0, lerpf(0.52, 0.16, full), lerpf(0.20, 0.10, full)))
		if now > KISS and not q["kiss"]:
			q["kiss"] = true
			arena.sound("chuong", at, 0.45)
			arena.sound("gam", mid, 0.42)
			arena._quake(at, 2.0)
			arena._ring(mid + f * BIG, f, 60.0, 1.1)
			for d in a.inside(by, at, R, 18.0):
				if d is Player:
					(d as Player).slow(1.2)
		# ---- tơ máu buộc người ----
		if now > PULL - 0.15 and not q["bound"]:
			q["bound"] = true
			arena.sound("re", at, 0.5)
			for d in a.inside(by, at, R, 18.0).slice(0, N):
				tied.append(d)
		for i in range(tied.size() - 1, -1, -1):
			var d: Variant = tied[i]
			# ra khỏi vùng tối thì tơ đứt
			if not is_instance_valid(d) or not d.alive() or Vector2(d.global_position.x - at.x, d.global_position.z - at.z).length() > R + 1.5:
				tied.remove_at(i)
		if now > q["next"] and now < BREAK - 0.5:
			q["next"] += 0.5
			arena.sound("hit", at, 0.5)
			for d in tied:
				if s._strike(d, by, &"nhat_thuc", 11.0 * k0, Vector3.DOWN, false, true):
					s.sap(d, by, 18.0)
					if d is Player:
						(d as Player).slow(0.3)
		for d in tied:
			if d is Player and now < BREAK:
				var to := at - d.global_position
				if Vector2(to.x, to.z).length() > 2.0:
					(d as Player).drag(Vector3(to.x, 0, to.z).normalized() * 1.7)
		for i in N * 2:
			var tr := Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)
			var n := tied.size()
			if n > 0 and i < n * 2 and now < BREAK:
				# mỗi người hai sợi, mọc ra từ hai phía của vành sáng
				var p: Vector3 = tied[i % n].aim()
				var lean := clampf((p - at).dot(side) / R, -1.0, 1.0)
				var x := -PI / 2.0 + lean * 1.25 + (0.30 if i >= n else -0.30)
				var from := mid + (side * cos(x) + Vector3.UP * sin(x)) * BIG * 1.02
				var l: float = p.distance_to(from)
				var thick := (2.4 + 1.0 * sin(now * 14.0 + i)) * smoothstep(PULL - 0.15, PULL + 0.15, now)
				tr = Transform3D(s._face((from - p) / l) * Basis.from_scale(Vector3(thick, thick, l)), p)
				if randf() < 0.4:
					s.bit(4, p, (from - p) / 1.0, 1.0, 0.34, 0.12, Color(1.0, 0.12, 0.06, 1.0), 0.0)
			silk.multimesh.set_instance_transform(i, tr)
		q["out"] += dt * 60.0 * (1.0 - gone)
		while q["out"] > 1.0:
			q["out"] -= 1.0
			var x := randf() * TAU
			var g := s.ground(at + Vector3(sin(x), 0, cos(x)) * sqrt(randf()) * R)
			s.bit(4, g, Vector3(0, randf_range(2.0, 6.5), 0) + s._ball(0.7), 1.4, 0.26, 0.03, Color(1.0, 0.16, 0.07, 1.0), 0.4)
			if randf() < 0.25:
				s.bit(1, g + Vector3(0, 0.3, 0), s._ball(0.8) + Vector3(0, 0.6, 0), 1.6, 1.6, 3.6, Color(0.24, 0.05, 0.06, 0.6), 0.6)
		s._danger(e, at, Vector3.UP, 0.0, R if now < BREAK - 0.7 else BLAST)
		# ---- vành nhật thực giáng xuống ----
		if now > BREAK - 0.8 and not q["warned"]:
			q["warned"] = true
			a.warn(by, at, BLAST, 0.8)
			arena.sound("sam", at, 0.6)
		var fall := clampf((now - BREAK + 0.75) / 0.75, 0.0, 1.0)
		crown.visible = fall > 0.0 and gone < 1.0
		if crown.visible:
			var wide := lerpf(BIG * 0.9, BLAST, fall) * (1.0 + 1.3 * smoothstep(BREAK, BREAK + 0.9, now))
			var p := (mid + (at - mid).normalized() * BIG * 0.8).lerp(at + Vector3(0, 0.7, 0), fall * fall)
			crown.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0).scaled(Vector3.ONE * wide / RIM), p)
			crown.set_instance_shader_parameter("fade", 1.5 * smoothstep(0.0, 0.25, fall) * (1.0 - smoothstep(BREAK + 0.25, BREAK + 1.0, now)))
			gold.set_shader_parameter("hot", 1.0)
		ring.visible = now > BREAK - 0.12 and gone < 1.0
		ring2.visible = ring.visible
		if ring.visible:
			var k := smoothstep(BREAK - 0.12, BREAK + 0.02, now) * (1.0 - smoothstep(BREAK + 0.4, BREAK + 1.15, now))
			_beam(ring, mid, at, BLAST * (0.95 + 0.1 * k))
			_beam(ring2, mid, at, BLAST * 0.42 * k)
			ring.set_instance_shader_parameter("fade", 2.6 * k)
			ring2.set_instance_shader_parameter("fade", 2.0 * k)
		if now >= BREAK and not q["down"]:
			q["down"] = true
			e.erase("danger")
			for i in 5:
				var x := TAU * i / 5.0
				s._boom(s.ground(at + Vector3(sin(x), 0, cos(x)) * 4.5) + Vector3(0, 2.8, 0), by, Vector3.UP, 0.0)
			arena.sound("no", at, 0.55)
			arena._ring(at + Vector3(0, 0.5, 0), Vector3.UP, 40.0, 1.0)
			s._patch(at, BLAST, th.m["nut_vang"], 5.5)
			s._patch(at, BLAST * 0.95, s._mats["sem"], 4.2)
			a._slam(by, &"nhat_thuc", at, BLAST, 100.0 * k0, 3.2, Color(1.0, 0.36, 0.20))
			s._wave(by, &"nhat_thuc", at, 22.0, 50.0 * k0)
			s._linger(by, &"nhat_thuc", at, BLAST * 0.8, 2.0, 4.0)
			for d in a.inside(by, at, BLAST, 18.0):
				s.ignite(d, by), func() -> void:
		arena.dawn(Vector3.UP, 0.0))
