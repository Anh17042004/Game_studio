class_name TuyetB
extends RefCounted
## Năm tuyệt kỹ đợt hai: Diệt Thế Nhất Chỉ, Ngũ Chỉ Sơn, Tứ Tuyệt Kiếm Trận, Thái Cực Đồ, Bích Hải Minh Nguyệt.

const T := Spells.DOWN_T
## Bốn thanh kiếm trấn bốn cửa: đỏ, lục, trắng, tím.
const FOUR := [Color(1.0, 0.16, 0.10), Color(0.25, 1.0, 0.55), Color(0.86, 0.95, 1.0), Color(0.66, 0.30, 1.0)]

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
	for k: Array in [["ngon", "ngon_tay"], ["nui", "nui_ngon"], ["am_duong", "am_duong"], ["bien", "bien_trang"], ["song", "song_trang"]]:
		m[k[0]] = th._mat(k[1])
	m["vang"] = th._mat("cot", {"tint": Color(1.0, 0.76, 0.34), "speed": 0.8})
	m["tim"] = th._mat("cot", {"tint": Color(0.70, 0.32, 1.0), "speed": 1.6})
	m["bac"] = th._mat("cot", {"tint": Color(0.80, 0.92, 1.0), "speed": 1.2})
	for i in 4:
		var x: ShaderMaterial = s._mats["cu_kiem"].duplicate()
		x.set_shader_parameter("tint", FOUR[i])
		m["kiem%d" % i] = x
		m["cua%d" % i] = th._mat("cot", {"tint": FOUR[i], "speed": 1.4})
	_finger_mesh()
	_peak_mesh()
	_wave_mesh()
	var pl := PlaneMesh.new()
	pl.size = Vector2.ONE * 2.0
	g["dia"] = pl
	var sea := PlaneMesh.new()
	sea.size = Vector2.ONE * 2.0
	sea.subdivide_width = 40
	sea.subdivide_depth = 40
	g["bien"] = sea


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"diet_chi": _finger(by, dir, t)
		&"ngu_chi": _five_peaks(by, dir, t)
		&"tu_tuyet": _four_swords(by, dir, t)
		&"am_duong": _taiji(by)
		&"bich_hai": _moon_sea(by, dir, t)


# ---------- hình khối ----------

## Bàn tay nắm, chỉ duỗi một ngón: đầu ngón ở gốc tọa độ, ngón dựng theo +Y dài 1, nắm tay ở phía trên. Bụng ngón quay ra +Z.
func _finger_mesh() -> void:
	var st := a._st()
	var base := 0
	# [cao, bán kính ngang, bán kính trước sau, nếp khớp]
	var rows := []
	for i in 101:
		var y := i / 100.0
		var r := 0.082 * sqrt(clampf(1.0 - pow(1.0 - minf(y / 0.10, 1.0), 2.0), 0.0, 1.0)) + 0.030 * smoothstep(0.05, 1.0, y)
		r *= 1.0 + 0.040 * exp(-pow((y - 0.34) * 13.0, 2.0)) + 0.050 * exp(-pow((y - 0.66) * 12.0, 2.0)) - 0.02 * exp(-pow((y - 0.22) * 12.0, 2.0)) - 0.02 * exp(-pow((y - 0.50) * 11.0, 2.0))
		var fold := maxf(maxf(exp(-pow((y - 0.33) * 90.0, 2.0)), exp(-pow((y - 0.355) * 90.0, 2.0)) * 0.8), maxf(exp(-pow((y - 0.65) * 90.0, 2.0)), exp(-pow((y - 0.68) * 90.0, 2.0)) * 0.8))
		rows.append([y, r, r * 0.92, fold])
	const N := 36
	for r: Array in rows:
		for k in N + 1:
			var x := TAU * k / N
			var c := Vector3(sin(x) * r[1], r[0], cos(x) * r[2])
			var back := smoothstep(-0.2, -0.9, cos(x))
			# móng tay ở mặt sau, hơi dẹt
			var nail := smoothstep(0.62, 0.50, absf(sin(x))) * back * smoothstep(0.012, 0.030, r[0]) * smoothstep(0.150, 0.125, r[0])
			c.z += 0.012 * nail
			st.set_color(Color(0.5 * nail + smoothstep(0.1, 0.8, cos(x)) * (1.0 - nail), r[0], r[3] * (0.6 + 0.4 * absf(cos(x)))))
			st.set_uv(Vector2(float(k) / N, r[0]))
			st.add_vertex(c)
	for i in rows.size() - 1:
		for k in N:
			var o := i * (N + 1) + k
			for j: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(j)
	base = rows.size() * (N + 1)
	# mu bàn tay và ba ngón co lại, phần lớn chìm trong mây
	for b: Array in [[Vector3(0.13, 1.17, 0.0), Vector3(0.30, 0.26, 0.15)], [Vector3(0.20, 0.99, 0.045), Vector3(0.080, 0.115, 0.105)], [Vector3(0.345, 1.02, 0.045), Vector3(0.074, 0.105, 0.10)], [Vector3(0.47, 1.07, 0.035), Vector3(0.064, 0.09, 0.09)],
			[Vector3(0.02, 1.10, 0.15), Vector3(0.20, 0.075, 0.08)], [Vector3(0.14, 1.55, 0.0), Vector3(0.21, 0.42, 0.13)]]:
		var c: Vector3 = b[0]
		var e: Vector3 = b[1]
		for i in 13:
			for k in 21:
				var p := PI * i / 12.0
				var x := TAU * k / 20.0
				st.set_color(Color(0, 0.9, 0))
				st.set_uv(Vector2(k / 20.0, i / 12.0))
				st.add_vertex(c + Vector3(sin(p) * sin(x) * e.x, -cos(p) * e.y, sin(p) * cos(x) * e.z))
		for i in 12:
			for k in 20:
				var o := base + i * 21 + k
				for j: int in [o, o + 21, o + 22, o, o + 22, o + 1]:
					st.add_index(j)
		base += 13 * 21
	st.generate_normals()
	g["ngon"] = st.commit()


