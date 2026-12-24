class_name TuyetE
extends RefCounted
## Tuyệt kỹ cấp kinh thiên theo tài liệu thiết kế: Cửu Long Lạp Cung, Thiên Khuynh Cửu Trùng, Thương Khung Toái Kính, Chúc Long Khai Mục, Cốt Sơn Huyết Táng.

const T := Spells.DOWN_T
const GOLD := Color(1.0, 0.80, 0.42)
const DYES := [Color(0.86, 0.56, 0.20), Color(0.24, 0.56, 0.46), Color(0.72, 0.30, 0.17), Color(0.90, 0.66, 0.28), Color(1.0, 0.74, 0.30), Color(0.26, 0.60, 0.50), Color(0.84, 0.52, 0.18), Color(0.70, 0.28, 0.16), Color(0.30, 0.55, 0.44)]

var s: Spells
var a: Dao
var arena: Arena
var th: ThanThong
var m := {}
var g := {}


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	arena = sp.arena
	th = sp.than


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"cuu_long": _nine(by, dir, t)
		&"cuu_trung": _heavens(by, dir, t)
		&"toai_kinh": _mirror(by, dir, t)
		&"chuc_long": _torch(by, dir, t)
		&"cot_son": _cage(by, dir, t)


func _at(x: float, y: float, z: float, tilt := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(tilt), Vector3(x, y, z))


## Dựng cung điện, mắt xích và đống hoang tàn một lần rồi dùng mãi.
func build() -> void:
	if g.has("cung"):
		return
	var W := TienCanh.WHITE * Color(1.12, 1.12, 1.14, 1.0)
	var GO := TienCanh.GOLD
	var tex := {"stone": arena._tex("rock_face_03"), "wood": arena._tex("oak_wood_planks")}
	m["cung"] = th._mat("cung_bay", tex)
	m["ngoi"] = th._mat("ngoi_bay", {"glaze": Color(0.62, 0.36, 0.07), "old": Color(0.40, 0.22, 0.06)})
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.92, 0.66, 0.26)
	iron.metallic = 0.7
	iron.roughness = 0.38
	iron.emission_enabled = true
	iron.emission = Color(0.55, 0.32, 0.08)
	m["xich"] = iron
	var tc := arena.tien
	var k := TienCanh.Khoi.new()
	var r := TienCanh.Khoi.new()
	# đáy: đài sen đá thót dần, viền vàng, nhìn từ dưới lên vẫn đẹp
	var low := [[21.0, 13.5, 0.0], [18.6, 11.8, -1.15], [15.2, 9.4, -2.25], [11.0, 6.8, -3.35], [6.0, 3.8, -4.5]]
	for i in low.size():
		k.box(_at(0, low[i][2] - 0.55, 0), Vector3(low[i][0] * 2.0, 1.25, low[i][1] * 2.0), W * Color(0.94 - 0.05 * i, 0.94 - 0.05 * i, 0.96 - 0.05 * i, 1.0))
		k.box(_at(0, low[i][2] - 0.05, 0), Vector3(low[i][0] * 2.0 + 0.5, 0.34, low[i][1] * 2.0 + 0.5), GO)
	k.cyl(_at(0, -7.6, 0), 0.3, 3.4, 2.6, 12, GO)
	for e: float in [-1.0, 1.0]:
		tc._rail(k, Vector3(e * 20.6, 0.1, 13.1), Vector3(e * 20.6, 0.1, -13.1))
		tc._rail(k, Vector3(e * 4.0, 0.1, 13.1), Vector3(e * 20.6, 0.1, 13.1))
		tc._rail(k, Vector3(-20.6, 0.1, e * 13.1) if e < 0.0 else Vector3(-20.6, 0.1, -13.1), Vector3(20.6, 0.1, -13.1))
	k.box(_at(0, 0.5, -1.0), Vector3(29.0, 1.2, 17.0), W)
	tc._storey(k, _at(0, 1.1, -1.0), 13.5, 7.6, 6.2, 9, 2.0)
	tc._roof(r, k, _at(0, 7.95, -1.0), 10.0, 5.2, 17.0, 11.0, 2.7, 2.0)
	tc._storey(k, _at(0, 10.2, -1.0), 10.2, 5.3, 3.4, 7, 0.9)
	tc._roof(r, k, _at(0, 14.25, -1.0), 7.2, 3.6, 13.0, 8.2, 2.1, 1.7)
	tc._storey(k, _at(0, 16.0, -1.0), 7.4, 3.7, 3.0, 5, 0.7)
	tc._roof(r, k, _at(0, 19.6, -1.0), 5.6, 0.0, 10.2, 6.6, 4.0, 1.8)
	k.cyl(_at(0, 23.4, -1.0), 0.5, 0.05, 3.2, 8, GO)
	for e: float in [-1.0, 1.0]:
		for z: float in [9.4, -9.4]:
			k.box(_at(e * 17.2, 0.4, z), Vector3(6.4, 0.8, 6.4), W)
			tc._storey(k, _at(e * 17.2, 0.8, z), 2.9, 2.9, 4.2, 3, 0.8)
			tc._roof(r, k, _at(e * 17.2, 5.6, z), 0.02, 0.0, 4.6, 4.6, 3.4, 1.3)
			k.cyl(_at(e * 17.2, 8.9, z), 0.3, 0.04, 1.6, 8, GO)
	g["cung"] = k.mesh()
	_tier_mesh()
	_mirror_mesh()
	_bone_mesh()
	m["mat"] = th._mat("mat_rong")
	m["tia"] = th._mat("cot", {"tint": Color(1.0, 0.70, 0.30), "speed": -2.4})
	g["ngoi"] = r.mesh()
	# hoang tàn: cột gãy, tường đổ quanh hố, hai góc mái cắm xéo
	k = TienCanh.Khoi.new()
	r = TienCanh.Khoi.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 87
	for i in 15:
		var x := TAU * i / 15.0 + rng.randf_range(-0.12, 0.12)
		var d := rng.randf_range(6.6, 10.2)
		var tilt := Vector3(rng.randf_range(-0.28, 0.28), rng.randf() * TAU, rng.randf_range(-0.28, 0.28))
		if i % 3 == 0:
			k.box(_at(sin(x) * d, 0.5, cos(x) * d, tilt), Vector3(rng.randf_range(1.6, 3.2), rng.randf_range(1.2, 2.4), 0.9), W)
		else:
			var h := rng.randf_range(1.6, 5.0)
			var c := _at(sin(x) * d, -0.4, cos(x) * d, tilt)
			k.cyl(c, 0.50, 0.44, h, 12, TienCanh.RED if i % 3 == 1 else W)
			k.cyl(c, 0.78, 0.60, 0.8, 12, W)
			k.cyl(c * _at(0, h, 0), 0.44, 0.01, 0.10, 12, Color(0.30, 0.17, 0.10, 1.0))
	tc._roof(r, k, _at(7.4, -0.6, -4.6, Vector3(0.45, 0.7, 0.35)), 0.02, 0.0, 3.6, 3.6, 2.8, 1.1)
	tc._roof(r, k, _at(-7.2, -0.8, 4.0, Vector3(-0.40, 2.2, 0.50)), 0.02, 0.0, 3.0, 3.0, 2.4, 1.0)
	g["tan"] = k.mesh()
	g["tan_ngoi"] = r.mesh()
	# một mắt xích dài 1, dọc trục Y
	k = TienCanh.Khoi.new()
	var line := PackedVector3Array()
	for i in 13:
		var x := TAU * i / 12.0
		line.append(Vector3(sin(x) * 0.30, cos(x) * 0.62, 0))
	k.tube(line, 0.11, 0.11, 5, Color.WHITE)
	g["mat"] = k.mesh()


