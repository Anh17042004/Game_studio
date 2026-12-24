class_name ThaoThiet
extends RefCounted
## Thao Thiết Thôn Thiên: hung thú tham ăn thò đầu từ trên trời, há miệng hút cả chiến trường vào bụng,
## ngậm lại nhai rồi phun tất cả xuống.

const T := Spells.DOWN_T
const SNAP := T + 2.55             # ngậm miệng
const SPIT := SNAP + 0.95          # phun ra
const LIFE := SPIT + 2.0
const BIG := 10.0                  # một đơn vị khối nặn thành bao nhiêu mét; cả đầu rộng chừng 40 mét
const R := 11.0
const BITE := 3.4                  # vào tới đây thì bị nhấc lên nuốt
const HINGE := Vector3(0, -0.12, 0.0)

var s: Spells
var a: Dao
var u: Ults
var th: ThanThong
var arena: Arena
var head: Mesh = load("res://assets/skill/thao_thiet_dau.res")
var jaw: Mesh = load("res://assets/skill/thao_thiet_ham.res")
var tile := QuadMesh.new()


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	u = sp.ults
	th = sp.than
	arena = sp.arena
	tile.size = Vector2.ONE * 2.0


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	if id == &"thao_thiet":
		_devour(by, dir, t)


## Dựng cái đầu; trả về hàm đặt tư thế: chỗ đứng, độ chúi, độ há (radian), lửa, hiện.
func beast(nodes: Array) -> Callable:
	var hide := th._mat("thao_thiet")
	var top := s._node(head, hide, Vector3.ZERO)
	var low := s._node(jaw, hide, Vector3.ZERO)
	var gorge := s._node(tile, th._mat("hong"), Vector3.ZERO)
	gorge.sorting_offset = 6.0
	for n: MeshInstance3D in [top, low, gorge]:
		n.extra_cull_margin = 30.0
		nodes.append(n)
	return func(x: Transform3D, open: float, power: float, maw: float, fade: float, run: float) -> void:
		top.transform = x
		low.transform = x * Transform3D(Basis(Vector3.RIGHT, open), HINGE) * Transform3D(Basis(), -HINGE)
		gorge.transform = x * Transform3D(Basis(Vector3.RIGHT, open * 0.20).scaled(Vector3(0.66, 0.26 + 0.42 * open, 0.66)), Vector3(0, -0.34 - 0.36 * open, 0.12))
		gorge.visible = open > 0.08 and fade > 0.5
		gorge.set_instance_shader_parameter("run", run)
		gorge.set_instance_shader_parameter("hot", maxf(maw - 0.8, 0.0))
		for n in [top, low]:
			n.set_instance_shader_parameter("fade", fade)
			n.set_instance_shader_parameter("power", power)
			n.set_instance_shader_parameter("maw", maw)