## Ngọn núi hình ngón tay cao 1 mét, gốc ở gốc tọa độ.
func _peak_mesh() -> void:
	var f := FastNoiseLite.new()
	f.seed = 33
	f.frequency = 1.6
	f.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	f.fractal_octaves = 4
	var st := a._st()
	const N := 40
	const H := 34
	for i in H + 1:
		var y := i / float(H)
		var r := 0.150 * (1.0 - 0.42 * y) * sqrt(clampf(1.0 - pow(maxf(y - 0.62, 0.0) / 0.38, 2.2), 0.0, 1.0))
		r *= 1.0 + 0.55 * exp(-y * 9.0) + 0.10 * exp(-pow((y - 0.42) * 11.0, 2.0)) + 0.09 * exp(-pow((y - 0.70) * 11.0, 2.0))
		for k in N + 1:
			var x := TAU * k / N
			var o := Vector3(sin(x), 0, cos(x))
			var n := f.get_noise_3d(o.x * 0.9, y * 2.6, o.z * 0.9)
			st.set_uv(Vector2(float(k) / N, y))
			st.add_vertex(o * r * (1.0 + 0.34 * n) + Vector3(0, y + 0.03 * n * (1.0 - y), 0))
	for i in H:
		for k in N:
			var o := i * (N + 1) + k
			for j: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(j)
	st.generate_normals()
	g["nui"] = st.commit()


## Tường sóng rộng 1, cao 1, cuộn về phía -Z.
func _wave_mesh() -> void:
	var st := a._st()
	const W := 28
	const PROF := [[0.55, 0.0], [0.30, 0.14], [0.12, 0.34], [0.05, 0.56], [0.02, 0.76], [-0.06, 0.92], [-0.20, 1.0], [-0.36, 0.97], [-0.46, 0.86], [-0.48, 0.72]]
	for i in W + 1:
		var x := i / float(W)
		var k := sin(PI * x)
		var h := 0.62 + 0.38 * k + 0.05 * sin(x * 21.0)
		for j in PROF.size():
			st.set_uv(Vector2(x, j / float(PROF.size() - 1)))
			st.add_vertex(Vector3(x - 0.5, PROF[j][1] * h, PROF[j][0] * h * 0.30 + 0.16 * (1.0 - k) + 0.012 * sin(x * 33.0 + j)))
	for i in W:
		for j in PROF.size() - 1:
			var o := i * PROF.size() + j
			for q: int in [o, o + PROF.size(), o + PROF.size() + 1, o, o + PROF.size() + 1, o + 1]:
				st.add_index(q)
	st.generate_normals()
	g["song"] = st.commit()


# ---------- Diệt Thế Nhất Chỉ ----------

