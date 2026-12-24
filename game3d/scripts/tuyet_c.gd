class_name TuyetC
extends RefCounted
## Năm tuyệt kỹ đợt ba: Kim Giao Tiễn, Cửu Khúc Hoàng Hà, Đinh Đầu Thất Tiễn, Tát Đậu Thành Binh, Nguyên Từ Sơn.

const T := Spells.DOWN_T
const GOLD := Color(1.0, 0.76, 0.34)
const FIVE := [Color(1.0, 0.80, 0.34), Color(0.25, 1.0, 0.48), Color(0.28, 0.62, 1.0), Color(1.0, 0.26, 0.16), Color(0.84, 0.42, 1.0)]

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
	m["vang"] = th._mat("kim_quang", {"tint": GOLD})
	m["do"] = th._mat("kim_quang", {"tint": Color(1.0, 0.14, 0.10), "flow": 9.0})
	m["song"] = th._mat("hoang_ha")
	m["ten"] = th._mat("ten_nguyen")
	m["nui"] = th._mat("nguyen_tu")
	m["cot"] = th._mat("cot", {"tint": GOLD, "speed": 1.0})
	for i in 5:
		m["tu%d" % i] = th._mat("kim_quang", {"tint": FIVE[i], "flow": 4.0})
	_arrow_mesh()
	_ore_mesh()
	_drill_mesh()


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"kim_giao": _shears(by, dir, t)
		&"hoang_ha": _nine_bends(by, dir, t)
		&"that_tien": _seven_arrows(by, dir, t)
		&"tat_dau": _bean_army(by, dir, t)
		&"nguyen_tu": _magnet(by, dir, t)


# ---------- hình khối ----------

## Mũi tên dài 1: đầu nhọn ở gốc, thân kéo theo +Y.
func _arrow_mesh() -> void:
	var st := a._st()
	const N := 8
	var rows := [[0.0, 0.0, 0.5], [0.030, 0.085, 0.5], [0.040, 0.115, 0.5], [0.011, 0.120, 0.5], [0.0115, 0.121, 0.0], [0.0115, 1.0, 0.0], [0.0, 1.004, 0.0]]
	for r: Array in rows:
		for k in N + 1:
			var x := TAU * k / N
			st.set_color(Color(r[2], 0, 0))
			st.set_uv(Vector2(float(k) / N, r[1]))
			# đầu tên dẹt có ngạnh
			st.add_vertex(Vector3(sin(x) * r[0], r[1], cos(x) * r[0] * (0.45 if r[2] > 0.2 else 1.0)))
	for i in rows.size() - 1:
		for k in N:
			var o := i * (N + 1) + k
			for j: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(j)
	var base := rows.size() * (N + 1)
	for f in 3:
		var x := TAU * f / 3.0
		var o := Vector3(sin(x), 0, cos(x))
		for c: Array in [[0.0, 0.76], [0.060, 0.83], [0.066, 1.02], [0.0, 0.97]]:
			st.set_color(Color(1, 0, 0))
			st.set_uv(Vector2(c[0], c[1]))
			st.add_vertex(o * c[0] + Vector3(0, c[1], 0))
		for j: int in [0, 1, 2, 0, 2, 3]:
			st.add_index(base + f * 4 + j)
	st.generate_normals()
	g["ten"] = st.commit()


## Núi quặng treo ngược: chân nhọn như mũi khoan ở gốc, vai xù xì, đỉnh lởm chởm ở cao độ 1.
func _ore_mesh() -> void:
	var f := FastNoiseLite.new()
	f.seed = 91
	f.frequency = 1.5
	f.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	f.fractal_octaves = 3
	var c := FastNoiseLite.new()
	c.seed = 12
	c.noise_type = FastNoiseLite.TYPE_CELLULAR
	c.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	c.frequency = 1.9
	var st := a._st()
	const N := 44
	const H := 34
	for i in H + 1:
		var y := i / float(H)
		var r := 0.44 * pow(smoothstep(0.0, 0.66, y), 0.85) * (1.0 - smoothstep(0.66, 1.0, y) * 0.55)
		if i == H:
			r = 0.0
		for k in N + 1:
			var x := TAU * k / N
			var o := Vector3(sin(x), 0, cos(x))
			var n := f.get_noise_3d(o.x * 0.8, y * 2.0, o.z * 0.8)
			var q := c.get_noise_3d(o.x * 0.9, y * 1.7, o.z * 0.9)
			var up := 0.20 * smoothstep(0.62, 0.95, y) * (n + 0.4)
			st.set_uv(Vector2(float(k) / N, y))
			st.add_vertex(o * r * (1.0 + 0.30 * n + 0.32 * q) + Vector3(0, y * 0.84 + up, 0))
	for i in H:
		for k in N:
			var o := i * (N + 1) + k
			for j: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(j)
	st.generate_normals()
	g["nui"] = st.commit()


## Luống nước chạy dọc theo đường pts. Màu đỉnh giữ hướng lên của luống để nước dâng theo.
func _river(pts: PackedVector3Array, half: float, high: float, wide_n := 0) -> ArrayMesh:
	var st := a._st()
	const PROF := [[-1.0, -0.25], [-0.86, 0.62], [-0.55, 1.0], [0.0, 0.80], [0.55, 1.0], [0.86, 0.62], [1.0, -0.25]]
	var side := Vector3.RIGHT
	var run := 0.0
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var want := d.cross(Vector3.UP)
		if want.length() > 0.2:
			side = want.normalized()
		side = (side - d * side.dot(d)).normalized()
		var up := side.cross(d).normalized()
		var big := lerpf(3.4, 1.0, smoothstep(0.55, 1.0, i / float(wide_n))) if i < wide_n else 1.0      # khúc đổ từ trời to gấp mấy lần
		if i > 0:
			run += pts[i].distance_to(pts[i - 1])
		for j in PROF.size():
			st.set_uv(Vector2(run, j / float(PROF.size() - 1)))
			st.set_color(Color(up.x * 0.5 + 0.5, up.y * 0.5 + 0.5, up.z * 0.5 + 0.5))
			st.add_vertex(pts[i] + side * PROF[j][0] * half * big + up * PROF[j][1] * high * big)
	for i in pts.size() - 1:
		for j in PROF.size() - 1:
			var o := i * PROF.size() + j
			for q: int in [o, o + 1, o + PROF.size() + 1, o, o + PROF.size() + 1, o + PROF.size()]:
				st.add_index(q)
	st.generate_normals()
	return st.commit()