func _devour(by: Player, dir: Vector3, t: Node3D) -> void:
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	s._omen(by, at, R, LIFE - T - 0.6, u._m["may_do"], 30.0)
	if by == arena.me:
		by.rig.gaze(LIFE - 1.2, 2.2, 0.16)
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var nodes: Array = []
	var sky := s.nhat._sky(at, f, nodes, Vector3(0.030, 0.014, 0.016), Vector3(0.17, 0.085, 0.070), Vector3(0.70, 0.36, 0.20))
	var scr: ShaderMaterial = sky[0]
	scr.set_shader_parameter("cast", Vector3(0.56, 0.46, 0.44))
	var pose := beast(nodes)
	var home := s.ground(at) - f * 15.0 + Vector3(0, 19.5, 0)
	# mây giông ôm quanh cổ
	var soot: ShaderMaterial = th.m["cum"].duplicate()
	soot.set_shader_parameter("dark", Color(0.055, 0.040, 0.046))
	soot.set_shader_parameter("pale", Color(0.30, 0.215, 0.20))
	var banks: Array[Node3D] = []
	for o: Vector3 in [Vector3(0, 9, 12), Vector3(-15, 1, 11), Vector3(15, 1, 11), Vector3(0, -7, 14)]:
		var n := th._swarm_node(th.g["cum"], soot, home + side * o.x + Vector3(0, o.y, 0) - f * o.z, 45.0)
		n.sorting_offset = -60.0
		banks.append(n)
	nodes.append_array(banks)
	var hut: ShaderMaterial = th.m["hut"].duplicate()
	hut.set_shader_parameter("lua", 1.0)
	hut.set_shader_parameter("base", at)
	hut.set_shader_parameter("wide", R)
	var flow := th._swarm_node(th.g["hut"], hut, at, 50.0)
	flow.sorting_offset = 20.0
	var wind := s._node(a.g["gio_xoay"], th._mat("gio_xoay"), at)
	var stones := s._many(s._meshes["da"], s._stone, at, 60, 40.0)
	stones.custom_aabb = AABB(Vector3.ONE * -45, Vector3.ONE * 90)
	var beam := s._node(a.g["cot"], a.m["cot"], at)
	var core := s._node(a.g["cot"], a.m["cot_trang"], at)
	beam.visible = false
	core.visible = false
	nodes.append_array([flow, wind, stones, beam, core])
	var seeds: Array[float] = []
	for i in 60:
		seeds.append(randf())
	var gone: Array[Dictionary] = []          # người đang nằm trong bụng
	var q := {"run": 0.0, "tick": 0, "out": 0.0, "roar": false, "snap": false, "spit": false, "bite": 0, "ate": 0}
	var free := func(d: Player) -> void:
		if not d.dead:
			d.hero.visible = true
			d.collision_layer = 2
	var s0 := s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var show := smoothstep(0.0, 0.5, now) * (1.0 - smoothstep(LIFE - 0.75, LIFE - 0.05, now))
		var sucking := smoothstep(T - 0.10, T + 0.35, now) * (1.0 - smoothstep(SNAP - 0.10, SNAP + 0.05, now))
		var spew := smoothstep(SPIT - 0.04, SPIT + 0.05, now) * (1.0 - smoothstep(SPIT + 0.55, SPIT + 1.0, now))
		# ---- thần thái ----
		var chew := float(now > SNAP and now < SPIT - 0.15)
		var grind := absf(sin((now - SNAP) * 10.5)) * 0.16 * chew
		var open := 1.22 * smoothstep(T - 0.45, T + 0.10, now)
		open = lerpf(open, 0.0, smoothstep(SNAP - 0.13, SNAP + 0.02, now)) + grind
		open = lerpf(open, 1.20, smoothstep(SPIT - 0.12, SPIT + 0.02, now)) * (1.0 - smoothstep(SPIT + 0.9, SPIT + 1.4, now))
		if sucking > 0.0:
			open += 0.035 * sin(now * 23.0) * sucking
		# hạ xuống khỏi mây, chồm tới khi hút, ngửa ra lấy đà rồi quật xuống lúc phun
		var drop := 34.0 * pow(1.0 - smoothstep(0.05, T - 0.05, now), 2.0) + 30.0 * pow(smoothstep(SPIT + 0.85, LIFE, now), 1.6)
		var lean := 0.30 - 0.36 * sucking - 0.40 * smoothstep(SNAP + 0.35, SPIT - 0.14, now) * (1.0 - smoothstep(SPIT - 0.12, SPIT + 0.04, now)) - 0.16 * spew
		var push := 3.0 * sucking + 4.0 * spew - 2.0 * smoothstep(SNAP + 0.3, SPIT - 0.15, now) * (1.0 - spew)
		var shake := s._ball(0.10 * sucking + 0.28 * spew + 0.12 * chew)
		var o := home + Vector3(0, drop, 0) + f * push + shake + side * sin(now * 1.1) * 0.6
		var face := Basis.looking_at(-f, Vector3.UP) * Basis(Vector3.RIGHT, lean) * Basis(Vector3.BACK, 0.05 * sin(now * 1.7) + 0.10 * sin((now - SNAP) * 5.2) * chew)
		var x := Transform3D(face.scaled_local(Vector3.ONE * BIG), o)
		var power := smoothstep(0.55, 1.1, now) * (0.35 + 0.65 * sucking) + 0.9 * chew * (0.6 + 0.4 * sin(now * 21.0)) + 1.0 * spew
		var maw := 0.75 * smoothstep(T - 0.4, T + 0.1, now) * (1.0 - chew) + 0.30 * chew + 1.5 * spew + 0.8 * smoothstep(SPIT - 0.25, SPIT, now) * (1.0 - spew)
		q["run"] += dt * (sucking * 1.7 + 0.15 - spew * 3.2)
		pose.call(x, open, power, maw, 1.0 if now < LIFE - 0.5 else clampf((LIFE - now) / 0.5, 0.0, 1.0), q["run"])
		var mouth := x * Vector3(0, -0.72, 0.55)
		# ---- trời ----
		scr.set_shader_parameter("storm", 0.90 * show)
		(sky[1] as ShaderMaterial).set_shader_parameter("fade", show)
		scr.set_shader_parameter("fire", Vector4(at.x - f.x * 4.0, at.y + 3.0, at.z - f.z * 4.0, 22.0))
		scr.set_shader_parameter("fire_k", 0.40 * sucking + 1.15 * spew)
		scr.set_shader_parameter("pull_at", Vector4(mouth.x, mouth.y, mouth.z, 17.0))
		scr.set_shader_parameter("pull_k", 0.75 * sucking)
		scr.set_shader_parameter("flash", 0.7 * exp(-absf(now - SPIT) * 9.0))
		scr.set_shader_parameter("flash_tint", Vector3(1.0, 0.50, 0.18))
		arena.ember(mouth, 2.2 * spew + 0.8 * sucking, 34.0, Color(1.0, 0.42, 0.14))
		for n in banks:
			n.set_instance_shader_parameter("fade", show * 0.95)
			n.set_instance_shader_parameter("flash", 0.12 * exp(-pow((now - 0.5) * 6.0, 2.0)))
		# ---- dòng xoáy cuốn đá, bụi vào họng ----
		hut.set_shader_parameter("mouth", mouth)
		hut.set_shader_parameter("run", q["run"] * 1.1)
		hut.set_shader_parameter("pull", 1.7 * sucking)
		var axis := mouth - at
		wind.visible = sucking > 0.01
		wind.transform = Transform3D((Basis(Quaternion(Vector3.UP, axis.normalized())) * Basis(Vector3.UP, now * 6.0)).scaled_local(Vector3(R * 0.60, axis.length(), R * 0.60)), at)
		(wind.material_override as ShaderMaterial).set_shader_parameter("fade", sucking * 0.8)
		for i in 60:
			var c := seeds[i]
			var tr := Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)
			if spew > 0.0 or now > SPIT:
				# đá bị phun trở lại xuống sân
				var k := clampf((now - SPIT - c * 0.30) / 0.42, 0.0, 1.0)
				if k > 0.0 and k < 1.0:
					tr = Transform3D(Basis.from_euler(Vector3(c * 9.0 + k * 8.0, k * 6.0, 0)).scaled(Vector3.ONE * (0.35 + 0.9 * c)), axis.lerp(Vector3(sin(c * 60.0), 0.05, cos(c * 60.0)) * 6.5 * c, k))
			elif sucking > 0.0:
				var k := fmod(q["run"] * (0.40 + 0.30 * c) + c * 7.0, 1.0)
				var w := c * 40.0 + k * 8.0
				var r := lerpf(R, 1.0, k)
				var p := Vector3(sin(w) * r, 0.1, cos(w) * r).lerp(axis + Vector3(sin(w), 0, cos(w)), k * k)
				tr = Transform3D(Basis.from_euler(Vector3(w, w * 1.7, 0)).scaled(Vector3.ONE * maxf((0.45 + 1.5 * c * c) * sucking * (1.0 - k * 0.3), 0.001)), p)
			stones.multimesh.set_instance_transform(i, tr)
		# ---- người trong miệng ----
		for g in gone:
			var d: Variant = g["d"]
			if not is_instance_valid(d) or d.dead or g["out"]:
				continue
			d.velocity = Vector3.ZERO
			d.stun_t = maxf(d.stun_t, 0.15)
			if now < SPIT:
				var k := clampf((now - g["t"]) / 0.45, 0.0, 1.0)
				d.global_position = (g["p"] as Vector3).lerp(mouth, k * k) + Vector3(sin(k * 9.0), 0, cos(k * 9.0)) * (1.0 - k) * 1.2
				d.hero.visible = k < 0.92
				d.collision_layer = 0
				if d == arena.me and k >= 0.92:
					scr.set_shader_parameter("red", 0.75)
			else:
				var k := clampf((now - SPIT) / 0.26, 0.0, 1.0)
				d.global_position = mouth.lerp(g["to"], k)
				if k >= 1.0:
					g["out"] = true
					free.call(d)
					scr.set_shader_parameter("red", 0.0)
					d.reset_physics_interpolation()
					s._dust(g["to"], 1.6, 8)
					if s._strike(d, by, &"thao_thiet", 112.0 * (1.0 + minf(0.1 * q["ate"], 0.3)), Vector3.DOWN, true):
						d.press_down(1.0)
						s.ignite(d, by)
		if now < SPIT:
			s._danger(e, at, Vector3.UP, 0.0, R if now < SNAP else 8.0)
		if now < T:
			if now > 0.45 and not q["roar"]:
				q["roar"] = true
				arena.sound("gam", home, 0.36)
				arena._quake(at, 1.2)
			return
		if now < SNAP:
			if not e.has("howl"):
				e["howl"] = true
				arena.sound("gio", mouth, 0.45)
				arena.sound("ma", mouth, 0.42)
				arena._quake(at, 1.6)
				arena._ring(mouth, (at - mouth).normalized(), 40.0, 0.7)
			q["out"] += dt * 90.0
			while q["out"] > 1.0:
				q["out"] -= 1.0
				var w := randf() * TAU
				var p := s.ground(at + Vector3(sin(w), 0, cos(w)) * randf_range(2.0, R * 1.2)) + Vector3(0, 0.3, 0)
				var v := (mouth - p) / 0.9 + Vector3(cos(w), 0, -sin(w)) * 8.0
				match randi() % 5:
					0, 1: s.bit(1, p, v * 0.75, 1.0, 1.0, 2.6, Color(0.42, 0.34, 0.30, 0.60), 0.2)
					2: s.bit(3, p, v, 0.9, 0.34, 0.12, Color(0.40, 0.42, 0.20, 1.0), 0.1)
					_: s.bit(4, p, v, 0.9, 0.20, 0.05, Color(1.0, 0.52, 0.20, 1.0), 0.1)
			var inside := a.inside(by, at, R, 16.0)
			for d in inside:
				if not d is Player or gone.any(func(g: Dictionary) -> bool: return is_same(g["d"], d)):
					continue
				# có tảng đá hay cột chắn giữa mình với cái miệng thì bám trụ được
				if not s._wall(d.aim(), at.lerp(mouth, 0.35)).is_empty():
					continue
				var to: Vector3 = at - d.global_position
				var l := Vector2(to.x, to.z).length()
				if l < BITE and now > T + 0.7 and d._dash_t <= 0.0 and d.titan_t <= 0.0:
					if d.flying:
						d._land()
					var w := gone.size() * 2.4
					gone.append({"d": d, "t": now, "p": d.global_position, "out": false, "to": s.ground(at + Vector3(sin(w), 0, cos(w)) * (0.0 if gone.is_empty() else 2.6)) + Vector3(0, 0.1, 0)})
					q["ate"] += 1
					d.hero.full("Jump_Start", 1.0)
					continue
				d.drag(Vector3(to.x, 0, to.z).normalized() * lerpf(7.6, 4.4, clampf(l / R, 0.0, 1.0)))
			# nuốt luôn chiêu đang bay
			for y: Dictionary in arena._shots:
				if y["by"] != by and not y.has("eaten") and (y["node"] as Node3D).position.distance_to(at + Vector3(0, 2, 0)) < R:
					y["eaten"] = true
					y["dir"] = (mouth - (y["node"] as Node3D).position).normalized()
					y["target"] = null
					y["t"] = maxf(y["t"], y["life"] - 0.25)
					q["ate"] += 1
			if now > T + 0.35 + q["tick"] * 0.55:
				q["tick"] += 1
				for d in inside:
					s._strike(d, by, &"thao_thiet", 5.0, Vector3.UP, false, true)
			return
		if not q["snap"]:
			q["snap"] = true
			arena.sound("no", mouth, 0.55)
			arena.sound("re", mouth, 0.45)
			arena._quake(at, 2.4)
			arena._ring(mouth, f, 34.0, 0.6)
			for i in 34:
				s.bit(4, mouth + s._ball(4.0), s._ball(1.0).normalized() * randf_range(6.0, 18.0), 1.0, 0.5, 0.05, Color(1.0, 0.50, 0.18, 1.0), 1.4, 5.0)
		if now < SPIT:
			var n := int((now - SNAP) / 0.30)
			if n > q["bite"]:
				q["bite"] = n
				arena.sound("hit", mouth, 0.35)
				arena._quake(at, 0.9)
				for i in 16:
					s.bit(4, mouth + side * randf_range(-6, 6), Vector3(0, -6, 0) + s._ball(5.0) + f * 3.0, 0.9, 0.45, 0.05, Color(1.0, 0.40, 0.12, 1.0), 0.8, 6.0)
			if not e.has("aim"):
				e["aim"] = true
				a.warn(by, at, 8.0, SPIT - SNAP)
			return
		# ---- phun ----
		beam.visible = spew > 0.0
		core.visible = beam.visible
		if beam.visible:
			s.nhat._beam(beam, mouth, at, 7.0 + 0.5 * sin(now * 40.0))
			s.nhat._beam(core, mouth, at, 3.6)
			beam.set_instance_shader_parameter("fade", 2.3 * spew)
			core.set_instance_shader_parameter("fade", 1.9 * spew)
			q["out"] += dt * 120.0
			while q["out"] > 1.0:
				q["out"] -= 1.0
				var w := randf() * TAU
				var p := mouth + s._ball(2.5)
				var g := s.ground(at + Vector3(sin(w), 0, cos(w)) * randf() * 6.5)
				s.bit([0, 1, 4][randi() % 3], p, (g - p) / 0.42, 0.42, 1.2, 2.2, Color(1.0, 0.62, 0.30, 0.9), 0.0)
		if not q["spit"]:
			q["spit"] = true
			arena.sound("gam", mouth, 0.42)
			arena.sound("no", at, 0.5)
		if now > SPIT + 0.22 and not e.has("land"):
			e["land"] = true
			e.erase("danger")
			for i in 4:
				var w := TAU * i / 4.0 + 0.4
				s._boom(s.ground(at + Vector3(sin(w), 0, cos(w)) * 3.4) + Vector3(0, 2.8, 0), by, Vector3.UP, 0.0)
			arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 36.0, 0.9)
			s._patch(at, 8.0, s._mats["sem"], 4.6)
			a._slam(by, &"thao_thiet", at, 7.0, 62.0, 2.8, Color(1.0, 0.56, 0.22))
			s._wave(by, &"thao_thiet", at, 17.0, 42.0)
			s._linger(by, &"thao_thiet", at, 6.0, 1.6, 4.0), func() -> void:
		arena.ember(Vector3.ZERO, 0.0)
		for g in gone:
			if is_instance_valid(g["d"]) and not g["out"]:
				g["d"].global_position = g["to"]
				free.call(g["d"]))
	s._danger(s0, at, Vector3.UP, 0.0, R)