func _finger(by: Player, dir: Vector3, t: Node3D) -> void:
	const HIT := 1.55
	const LOCK := 0.55
	const GRIND := 0.95               # ấn xuống rồi còn xoáy thêm
	const LIFE := 4.0
	const R := 6.6
	const LONG := 23.0
	var at := s._spot(by, dir, t, 24.0)
	var flat := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	s._omen(by, at, 0.0, LIFE - T, a.m["may_gio"], 5.0)
	arena.sound("chuong", by.aim(), 0.5)
	if by == arena.me:
		by.rig.gaze(HIT + 1.0, 2.1, 0.17)
	by.hero.full("Gio_Kiem", 1.0)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.86)
	scr.set_shader_parameter("flash_tint", Vector3(0.62, 0.34, 0.95))
	scr.set_shader_parameter("fire_c", Vector3(0.70, 0.28, 1.0))
	var hand := s._node(g["ngon"], m["ngon"], at, true)
	hand.sorting_offset = 3.0
	var beam := s._node(a.g["cot"], m["tim"], at)
	beam.set_instance_shader_parameter("fade", 0.0)
	nodes.append_array([hand, beam])
	var st0 := {"at": at, "pulse": 0}
	# bụng ngón nghiêng về phía người ra chiêu để thấy vân tay
	var stand := Basis(flat.cross(Vector3.UP).normalized() * -1.0, Vector3.UP, -flat)
	if stand.determinant() < 0.0:
		stand.x = -stand.x
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < HIT - 0.3:
			e["t"] = LIFE
			return
		if now < LOCK and is_instance_valid(t) and t.alive():
			var to: Vector3 = t.global_position - by.global_position
			st0["at"] = s.ground(by.global_position + Vector3(to.x, 0, to.z).limit_length(25.0))
		var goal: Vector3 = st0["at"]
		if now >= LOCK and not e.has("mark"):
			e["mark"] = true
			a.warn(by, goal, R, HIT - LOCK)
		var show := smoothstep(0.25, 0.60, now)
		var press := smoothstep(0.30, HIT - 0.22, now)
		var fall := pow(clampf((now - HIT + 0.22) / 0.22, 0.0, 1.0), 2.4)
		var after := maxf(now - HIT, 0.0)
		var y := lerpf(lerpf(30.0, 13.0, press), -0.8, fall) - 0.5 * smoothstep(0.0, GRIND, after)
		var lift := smoothstep(GRIND + 0.25, GRIND + 1.5, after)
		y += 6.0 * lift * lift
		var shake := s._ball(0.10) * (press * (1.0 - fall) + exp(-after * 3.0) * float(now > HIT))
		var tilt := Basis(stand.x, -0.20 * (1.0 - fall) - 0.10) * Basis(Vector3.UP, 0.10 * sin(after * 18.0) * exp(-after * 2.0))
		hand.transform = Transform3D(tilt * stand * Basis.from_scale(Vector3(1.32, 1.0, 1.32) * LONG), goal + Vector3(0, y, 0) + shake)
		hand.set_instance_shader_parameter("fade", show * (1.0 - lift))
		var hot := smoothstep(0.7, HIT, now) * (1.0 - smoothstep(GRIND, GRIND + 0.8, after))
		hand.set_instance_shader_parameter("hot", hot)
		beam.transform = Transform3D(Basis.from_scale(Vector3(R * 0.62, maxf(y, 0.5), R * 0.62)), goal)
		beam.set_instance_shader_parameter("fade", 0.55 * press * (1.0 - fall))
		var burst := exp(-after * 5.0) if now >= HIT else 0.0
		scr.set_shader_parameter("fire", Vector4(goal.x, goal.y + 1.5, goal.z, 10.0))
		scr.set_shader_parameter("fire_k", (0.5 * press * (1.0 - fall) + 1.1 * burst + 0.45 * hot * float(now > HIT)))
		scr.set_shader_parameter("flash", 0.30 * burst)
		if now < HIT:
			s._danger(e, goal, Vector3.UP, 0.0, R)
			if now > 0.7:                          # khí bị ép dạt ra trước khi ngón tay tới
				for j in 2:
					var x := randf() * TAU
					var o := Vector3(sin(x), 0, cos(x))
					s.bit(1, goal + o * R * randf_range(0.4, 0.9) + Vector3(0, 0.3, 0), o * randf_range(6.0, 13.0), 0.9, 0.8, 2.8, Color(0.58, 0.50, 0.62, 0.45), 2.4)
				var x2 := randf() * TAU
				s.bit(4, goal + Vector3(sin(x2) * R, 0.2, cos(x2) * R), Vector3(-sin(x2) * 3.0, 6.0, -cos(x2) * 3.0), 1.0, 0.30, 0.03, Color(0.78, 0.42, 1.0, 1.0), 0.3)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			arena.sound("giang", goal, 0.75)
			arena.sound("no", goal, 0.7)
			arena._quake(goal, 1.6)
			s._lamp(goal + Vector3(0, 2, 0), Color(0.75, 0.40, 1.0), 6.0, 0.8)
			arena._ring(goal + Vector3(0, 0.4, 0), Vector3.UP, R * 3.2, 0.6, true)
			arena._ring(goal + Vector3(0, 3.0, 0), Vector3.UP, R * 2.2, 0.45)
			s._patch(goal, R * 1.5, s._mats["nut"], 6.0)
			s._dust(goal, R, 26)
			s._debris(goal, R * 0.7, 28)
			s._crush(by, &"diet_chi", goal, R, 82.0)
			s._wave(by, &"diet_chi", goal, 14.0, 34.0)
			s._linger(by, &"diet_chi", goal, R * 0.8, 1.6, 5.0)
		# ngón tay xoáy nghiền: hai nhịp chấn nữa
		if st0["pulse"] < 2 and after > 0.38 * (st0["pulse"] + 1):
			st0["pulse"] += 1
			arena.sound("palm", goal, 0.5)
			arena._quake(goal, 0.7)
			arena._ring(goal + Vector3(0, 0.3, 0), Vector3.UP, R * 2.4, 0.4, true)
			s._dust(goal, R * 0.7, 10)
			for d in a.inside(by, goal, R * 0.85, 4.0):
				s._strike(d, by, &"diet_chi", 14.0, Vector3.DOWN, true)
		if lift > 0.02 and randf() < 0.9:
			for j in 3:
				s.bit(4, goal + Vector3(randf_range(-1.6, 1.6), randf_range(0.5, 14.0), randf_range(-1.6, 1.6)), Vector3(0, 2.0, 0) + s._ball(1.5), 1.0, 0.40, 0.05, Color(0.78, 0.45, 1.0, 0.9), 0.5))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Ngũ Chỉ Sơn ----------