## Dòng sông cuộn thành mũi khoan, dùng khi đấu chiêu: mũi ở gốc, thân xoắn rộng dần về +Z.
func _drill_mesh() -> void:
	var pts := PackedVector3Array()
	for i in 150:
		var v := i / 149.0
		var r := 1.0 + 8.0 * pow(v, 0.8)
		var x := v * TAU * 4.5
		pts.append(Vector3(sin(x) * r, cos(x) * r, v * 27.0))
	g["khoan"] = _river(pts, 1.5, 1.3)


# ---------- Kim Giao Tiễn ----------

## Hai giao long vàng bay lên quấn nhau, duỗi thành cây kéo khổng lồ chúc mũi xuống đầu địch, sập lại một nhát cắt ngang.
func _shears(by: Player, dir: Vector3, t: Node3D) -> void:
	const LOCK := 1.20
	const HIT := 2.05
	const LIFE := 4.0
	const WIDE := 9.0                 # nửa bề ngang bị cắt
	const DEEP := 3.8                 # nửa bề dày
	const LONG := 15.5
	const SIZE := 0.56
	const UP := 15.0
	var at := s._spot(by, dir, t, 24.0)
	var f := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	var side := a._right(f)
	var st0 := {"at": at}
	arena.gloom(LIFE)
	arena.sound("rong", by.aim(), 1.25)
	arena.sound("sword", by.aim(), 0.6)
	if by == arena.me:
		by.rig.gaze(HIT + 1.0, 2.25, 0.16)
	by.hero.full("Gio_Kiem", 1.0)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.80)
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.74, 0.32))
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.68, 0.24))
	var rong: Array[ThanhLong] = []
	var edge: Array[MeshInstance3D] = []
	for i in 2:
		var d := ThanhLong.new(s._noise)
		s.add_child(d)
		d.resize(SIZE)
		d.dye([Color(1.0, 0.58, 0.13), Color(1.0, 0.72, 0.22)][i])
		d.day(0.8)
		d.near_cut(3.5)
		rong.append(d)
		edge.append(s.phap_b._strip(m["vang"]))
	var gem := s._node(a.g["tam"], th._mat("hao_quang", {"tint": GOLD}), at)
	gem.extra_cull_margin = 20.0
	nodes.append_array(rong)
	nodes.append_array(edge)
	nodes.append(gem)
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
			for i in range(-2, 3):
				a.warn(by, s.ground(goal + side * i * WIDE * 0.42), DEEP, HIT - LOCK)
			arena.sound("sword", goal, 0.45)
		var pivot := goal + Vector3(0, UP + 1.5 * (1.0 - smoothstep(LOCK, HIT, now)), 0)
		var form := smoothstep(0.70, 1.30, now)
		var wide := 0.66 + 0.16 * smoothstep(LOCK, HIT - 0.22, now)
		wide *= 1.0 - pow(smoothstep(HIT - 0.20, HIT, now), 2.0)
		if now >= HIT:
			wide = 0.06 * exp(-(now - HIT) * 9.0) * absf(sin(now * 40.0))
		wide = maxf(wide, 0.045)
		var out := 1.0 - smoothstep(HIT + 0.9, LIFE - 0.15, now)
		var hot := smoothstep(LOCK, HIT, now) * (1.0 - smoothstep(HIT + 0.2, HIT + 1.2, now))
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0
			var lay_f := f * 0.75 * sg
			var blade := (Vector3.DOWN * cos(wide) + side * sg * sin(wide)).normalized()
			var hand := -blade
			var out_way := (hand.cross(f) * (1.0 if hand.cross(f).dot(-side * sg) > 0.0 else -1.0)).normalized()
			var r := rong[i]
			var turn := now * 3.4 + PI * i
			for j in ThanhLong.N:
				var v := j / float(ThanhLong.N - 1)
				# lúc đầu: hai con xoắn quanh nhau từ đất vút lên trời
				var x := turn - v * 7.5
				var p0 := goal + (side * sin(x) + f * cos(x)) * 4.8 + Vector3(0, lerpf(0.0, 26.0, smoothstep(0.0, 0.95, now)) - v * 20.0, 0)
				# thành kéo: nửa trước là lưỡi chúc xuống, nửa sau là tay cầm cuộn vòng
				var p1: Vector3
				if v < 0.58:
					var k := 1.0 - v / 0.58
					p1 = pivot + blade * LONG * k + out_way * -1.5 * sin(PI * k) + lay_f
				else:
					var k := (v - 0.58) / 0.42
					var ring := k * TAU * 0.94
					var c := pivot + hand * 5.6 + out_way * 1.6
					p1 = c + (-hand * cos(ring) + out_way * sin(ring)) * 3.7 + lay_f * (1.0 - 0.6 * k)
					p1 = (pivot + lay_f + hand * 2.2 * k * 3.0).lerp(p1, smoothstep(0.0, 0.30, k))
				r.pts[j] = p0.lerp(p1, form)
			var look := (r.pts[0] - r.pts[1]).normalized()
			var gape := 0.80 * (1.0 - smoothstep(HIT - 0.12, HIT, now)) * form + 0.25 * (1.0 - form)
			r.lay(f * sg, look, gape, now)
			r.moon(Vector3(0.2, 0.9, 0.2))
			r.fade(smoothstep(0.0, 0.35, now) * out, 0.45 + hot)
			var line := PackedVector3Array()
			var w := PackedFloat32Array()
			for j in 14:
				var k := j / 13.0
				line.append(pivot + blade * LONG * (0.06 + 1.12 * k) + out_way * (-1.5 * sin(PI * minf(k, 1.0)) + 1.35) + lay_f)
				w.append(0.95 * sin(PI * (0.08 + 0.9 * k)))
			s.phap_b._band(edge[i], line, w)
			edge[i].set_instance_shader_parameter("fade", form * out * (0.45 + 1.3 * hot))
		gem.transform = Transform3D(a._to_eye(pivot).scaled(Vector3.ONE * (3.6 + 1.0 * hot)), pivot - f * 1.6)
		gem.set_instance_shader_parameter("fade", form * out * (0.6 + hot))
		scr.set_shader_parameter("fire", Vector4(pivot.x, pivot.y - 4.0, pivot.z, 16.0))
		scr.set_shader_parameter("fire_k", 0.35 * form * out + 0.3 * hot)
		if now < HIT + 0.5 and randf() < 0.9:
			for j in 3:
				s.bit(4, rong[randi() % 2].pts[randi() % ThanhLong.N] + s._ball(1.0), s._ball(1.5), 0.9, 0.35, 0.05, Color(1.0, 0.80, 0.40, 1.0), 0.6)
		if now < HIT:
			s._danger(e, goal, Vector3.UP, 0.0, DEEP + 2.5)
			return
		var after := now - HIT
		scr.set_shader_parameter("flash", 0.34 * exp(-after * 6.0))
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("sword", goal, 0.5)
		arena.sound("kiem_tran", goal, 0.6)
		arena.sound("giang", goal, 0.9)
		arena._quake(goal, 1.6)
		for i in 2:                         # hai vệt cắt chéo chữ X rồi một vệt dọc đất
			s.quyet._wave_cut(goal + Vector3(0, 5.0, 0) - f * 2.0, f, [PI * 0.32, -PI * 0.32][i], 17.0, GOLD, 13.0, 0.55, 0.02 * i)
		for i in range(-3, 4):
			var p := s.ground(goal + side * i * WIDE * 0.33)
			s._patch(p, 3.0, s._mats["nut"], 5.0)
			s._dust(p, 2.2, 6)
		for i in 3:
			arena._ring(goal + Vector3(0, 0.5 + i, 0), Vector3.UP, 20.0 - 4.0 * i, 0.5, i == 0)
		s._debris(goal, 5.0, 24)
		s._lamp(goal + Vector3(0, 3, 0), GOLD, 6.0, 0.6)
		for j in 80:
			s.bit(4, goal + side * randf_range(-WIDE, WIDE) + Vector3(0, randf_range(0.4, 3.5), 0), f * randf_range(-14.0, 14.0) + Vector3(0, randf_range(1.0, 9.0), 0), 1.0, 0.50, 0.04, Color(1.0, 0.82, 0.42, 1.0), 1.5)
		for d in s._others(by):
			var to: Vector3 = d.global_position - goal
			if absf(to.dot(side)) < WIDE and absf(to.dot(f)) < DEEP and to.y < Spells.SKY:
				s._strike(d, by, &"kim_giao", lerpf(114.0, 60.0, absf(to.dot(side)) / WIDE), (f * signf(to.dot(f) + 0.01) + Vector3.DOWN).normalized(), true)
		s._wave(by, &"kim_giao", goal, 13.0, 16.0)
		s._linger(by, &"kim_giao", goal, DEEP, 1.2, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, DEEP + 2.5)