## Chín rồng kéo cung điện từ chân trời tới, tản ra chín hướng căng xích giữa trời; xích đứt thì cung điện rơi.
## Đường bay chốt ngay từ lúc niệm nên thấy bóng cung điện là chạy ngang ra ngoài.
func _nine(by: Player, dir: Vector3, t: Node3D) -> void:
	const COME := 1.9
	const SNAP := 2.62
	const HIT := 3.05
	const LIFE := 7.4
	const R := 9.0
	const K := 0.62
	const UP := 19.5
	const LINKS := 13
	const COILS := 0.30              # cỡ rồng
	build()
	var at := s._spot(by, dir, t, 24.0)
	s._omen(by, at, 0.0, SNAP, a.m["may_gio"], 26.0)
	arena.sound("rong", at + Vector3(0, 20, 0), 0.7)
	arena.sound("chuong", at, 0.5)
	if by == arena.me:
		by.rig.gaze(HIT + 1.3, 2.5, 0.31)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, HIT)
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	if t != null:
		var to := t.global_position - by.global_position
		flat = Vector3(to.x, 0, to.z).normalized() if Vector2(to.x, to.z).length() > 0.5 else flat
	# của mình thì bay từ sau lưng địch tới, thấy trọn mặt cung và đầu rồng; của địch thì ngược lại
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var way := (f * 0.86 + side * 0.50).normalized()
	var face := Basis(Vector3.UP, atan2(f.x, f.z) + 0.30)
	var nodes: Array = []
	var scr := th._dusk(nodes, HIT + 1.6, 0.62)
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.86, 0.60))
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.72, 0.34))
	var house: Array[MeshInstance3D] = []
	for n: String in ["cung", "ngoi"]:
		house.append(s._node(g[n], m[n], at, true))
	var ruin: Array[MeshInstance3D] = []
	for n: Array in [["tan", "cung"], ["tan_ngoi", "ngoi"]]:
		var x := s._node(g[n[0]], m[n[1]], at, true)
		x.visible = false
		ruin.append(x)
	nodes.append_array(house)
	nodes.append_array(ruin)
	var links := s._many(g["mat"], m["xich"], at, LINKS * 9, 90.0)
	links.custom_aabb = AABB(Vector3.ONE * -120.0, Vector3.ONE * 240.0)
	nodes.append(links)
	var nine: Array[ThanhLong] = []
	for i in 9:
		var d := ThanhLong.new(s._noise)
		s.add_child(d)
		d.light()
		d.resize(COILS * (1.25 if i == 4 else 1.0))
		d.dye(DYES[i])
		d.day(0.45)
		d.moon(Vector3(0, 0.7, 0) - f * 0.6)
		nine.append(d)
	nodes.append_array(nine)
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < COME:
			e["t"] = LIFE
			return
		var show := smoothstep(0.0, 0.45, now)
		var come := 1.0 - pow(1.0 - clampf(now / COME, 0.0, 1.0), 2.2)
		var loose := maxf(now - SNAP, 0.0)
		var after := maxf(now - HIT, 0.0)
		var fall := pow(clampf(loose / (HIT - SNAP), 0.0, 1.0), 2.0)
		# ---- cung điện
		var air := at + Vector3(0, UP + 0.5 * sin(now * 2.6), 0) - way * 78.0 * (1.0 - come) + Vector3(0, 13.0 * (1.0 - come), 0)
		var pos := air.lerp(at + Vector3(0, 1.4 - 2.6 * smoothstep(0.1, 1.5, after), 0), fall)
		var shake := s._ball(0.35) * exp(-after * 5.0) * float(now > HIT) + s._ball(0.10) * smoothstep(SNAP - 0.5, SNAP, now) * float(now < SNAP)
		var lean := Basis(Vector3.UP.cross(f).normalized(), (0.20 + 0.04 * sin(now * 2.0)) * (1.0 - fall)) * Basis(f, 0.07 * fall)
		var gone := 1.0 - smoothstep(0.35, 1.7, after)
		for n in house:
			n.transform = Transform3D((lean * face).scaled(Vector3.ONE * K), pos + shake)
			n.set_instance_shader_parameter("fade", minf(show * 1.2, 1.0) * gone)
			n.visible = gone > 0.02
		for n in ruin:
			n.visible = after > 0.0
			n.transform = Transform3D(face, at + Vector3(0, -3.0 * smoothstep(LIFE - 1.4, LIFE, now), 0))
			n.set_instance_shader_parameter("fade", 1.0 - smoothstep(LIFE - 1.2, LIFE - 0.1, now))
		# ---- chín rồng: lúc kéo thì xòe quạt phía trước, tới nơi thì tản ra chín hướng
		var fan := lerpf(0.24, TAU / 9.0, smoothstep(COME - 0.75, COME + 0.45, now))
		var ride := 1.0 - smoothstep(0.0, 1.2, loose)
		for i in 9:
			var d := nine[i]
			var az := atan2(way.x, way.z) + (i - 4) * fan + 0.10 * sin(now * 1.7 + i) + loose * 0.5
			var o := Vector3(sin(az), 0.16 * sin(i * 2.1 + now * 1.3) + 0.10 + loose * 0.55, cos(az)).normalized()
			var x := o.cross(Vector3.UP).normalized()
			var y := x.cross(o)
			var base := (air if now > SNAP else pos) + o * (17.0 + 2.5 * (i % 2) + loose * loose * 26.0) + Vector3(0, -1.0 + 3.0 * (i % 3) * 0.6, 0)
			for j in ThanhLong.N:
				var u := j / float(ThanhLong.N - 1)
				var w := smoothstep(0.0, 0.25, u) * (1.0 - 0.35 * u)
				d.pts[j] = base + o * (17.0 * (1.0 - u) - 2.0) + x * sin(j * 0.46 - now * 5.0 + i * 1.3) * 2.0 * w + y * cos(j * 0.38 - now * 4.2 + i) * 1.5 * w
			var roar := clampf(0.25 + 0.75 * smoothstep(COME - 0.1, COME + 0.25, now) * ride + 0.1 * sin(now * 9.0 + i), 0.0, 1.0)
			d.lay(x, (o + Vector3(0, -0.10, 0) + x * 0.12 * sin(now * 2.0 + i)).normalized(), roar, now + i)
			d.fade(show * (1.0 - smoothstep(0.7, 1.5, loose)), 0.5 + 0.5 * roar)
			d.visible = loose < 1.5
			# ---- xích: từ mép đài cung điện tới đai giữa thân; đứt thì các mắt rơi tung
			var from := pos + Vector3(o.x, 0, o.z).normalized() * 9.5 + Vector3(0, -0.6, 0)
			var to: Vector3 = d.pts[9]
			for q in LINKS:
				var id := i * LINKS + q
				var u := (q + 0.5) / LINKS
				var p := from.lerp(to, u) - Vector3(0, sin(u * PI) * lerpf(1.6, 0.25, smoothstep(COME - 0.2, SNAP, now)), 0)
				var long := from.distance_to(to) / LINKS
				var dir_ := (to - from).normalized()
				var b := Basis(Quaternion(Vector3.UP, dir_)) * Basis(Vector3.UP, PI / 2.0 * (q % 2))
				var big := clampf(long * 1.05, 0.4, 2.4) * show
				if loose > 0.0:
					var kick := Vector3(sin(id * 7.1), 0.6 + 0.5 * sin(id * 3.3), cos(id * 5.7)) * 9.0
					p = (air + o * lerpf(9.5, 22.0, u)) + kick * loose - Vector3(0, 17.0 * loose * loose, 0)
					b = Basis.from_euler(Vector3(id, id * 2.0, id * 3.0) + Vector3(5, 7, 3) * loose)
					big = 1.25 * (1.0 - smoothstep(0.8, 1.4, loose))
				links.multimesh.set_instance_transform(id, Transform3D(b.scaled(Vector3.ONE * maxf(big, 0.001)), p - at))
		scr.set_shader_parameter("fire", Vector4(pos.x, pos.y, pos.z, 22.0))
		scr.set_shader_parameter("fire_k", 0.30 * show * gone)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			# mây cuộn dưới đài, linh quang rơi theo đường bay
			for i in 3:
				var b := s._ball(1.0)
				s.bit(1, pos + Vector3(b.x * 13.0, -4.0 + b.y * 1.5, b.z * 9.0), -way * 3.0 + s._ball(1.0), 1.1, 2.6, 5.5, Color(0.95, 0.86, 0.68, 0.34), 0.8)
				s.bit(4, pos + Vector3(b.z * 12.0, -3.0, b.x * 9.0), Vector3(0, -5.0, 0) + s._ball(1.5), 1.1, 0.34, 0.04, Color(GOLD, 1.0), 0.3)
			if now > 1.4:                      # đứng dưới bóng cung điện thì nặng chân
				for d in a.inside(by, at, R, 40.0):
					if d is Player:
						(d as Player).slow(0.3)
		if now >= COME and not e.has("roar"):
			e["roar"] = true
			arena.sound("rong", at + Vector3(0, UP, 0), 0.55)
			arena._quake(at, 1.0)
			arena._ring(pos, Vector3.UP, 30.0, 0.7, true)
		if now >= SNAP and not e.has("snap"):
			e["snap"] = true
			arena.sound("kiem_tran", at + Vector3(0, UP, 0), 0.5)
			for i in 40:
				var x := TAU * i / 40.0
				s.bit(4, pos + Vector3(sin(x) * 12.0, 0, cos(x) * 9.0), Vector3(sin(x), 0.4, cos(x)) * randf_range(4.0, 12.0), 0.7, 0.6, 0.05, Color(1.0, 0.86, 0.5, 1.0), 1.0)
		if now < HIT:
			return
		scr.set_shader_parameter("flash", 0.32 * exp(-after * 5.0))
		if gone > 0.1 and gone < 0.98:         # cung điện rã thành tro vàng
			for i in 5:
				var b := s._ball(1.0)
				s.bit(4, at + Vector3(b.x * 11.0, absf(b.y) * 11.0 * gone + 1.0, b.z * 8.0), Vector3(0, randf_range(1.5, 4.0), 0) + s._ball(1.5), 1.3, 0.42, 0.04, Color(GOLD, 1.0), 0.6)
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("giang", at, 0.5)
		arena.sound("no", at, 0.55)
		arena._quake(at, 2.6)
		for i in 5:
			arena._ring(at + Vector3(0, 0.4 + 0.8 * i, 0), Vector3.UP, 30.0 - 4.0 * i, 0.75 - 0.06 * i, i % 2 == 0)
		s._lamp(at + Vector3(0, 4, 0), Color(1.0, 0.82, 0.5), 7.0, 0.9)
		s._patch(at, R * 1.7, s._mats["nut"], LIFE - HIT)
		s._dust(at, R * 1.3, 40)
		s._debris(at, R, 34)
		for j in 26:
			var x := TAU * j / 26.0
			s.bit(1, s.ground(at + Vector3(sin(x), 0, cos(x)) * R) + Vector3(0, 1.0, 0), Vector3(sin(x) * 13.0, randf_range(2.0, 5.0), cos(x) * 13.0), 1.9, 2.6, 7.0, Color(0.72, 0.62, 0.50, 0.5), 1.4)
		s._crush(by, &"cuu_long", at, R, 96.0)
		s._wave(by, &"cuu_long", at, 24.0, 34.0)
		s._linger(by, &"cuu_long", at, R * 0.7, 1.6, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Thiên Khuynh Cửu Trùng ----------

## Một tầng trời: đĩa ngọc bán kính 1, dày 1 (co giãn lúc đặt), viền vàng trên dưới, tám đầu đao hất lên.
func _tier_mesh() -> void:
	m["tang"] = th._mat("thien_tang")
	var st := a._st()
	const N := 64
	var rows := [[0.0, -0.5, 0], [0.80, -0.5, 0], [0.80, -0.5, 1], [0.86, -0.38, 1], [0.86, -0.38, 0], [0.93, -0.30, 0], [0.93, 0.26, 0], [0.93, 0.26, 1], [1.0, 0.32, 1], [1.0, 0.46, 1], [0.95, 0.5, 1], [0.95, 0.5, 0], [0.0, 0.5, 0]]
	for i in rows.size():
		var p: Array = rows[maxi(i - 1, 0)]
		var q: Array = rows[mini(i + 1, rows.size() - 1)]
		if i > 0 and rows[i - 1][0] == rows[i][0] and rows[i - 1][1] == rows[i][1]:
			p = rows[i]
		if i < rows.size() - 1 and rows[i + 1][0] == rows[i][0] and rows[i + 1][1] == rows[i][1]:
			q = rows[i]
		var d := Vector2(q[0] - p[0], q[1] - p[1]).normalized()
		for k in N + 1:
			var x := TAU * k / N
			var tip := 0.30 * pow(absf(cos(x * 4.0)), 14.0) if rows[i][0] > 0.99 else 0.0
			st.set_color(Color(rows[i][2], 0, 0))
			st.set_normal(Vector3(sin(x) * d.y, -d.x, cos(x) * d.y))
			st.add_vertex(Vector3(sin(x) * (rows[i][0] + tip * 0.22), rows[i][1] + tip, cos(x) * (rows[i][0] + tip * 0.22)))
	for i in rows.size() - 1:
		for k in N:
			var o := i * (N + 1) + k
			for j: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(j)
	g["tang"] = st.commit()


## Trời nghiêng, chín tầng thiên cung treo lơ lửng rồi lần lượt sập xuống chồng thành tháp; tầng thứ chín nện thì nổ.
## Mỗi tầng ghìm chân thêm một ít: lướt ra khỏi bóng trước tầng cuối là thoát phần nặng nhất.
func _heavens(by: Player, dir: Vector3, t: Node3D) -> void:
	const FIRST := 1.30
	const GAP := 0.27
	const LAST := FIRST + GAP * 8.0
	const DROP := 0.34
	const LIFE := 7.2
	const R := 8.6
	const TALL := 2.15
	build()
	var at := s._spot(by, dir, t, 24.0)
	s._omen(by, at, 0.0, LAST - 0.6, a.m["may_gio"], 34.0)
	arena.sound("giang", at, 0.4)
	arena.sound("chuong", at, 0.4)
	if by == arena.me:
		by.rig.gaze(LAST + 1.3, 2.35, 0.32)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, LAST)
	var nodes: Array = []
	var scr := th._dusk(nodes, LAST + 1.6, 0.70)
	scr.set_shader_parameter("flash_tint", Vector3(0.72, 0.88, 1.0))
	scr.set_shader_parameter("fire_c", Vector3(0.46, 0.74, 1.0))
	var tier: Array[MeshInstance3D] = []
	for i in 9:
		var n := s._node(g["tang"], m["tang"], at, true)
		n.extra_cull_margin = 20.0
		n.set_instance_shader_parameter("id", float(i))
		tier.append(n)
	nodes.append_array(tier)
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	var axis := flat.cross(Vector3.UP).normalized()
	var st0 := {"n": 0}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < FIRST:
			e["t"] = LIFE
			return
		var show := smoothstep(0.0, 0.7, now)
		var after := maxf(now - LAST, 0.0)
		for i in 9:
			var hit := FIRST + GAP * i
			var r := (R + 1.2) * (1.0 - 0.066 * i)
			var fall := pow(clampf((now - hit + DROP) / DROP, 0.0, 1.0), 2.0)
			# treo trên trời: cả chồng nghiêng như trời lệch trục, tầng cao thì nhỏ và xoay ngược nhau
			var hang := at + Vector3(0, 16.0 + 3.6 * (i - st0["n"] * 0.76) + 14.0 * (1.0 - show) + 0.4 * sin(now * 1.6 + i), 0) + flat * (0.55 * i)
			var rest := at + Vector3(0, TALL * (i + 0.5), 0)
			var lean := Basis(axis, 0.24 * (1.0 - fall))
			var spin := Basis(Vector3.UP, (0.5 if i % 2 == 0 else -0.5) * (now * (1.0 - fall) + hit * fall) + i * 0.4)
			var p := hang.lerp(rest, fall)
			var fade := show
			if now > hit:                        # mỗi tầng mới nện xuống thì cả tháp rung
				p += s._ball(0.10) * exp(-fposmod(now - FIRST, GAP) * 14.0) * float(now < LAST)
			if after > 0.0:                      # nổ: ba tầng trên trượt xuống cắm xéo quanh hố, các tầng còn lại rã thành sao
				if i >= 6:
					var az := TAU * (i - 6) / 3.0 + 0.6
					var o := Vector3(sin(az), 0, cos(az))
					var go := clampf(after / 0.75, 0.0, 1.0)
					var land := s.ground(at + o * (R + 2.2)) + Vector3(0, 0.9, 0)
					p = rest.lerp(land, go) + Vector3(0, sin(go * PI) * 5.0, 0)
					lean = Basis(o.cross(Vector3.UP).normalized(), -0.95 * go)
					r *= lerpf(1.0, 0.62, go)
					fade = 1.0 - smoothstep(LIFE - 1.3, LIFE - 0.1, now)
				else:
					p += Vector3(0, -0.35 * after, 0) + s._ball(0.12) * exp(-after * 4.0)
					fade = 1.0 - smoothstep(0.15 + 0.12 * (5 - i), 0.9 + 0.14 * (5 - i), after)
			tier[i].transform = Transform3D(lean * spin * Basis.from_scale(Vector3(r, TALL, r)), p)
			tier[i].set_instance_shader_parameter("fade", fade)
			tier[i].set_instance_shader_parameter("hot", clampf(0.25 * show + fall * float(now < hit + 0.3) + 1.2 * smoothstep(LAST - 0.5, LAST, now), 0.0, 1.6) * exp(-after * 1.6))
			tier[i].visible = fade > 0.02
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 12.0, at.z, 20.0))
		scr.set_shader_parameter("fire_k", 0.30 * show * exp(-after * 2.0))
		if now < LAST:
			s._danger(e, at, Vector3.UP, 0.0, R)
			for i in 2:
				var x := randf() * TAU
				s.bit(4, at + Vector3(sin(x) * R * 1.2, randf_range(16.0, 34.0), cos(x) * R * 1.2), Vector3(0, -14.0, 0), 1.4, 0.34, 0.05, Color(0.62, 0.86, 1.0, 1.0), 0.0)
			if st0["n"] < 8 and now >= FIRST + GAP * st0["n"]:
				var k: int = st0["n"]
				st0["n"] = k + 1
				arena.sound("giang", at, 0.9 - 0.04 * k)
				arena._quake(at, 0.5 + 0.09 * k)
				arena._ring(at + Vector3(0, TALL * k + 0.4, 0), Vector3.UP, R * 1.9, 0.4, k % 2 == 0)
				s._dust(at, R * 0.9, 10)
				for d in a.inside(by, at, R, 30.0):
					if s._strike(d, by, &"cuu_trung", 5.0, Vector3.ZERO, false, true) and d is Player:
						(d as Player).slow(0.22 + 0.03 * k)
			return
		scr.set_shader_parameter("flash", 0.34 * exp(-after * 5.0))
		if after < 1.4:
			for i in 4:
				var b := s._ball(1.0)
				s.bit(4, at + Vector3(b.x * R, absf(b.y) * 11.0 + 0.5, b.z * R), Vector3(0, randf_range(2.0, 6.0), 0) + s._ball(2.0), 1.3, 0.42, 0.04, Color(0.66, 0.88, 1.0, 1.0), 0.6)
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("giang", at, 0.5)
		arena.sound("no", at, 0.55)
		arena._quake(at, 2.5)
		for i in 6:
			arena._ring(at + Vector3(0, 0.4 + 2.4 * i, 0), Vector3.UP, 27.0 - 2.6 * i, 0.7 - 0.04 * i, i % 2 == 0)
		s._lamp(at + Vector3(0, 6, 0), Color(0.66, 0.86, 1.0), 7.0, 0.9)
		s._patch(at, R * 1.8, s._mats["nut"], LIFE - LAST)
		s._dust(at, R * 1.2, 36)
		s._debris(at, R, 34)
		for j in 80:
			var x := randf() * TAU
			s.bit(4, at + Vector3(0, randf_range(1.0, 14.0), 0), Vector3(sin(x), randf_range(0.0, 0.7), cos(x)) * randf_range(9.0, 22.0), 1.2, 0.55, 0.04, Color(0.70, 0.90, 1.0, 1.0) if j % 3 else Color(1.0, 0.84, 0.5, 1.0), 1.2)
		s._crush(by, &"cuu_trung", at, R, 66.0)
		s._wave(by, &"cuu_trung", at, 19.0, 32.0)
		s._linger(by, &"cuu_trung", at, R * 0.7, 1.5, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Thương Khung Toái Kính ----------

var _shard: Array = []             # [tâm mảnh, chậm rơi]: chung với khối, để chỗ mảnh rơi thật thì mới trúng

## Bầu trời là tấm gương tròn bán kính 26, nứt theo vòng và tia; mỗi mảnh nhớ tâm và số riêng để tự rơi trong shader.
func _mirror_mesh() -> void:
	m["guong"] = th._mat("troi_guong")
	m["rach"] = th._mat("vet_rach_troi")
	var rng := RandomNumberGenerator.new()
	rng.seed = 106
	const N := 13
	var rad := [0.0, 2.4, 5.2, 8.6, 13.0, 19.0, 26.0]
	var pt := []
	for i in rad.size():
		var row := []
		for k in N:
			var x := TAU * (k + rng.randf_range(-0.30, 0.30) + 0.5 * (i % 2)) / N
			row.append(Vector3(sin(x), 0, cos(x)) * (rad[i] * rng.randf_range(0.86, 1.14)))
		pt.append(row)
	var st := a._st()
	var n := 0
	for i in rad.size() - 1:
		for k in N:
			var A: Vector3 = pt[i][k]
			var B: Vector3 = pt[i][(k + 1) % N]
			var C: Vector3 = pt[i + 1][(k + 1) % N]
			var E: Vector3 = pt[i + 1][k]
			var parts := [[Vector3.ZERO, C, E]] if i == 0 else ([[A, B, C], [A, C, E]] if rng.randf() < 0.5 else [[A, B, E], [B, C, E]])
			for p: Array in parts:
				var mid: Vector3 = (p[0] + p[1] + p[2]) / 3.0
				var id := rng.randf()
				_shard.append([mid, id])
				for y: float in [0.05, -0.05]:
					for j in 3:
						for v: Array in [[mid, 0.0], [p[j], 1.0], [p[(j + 1) % 3], 1.0]]:
							st.set_normal(Vector3.UP * signf(y))
							st.set_uv(Vector2(mid.x, mid.z))
							st.set_uv2(Vector2(id, v[1]))
							st.add_vertex(v[0] + Vector3(0, y, 0))
							n += 1
	g["guong"] = st.commit()
	# mũi kính khổng lồ rơi sau cùng: sáu mặt phẳng, mũi chúc xuống
	st = a._st()
	var rows := [[0.02, -8.5], [1.25, -3.4], [1.7, 1.6], [1.0, 5.4], [0.02, 7.6]]
	for i in rows.size() - 1:
		for k in 6:
			var c := []
			for z: Array in [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]:
				var x: float = TAU * float(z[1]) / 6.0
				c.append(Vector3(sin(x) * rows[z[0]][0] * (1.0 + 0.16 * sin(z[1] % 6 * 2.4)), rows[z[0]][1] + 0.5 * sin(z[1] % 6 * 1.7) * float(z[0] > 0), cos(x) * rows[z[0]][0] * 0.62))
			var mid: Vector3 = (c[0] + c[1] + c[2] + c[3]) / 4.0
			var nor: Vector3 = (c[2] - c[0]).cross(c[3] - c[1]).normalized()
			if nor.dot(Vector3(mid.x, 0, mid.z)) < 0.0:
				nor = -nor
			for j in 4:
				for v: Array in [[mid, 0.0], [c[j], 1.0], [c[(j + 1) % 4], 1.0]]:
					st.set_normal(nor)
					st.set_uv(Vector2.ZERO)
					st.set_uv2(Vector2(0.0, v[1]))
					st.add_vertex(v[0])
	g["mui"] = st.commit()


## Trời nứt như gương, vỡ ra lộ biển sao; mảnh trời rơi như mưa, mũi kính lớn nhất cắm xuống giữa vòng.
## Vết rách còn đứng lại trên đất: ai chạm vào bị quăng sang chỗ khác.
func _mirror(by: Player, dir: Vector3, t: Node3D) -> void:
	const SNAP := 1.55
	const HIT := 3.05
	const LIFE := 7.2
	const R := 8.0
	const HIGH := 18.0
	build()
	var at := s._spot(by, dir, t, 24.0)
	s._omen(by, at, 0.0, 0.6, a.m["may_gio"], 30.0)
	arena.sound("kiem_tran", at + Vector3(0, 12, 0), 0.45)
	if by == arena.me:
		by.rig.gaze(HIT + 1.1, 2.35, 0.30)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, HIT)
	var nodes: Array = []
	var scr := a._screen(nodes)
	scr.set_shader_parameter("flash_tint", Vector3(0.75, 0.90, 1.0))
	scr.set_shader_parameter("fire_c", Vector3(0.50, 0.74, 1.0))
	scr.set_shader_parameter("land", Vector3(0.42, 0.50, 0.78))
	var pane := s._node(g["guong"], m["guong"], at + Vector3(0, HIGH, 0))
	pane.custom_aabb = AABB(Vector3(-34, -HIGH - 6.0, -34), Vector3(68, HIGH + 10.0, 68))
	pane.set_instance_shader_parameter("high", HIGH)
	pane.rotation.y = randf() * TAU
	var tip := s._node(g["mui"], m["guong"], at, true)
	tip.set_instance_shader_parameter("solid", 1.0)
	tip.extra_cull_margin = 20.0
	var q := QuadMesh.new()
	var tears: Array[MeshInstance3D] = []
	var holes: Array[Vector3] = []
	for i in 3:
		var x := TAU * i / 3.0 + randf() * 1.2
		var p := s.ground(at + Vector3(sin(x), 0, cos(x)) * randf_range(4.5, 7.0))
		holes.append(p)
		var n := s._node(q, m["rach"], p + Vector3(0, 1.9, 0))
		n.scale = Vector3(4.2, 4.6, 1.0)
		n.extra_cull_margin = 6.0
		n.set_instance_shader_parameter("id", float(i) + randf())
		n.set_instance_shader_parameter("open", 0.0)
		tears.append(n)
	nodes.append_array([pane, tip])
	nodes.append_array(tears)
	# mảnh nào rơi vào vòng thì ghi giờ chạm đất
	var rain: Array = []
	var land := sqrt(2.0 * HIGH / 34.0)
	for d: Array in _shard:
		var p: Vector3 = pane.global_transform * (d[0] as Vector3)
		if Vector2(p.x - at.x, p.z - at.z).length() < R * 1.5:
			rain.append([SNAP + float(d[1]) * 1.30 + land, s.ground(p)])
	rain.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var st0 := {"rain": 0, "knock": 0, "moved": []}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < SNAP:
			e["t"] = LIFE
			return
		var out := 1.0 - smoothstep(LIFE - 1.2, LIFE - 0.1, now)
		var after := maxf(now - HIT, 0.0)
		scr.set_shader_parameter("storm", 0.62 * smoothstep(0.0, 0.5, now) * (1.0 - smoothstep(SNAP, SNAP + 0.15, now)))
		scr.set_shader_parameter("stars", smoothstep(SNAP - 0.02, SNAP + 0.12, now) * out)
		scr.set_shader_parameter("flash", 0.30 * exp(-absf(now - SNAP) * 9.0) + 0.22 * exp(-after * 5.0) * float(now > HIT))
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 2.0, at.z, 14.0))
		scr.set_shader_parameter("fire_k", 0.9 * smoothstep(HIT - 0.2, HIT, now) * exp(-after * 1.2))
		pane.set_instance_shader_parameter("age", now - SNAP)
		pane.set_instance_shader_parameter("crack", 30.0 * pow(clampf(now / SNAP, 0.0, 1.0), 1.7))
		pane.set_instance_shader_parameter("fade", smoothstep(0.0, 0.3, now) * out)
		var fall := pow(clampf((now - HIT + 0.42) / 0.42, 0.0, 1.0), 1.8)
		tip.visible = now > SNAP
		tip.transform = Transform3D(Basis(Vector3.UP, now * 2.2 * (1.0 - fall)) * Basis(Vector3.RIGHT, 0.12 * fall), at + Vector3(0, lerpf(HIGH + 3.0 + 1.5 * (1.0 - smoothstep(SNAP, HIT - 0.5, now)), 5.4, fall), 0) + s._ball(0.18) * exp(-after * 6.0) * float(now > HIT))
		tip.scale = Vector3.ONE * 1.25 * smoothstep(SNAP, SNAP + 0.5, now)
		tip.set_instance_shader_parameter("fade", out)
		if now < SNAP:
			if st0["knock"] < 4 and now > [0.30, 0.70, 1.02, 1.30][st0["knock"]]:
				st0["knock"] += 1
				arena.sound("kiem_tran", at + Vector3(0, HIGH, 0), 1.5 - 0.2 * float(st0["knock"]))
				arena._quake(at, 0.35 + 0.15 * float(st0["knock"]))
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("snap"):
			e["snap"] = true
			arena.sound("no", at + Vector3(0, HIGH, 0), 1.3)
			arena.sound("kiem_tran", at + Vector3(0, HIGH, 0), 0.6)
			arena._quake(at, 1.6)
			for i in 60:
				var x := randf() * TAU
				s.bit(4, at + Vector3(sin(x), 0, cos(x)) * randf_range(0.0, 20.0) + Vector3(0, HIGH, 0), s._ball(4.0) + Vector3(0, -6.0, 0), 1.4, 0.40, 0.04, Color(0.80, 0.94, 1.0, 1.0), 0.3, 9.0)
		# từng mảnh chạm đất: cắt người đứng đúng chỗ ấy
		while st0["rain"] < rain.size() and now >= rain[st0["rain"]][0]:
			var p: Vector3 = rain[st0["rain"]][1]
			if st0["rain"] % 9 == 0:
				arena.sound("kiem_tran", p, randf_range(1.5, 2.0))
			st0["rain"] += 1
			for i in 3:
				s.bit(4, p + Vector3(0, 0.4, 0), s._ball(3.5) + Vector3(0, 4.0, 0), 0.6, 0.30, 0.03, Color(0.80, 0.94, 1.0, 1.0), 0.8, 9.0)
			for d in a.inside(by, p, 1.7, 7.0):
				if s._strike(d, by, &"toai_kinh", 3.5, Vector3.ZERO, false, true) and d is Player:
					(d as Player).slow(0.35)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		# vết rách đứng lại: chạm vào thì bị quăng sang chỗ khác
		for i in 3:
			tears[i].set_instance_shader_parameter("open", smoothstep(0.10 * i, 0.35 + 0.10 * i, after) * out)
		if after > 0.4 and out > 0.6:
			for i in 3:
				for d in a.inside(by, holes[i], 1.25, 4.0):
					if st0["moved"].has(d):
						continue
					st0["moved"].append(d)
					s._strike(d, by, &"toai_kinh", 14.0, Vector3.ZERO, false, true)
					arena.sound("ma", holes[i], 1.5)
					if d is Player and not d is Khach and not (d as Player).giant() and not (d as Player).clash and (d as Player).kiep.is_empty():
						var x := randf() * TAU
						var there := s.ground(at + Vector3(sin(x), 0, cos(x)) * randf_range(9.0, 12.0))
						s.phap_b._put(d as Player, there)
						arena._ring(there + Vector3(0, 1.0, 0), Vector3.UP, 4.0, 0.35, true)
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("giang", at, 0.7)
		arena.sound("no", at, 0.8)
		arena._quake(at, 2.3)
		for i in 4:
			arena._ring(at + Vector3(0, 0.4 + 0.9 * i, 0), Vector3.UP, 24.0 - 3.5 * i, 0.65 - 0.05 * i, i % 2 == 0)
		s._lamp(at + Vector3(0, 4, 0), Color(0.70, 0.88, 1.0), 6.5, 0.8)
		s._patch(at, R * 1.6, s._mats["nut"], LIFE - HIT)
		s._dust(at, R, 24)
		for j in 90:
			var x := randf() * TAU
			s.bit(4, at + Vector3(0, randf_range(0.5, 6.0), 0), Vector3(sin(x), randf_range(0.2, 1.0), cos(x)) * randf_range(8.0, 20.0), 1.2, 0.5, 0.04, Color(0.82, 0.95, 1.0, 1.0), 1.0, 7.0)
		s._crush(by, &"toai_kinh", at, R, 84.0)
		s._wave(by, &"toai_kinh", at, 17.0, 32.0)
		s._linger(by, &"toai_kinh", at, R * 0.6, 1.4, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Chúc Long Khai Mục ----------

## Rồng đỏ quấn kín bầu trời. Mở mắt thì sáng lòa, đốt kẻ đứng giữa trời mà nhìn về phía nó;
## nhắm mắt thì đêm đen, rồi mắt bật mở lần nữa phóng hai luồng nhật quang xuống giữa vòng.
## Quay lưng lại, hoặc có vật che đầu, thì không bị đốt.
func _torch(by: Player, dir: Vector3, t: Node3D) -> void:
	const OPEN := 1.55
	const SHUT := 3.25
	const HIT := 4.05
	const LIFE := 7.4
	const R := 9.0
	const TICK := 0.28
	const BIG := 1.30
	const RING := 25.0
	const HIGH := 27.0
	build()
	var at := s._spot(by, dir, t, 24.0)
	s._omen(by, at, 0.0, 0.8, a.m["may_gio"], 34.0)
	arena.sound("rong", at + Vector3(0, HIGH, 0), 0.42)
	if by == arena.me:
		by.rig.gaze(HIT + 0.9, 2.35, 0.36)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, HIT)
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	if t != null:
		var to := t.global_position - by.global_position
		flat = Vector3(to.x, 0, to.z).normalized() if Vector2(to.x, to.z).length() > 0.5 else flat
	# của mình thì đầu rồng ở sau lưng địch nhìn về phía mình; của địch thì đầu ở sau lưng nó
	var f := -flat if by == arena.me else flat
	var base := atan2(-f.x, -f.z)
	var nodes: Array = []
	var scr := a._screen(nodes)
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.66, 0.30))
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.80, 0.50))
	var rong := ThanhLong.new(s._noise)
	s.add_child(rong)
	rong.resize(BIG)
	rong.dye(Color(0.60, 0.105, 0.055))
	rong.day(0.18)
	rong.moon(Vector3(0, 0.5, 0) - f * 0.6)
	rong.fade(0.0, 0.0)
	nodes.append(rong)
	var suns: Array[MeshInstance3D] = []
	var rays: Array[MeshInstance3D] = []
	for i in 2:
		var x := s._node(a.g["tam"], m["mat"], at)
		x.extra_cull_margin = 40.0
		suns.append(x)
		var y := s._node(a.g["cot"], m["tia"], at)
		y.extra_cull_margin = 60.0
		rays.append(y)
	nodes.append_array(suns)
	nodes.append_array(rays)
	var st0 := {"tick": OPEN + 0.10}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < OPEN:
			e["t"] = LIFE
			return
		var show := smoothstep(0.0, 0.8, now)
		var out := 1.0 - smoothstep(LIFE - 1.4, LIFE - 0.2, now)
		var after := maxf(now - HIT, 0.0)
		var lids := smoothstep(OPEN, OPEN + 0.14, now) * (1.0 - smoothstep(SHUT, SHUT + 0.22, now)) + smoothstep(HIT - 0.14, HIT - 0.02, now) * (1.0 - smoothstep(0.7, 1.5, after))
		var dark := smoothstep(SHUT + 0.02, SHUT + 0.35, now) * (1.0 - 0.45 * smoothstep(HIT - 0.12, HIT, now)) * (1.0 - smoothstep(1.2, 2.6, after))
		var pre := 0.55 * smoothstep(0.0, 0.7, now) * (1.0 - smoothstep(OPEN, OPEN + 0.12, now))
		# ---- ngày và đêm
		var lit := smoothstep(OPEN, OPEN + 0.12, now) * (1.0 - smoothstep(SHUT, SHUT + 0.2, now))
		scr.set_shader_parameter("storm", maxf(pre, 0.92 * dark))
		scr.set_shader_parameter("flash", lit * (0.24 + 0.16 * exp(-(now - OPEN) * 4.0)) * (1.0 - dark) + 0.30 * exp(-after * 5.0) * float(now > HIT))
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 4.0, at.z, 26.0))
		scr.set_shader_parameter("fire_k", 0.95 * smoothstep(HIT - 0.12, HIT, now) * exp(-after * 1.3))
		# ---- thân quấn thành vòng quanh trời, đầu thò vào trong nhìn xuống
		var step := ThanhLong.LONG * BIG / (ThanhLong.N - 1) / RING
		var crawl := base + 0.42 - 3.4 * pow(1.0 - clampf(now / 1.45, 0.0, 1.0), 2.0) + 0.05 * sin(now * 0.9)
		for i in ThanhLong.N:
			var az := crawl - i * step
			var neck := 1.0 - smoothstep(0.0, 7.0, i)
			var r := RING - 8.0 * neck + 2.0 * sin(i * 0.55 - now * 1.6)
			rong.pts[i] = at + Vector3(sin(az) * r, HIGH - 10.5 * neck * smoothstep(0.6, 1.5, now) + 2.2 * sin(i * 0.42 - now * 1.9) * (1.0 - neck) - 0.10 * i, cos(az) * r)
		var run := (rong.pts[0] - rong.pts[1]).normalized()
		var gaze := (at + Vector3(0, 9.0, 0) + f * 17.0 - rong.pts[0]).normalized()
		var look := (run * lerpf(1.0, 0.12, smoothstep(0.7, 1.5, now)) + gaze * 1.1 * smoothstep(0.5, 1.4, now)).normalized()
		var jaw := 0.15 + 0.75 * smoothstep(OPEN - 0.15, OPEN + 0.1, now) * (1.0 - smoothstep(OPEN + 0.6, OPEN + 1.2, now)) + 0.75 * smoothstep(HIT - 0.3, HIT, now) * (1.0 - smoothstep(0.5, 1.2, after))
		rong.lay(Vector3.UP.cross(run).normalized(), look, jaw, now)
		rong.fade(show * out, 0.3 + 0.9 * lids)
		# ---- hai con mắt là hai mặt trời
		for i in 2:
			var eye: Vector3 = rong.eyes[i] + look * 0.6
			suns[i].global_position = eye
			suns[i].scale = Vector3.ONE * maxf((13.0 + 1.2 * sin(now * 23.0 + i)) * lids, 0.001)
			suns[i].visible = lids > 0.01
			var hit := smoothstep(HIT - 0.10, HIT, now) * (1.0 - smoothstep(0.55, 1.0, after))
			var to: Vector3 = at - eye
			var wide := 0.35 + 1.9 * hit
			rays[i].visible = lids > 0.01
			rays[i].transform = Transform3D(Basis(Quaternion(Vector3.UP, to.normalized())).scaled_local(Vector3(wide * (1.6 if hit < 0.1 else 1.0), to.length() * 1.25, wide * (1.6 if hit < 0.1 else 1.0))), eye)
			rays[i].set_instance_shader_parameter("fade", lids * (0.30 + 1.5 * hit) * out)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			if now > OPEN and now < SHUT:
				if not e.has("open"):
					e["open"] = true
					arena.sound("rong", rong.maw, 0.5)
					arena.sound("lua", at, 0.6)
					arena._quake(at, 1.2)
					arena._ring(rong.maw, look, 24.0, 0.7, true)
				for i in 3:                    # mặt đất bốc hơi nóng
					var x := randf() * TAU
					var g0 := s.ground(at + Vector3(sin(x), 0, cos(x)) * randf_range(0.0, R))
					s.bit(4, g0 + Vector3(0, 0.2, 0), Vector3(0, randf_range(2.0, 5.0), 0), 0.8, 0.34, 0.04, Color(1.0, 0.72, 0.32, 1.0), 0.3)
				if now >= st0["tick"]:
					st0["tick"] += TICK
					for d in a.inside(by, at, R, 30.0):
						var top: Vector3 = d.aim()
						if not s._wall(top + Vector3(0, 0.8, 0), rong.pts[0]).is_empty():
							continue
						if d is Player:
							var to: Vector3 = by.global_position - top       # trên máy người bị đánh, đầu rồng ở phía người ra chiêu
							if Vector2(sin((d as Player).face), cos((d as Player).face)).dot(Vector2(to.x, to.z).normalized()) < -0.25:
								continue
							(d as Player).slow(0.3)
						s._strike(d, by, &"chuc_long", 7.0, Vector3.ZERO, false, true)
			if now > SHUT and not e.has("shut"):
				e["shut"] = true
				arena.sound("chuong", at, 0.4)
				for d in a.inside(by, at, R * 1.4, 30.0):
					if d is Player:
						(d as Player).slow(0.8)
			return
		if after < 0.6:
			for i in 5:
				var x := randf() * TAU
				s.bit(4, at + Vector3(sin(x), 0, cos(x)) * randf_range(0.0, 4.0) + Vector3(0, 0.4, 0), Vector3(sin(x) * 5.0, randf_range(6.0, 13.0), cos(x) * 5.0), 1.0, 0.6, 0.05, Color(1.0, 0.70, 0.28, 1.0), 0.8, 8.0)
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("rong", at, 0.5)
		arena.sound("no", at, 0.6)
		arena._quake(at, 2.3)
		for i in 4:
			arena._ring(at + Vector3(0, 0.4 + 0.8 * i, 0), Vector3.UP, 24.0 - 3.5 * i, 0.65 - 0.05 * i, i % 2 == 0)
		s._lamp(at + Vector3(0, 4, 0), Color(1.0, 0.72, 0.36), 7.0, 0.9)
		s._patch(at, R * 1.5, s._mats["nut"], LIFE - HIT)
		s._dust(at, R, 26)
		s._debris(at, R * 0.8, 24)
		s._crush(by, &"chuc_long", at, R, 72.0)
		s._wave(by, &"chuc_long", at, 18.0, 32.0)
		s._linger(by, &"chuc_long", at, R * 0.6, 1.4, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Cốt Sơn Huyết Táng ----------

## Một xương sườn cong, chân ở gốc tọa độ, ngọn vươn về phía -X lên đỉnh lồng; một gai xương; đốt sống.
func _bone_mesh() -> void:
	m["xuong"] = th._mat("xuong")
	m["so"] = th._mat("xuong", {"skull": 1.0})
	ThanhLong.warm()
	var k := TienCanh.Khoi.new()
	var line := PackedVector3Array()
	var N := 22
	var P := PackedVector3Array()
	for i in N + 1:
		var u := i / float(N)
		line.append(Vector3(1.9 * sin(u * PI * 0.80) - 8.4 * pow(u, 2.3), -1.2 + 13.2 * sin(u * PI * 0.5), 0.0))
	for i in N + 1:
		var u := i / float(N)
		var d := (line[mini(i + 1, N)] - line[maxi(i - 1, 0)]).normalized()
		var x := Vector3(0, 0, 1)
		var y := d.cross(x)
		var r := lerpf(0.74, 0.10, pow(u, 1.25)) * (1.0 + 0.16 * sin(u * 37.0) * (1.0 - u)) + 0.35 * pow(1.0 - u, 9.0)
		for s_ in 11:
			P.append(line[i] + (x * cos(TAU * s_ / 10.0) * 0.72 + y * sin(TAU * s_ / 10.0)) * r)
	k.sheet(P, 10, N, Color.WHITE, Vector2.ONE)
	g["suon"] = k.mesh()
	k = TienCanh.Khoi.new()
	P = PackedVector3Array()
	for i in 9:
		var u := i / 8.0
		var r := 0.52 * pow(1.0 - u, 0.85) * (1.0 + 0.12 * sin(u * 25.0)) + 0.005
		for s_ in 9:
			P.append(Vector3(0.9 * u * u + cos(TAU * s_ / 8.0) * r, 5.4 * u - 0.6, sin(TAU * s_ / 8.0) * r))
	k.sheet(P, 8, 8, Color.WHITE, Vector2.ONE)
	g["gai"] = k.mesh()


## Sọ cổ thú trồi lên khỏi đất, tám cặp xương sườn mọc hai bên rồi khép trên đầu thành lồng; trong lồng gai xương đâm lên từng đợt,
## cuối cùng cả lồng siết lại. Lồng chưa khép thì nhảy hay lướt ra được; khép rồi thì phải lướt.
func _cage(by: Player, dir: Vector3, t: Node3D) -> void:
	const SHUT := 1.50
	const HIT := 3.70
	const LIFE := 7.4
	const R := 7.6
	const RIBS := 16
	const WAVES := [1.85, 2.30, 2.75, 3.20]
	const PER := 13
	build()
	var at := s._spot(by, dir, t, 24.0)
	s._omen(by, at, 0.0, HIT - 0.8, a.m["may_mau"], 26.0)
	arena.sound("giang", at, 0.5)
	arena.sound("ma", at, 0.6)
	if by == arena.me:
		by.rig.gaze(HIT + 0.9, 1.9, 0.20)
	by.hero.full("Gio_Kiem", 1.0)
	a.warn(by, at, R, SHUT)
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	if t != null:
		var to := t.global_position - by.global_position
		flat = Vector3(to.x, 0, to.z).normalized() if Vector2(to.x, to.z).length() > 0.5 else flat
	# sống lưng nằm dọc theo hướng nhìn, hơi chếch cho thấy cả hàng sườn; sọ ở đầu xa, mặt quay về người ra chiêu
	var f := (-flat if by == arena.me else flat).rotated(Vector3.UP, 0.42)
	var side := f.cross(Vector3.UP).normalized()
	var nodes: Array = []
	var scr := th._dusk(nodes, HIT + 1.8, 0.66)
	scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.22, 0.14))
	scr.set_shader_parameter("fire_c", Vector3(1.0, 0.12, 0.05))
	(m["xuong"] as ShaderMaterial).set_shader_parameter("ground", at.y)
	var ribs := s._many(g["suon"], m["xuong"], at, RIBS, 40.0)
	ribs.custom_aabb = AABB(Vector3(-24, -16, -24), Vector3(48, 40, 48))
	ribs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var thorns := s._many(g["gai"], m["xuong"], at, PER * WAVES.size(), 20.0)
	var skull: Array[MeshInstance3D] = []
	for n: String in ["dau", "ham"]:
		var x := s._node(ThanhLong._g[n], m["so"], at, true)
		x.extra_cull_margin = 10.0
		skull.append(x)
	nodes.append_array([ribs, thorns])
	nodes.append_array(skull)
	var root_: Array = []
	for i in PER * WAVES.size():
		var x := randf() * TAU
		root_.append([s.ground(at + Vector3(sin(x), 0, cos(x)) * sqrt(randf()) * (R - 0.8)), randf() * TAU, randf_range(0.7, 1.25)])
	var st0 := {"wave": 0}
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if by.dead and now < SHUT:
			e["t"] = LIFE
			return
		var out := 1.0 - smoothstep(LIFE - 1.4, LIFE - 0.1, now)
		var after := maxf(now - HIT, 0.0)
		var hot := smoothstep(HIT - 0.8, HIT, now) * exp(-after * 1.4)
		var squeeze := pow(clampf((now - HIT + 0.30) / 0.30, 0.0, 1.0), 2.0) * (1.0 - 0.55 * smoothstep(0.1, 1.0, after))
		var tremble := 0.05 * smoothstep(SHUT, HIT, now) * (1.0 - smoothstep(0.0, 0.4, after))
		for i in RIBS:
			var row := i / 2
			var w := 1.0 if i % 2 == 0 else -1.0
			var born := smoothstep(0.10 + 0.07 * row, 0.80 + 0.07 * row, now)
			var close := smoothstep(0.75 + 0.05 * row, SHUT, now)
			var along := (row - 3.5) * 2.35
			var tall := 1.0 - 0.30 * pow(absf(row - 3.2) / 4.0, 2.0)
			var foot := at + f * along + side * w * (R * (0.80 + 0.20 * tall) - 1.5 * squeeze)
			var gy := s.ground(foot)
			foot.y = gy.y - 13.0 * (1.0 - born) - 5.0 * (1.0 - out)
			var open := lerpf(-0.62, 0.0, close) + 0.16 * squeeze + tremble * sin(now * 47.0 + i * 2.0)
			var b := Basis(side * w, Vector3.UP, (side * w).cross(Vector3.UP)) * Basis(Vector3.BACK, open)
			ribs.multimesh.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * tall), foot - at))
		ribs.set_instance_shader_parameter("fade", out)
		ribs.set_instance_shader_parameter("hot", hot)
		# ---- sọ: trồi lên ở đầu sống lưng, há hàm gầm rồi cắn xuống
		var up := smoothstep(0.15, 0.95, now)
		var bite := smoothstep(HIT - 0.25, HIT, now)
		var open := 0.15 + 0.85 * smoothstep(0.9, 1.25, now) * (1.0 - bite) + 0.05 * sin(now * 31.0) * float(now < HIT)
		var look := (f + Vector3(0, -0.42 - 0.25 * bite + 0.10 * sin(now * 1.7), 0) + side * 0.18 * sin(now * 1.3)).normalized()
		var x := look.cross(Vector3.UP).normalized()
		var gz := s.ground(at - f * 9.5)
		var h := Transform3D(Basis(x, x.cross(look), -look).scaled(Vector3.ONE * 6.0), Vector3(gz.x, gz.y + lerpf(-8.0, 15.5 - 5.0 * bite, up) - 9.0 * (1.0 - out), gz.z) + f * (3.0 + 5.0 * bite))
		skull[0].transform = h * Transform3D(Basis(Vector3.RIGHT, open * 0.16), Vector3.ZERO)
		skull[1].transform = h * Transform3D(Basis(Vector3.RIGHT, -open * 0.72), Vector3(0, -0.10, 0.12))
		for n in skull:
			n.set_instance_shader_parameter("fade", out)
			n.set_instance_shader_parameter("hot", 0.4 * smoothstep(0.8, 1.2, now) + hot)
		# ---- gai đâm lên từng đợt
		for i in root_.size():
			var born: float = WAVES[i / PER]
			var go := smoothstep(born - 0.10, born + 0.06, now)
			var g0: Vector3 = root_[i][0]
			var b := Basis(Vector3.UP, root_[i][1]) * Basis(Vector3.RIGHT, 0.22)
			thorns.multimesh.set_instance_transform(i, Transform3D(b.scaled(Vector3(1, 0.02 + 0.98 * go * out, 1) * (float(root_[i][2]) * (0.01 + 0.99 * go))), g0 - at - Vector3(0, 3.5 * (1.0 - out), 0)))
		thorns.set_instance_shader_parameter("fade", out)
		thorns.set_instance_shader_parameter("hot", 0.5 + hot)
		scr.set_shader_parameter("fire", Vector4(at.x, at.y + 3.0, at.z, 13.0))
		scr.set_shader_parameter("fire_k", (0.22 * up + 0.8 * hot) * out)
		if now < 1.1:                                   # đất nứt, máu phun theo chân xương
			for i in 4:
				var w := 1.0 if randf() < 0.5 else -1.0
				var p := s.ground(at + f * randf_range(-8.5, 8.5) + side * w * R)
				s.bit(1, p + Vector3(0, 0.3, 0), Vector3(0, randf_range(2.0, 5.0), 0) + s._ball(1.5), 1.2, 1.2, 3.4, Color(0.30, 0.10, 0.08, 0.5), 1.4)
				s.bit(4, p + Vector3(0, 0.3, 0), Vector3(0, randf_range(5.0, 11.0), 0) + s._ball(2.5), 0.9, 0.40, 0.08, Color(1.0, 0.12, 0.05, 1.0), 0.4, 14.0)
		if now < SHUT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("shut"):
			e["shut"] = true
			arena.sound("gam", at + Vector3(0, 7, 0), 0.45)
			arena.sound("giang", at, 0.8)
			arena._quake(at, 1.4)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, R * 2.4, 0.5, true)
			s._patch(at, R * 1.4, s._mats["nut"], LIFE - SHUT)
			s._dust(at, R, 20)
			a.warn(by, at, R, HIT - SHUT)
		if now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			for d in a.inside(by, at, R + 0.4, 9.0):          # đụng vào xương thì bật lại; đang lướt thì lọt qua kẽ
				if d is Player:
					var to: Vector3 = at - d.global_position
					to.y = 0.0
					if to.length() > R - 1.5:
						(d as Player).drag(to.normalized() * 6.5)
			if st0["wave"] < WAVES.size() and now >= WAVES[st0["wave"]]:
				st0["wave"] += 1
				arena.sound("kiem_tran", at, 0.6 + 0.08 * float(st0["wave"]))
				arena._quake(at, 0.8)
				for d in a.inside(by, at, R, 5.0):
					if s._strike(d, by, &"cot_son", 9.0, Vector3.ZERO, false, true):
						for i in 6:
							s.bit(4, d.aim(), s._ball(4.0) + Vector3(0, 3.0, 0), 0.6, 0.30, 0.05, Color(1.0, 0.14, 0.08, 1.0), 0.6, 9.0)
						if d is Player:
							(d as Player).slow(0.4)
			return
		scr.set_shader_parameter("flash", 0.26 * exp(-after * 5.0))
		if e.has("go"):
			return
		e["go"] = true
		e.erase("danger")
		arena.sound("gam", at, 0.5)
		arena.sound("no", at, 0.6)
		arena._quake(at, 2.2)
		for i in 4:
			arena._ring(at + Vector3(0, 0.4 + 1.6 * i, 0), Vector3.UP, 21.0 - 3.0 * i, 0.6 - 0.04 * i, i % 2 == 0)
		s._lamp(at + Vector3(0, 3, 0), Color(1.0, 0.20, 0.10), 6.5, 0.8)
		s._dust(at, R, 26)
		s._debris(at, R * 0.8, 26)
		for j in 80:
			var z := randf() * TAU
			s.bit(4, at + Vector3(0, randf_range(0.5, 5.0), 0), Vector3(sin(z), randf_range(0.2, 1.1), cos(z)) * randf_range(7.0, 18.0), 1.1, 0.5, 0.06, Color(1.0, 0.14, 0.06, 1.0), 1.1, 8.0)
		s._crush(by, &"cot_son", at, R, 72.0)
		s._wave(by, &"cot_son", at, 16.0, 30.0)
		s._linger(by, &"cot_son", at, R * 0.7, 1.4, 5.0))
	s._danger(s0, at, Vector3.UP, 0.0, R)