## Năm ngọn núi như năm ngón tay trồi quanh địch, khum lại thành nắm đấm, đạo bùa vàng dán xuống trấn áp.
func _five_peaks(by: Player, dir: Vector3, t: Node3D) -> void:
	const RISE := 0.95                # núi trồi hết, chặn đường ra
	const HIT := 2.35                 # nắm tay khép lại
	const LIFE := 4.9
	const R := 6.4
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	arena.gloom(LIFE)
	arena.sound("sam", by.aim(), 0.8)
	arena.sound("re", at, 0.5)
	if by == arena.me:
		by.rig.gaze(HIT + 1.0, 1.75, 0.12)
	by.hero.full("Gio_Kiem", 1.1)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.62)
	scr.set_shader_parameter("flash_tint", Vector3(0.95, 0.68, 0.28))
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.60, 0.16))
	a.warn(by, at, R, RISE)
	var peaks: Array[MeshInstance3D] = []
	for i in 5:
		var n := s._node(g["nui"], m["nui"], at, true)
		n.extra_cull_margin = 12.0
		peaks.append(n)
	nodes.append_array(peaks)
	var charm := s._node(s.phap_b.g["bua"], s.phap_b.m["bua"], at)
	charm.visible = false
	var word := Label3D.new()
	word.text = "Trấn"
	word.font = Hud.BRUSH
	word.font_size = 120
	word.pixel_size = 0.0031
	word.outline_size = 0
	word.modulate = Color(0.66, 0.03, 0.01)
	word.position = Vector3(0, 0.02, 0.02)
	word.render_priority = 2
	charm.add_child(word)
	var beam := s._node(a.g["cot"], m["vang"], at)
	beam.set_instance_shader_parameter("fade", 0.0)
	nodes.append_array([charm, beam])
	# ngón cái thấp và to, ngón giữa cao nhất
	const TALL := [9.5, 14.0, 16.0, 14.5, 11.5]
	const FATE := [0.42, 0.30, 0.34, 0.28, 0.24]
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var shut := smoothstep(HIT - 0.75, HIT, now)
		shut = shut * shut
		var after := maxf(now - HIT, 0.0)
		var out := smoothstep(LIFE - 1.15, LIFE - 0.1, now)
		for i in 5:
			var x := TAU * i / 5.0 + PI          # khe ngón quay về phía người ra chiêu
			var o := flat.rotated(Vector3.UP, x)
			var up := smoothstep(0.30 + 0.07 * i, 0.62 + 0.07 * i, now)
			up = 1.0 - pow(1.0 - up, 2.0)
			var p := s.ground(at + o * R * lerpf(1.06, 0.80, shut))
			var tall: float = TALL[i]
			var jolt := s._ball(0.05) * float(now < RISE or (shut > 0.05 and after < 0.3))
			var n := peaks[i]
			n.transform = Transform3D(s._face(-o) * Basis.from_scale(Vector3(tall * (1.0 + FATE[i]), tall, tall * (1.0 + FATE[i]))), p + Vector3(0, -tall * 1.05 * (1.0 - up) - tall * 0.9 * out * out, 0) + jolt)
			n.set_instance_shader_parameter("curl", lerpf(0.05 - 0.25 * (1.0 - up), 0.78, shut) * (1.0 - 0.4 * out))
			n.set_instance_shader_parameter("hot", 0.25 * up + 1.0 * shut * (1.0 - smoothstep(0.7, 1.6, after)))
			if up > 0.05 and not e.has(i):
				e[i] = true
				arena.sound("palm", p, 0.55 + 0.06 * i)
				arena._quake(p, 0.6)
				s._dust(p, 2.2, 7)
				s._debris(p, 1.6, 6)
			if up > 0.02 and up < 0.98 and randf() < 0.6:
				s.bit(1, p + s._ball(1.6), Vector3(0, 3.0, 0) + s._ball(3.0), 1.3, 1.4, 3.6, Color(0.70, 0.62, 0.52, 0.6), 1.4)
		var goal := at + Vector3(0, 12.5, 0)
		var drop := smoothstep(HIT - 0.15, HIT + 0.10, now)
		charm.visible = now > HIT - 0.6
		if charm.visible:
			var pos := (goal + Vector3(0, 9.0, 0)).lerp(goal, drop * drop) - flat * 7.0
			charm.transform = Transform3D(a._to_eye(pos).scaled(Vector3.ONE * 5.2 * smoothstep(HIT - 0.6, HIT - 0.35, now)), pos)
			var cf := 1.0 - smoothstep(1.0, 1.6, after)
			charm.set_instance_shader_parameter("fade", cf)
			charm.set_instance_shader_parameter("hot", 0.4 + 1.2 * exp(-after * 3.0) * float(now > HIT))
			word.modulate.a = cf
		beam.transform = Transform3D(Basis.from_scale(Vector3(R * 0.72, 26.0, R * 0.72)), at)
		beam.set_instance_shader_parameter("fade", 0.9 * exp(-after * 2.4) * float(now > HIT) + 0.22 * shut * float(now <= HIT))
		var burst := exp(-after * 4.0) if now >= HIT else 0.0
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 2.0, at.z, 11.0))
		scr.set_shader_parameter("fire_k", 0.35 * shut + 1.1 * burst)
		scr.set_shader_parameter("flash", 0.28 * burst)
		if now < RISE:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("cage"):
			e["cage"] = true
			for d in a.inside(by, at, R, 7.0):
				if s._strike(d, by, &"ngu_chi", 30.0, Vector3.UP, true) and d is Player:
					(d as Player).slow(1.4)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			# núi khép lại thì hút người trong lòng tay về giữa
			for d in a.inside(by, at, R * 0.95, 9.0):
				if d is Player and shut > 0.0:
					var to: Vector3 = at - d.global_position
					(d as Player).drag(Vector3(to.x, 0, to.z) * 1.6)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			arena.sound("giang", at, 0.8)
			arena.sound("chuong", at, 0.6)
			arena._quake(at, 1.5)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, R * 3.0, 0.6)
			arena._ring(at + Vector3(0, 7.0, 0), Vector3.UP, R * 2.2, 0.5)
			s._wave(by, &"ngu_chi", at, 14.0, 34.0)
			s._lamp(at + Vector3(0, 3, 0), Color(1.0, 0.74, 0.32), 6.0, 0.8)
			s._patch(at, R * 1.4, s._mats["nut"], 6.0)
			s._dust(at, R, 22)
			for i in 40:
				s.bit(4, at + Vector3(0, randf_range(1, 9), 0) + s._ball(3.0), s._ball(1.0).normalized() * randf_range(5.0, 13.0), 1.1, 0.40, 0.04, Color(1.0, 0.78, 0.36, 1.0), 1.4)
			s._crush(by, &"ngu_chi", at, R * 0.92, 80.0)
			s._linger(by, &"ngu_chi", at, R * 0.8, 1.2, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Tứ Tuyệt Kiếm Trận ----------

func _four_swords(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 9.0
	const BIG := 17.0
	const FALL := [0.80, 0.95, 1.10, 1.25]
	const CUT := [1.75, 2.15, 2.55, 2.95]
	const END := 3.55
	const LIFE := 5.0
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	s._omen(by, at, R, LIFE - T - 0.4, a.m["may_trang"], 4.0)
	if by == arena.me:
		by.rig.gaze(END + 0.7, 2.0, 0.16)
	by.hero.full("Gio_Kiem", 1.0)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.78)
	var swords: Array[MeshInstance3D] = []
	var doors: Array[MeshInstance3D] = []
	var spot: Array[Vector3] = []
	for i in 4:
		var o := flat.rotated(Vector3.UP, PI * 0.25 + i * PI * 0.5)
		spot.append(s.ground(at + o * R))
		var n := s._node(Sword.mesh(), s._steel(), at, true)
		n.material_overlay = m["kiem%d" % i]
		swords.append(n)
		doors.append(s._node(a.g["cot"], m["cua%d" % i], spot[i]))
		doors[i].set_instance_shader_parameter("fade", 0.0)
	nodes.append_array(swords)
	nodes.append_array(doors)
	# bốn vách kiếm khí nối bốn cửa
	var walls: Array[MeshInstance3D] = []
	for i in 4:
		var p0 := spot[i]
		var p1 := spot[(i + 1) % 4]
		var q := QuadMesh.new()
		q.size = Vector2(p0.distance_to(p1), 5.0)
		var n := s._node(q, th._mat("ket_gioi_kiem", {"c0": FOUR[i], "c1": FOUR[(i + 1) % 4]}), (p0 + p1) * 0.5 + Vector3(0, 2.4, 0))
		var x := (p1 - p0).normalized()
		n.basis = Basis(x, Vector3.UP, x.cross(Vector3.UP).normalized())
		n.set_instance_shader_parameter("fade", 0.0)
		walls.append(n)
	nodes.append_array(walls)
	var stand := Basis(flat.cross(Vector3.UP).normalized() * -1.0, Vector3.DOWN, flat)
	if stand.determinant() < 0.0:
		stand.x = -stand.x
	var st0 := {"cut": 0}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var out := 1.0 - smoothstep(END + 0.55, LIFE - 0.1, now)
		for i in 4:
			var show := smoothstep(0.12 + 0.08 * i, 0.45 + 0.08 * i, now)
			var k := clampf((now - FALL[i] + 0.16) / 0.16, 0.0, 1.0)
			var y := lerpf(30.0, BIG * 0.72, k * k)
			var after := maxf(now - FALL[i], 0.0)
			var wob := sin(after * 50.0) * 0.02 * exp(-after * 4.0)
			var n := swords[i]
			n.transform = Transform3D((Basis(flat, wob) * Basis(Vector3.UP, (1.0 - k) * now * 1.5) * stand).scaled(Vector3(3.6, 1.0, 3.6) * BIG * maxf(show, 0.01)), spot[i] + Vector3(0, y, 0))
			n.set_instance_shader_parameter("fade", show * out * (1.0 + 0.8 * exp(-absf(now - CUT[i]) * 8.0)))
			n.transparency = 1.0 - out
			doors[i].transform = Transform3D(Basis.from_scale(Vector3(1.3, 20.0, 1.3)), spot[i])
			doors[i].set_instance_shader_parameter("fade", 0.22 * k * out + 0.8 * exp(-after * 5.0) * float(k >= 1.0))
			if k >= 1.0 and not e.has(i):
				e[i] = true
				arena.sound("kiem_tran", spot[i], 0.55 + 0.1 * i)
				arena.sound("giang", spot[i], 1.4)
				arena._quake(spot[i], 0.7)
				arena._ring(spot[i] + Vector3(0, 0.3, 0), Vector3.UP, 7.0, 0.4, true)
				s._patch(spot[i], 3.0, s._mats["nut"], 5.0)
				s._dust(spot[i], 1.8, 8)
			walls[i].set_instance_shader_parameter("fade", smoothstep(FALL[3], FALL[3] + 0.3, now) * out)
		if now < FALL[3]:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		var c: int = st0["cut"]
		if now < END:
			s._danger(e, at, Vector3.UP, 0.0, R * 0.9)
		if c < 4 and now >= CUT[c]:
			st0["cut"] = c + 1
			# mỗi kiếm chém một nhát từ cửa mình sang cửa đối diện
			var from: Vector3 = spot[c]
			var to: Vector3 = spot[(c + 2) % 4]
			var way := u._flat(to - from)
			var long := Vector2(to.x - from.x, to.z - from.z).length()
			arena.sound("sword", from, 0.6)
			arena.sound("kiem_tran", at, 1.3)
			arena._quake(at, 0.5)
			for j in 3:
				s.quyet._wave_cut(from + Vector3(0, 1.4 + 0.5 * j, 0), way, [PI * 0.5, 0.35, -0.35][j], [8.0, 6.5, 6.5][j], FOUR[c], long / 0.34, 0.42, 0.05 * j)
			s._lamp(at + Vector3(0, 2, 0), FOUR[c], 4.0, 0.35)
			for i in 14:
				s.bit(4, from + way * long * randf() + Vector3(0, randf_range(0.3, 2.4), 0), way * 9.0 + s._ball(3.0), 0.7, 0.32, 0.03, Color(FOUR[c], 1.0), 1.2)
			for d in th._in_lane(by, from, way, long, 2.3, 6.0):
				s._strike(d, by, &"tu_tuyet", 20.0, way, true)
		if now >= END - 0.35 and now < END:
			for j in 3:
				var i := randi() % 4
				var p := spot[i] + Vector3(0, randf_range(1.0, 9.0), 0)
				s.bit(4, p, (at + Vector3(0, 3, 0) - p) / 0.35, 0.35, 0.5, 0.2, Color(FOUR[i], 1.0), 0.0)
		if now >= END and not e.has("go"):
			e["go"] = true
			e.erase("danger")
			arena.sound("no", at, 0.8)
			arena.sound("kiem_tran", at, 0.45)
			arena._quake(at, 1.4)
			for i in 4:
				arena._ring(at + Vector3(0, 0.4 + 1.6 * i, 0), Vector3.UP, R * (2.6 - 0.4 * i), 0.4 + 0.08 * i, i % 2 == 0)
				s.quyet._wave_cut(at + Vector3(0, 0.5, 0), Vector3.UP, PI * 0.25 * i, 11.0, FOUR[i], 22.0, 0.65, 0.03 * i)
			s._lamp(at + Vector3(0, 3, 0), Color(1.0, 0.92, 0.88), 6.0, 0.6)
			s._patch(at, R * 1.1, s._mats["nut"], 5.0)
			s._dust(at, R * 0.8, 18)
			s._wave(by, &"tu_tuyet", at, 15.0, 34.0)
			s._crush(by, &"tu_tuyet", at, R * 0.80, 50.0)
			s._linger(by, &"tu_tuyet", at, R * 0.8, 1.2, 4.0)
		var after2 := maxf(now - END, 0.0)
		scr.set_shader_parameter("flash", 0.30 * exp(-after2 * 5.0) * float(now >= END)))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Thái Cực Đồ ----------