# ---------- Cửu Khúc Hoàng Hà Trận ----------

## Sông vàng đổ từ trên trời xuống, uốn chín khúc thành mê cung; ai mắc trong trận bị dòng nước cuốn đi, cuối cùng chín khúc cùng dâng.
func _nine_bends(by: Player, dir: Vector3, t: Node3D) -> void:
	const FALL := 0.95               # nước chạm đất
	const FULL := 1.75               # đủ chín khúc
	const END := 4.4
	const LIFE := 6.2
	const R := 11.0
	const TICK := 0.45
	const ROWS := 9
	const GAP := 2.45
	var at := s._spot(by, dir, t, 24.0)
	var f := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	var side := a._right(f)
	arena.gloom(LIFE)
	arena.sound("sam", by.aim(), 0.8)
	arena.sound("nuoc", at, 0.6)
	if by == arena.me:
		by.rig.gaze(END + 0.6, 2.2, -0.36)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, FALL + 0.3)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.60)
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.74, 0.34))
	# đường sông: từ trời phía sau địch đổ xuống rồi quanh co chín khúc về phía người ra chiêu
	var pts := PackedVector3Array()
	var top := at + f * 30.0 - side * 12.0 + Vector3(0, 46.0, 0)
	var foot := at + f * (GAP * 4.0) - side * 9.5
	var sky_n := 36
	for i in sky_n:
		var v := i / float(sky_n)
		var p := top.lerp(foot, v)
		p.y = lerpf(top.y, arena.height(foot.x, foot.z) + 0.2, 1.0 - pow(1.0 - v, 1.9))
		p += side * sin(v * 7.0) * 2.6 * (1.0 - v)
		pts.append(p)
	for r in ROWS:
		var z := GAP * (4.0 - r)
		var way := 1.0 if r % 2 == 0 else -1.0
		var reach := sqrt(maxf(R * R - z * z, 9.0)) - 1.4
		for j in 15:
			var x := lerpf(-reach, reach, j / 14.0) * way
			var p := at + f * (z + 0.25 * sin(x * 0.9 + r)) + side * x
			pts.append(s.ground(p) + Vector3(0, 0.12, 0))
		if r < ROWS - 1:
			var next := sqrt(maxf(R * R - pow(z - GAP, 2.0), 9.0)) - 1.4
			for j in range(1, 7):
				var w := PI * j / 7.0
				var p := at + f * (z - GAP * 0.5 + GAP * 0.5 * cos(w)) + side * way * (lerpf(reach, next, j / 7.0) + sin(w) * GAP * 0.55)
				pts.append(s.ground(p) + Vector3(0, 0.12, 0))
	var run := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		run.append(run[i - 1] + pts[i].distance_to(pts[i - 1]))
	var wet := run[sky_n]
	var whole := run[run.size() - 1]
	var river := s._node(_river(pts, 0.66, 0.42, sky_n), m["song"], Vector3.ZERO)
	river.set_instance_shader_parameter("grow", 0.0)
	nodes.append(river)
	var st0 := {"tick": FULL - 0.4}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var grow := wet * smoothstep(0.10, FALL, now) + (whole - wet + 4.0) * smoothstep(FALL - 0.05, FULL, now)
		var rise := smoothstep(END - 0.75, END, now)
		var after := maxf(now - END, 0.0)
		river.set_instance_shader_parameter("grow", grow)
		river.set_instance_shader_parameter("swell", 1.0 + 3.4 * rise * rise * exp(-after * 2.2))
		river.set_instance_shader_parameter("hot", 0.12 + 0.9 * rise * exp(-after * 2.0))
		river.set_instance_shader_parameter("fade", 1.0 - smoothstep(END + 0.5, LIFE - 0.15, now))
		if now > FALL and not e.has("land"):
			e["land"] = true
			arena.sound("nuoc_vo", foot, 0.6)
			arena._quake(foot, 0.8)
			arena._ring(foot + Vector3(0, 0.4, 0), Vector3.UP, 9.0, 0.5, true)
		if now > FALL - 0.1 and now < END:
			for j in 3:                   # bọt vàng tung ở chỗ thác nện đất và dọc các khúc
				var p := foot if j == 0 else pts[sky_n + randi() % (pts.size() - sky_n)]
				if j > 0 and run[pts.find(p)] > grow:
					continue
				s.bit(2, p + Vector3(0, 0.9, 0) + s._ball(0.6), Vector3(randf_range(-2, 2), randf_range(2.5, 5.5), randf_range(-2, 2)), 0.7, 0.45, 0.9, Color(1.0, 0.86, 0.56, 0.75), 0.8, 9.0)
		if now < END:
			s._danger(e, at, Vector3.UP, 0.0, R)
			if now > FULL - 0.5:
				for d in a.inside(by, at, R, 4.0):
					if d is Player:            # dòng cuốn đi theo khúc mình đang đứng
						var z: float = (d.global_position - at).dot(f)
						var r := clampi(int(round(4.0 - z / GAP)), 0, ROWS - 1)
						(d as Player).drag(side * (3.0 if r % 2 == 0 else -3.0) - f * 0.6)
						(d as Player).slow(0.3)
			if now >= st0["tick"]:
				st0["tick"] += TICK
				for d in a.inside(by, at, R, 4.0):
					if s._strike(d, by, &"hoang_ha", 8.0, Vector3.ZERO, false, true):
						for j in 5:
							s.bit(2, d.aim(), s._ball(3.0) + Vector3(0, 2.5, 0), 0.6, 0.35, 0.7, Color(1.0, 0.86, 0.56, 0.8), 1.0, 9.0)
			return
		scr.set_shader_parameter("flash", 0.22 * exp(-after * 5.0))
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("nuoc_vo", at, 0.45)
		arena.sound("giang", at, 0.8)
		arena._quake(at, 1.5)
		arena._ring(at + Vector3(0, 0.5, 0), Vector3.UP, R * 2.6, 0.6, true)
		s._lamp(at + Vector3(0, 3, 0), GOLD, 5.0, 0.7)
		for j in 90:
			var p := pts[sky_n + randi() % (pts.size() - sky_n)]
			s.bit(2, p + Vector3(0, 1.5, 0), Vector3(randf_range(-3, 3), randf_range(6.0, 15.0), randf_range(-3, 3)), randf_range(0.9, 1.5), 0.8, 1.9, Color(1.0, 0.84, 0.52, 0.80), 0.6, 13.0)
		s._crush(by, &"hoang_ha", at, R, 64.0)
		s._wave(by, &"hoang_ha", at, 15.0, 20.0)
		s._linger(by, &"hoang_ha", at, R * 0.8, 1.0, 4.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Đinh Đầu Thất Tiễn ----------

## Hư ảnh của kẻ bị nguyền hiện khổng lồ sau lưng; bảy mũi tên lần lượt ghim vào gối, vai, bụng, tim, mi tâm. Ghim vào ảnh thì người đau.
func _seven_arrows(by: Player, dir: Vector3, t: Node3D) -> void:
	const FIRST := 1.05
	const STEP := 0.27
	const LAST := 2.95
	const FLY := 0.16
	const LIFE := 4.5
	const R := 3.6
	const BIG := 9.6
	const NAIL := [Vector3(-0.13, 0.50, 0.08), Vector3(0.13, 0.50, 0.08), Vector3(-0.19, 1.40, 0.04), Vector3(0.19, 1.40, 0.04), Vector3(0.0, 1.02, 0.12), Vector3(0.05, 1.27, 0.14), Vector3(0.0, 1.63, 0.12)]
	var at := s._spot(by, dir, t, 24.0)
	var f := u._flat(at - by.global_position + u._flat(dir) * 0.01)
	var side := a._right(f)
	arena.gloom(LIFE)
	arena.sound("ma", by.aim(), 0.6)
	arena.sound("chuong", at, 0.4)
	if by == arena.me:
		by.rig.gaze(LAST + 0.8, 1.9, 0.12)
	by.hero.full("Gio_Kiem", 1.0)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.88)
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.16, 0.12))
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.12, 0.08))
	var soul := s.quyet._ghost(th._mat("nguyen_anh"), BIG)
	for c in soul.cloth:
		c.set_instance_shader_parameter("tint", Vector3(0.85, 0.12, 0.16))
	soul.sword.visible = false
	for x in soul._arcs:
		x.visible = false
	nodes.append(soul)
	var bolts: Array[MeshInstance3D] = []
	var tails: Array[MeshInstance3D] = []
	var lamps: Array[MeshInstance3D] = []
	for i in 7:
		var n := s._node(g["ten"], m["ten"], at)
		n.extra_cull_margin = 10.0
		bolts.append(n)
		tails.append(s.phap_b._strip(m["do"]))
		var l := s._node(a.g["tam"], th._mat("hao_quang", {"tint": Color(1.0, 0.22, 0.12)}), at)
		lamps.append(l)
	nodes.append_array(bolts)
	nodes.append_array(tails)
	nodes.append_array(lamps)
	var st0 := {"at": at, "n": 0}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < FIRST:
			e["t"] = LIFE
			return
		var p: Vector3 = st0["at"]
		if now < LAST - 0.2 and is_instance_valid(t) and t.alive():
			# lời nguyền bám theo, nhưng chậm hơn bước chạy
			var to: Vector3 = t.global_position - p
			to.y = 0.0
			p += to.limit_length((30.0 if now < 0.5 else 3.2) * dt)
			p = s.ground(by.global_position + Vector3(p.x - by.global_position.x, 0, p.z - by.global_position.z).limit_length(27.0))
			st0["at"] = p
		if now > 0.5 and not e.has("mark"):
			e["mark"] = true
			a.warn(by, p, R, LAST - now)
		var show := smoothstep(0.15, 0.85, now)
		var after := maxf(now - LAST, 0.0)
		var out := 1.0 - smoothstep(0.05, 0.75, after)
		var foot := p + f * 8.5 + Vector3(0, -1.0, 0)
		var jolt := s._ball(0.10) * exp(-(now - e.get("bang", -9.0)) * 9.0)
		soul.transform = Transform3D(Basis(Vector3.UP, atan2(-f.x, -f.z)).scaled(Vector3.ONE * BIG), foot + jolt * 4.0)
		soul.drive(Vector3.ZERO, true, dt)
		for c in soul.cloth:
			c.set_instance_shader_parameter("fade", show * out * 0.95)
			c.set_instance_shader_parameter("hot", 0.15 + 0.12 * st0["n"] + 1.2 * exp(-(now - e.get("bang", -9.0)) * 6.0))
		for i in 7:
			var hit := LAST if i == 6 else FIRST + STEP * i
			var goal := soul.transform * (NAIL[i] as Vector3)
			var x := lerpf(-1.05, 1.05, i / 6.0)
			var home := foot + Vector3(0, 13.5 + 5.0 * cos(x * 1.2), 0) + side * sin(x) * 15.0 - f * (13.0 + 2.0 * cos(x))
			var way := (goal - home).normalized()
			var k := clampf((now - hit + FLY) / FLY, 0.0, 1.0)
			var pull := smoothstep(hit - FLY - 0.30, hit - FLY, now) * float(k <= 0.0)
			var long := 10.5 if i == 6 else 7.6
			var tip := home.lerp(goal, k * k) - way * 2.0 * pull + way * 0.10 * long * float(k >= 1.0)
			if k >= 1.0:
				tip += s._ball(0.05) * exp(-(now - hit) * 5.0)
			var n := bolts[i]
			var y := -way
			var x0 := y.cross(Vector3.UP).normalized()
			n.transform = Transform3D(Basis(x0, y, x0.cross(y)) * Basis(Vector3.UP, now * 7.0 * float(k > 0.0 and k < 1.0)) * Basis.from_scale(Vector3(1.5, 1.0, 1.5) * long), tip)
			n.set_instance_shader_parameter("fade", smoothstep(0.20 + 0.07 * i, 0.60 + 0.07 * i, now) * out)
			n.set_instance_shader_parameter("hot", pull + float(k > 0.0) * (0.4 + exp(-maxf(now - hit, 0.0) * 5.0)))
			# vệt đỏ sau đuôi tên
			tails[i].visible = k > 0.0 and now < hit + 0.45
			if tails[i].visible:
				s.phap_b._band(tails[i], PackedVector3Array([goal, goal.lerp(home, 0.35), goal.lerp(home, 0.7), home]), PackedFloat32Array([0.9, 0.7, 0.45, 0.0]))
				tails[i].set_instance_shader_parameter("fade", exp(-maxf(now - hit, 0.0) * 6.0))
			# bảy ngọn đèn vây quanh kẻ bị nguyền, tên ghim thì đèn tắt
			var w := TAU * i / 7.0 + now * 0.5
			var lp := s.ground(p + Vector3(sin(w), 0, cos(w)) * R) + Vector3(0, 0.9 + 0.12 * sin(now * 5.0 + i), 0)
			lamps[i].transform = Transform3D(a._to_eye(lp).scaled(Vector3.ONE * (0.75 + 0.1 * sin(now * 23.0 + i * 3.0))), lp)
			lamps[i].set_instance_shader_parameter("fade", smoothstep(0.35, 0.8, now) * (1.0 if now < hit else exp(-(now - hit) * 9.0)) * 1.4)
			if now < hit and now > 0.5 and randf() < 0.18:
				s.bit(0, lp, Vector3(0, 1.4, 0) + s._ball(0.3), 0.6, 0.40, 0.08, Color(1.0, 0.30, 0.14, 0.9), 0.6)
			if now >= hit and i == int(st0["n"]):
				st0["n"] = i + 1
				e["bang"] = now
				var last := i == 6
				arena.sound("kiem_tran", goal, 0.5 if last else 0.9 + 0.05 * i)
				arena.sound("palm", p, 0.7 if last else 1.1)
				arena._quake(p, 1.4 if last else 0.45)
				arena._ring(goal, -way, 13.0 if last else 5.0, 0.4)
				for j in (70 if last else 16):
					s.bit(4, goal, -way * randf_range(2.0, 9.0) + s._ball(9.0 if last else 5.0), randf_range(0.5, 1.2), 0.55, 0.05, Color(1.0, 0.26, 0.18, 1.0), 1.4)
				for d in a.inside(by, p, R, 7.0):
					s._strike(d, by, &"that_tien", 52.0 if last else 10.0, f, last, not last)
					for j in 8:
						s.bit(4, d.aim(), s._ball(5.0), 0.5, 0.24, 0.03, Color(1.0, 0.22, 0.16, 1.0), 1.4)
				if last:
					arena.sound("no", p, 0.7)
					s._lamp(p + Vector3(0, 3, 0), Color(1.0, 0.2, 0.15), 6.0, 0.7)
					s._patch(p, R * 1.3, s._mats["nut"], 5.0)
					arena._ring(p + Vector3(0, 0.4, 0), Vector3.UP, R * 3.0, 0.5)
					s._linger(by, &"that_tien", p, R, 1.4, 4.0)
					s._wave(by, &"that_tien", p, 14.0, 36.0)          # lời nguyền lan sang người đứng gần
					# ảnh vỡ thành khói đỏ
					for j in 60:
						s.bit(1, soul.transform * Vector3(randf_range(-0.3, 0.3), randf_range(0.2, 1.75), randf_range(-0.2, 0.2)), s._ball(4.0) + Vector3(0, 2.5, 0), 1.3, 1.6, 4.0, Color(0.42, 0.05, 0.08, 0.55), 1.2)
		scr.set_shader_parameter("fire", Vector4(foot.x, foot.y + 7.0, foot.z, 16.0))
		scr.set_shader_parameter("fire_k", 0.30 * show * out + 0.5 * exp(-(now - e.get("bang", -9.0)) * 7.0))
		scr.set_shader_parameter("flash", 0.28 * exp(-after * 6.0) * float(now >= LAST))
		if now < LAST:
			s._danger(e, p, Vector3.UP, 0.0, R)
		else:
			e.erase("danger"))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Tát Đậu Thành Binh ----------

## Vãi nắm đậu vàng ra sân: mỗi hạt mọc lên một thần binh, sáu lính và một tướng, tự tìm địch mà chém, hết giờ tướng nhảy bổ một nhát.
func _bean_army(by: Player, dir: Vector3, t: Node3D) -> void:
	const LIFE := 8.4
	const END := 7.0
	const SIZE := 2.3
	const CHIEF := 5.0
	const RUN := 5.0               # chậm hơn người chạy một chút, chạy đều thì thoát
	const REST := 1.9
	var from := by.global_position
	var f := u._flat((t.global_position - from) if is_instance_valid(t) and t.global_position.distance_to(from) < 30.0 else dir)
	var side := a._right(f)
	arena.gloom(2.0)
	arena.sound("ngoc", by.aim(), 1.3)
	arena.sound("chuong", by.aim(), 0.9)
	if by == arena.me:
		by.rig.gaze(1.9, 2.2, -0.04)
	by.hero.act("Spell_Simple_Shoot", 1.3)
	var nodes: Array = []
	th._dusk(nodes, 2.6, 0.40)
	var men: Array = []
	for i in 7:
		var chief := i == 6
		var row := i / 3
		var spot := from + f * (6.5 if chief else 7.5 + 3.0 * row) + side * (-6.5 if chief else ((i % 3) - 0.6) * 3.4)
		var bean := s._node(s.nhat.ball, m_bean(), by.aim())
		var beam := s._node(a.g["cot"], m["cot"], spot)
		beam.set_instance_shader_parameter("fade", 0.0)
		nodes.append_array([bean, beam])
		men.append({"p": s.ground(spot), "bean": bean, "beam": beam, "up": 0.45 + 0.09 * i + (0.25 if chief else 0.0), "body": null, "cool": 0.5 + 0.27 * i, "dir": f, "size": CHIEF if chief else SIZE, "chief": chief, "swing": -1.0})
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var foes := s._others(by)
		var made := false
		for i in 7:
			var x: Dictionary = men[i]
			var up: float = x["up"]
			var bean: MeshInstance3D = x["bean"]
			var p: Vector3 = x["p"]
			if now < up:
				var k := clampf((now - 0.12) / (up - 0.12), 0.0, 1.0)
				var q := by.aim().lerp(p, k) + Vector3(0, 5.0 * sin(PI * k), 0)
				bean.transform = Transform3D(Basis.from_scale(Vector3.ONE * (0.30 if x["chief"] else 0.20) * float(k > 0.0)), q)
				if k > 0.0:
					s.bit(4, q, s._ball(0.6), 0.5, 0.45, 0.04, Color(1.0, 0.82, 0.40, 1.0), 0.8)
				continue
			if x["body"] == null:
				if made:                    # mỗi khung chỉ dựng một người cho khỏi khựng
					continue
				made = true
				bean.visible = false
				var h := s.quyet._ghost(m_gold(), x["size"])
				h.sword.visible = true
				for c in h._arcs:
					c.visible = false
				(e["nodes"] as Array).append(h)
				x["body"] = h
				arena.sound("chuong", p, 0.7 if x["chief"] else 1.3 + 0.08 * i)
				arena._ring(p + Vector3(0, 0.3, 0), Vector3.UP, 3.0 * x["size"] / SIZE, 0.4, true)
				s._dust(p, 1.2, 4)
				s._patch(p, 1.1 * x["size"] / SIZE, s._mats["nut"], 3.0)
			var body: Hero = x["body"]
			var age := now - up
			var out := 1.0 - smoothstep(END + 0.55, LIFE - 0.15, now)
			var rise := smoothstep(0.0, 0.45, age)
			var beam: MeshInstance3D = x["beam"]
			beam.transform = Transform3D(Basis.from_scale(Vector3(0.8 * x["size"] / SIZE, 9.0, 0.8 * x["size"] / SIZE)), p)
			beam.set_instance_shader_parameter("fade", exp(-age * 3.5) + 0.5 * smoothstep(END + 0.5, END + 0.8, now) * out)
			var pace := Vector3.ZERO
			var foe: Node3D = null
			var best := 26.0
			for d: Node3D in foes:
				var far := Vector2(d.global_position.x - p.x, d.global_position.z - p.z).length()
				if far < best and d.global_position.distance_to(by.global_position) < 34.0:
					best = far
					foe = d
			var reach: float = 1.25 * x["size"]
			if foe != null and age > 0.5 and now < END + 0.4:
				var to := u._flat(foe.global_position - p + x["dir"] * 0.01)
				x["dir"] = (x["dir"] as Vector3).slerp(to, 1.0 - exp(-9.0 * dt)).normalized() if to.dot(x["dir"]) > -0.98 else to
				# mỗi lính nhắm một chỗ quanh địch để khỏi dẫm lên nhau
				var w := TAU * i / 6.0
				var goal: Vector3 = foe.global_position + (Vector3(sin(w), 0, cos(w)) * reach * 0.75 if not x["chief"] else (-side - f * 0.25).normalized() * reach * 0.8)
				var gap := goal - p
				gap.y = 0.0
				if gap.length() > 0.5 and x["swing"] < 0.0:
					pace = gap.normalized() * minf(RUN if not x["chief"] else 4.5, gap.length() * 5.0)
					p = s.ground(p + pace * dt)
					x["p"] = p
			x["cool"] -= dt
			if foe != null and best < reach + 0.9 and x["cool"] <= 0.0 and age > 0.6 and now < END - 0.35 and x["swing"] < 0.0:
				x["swing"] = now + body.slash(randi() % 3, false)
				x["cool"] = REST + (0.7 if x["chief"] else 0.0) + randf() * 0.2
			if x["swing"] > 0.0 and now >= x["swing"]:
				x["swing"] = -1.0
				var c: Vector3 = p + x["dir"] * reach * 0.6 + Vector3(0, 0.55 * x["size"], 0)
				arena.sound("sword", c, 0.7 if x["chief"] else 1.1)
				s.quyet._wave_cut(c - x["dir"] * 0.8, x["dir"], randf_range(-0.9, 0.9), 2.3 * x["size"] / SIZE * 1.3, GOLD, 9.0, 0.28)
				for d in a.inside(by, p + x["dir"] * reach * 0.55, reach * 0.85, 5.0):
					s._strike(d, by, &"tat_dau", 11.0 if x["chief"] else 5.5, x["dir"], false, not x["chief"])
			# tướng nhảy bổ kết màn
			var hop := 0.0
			if x["chief"]:
				if now > END - 0.75 and not e.has("leap"):
					e["leap"] = true
					e["from"] = p
					e["to"] = s.ground(foe.global_position - x["dir"] * 1.5) if foe != null and best < 16.0 else p + x["dir"] * 4.0
					a.warn(by, e["to"], 5.0, 0.75)
					body.full("Gio_Kiem", 1.6)
				if e.has("leap") and now <= END:
					var k := clampf((now - END + 0.75) / 0.75, 0.0, 1.0)
					p = s.ground((e["from"] as Vector3).lerp(e["to"], k))
					x["p"] = p
					hop = 7.0 * sin(PI * pow(k, 0.8))
					s._danger(e, e["to"], Vector3.UP, 0.0, 5.0)
				if now >= END and not e.has("go"):
					e["go"] = true
					e.erase("danger")
					body.slash(2, false)
					arena.sound("giang", p, 0.9)
					arena._quake(p, 1.2)
					arena._ring(p + Vector3(0, 0.4, 0), Vector3.UP, 13.0, 0.5, true)
					s._patch(p, 5.0, s._mats["nut"], 4.0)
					s._dust(p, 4.0, 16)
					s._debris(p, 3.0, 14)
					s._lamp(p + Vector3(0, 3, 0), GOLD, 5.0, 0.5)
					s._crush(by, &"tat_dau", p, 5.6, 46.0)
			body.transform = Transform3D(Basis(Vector3.UP, atan2(x["dir"].x, x["dir"].z)).scaled(Vector3.ONE * x["size"] * maxf(rise, 0.02)), p + Vector3(0, hop - 0.3 * x["size"] * (1.0 - rise), 0))
			body.drive(pace / (x["size"] * 0.6), hop < 0.1, dt)
			for c in body.cloth:
				c.set_instance_shader_parameter("fade", out)
				c.set_instance_shader_parameter("power", 0.15 + 0.7 * exp(-age * 2.5))
			body.sword.set_instance_shader_parameter("fade", out)
			if out < 0.95 and out > 0.05 and randf() < 0.7:
				s.bit(4, p + Vector3(randf_range(-0.4, 0.4) * x["size"], randf() * 1.7 * x["size"], randf_range(-0.4, 0.4)), Vector3(0, 2.0, 0) + s._ball(1.0), 1.0, 0.40, 0.04, Color(1.0, 0.82, 0.42, 1.0), 0.5))
	s._danger(s0, from + f * 8.0, Vector3.UP, 0.0, 5.0)