## Đồ âm dương trải dưới chân, đi theo người: đòn địch bay vào thì tan, kẻ đứng trong bị cuốn và mài mòn, cuối cùng âm dương nổ.
func _taiji(by: Player) -> void:
	const R := 9.5
	const END := 4.6
	const LIFE := 6.0
	const TICK := 0.5
	var at := by.global_position
	arena.gloom(LIFE - 0.5)
	arena.sound("chuong", at, 0.55)
	arena.sound("gio", at, 0.7)
	if by == arena.me:
		by.rig.gaze(END + 0.5, 2.5, -0.10)
	by.hero.full("Gio_Kiem", 1.1)
	by.ward = 6
	by.ward_t = END
	by.cleanse()
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.55)
	var disc := s._node(g["dia"], m["am_duong"], at)
	var up := s._node(g["dia"], m["am_duong"], at)
	disc.sorting_offset = -2.0
	nodes.append_array([disc, up])
	var fish: Array = []
	for i in 2:
		fish.append(s.phap_b._strip(th._mat("khi_ca", {"lite": float(i)})))
	nodes.append_array(fish)
	var st0 := {"tick": 0.8}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < END:
			e["t"] = LIFE
			return
		var c := by.global_position if now < END - 0.2 or not st0.has("c") else (st0["c"] as Vector3)
		st0["c"] = c
		var gl := s.ground(c)
		if c.y - gl.y > 4.0:
			gl.y = c.y - 1.2
		var open := smoothstep(0.0, 0.55, now)
		var out := 1.0 - smoothstep(END + 0.15, LIFE - 0.2, now)
		var hot := smoothstep(END - 0.9, END, now) * (1.0 - smoothstep(END, END + 0.6, now))
		var spin := now * 0.9 + 3.0 * pow(maxf(now - END + 1.2, 0.0), 2.0)
		disc.transform = Transform3D(Basis.from_scale(Vector3.ONE * R), gl + Vector3(0, 0.22, 0))
		disc.set_instance_shader_parameter("spin", spin)
		disc.set_instance_shader_parameter("age", open * 1.1)
		disc.set_instance_shader_parameter("fade", out)
		disc.set_instance_shader_parameter("hot", hot)
		# bóng đồ hình trên trời, úp xuống lúc kết thúc
		var fall := pow(smoothstep(END - 0.35, END, now), 2.0)
		up.transform = Transform3D(Basis(Vector3.RIGHT, 0.0).scaled(Vector3.ONE * R * lerpf(0.75, 1.0, fall)), gl + Vector3(0, lerpf(11.0, 0.5, fall), 0))
		up.set_instance_shader_parameter("spin", -spin)
		up.set_instance_shader_parameter("age", smoothstep(0.3, 1.0, now) * 1.1)
		up.set_instance_shader_parameter("fade", 0.75 * (1.0 - smoothstep(END, END + 0.2, now)))
		up.set_instance_shader_parameter("hot", hot)
		# hai con cá khí đen trắng lượn đuổi nhau
		for i in 2:
			var pts := PackedVector3Array()
			var wide := PackedFloat32Array()
			for j in 30:
				var v := j / 29.0
				var x := spin * 1.6 + PI * i - v * 2.3
				var r := R * (0.50 + 0.06 * sin(now * 2.0 + v * 4.0))
				pts.append(gl + Vector3(sin(x) * r, 0.9 + 0.45 * sin(now * 1.7 + v * 3.0 + PI * i) + 7.0 * hot * v, cos(x) * r))
				wide.append(0.75 * sin(PI * pow(1.0 - v, 0.65)) * open)
			s.phap_b._band(fish[i], pts, wide)
			(fish[i] as MeshInstance3D).set_instance_shader_parameter("fade", open * (1.0 - smoothstep(END, END + 0.35, now)))
		if now < END:
			s._danger(e, gl, Vector3.UP, 0.0, R)
			# kiếm khí và chưởng của địch bay vào thì tan thành khói mực
			for x: Dictionary in arena._shots.duplicate():
				var n: Node3D = x["node"]
				if x["by"] != by and is_instance_valid(n) and n.global_position.distance_to(c) < R:
					var col := Color(0.92, 0.95, 1.0, 0.9) if randf() < 0.5 else Color(0.08, 0.09, 0.14, 0.9)
					for j in 8:
						s.bit(1, n.global_position, s._ball(3.0), 0.8, 0.5, 1.8, col, 1.6)
					arena._ring(n.global_position, a._to_eye(n.global_position).z, 2.6, 0.3, true)
					n.queue_free()
					arena._shots.erase(x)
			for d in a.inside(by, gl, R, 5.0):
				if d is Player:
					var to: Vector3 = c - d.global_position
					var tan := Vector3(to.z, 0, -to.x).normalized()
					(d as Player).drag(Vector3(to.x, 0, to.z).normalized() * 2.6 + tan * 3.2)
			if now >= st0["tick"]:
				st0["tick"] += TICK
				for d in a.inside(by, gl, R, 5.0):
					if s._strike(d, by, &"am_duong", 9.0, Vector3.ZERO, false, true):
						for j in 4:
							s.bit(4, d.aim(), s._ball(4.0), 0.5, 0.26, 0.03, Color(1.0, 0.84, 0.46, 1.0), 1.4)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			by.ward = 0
			arena.sound("giang", gl, 0.9)
			arena.sound("chuong", gl, 0.8)
			arena._quake(gl, 1.4)
			s._lamp(gl + Vector3(0, 3, 0), Color(1.0, 0.95, 0.85), 5.0, 0.7)
			arena._ring(gl + Vector3(0, 0.4, 0), Vector3.UP, R * 2.8, 0.55)
			arena._ring(gl + Vector3(0, 1.8, 0), Vector3.UP, R * 2.2, 0.45, true)
			s._patch(gl, R * 1.15, s._mats["nut"], 5.0)
			for i in 44:
				var x := TAU * i / 44.0
				var o := Vector3(sin(x), 0, cos(x))
				var lite := sin(x + spin) > 0.0
				s.bit(1, gl + o * R * randf_range(0.3, 0.9), o * randf_range(4.0, 11.0) + Vector3(0, randf_range(4.0, 11.0), 0), randf_range(0.9, 1.5), 1.4, 3.8, Color(0.95, 0.97, 1.0, 0.75) if lite else Color(0.05, 0.06, 0.10, 0.80), 1.6)
			s._crush(by, &"am_duong", gl, R, 62.0)
			s._wave(by, &"am_duong", gl, 14.0, 24.0)
		scr.set_shader_parameter("flash", 0.25 * exp(-(now - END) * 5.0)))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Bích Hải Minh Nguyệt ----------