func m_bean() -> Material:
	if not m.has("dau"):
		m["dau"] = th._mat("mat_troi", {"nguyet": 0.0})
	return m["dau"]


func m_gold() -> Material:
	if not m.has("binh"):
		m["binh"] = th._mat("than_binh", {"tex": load("res://assets/hero/bach_y_mau.png")})
	return m["binh"]


# ---------- Nguyên Từ Sơn ----------

## Ngọn núi quặng từ treo ngược giữa trời: từ quang ngũ sắc kéo người đang bay rơi xuống, hút mọi thứ về chân núi rồi nện xuống.
func _magnet(by: Player, dir: Vector3, t: Node3D) -> void:
	const HIT := 2.75
	const LIFE := 5.2
	const R := 7.2
	const PULL := 15.0
	const TALL := 19.0
	const TICK := 0.45
	const LINES := 10
	const ROCKS := 30
	var at := s._spot(by, dir, t, 24.0)
	s._omen(by, at, 0.0, LIFE - T, a.m["may_gio"], 6.0)
	arena.sound("giang", at, 0.5)
	arena.sound("chuong", at, 0.45)
	if by == arena.me:
		by.rig.gaze(HIT + 1.0, 2.4, 0.13)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, HIT)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.78)
	scr.set_shader_parameter("flash_tint", Vector3(0.80, 0.70, 1.0))
	scr.set_shader_parameter("fire_c", Vector3(0.62, 0.52, 1.0))
	var hill := s._node(g["nui"], m["nui"], at, true)
	hill.extra_cull_margin = 10.0
	nodes.append(hill)
	var arcs: Array[MeshInstance3D] = []
	for i in LINES:
		arcs.append(s.phap_b._strip(m["tu%d" % (i % 5)]))
	nodes.append_array(arcs)
	var rocks := s._many(s._meshes["da"], s._stone, at, ROCKS, 40.0)
	nodes.append(rocks)
	var seed0 := []
	for i in ROCKS:
		seed0.append([randf() * TAU, randf_range(3.5, 13.0), randf_range(0.8, 11.0), randf_range(0.25, 0.9), Basis.from_euler(s._ball(PI)), randf_range(0.7, 1.5)])
	var st0 := {"tick": 0.7}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < HIT - 0.5:
			e["t"] = LIFE
			return
		var show := smoothstep(0.05, 0.65, now)
		var fall := pow(clampf((now - HIT + 0.24) / 0.24, 0.0, 1.0), 2.2)
		var after := maxf(now - HIT, 0.0)
		var out := 1.0 - smoothstep(LIFE - 1.1, LIFE - 0.1, now)
		var hot := smoothstep(0.3, HIT, now) * (1.0 - smoothstep(0.3, 1.6, after))
		var y := lerpf(lerpf(27.0, 11.5, smoothstep(0.0, 1.3, now)) + 0.35 * sin(now * 2.2) + 2.2 * smoothstep(HIT - 0.65, HIT - 0.24, now), -3.2, fall)
		hill.transform = Transform3D(Basis(Vector3.UP, now * 0.35 * (1.0 - fall) + 0.35 * HIT * fall).scaled(Vector3.ONE * TALL), at + Vector3(0, y, 0) + s._ball(0.12) * (exp(-after * 4.0) * float(now > HIT) + 0.4 * smoothstep(HIT - 0.7, HIT - 0.3, now) * (1.0 - fall)))
		hill.set_instance_shader_parameter("fade", show * out)
		hill.set_instance_shader_parameter("hot", hot)
		# đường sức từ: vòng từ đỉnh núi ôm xuống chân
		var mid := at + Vector3(0, maxf(y, 0.0) + 5.0, 0)
		for i in LINES:
			var pts := PackedVector3Array()
			var w := PackedFloat32Array()
			var az := TAU * i / LINES + now * 0.5
			var o := Vector3(sin(az), 0, cos(az))
			var big := (12.0 + 4.0 * (i % 3)) * (0.85 + 0.15 * sin(now * 3.0 + i)) * smoothstep(0.4, 1.2, now)
			for j in 44:
				var th0 := lerpf(0.10, PI - 0.10, j / 43.0)
				var r := big * pow(sin(th0), 2.0)
				var p := mid + o * r * sin(th0) + Vector3(0, r * cos(th0) * 1.1 + 5.0 * cos(th0), 0)
				p.y = maxf(p.y, arena.height(p.x, p.z) + 0.25)
				pts.append(p)
				w.append(0.32 * sin(PI * j / 43.0) + 0.06)
			s.phap_b._band(arcs[i], pts, w)
			arcs[i].set_instance_shader_parameter("fade", show * out * (0.45 + 0.75 * hot) * (0.65 + 0.35 * sin(now * 9.0 + i * 2.0)))
		# đá sắt bị nhấc khỏi đất bay vòng quanh núi, núi nện thì văng ra
		for i in ROCKS:
			var q: Array = seed0[i]
			var az: float = q[0] + now * 1.5 * q[5]
			var r: float = q[1] * lerpf(1.25, 0.80, smoothstep(0.5, HIT, now)) + after * 13.0 * q[5]
			var h: float = q[2] * smoothstep(0.35, 1.5, now) * (1.0 - fall * 0.3) + after * 6.0 - after * after * 14.0
			var gy := s.ground(at + Vector3(sin(az), 0, cos(az)) * r)
			rocks.multimesh.set_instance_transform(i, Transform3D(((q[4] as Basis) * Basis(Vector3.UP, now * 2.0)).scaled(Vector3.ONE * (q[3] * smoothstep(0.3, 0.7, now) * out + 0.001)), gy + Vector3(0, maxf(h, 0.0), 0) - at))
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 8.0, at.z, 15.0))
		scr.set_shader_parameter("fire_k", 0.35 * hot)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			if now > 0.55:
				for d in a.inside(by, at, PULL, 40.0):
					if d is Player:
						var p := d as Player
						if p.flying:             # lực từ kéo phi kiếm rơi thẳng xuống
							p._land()
							p.slow(1.0)
							arena._ring(p.aim(), Vector3.UP, 3.0, 0.35, true)
						var to: Vector3 = at - p.global_position
						to.y = 0.0
						if to.length() > 1.5:
							p.drag(to.normalized() * lerpf(4.2, 2.4, to.length() / PULL))
			if now >= st0["tick"]:
				st0["tick"] += TICK
				for d in a.inside(by, at, R, 30.0):
					if s._strike(d, by, &"nguyen_tu", 6.0, Vector3.ZERO, false, true):
						for j in 5:
							s.bit(4, d.aim(), s._ball(4.0), 0.5, 0.26, 0.03, Color(FIVE[j], 1.0), 1.4)
			for j in 2:
				var x := randf() * TAU
				var o := Vector3(sin(x), 0, cos(x))
				s.bit(4, s.ground(at + o * randf_range(4.0, PULL)) + Vector3(0, 0.3, 0), -o * 5.0 + Vector3(0, 7.0, 0), 1.1, 0.30, 0.04, Color(FIVE[randi() % 5], 1.0), 0.2)
			return
		scr.set_shader_parameter("flash", 0.30 * exp(-after * 5.0))
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("giang", at, 0.6)
		arena.sound("no", at, 0.6)
		arena._quake(at, 1.8)
		for i in 5:
			arena._ring(at + Vector3(0, 0.4 + 0.7 * i, 0), Vector3.UP, R * (3.4 - 0.35 * i), 0.5 + 0.06 * i, i % 2 == 0)
		s._lamp(at + Vector3(0, 3, 0), Color(0.75, 0.68, 1.0), 6.0, 0.8)
		s._patch(at, R * 1.6, s._mats["nut"], 6.0)
		s._dust(at, R, 28)
		s._debris(at, R * 0.8, 30)
		for j in 70:
			var x := randf() * TAU
			s.bit(4, at + Vector3(0, 1.0, 0), Vector3(sin(x), randf_range(0.2, 1.1), cos(x)) * randf_range(7.0, 19.0), 1.2, 0.5, 0.04, Color(FIVE[j % 5], 1.0), 1.3)
		s._crush(by, &"nguyen_tu", at, R, 92.0)
		s._wave(by, &"nguyen_tu", at, 16.0, 30.0)
		s._linger(by, &"nguyen_tu", at, R * 0.7, 1.4, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)