func _moon_sea(by: Player, dir: Vector3, t: Node3D) -> void:
	const FAR := 30.0
	const HALF := 7.5
	const GO := [1.15, 2.0, 2.95]
	const SPEED := 19.0
	const LIFE := 5.6
	const DMG := [32.0, 32.0, 52.0]
	var from := by.global_position
	var flat := u._flat((t.global_position - from) if is_instance_valid(t) and t.global_position.distance_to(from) < 28.0 else dir)
	arena.gloom(LIFE)
	arena.sound("nuoc", from, 0.5)
	arena.sound("ngoc", from, 0.5)
	if by == arena.me:
		by.rig.gaze(LIFE - 1.4, 2.0, 0.06)
	by.hero.full("Gio_Kiem", 0.9)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.86)
	scr.set_shader_parameter("dome", 1.0)
	scr.set_shader_parameter("far_tint", Vector3(0.030, 0.085, 0.125))
	var moon := s._node(s.nhat.ball, th._mat("trang_ngoc"), from)
	moon.sorting_offset = -90.0
	var halo := s._node(a.g["tam"], th._mat("quang_nen", {"kind": 2.0, "tint": Color(0.62, 0.84, 1.0)}), from)
	halo.sorting_offset = -95.0
	var sea := s._node(g["bien"], m["bien"], from)
	sea.sorting_offset = -6.0
	nodes.append_array([moon, halo, sea])
	var waves: Array[MeshInstance3D] = []
	for i in 3:
		var w := s._node(g["song"], m["song"], from)
		w.visible = false
		w.sorting_offset = 2.0 + i
		waves.append(w)
	nodes.append_array(waves)
	m["bien"].set_shader_parameter("moon", (flat + Vector3(0, 0.34, 0)).normalized())
	var side := a._right(flat)
	var mid := from + flat * FAR * 0.5
	# mặt biển đặt ngang chỗ cao nhất dọc đường, để không bị gò đất chọc thủng
	var level := -INF
	for i in 7:
		for x: float in [-HALF, 0.0, HALF]:
			var p := from + flat * FAR * i / 6.0 + side * x
			level = maxf(level, minf(arena.height(p.x, p.z), from.y + 0.6))
	level += 0.12
	var st0 := {}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < GO[0]:
			e["t"] = LIFE
			return
		var show := smoothstep(0.05, 0.8, now)
		var out := 1.0 - smoothstep(LIFE - 1.0, LIFE - 0.1, now)
		sea.transform = Transform3D(Basis.from_scale(Vector3(26.0, 1.0, 26.0) * lerpf(0.25, 1.0, show)), Vector3(mid.x, level, mid.z))
		sea.set_instance_shader_parameter("fade", show * out)
		var rise := smoothstep(0.1, 1.3, now)
		var mp := from + flat * 95.0 + Vector3(0, lerpf(-12.0, 27.0, rise), 0)
		moon.transform = Transform3D(Basis(Vector3.UP, 0.6 + now * 0.03) * Basis.from_scale(Vector3.ONE * 19.0), mp)
		moon.set_instance_shader_parameter("fade", show * out)
		halo.transform = Transform3D(a._to_eye(mp).scaled(Vector3.ONE * 52.0), mp)
		halo.set_instance_shader_parameter("fade", 0.75 * rise * out)
		scr.set_shader_parameter("fire", Vector4(mid.x, mid.y + 3.0, mid.z, 26.0))
		scr.set_shader_parameter("fire_c", Vector3(0.30, 0.62, 0.95))
		scr.set_shader_parameter("fire_k", 0.42 * rise * out)
		if now < GO[0]:
			s._danger(e, from + flat * 10.0, flat, 8.0, HALF)
		var live := false
		for i in 3:
			var w := waves[i]
			var k: float = now - GO[i]
			if k < 0.0:
				continue
			var gone := k * SPEED
			var tall: float = [4.2, 4.6, 7.0][i]
			w.visible = gone < FAR + 6.0
			if not w.visible:
				continue
			live = true
			if not e.has(i):
				e[i] = []
				arena.sound("nuoc_vo", from, [0.8, 0.75, 0.5][i])
				arena.sound("giang", from, 1.2 - 0.25 * i)
				arena._quake(from + flat * 6.0, 0.5 + 0.3 * float(i == 2))
			var grow := smoothstep(-1.0, 7.0, gone) * (1.0 - smoothstep(FAR - 2.0, FAR + 5.0, gone))
			var pos := from + flat * (gone + 1.0)
			pos.y = level - 0.3
			w.transform = Transform3D(s._face(flat) * Basis.from_scale(Vector3(HALF * 2.3, tall * maxf(grow, 0.02), tall * 1.7)), pos)
			w.set_instance_shader_parameter("fade", out)
			for j in 3:
				var x := randf_range(-HALF, HALF)
				s.bit(2, pos + side * x + Vector3(0, tall * grow * randf_range(0.7, 1.05), 0) + flat * 0.6, flat * SPEED * 0.8 + Vector3(0, randf_range(0.5, 3.0), 0) + s._ball(1.5), 0.8, 0.7, 0.25, Color(0.80, 0.95, 1.0, 0.9), 0.9, 7.0)
			if gone < FAR:
				s._danger(e, pos, flat, SPEED, HALF)
				for d in s._others(by):
					var to: Vector3 = d.global_position - pos
					if absf(to.dot(side)) < HALF and absf(to.dot(flat)) < 1.5 and to.y < tall * 0.62 + 0.4 and not e[i].has(d):
						e[i].append(d)
						if s._strike(d, by, &"bich_hai", DMG[i], flat + Vector3(0, 0.3, 0), true) and d is Player:
							(d as Player).slow(1.0)
							if i == 2:
								(d as Player).toss(0.6)
					elif e[i].has(d) and d is Player and absf(to.dot(flat)) < 2.4:
						(d as Player).drag(flat * SPEED * 0.55)
		if not live and now > GO[0]:
			e.erase("danger"))
	s._danger(s0, from + flat * 10.0, flat, 8.0, HALF)
