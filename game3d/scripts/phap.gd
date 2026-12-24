class_name Phap
extends RefCounted
## Chín chiêu thường ngoài ngũ hành: Quang, Ám, Lôi, Hỏa và khôi lỗi.

var s: Spells
var a: Dao
var arena: Arena


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	arena = sp.arena


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"pha_hieu": _dawn(by, dir)
		&"kim_lien": _petals(by)
		&"minh_vuong": _mark(by, dir, t)
		&"quy_trao": _grasp(by, dir, t)
		&"anh_phan": _shade(by, dir, t)
		&"phe_hon": _orb(by, dir, t)
		&"loi_chi": _finger(by, dir, t)
		&"tieu_lien": _mine(by, dir, t)
		&"khoi_loi": _puppet(by, dir)


## Đòn Quang: địch lộ vị trí, mình được xóa hiệu ứng xấu.
func _light(d: Node3D, by: Player, id: StringName, dmg: float, dir: Vector3, heavy := false) -> bool:
	if not s._strike(d, by, id, dmg, dir, heavy):
		return false
	by.cleanse()
	if d is Player:
		(d as Player).seen_t = 3.0
	return true


# ---------- Phá Hiểu Kiếm Quang ----------

func _dawn(by: Player, dir: Vector3) -> void:
	const FAR := 26.0
	const SPEED := 30.0
	var from := by.global_position + Vector3(0, 1.25, 0) + dir * 0.8
	var flat := s.ults._flat(dir)
	arena.sound("sword", from, 0.8)
	arena.sound("chuong", from, 2.0)
	var n := s._node(arena._crescent(), a.m["quang_kiem"], from)
	var thin := s._node(arena._crescent(), a.m["quang_kiem"], from)
	s._lamp(from, Color(1.0, 0.86, 0.55), 2.5, 0.8, n)
	var e0 := {"p": from}
	s._add(by, [n, thin], FAR / SPEED + 0.25, func(e: Dictionary, dt: float) -> void:
		var was: Vector3 = e0["p"]
		var gone := minf(e["t"] * SPEED, FAR)
		var pos := from + dir * gone
		if not e.has("stop") and not s._wall(was, pos).is_empty():
			e["stop"] = true
			e["t"] = maxf(e["t"], FAR / SPEED)
		e0["p"] = pos
		var out := 1.0 - smoothstep(FAR / SPEED - 0.15, FAR / SPEED + 0.2, e["t"])
		var size := lerpf(1.6, 3.6, smoothstep(0.0, 0.35, e["t"]))
		n.transform = Transform3D((s._face(dir) * Basis(Vector3.BACK, 0.12) * Basis(Vector3.RIGHT, 1.05)).scaled(Vector3.ONE * size), pos)
		thin.transform = Transform3D((s._face(dir) * Basis(Vector3.BACK, 1.45)).scaled(Vector3.ONE * size * 0.62), pos - dir * 0.6)
		n.set_instance_shader_parameter("fade", out)
		thin.set_instance_shader_parameter("fade", out * 0.8)
		if out < 0.9:
			e.erase("danger")
			return
		s._danger(e, pos, dir, SPEED, 2.0)
		for i in 3:
			s.bit(4, pos + _side(flat) * randf_range(-size, size) * 0.8, -dir * 4.0 + s._ball(1.0), 0.5, 0.22, 0.02, Color(1.0, 0.85, 0.50, 1.0), 1.0)
		for d in s._others(by):
			if not e["hit"].has(d) and Geometry3D.get_closest_point_to_segment(d.aim(), was, pos).distance_to(d.aim()) < 1.6:
				e["hit"].append(d)
				_light(d, by, &"pha_hieu", 34.0, dir, true))


func _side(flat: Vector3) -> Vector3:
	return flat.cross(Vector3.UP).normalized()


# ---------- Kim Liên Hộ Thể ----------

func _petals(by: Player) -> void:
	const LIFE := 7.0
	by.ward = 3
	by.ward_t = LIFE
	by.cleanse()
	arena.sound("ngoc", by.aim(), 0.8)
	arena._ring(by.global_position + Vector3(0, 0.2, 0), Vector3.UP, 5.0, 0.5)
	var n: Array = []
	for i in 3:
		n.append(s._node(s.dao.g["sen"], a.m["sen_vang"], by.aim()))
	var e0 := {"left": 3}
	s._add(by, n, LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if by.ward < e0["left"]:
			e0["left"] = by.ward
			var p: Vector3 = (n[by.ward] as Node3D).position
			arena.sound("kiem_tran", p, 1.4)
			for i in 14:
				s.bit(4, p, s._ball(1.0).normalized() * randf_range(2.0, 7.0), 0.6, 0.24, 0.02, Color(1.0, 0.82, 0.42, 1.0), 1.5)
		if by.ward <= 0 and now < LIFE - 0.1:
			e["t"] = LIFE
		for i in 3:
			var x := TAU * i / 3.0 + now * 2.6
			var node: MeshInstance3D = n[i]
			node.visible = i < by.ward
			var size := 0.36 * smoothstep(0.0, 0.3, now) * (1.0 - smoothstep(LIFE - 0.4, LIFE, now))
			node.transform = Transform3D(Basis(Vector3.UP, x * 2.0).scaled(Vector3.ONE * maxf(size, 0.01)), by.global_position + Vector3(sin(x) * 1.25, 0.95 + 0.12 * sin(now * 3.0 + i), cos(x) * 1.25))
			node.set_instance_shader_parameter("open", 0.72)
			if randf() < 0.12 and node.visible:
				s.bit(4, node.position + Vector3(0, 0.2, 0), Vector3(0, 0.6, 0), 0.7, 0.14, 0.02, Color(1.0, 0.85, 0.50, 1.0), 0.5))


# ---------- Minh Vương Ấn ----------

func _mark(by: Player, dir0: Vector3, t: Node3D) -> void:
	const SPEED := 24.0
	const HOLD := 6.0
	var pos0 := by.hero.hand() + dir0 * 0.4
	arena.sound("palm", pos0, 0.8)
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 1.3
	var n := s._node(q, s.ults._m["hao"], pos0)
	var e0 := {"p": pos0, "dir": dir0, "to": t, "on": null, "hp": 0.0, "at": 0.0}
	s._add(by, [n], HOLD + 1.2, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if e0["on"] == null:
			if now > 1.0:
				e["t"] = e["life"]
				return
			var was: Vector3 = e0["p"]
			e0["dir"] = s._toward(e0["dir"], was, e0["to"], 5.0, dt)
			var pos: Vector3 = was + e0["dir"] * SPEED * dt
			e0["p"] = pos
			n.transform = Transform3D(s._face(e0["dir"]) * Basis(Vector3.BACK, now * 9.0), pos)
			n.set_instance_shader_parameter("fade", 1.6)
			s._danger(e, pos, e0["dir"], SPEED, 1.0)
			s.bit(4, pos + s._ball(0.3), s._ball(0.6), 0.5, 0.22, 0.02, Color(1.0, 0.82, 0.42, 1.0), 1.0)
			if not s._wall(was, pos).is_empty():
				e["t"] = e["life"]
				return
			for d in s._others(by):
				if Geometry3D.get_closest_point_to_segment(d.aim(), was, pos).distance_to(d.aim()) < 1.0:
					if _light(d, by, &"minh_vuong", 16.0, e0["dir"]):
						e.erase("danger")
						e0["on"] = d
						e0["hp"] = d.hp
						e0["at"] = now
						arena.sound("chuong", d.aim(), 1.6)
					else:
						e["t"] = e["life"]
					return
			return
		var d: Variant = e0["on"]
		if not is_instance_valid(d) or not d.alive():
			e["t"] = e["life"]
			return
		# ấn xoay trước ngực địch, trúng thêm một đòn nữa thì nổ
		var p: Vector3 = d.aim()
		var beat := 1.0 + 0.10 * sin(now * 10.0)
		var to_eye: Basis = a._to_eye(p)
		n.transform = Transform3D((to_eye * Basis(Vector3.BACK, now * 1.5)).scaled(Vector3.ONE * beat * 1.15), p + to_eye.z * 0.55)
		n.set_instance_shader_parameter("fade", 1.5)
		if e0["hp"] - d.hp > 3.0 and now - e0["at"] > 0.12:
			e["t"] = e["life"]
			arena.sound("no", p, 1.3)
			arena.sound("chuong", p, 1.3)
			arena._quake(p, 0.8)
			s._lamp(p, Color(1.0, 0.80, 0.42), 5.0, 0.4)
			arena._ring(p, a._to_eye(p).z, 6.5, 0.45)
			for i in 26:
				s.bit(4, p, s._ball(1.0).normalized() * randf_range(4.0, 11.0), 0.7, 0.30, 0.03, Color(1.0, 0.82, 0.42, 1.0), 2.0)
			for x in a.inside(by, p - Vector3(0, 1.1, 0), 3.8, 4.0):
				_light(x, by, &"minh_vuong", 34.0, (x.global_position - by.global_position).normalized(), true)
			return
		e0["hp"] = d.hp)


# ---------- U Minh Quỷ Trảo ----------

func _grasp(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 2.3
	const WAIT := 0.50
	var at := s._spot(by, dir, t, 18.0)
	arena.sound("ma", at, 1.8)
	a.warn(by, at, R, WAIT)
	var pool := {"n": s._patch(at, R * 1.2, s.ults._m["dat"], 1.6, 0.08)}
	const N := 5
	var hands := s._many(s.ults._g["quy"], s.ults._m["quy"], at, N, 5.0)
	var s0 := s._add(by, [hands], 1.6, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		if is_instance_valid(pool["n"]):
			pool["n"].set_instance_shader_parameter("fade", smoothstep(0.0, 0.3, now) * (1.0 - smoothstep(1.2, 1.6, now)))
		var up := smoothstep(WAIT - 0.08, WAIT + 0.10, now) * (1.0 - smoothstep(1.15, 1.5, now))
		for i in N:
			var x := TAU * i / N + 0.4
			var o := Vector3(sin(x), 0, cos(x)) * (0.0 if i == 0 else 1.25)
			var size := 2.5 if i == 0 else 1.35
			var b := s._face(-o.normalized() if i > 0 else s.ults._flat(dir)) * Basis(Vector3.RIGHT, -0.25 - 0.35 * smoothstep(WAIT, WAIT + 0.3, now) + 0.08 * sin(now * 14.0 + i))
			hands.multimesh.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * size * maxf(up, 0.01)), o - (s.ults._flat(dir) * 0.6 if i == 0 else Vector3.ZERO) + Vector3(0, lerpf(-1.6, 1.0 * size * 0.62, up), 0)))
		if now < WAIT:
			s._danger(e, at, Vector3.UP, 0.0, R)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			arena.sound("re", at, 0.7)
			arena._quake(at, 0.5)
			s._dust(at, 1.4, 7)
			for i in 14:
				s.bit(4, at + s._ball(1.0), Vector3(0, randf_range(2, 7), 0) + s._ball(2.0), 0.8, 0.26, 0.03, Color(0.62, 0.30, 1.0, 1.0), 1.0)
			s._linger(by, &"quy_trao", at, R, 0.9, 4.0)
			for d in a.inside(by, at, R, 3.5):
				if s._strike(d, by, &"quy_trao", 34.0, Vector3.UP, true):
					s.sap(d, by, 34.0)
					if d is Player:
						(d as Player).bind(0.6))
	s._danger(s0, at, Vector3.UP, 0.0, R)


# ---------- Ảnh Phân Thân ----------

func _shade(by: Player, dir: Vector3, t: Node3D) -> void:
	const HIT := 0.55
	var flat := s.ults._flat(dir)
	var at := by.global_position + flat * 7.0
	if t != null and t.global_position.distance_to(by.global_position) < 18.0:
		at = t.global_position
		flat = s.ults._flat(at - by.global_position + flat * 0.01)
	arena.sound("dash", by.aim(), 0.7)
	arena.sound("ma", at, 2.0)
	var shade := Hero.new()
	s.add_child(shade)
	shade.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for c in shade.cloth:
		c.material_override = s.ults._m["quy"]
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.sword.material_override = s.ults._m["quy"]
	for x in shade._arcs:
		x.material_override = a.m["cao_den"]
	var from := by.global_position
	# lướt tới sau lưng địch rồi chém ngược lại
	var to := s.ground(at + flat * 1.7)
	s._add(by, [shade], HIT + 0.75, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var k := smoothstep(0.0, 0.26, now)
		shade.position = from.lerp(to, k) + _side(flat) * sin(PI * k) * 2.2
		shade.rotation.y = atan2(flat.x, flat.z) + (PI if k > 0.9 else 0.0)
		var fade := smoothstep(0.0, 0.08, now) * (1.0 - smoothstep(HIT + 0.2, HIT + 0.65, now))
		for c in shade.cloth:
			c.set_instance_shader_parameter("fade", fade)
		shade.sword.set_instance_shader_parameter("fade", fade)
		shade.drive(flat * 9.0 if k < 0.95 else Vector3.ZERO, true, dt)
		s.bit(1, shade.position + Vector3(0, randf_range(0.2, 1.7), 0) + s._ball(0.3), s._ball(0.5), 0.7, 0.6, 1.4, Color(0.10, 0.05, 0.16, 0.6), 1.0)
		if now > 0.28 and not e.has("cut"):
			e["cut"] = true
			shade.slash(1, false)
		if now >= HIT and not e.has("go"):
			e["go"] = true
			arena.sound("sword", at, 0.75)
			a._claw(at + Vector3(0, 1.1, 0), -flat, 1.7, a.m["cao_den"], 1)
			for d in a.inside(by, to - flat * 1.2, 2.5, 2.8):
				if s._strike(d, by, &"anh_phan", 36.0, -flat, true):
					s.sap(d, by, 36.0)
		elif now < HIT:
			s._danger(e, at, Vector3.UP, 0.0, 2.4))


# ---------- Phệ Hồn Châu ----------

func _orb(by: Player, dir0: Vector3, t: Node3D) -> void:
	const SPEED := 8.5
	const LIFE := 3.6
	var p0 := by.hero.hand() + dir0 * 0.7
	arena.sound("ma", p0, 1.5)
	var ball := s._node(a.g["cau"], s.ults._m["cau"], p0)
	var disk := s._node(a.g["tam"], s.ults._m["dia"], p0)
	var e0 := {"p": p0, "dir": dir0, "to": t}
	s._add(by, [ball, disk], LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var was: Vector3 = e0["p"]
		var to: Variant = e0["to"]
		if is_instance_valid(to) and to.alive():
			e0["dir"] = (e0["dir"] as Vector3).slerp((to.aim() - was).normalized(), 1.0 - exp(-3.2 * dt)).normalized()
		var pos: Vector3 = was + e0["dir"] * SPEED * dt
		e0["p"] = pos
		var k := smoothstep(0.0, 0.3, now) * (1.0 - smoothstep(LIFE - 0.3, LIFE, now))
		ball.transform = Transform3D(Basis.from_scale(Vector3.ONE * maxf(0.34 * k, 0.01)), pos)
		disk.transform = Transform3D((a._to_eye(pos) * Basis(Vector3.BACK, now * 3.0)).scaled(Vector3.ONE * maxf(1.05 * k, 0.01)), pos)
		s._danger(e, pos, e0["dir"], SPEED, 1.0)
		var o := s._ball(1.0).normalized() * 1.5
		s.bit(4, pos + o, -o / 0.4 + e0["dir"] * SPEED, 0.4, 0.16, 0.04, Color(0.66, 0.34, 1.0, 1.0), 0.0)
		s.bit(1, pos, s._ball(0.4), 0.8, 0.5, 1.2, Color(0.10, 0.05, 0.16, 0.6), 1.0)
		if not s._wall(was, pos).is_empty():
			e["t"] = LIFE
			return
		for d in s._others(by):
			if d.aim().distance_to(pos) < 0.95 and not e.has("go"):
				if s._strike(d, by, &"phe_hon", 40.0, e0["dir"], true):
					e["go"] = true
					e["t"] = LIFE
					s.sap(d, by, 40.0)
					by.hp = minf(by.hp + 16.0, Player.MAX_HP)
					arena._ring(pos, a._to_eye(pos).z, 4.5, 0.4, true)
					for i in 18:
						var q: Vector3 = d.aim() + s._ball(0.6)
						s.bit(4, q, (by.aim() - q) / 0.7, 0.7, 0.24, 0.08, Color(0.72, 0.36, 1.0, 1.0), 0.0))


# ---------- Độ Kiếp Lôi Chỉ ----------

func _finger(by: Player, dir: Vector3, t: Node3D) -> void:
	var from := by.hero.hand()
	arena.sound("loi", from, 1.6)
	var hit: Array[Node3D] = []
	var next: Node3D = t if t != null and t.global_position.distance_to(by.global_position) < 20.0 else null
	if next == null:
		var w := s._wall(from, from + dir * 18.0)
		a.bolt(from, w["position"] if not w.is_empty() else from + dir * 18.0, 0.05, a.m["set"], 0.25)
		return
	for i in 3:
		if next == null or not s._wall(from, next.aim()).is_empty():
			break
		var at: Vector3 = next.aim()
		a.bolt(from, at, 0.075 - 0.015 * i, a.m["set"], 0.34)
		a.bolt(from, at, 0.035, a.m["set"], 0.22, 1)
		s._lamp(at, Color(0.68, 0.52, 1.0), 3.5, 0.25)
		for j in 14:
			s.bit(4, at, s._ball(1.0).normalized() * randf_range(3.0, 8.0), 0.5, 0.20, 0.02, Color(0.74, 0.58, 1.0, 1.0), 1.6)
		hit.append(next)
		s._strike(next, by, &"loi_chi", [32.0, 24.0, 18.0][i], (at - from).normalized(), i == 0)
		from = at
		next = null
		var best := 9.0
		for d in s._others(by):
			var far: float = d.aim().distance_to(from)
			if not hit.has(d) and far < best:
				best = far
				next = d


# ---------- Tiểu Hỏa Liên ----------

func _mine(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 3.4
	const LIFE := 14.0
	const FLY := 0.55
	var at := s._spot(by, dir, t, 9.0)
	var from := by.hero.hand()
	arena.sound("lua", from, 1.4)
	var bud := s._node(s.dao.g["sen"], a.m["sen_lua"], from)
	bud.extra_cull_margin = 5.0
	var e0 := {"boom": -1.0}
	s._add(by, [bud], LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		var k := clampf(now / FLY, 0.0, 1.0)
		var pos := from.lerp(at + Vector3(0, 0.08, 0), k) + Vector3(0, sin(PI * k) * 1.8, 0)
		var pop: float = e0["boom"]
		if pop < 0.0:
			bud.transform = Transform3D(Basis(Vector3.UP, now * 1.2).scaled(Vector3.ONE * 0.62), pos)
			bud.set_instance_shader_parameter("open", 0.12 + 0.10 * sin(now * 4.0))
			if randf() < 0.5:
				s.bit(4, pos + Vector3(0, 0.4, 0), Vector3(0, 1.2, 0) + s._ball(0.4), 0.7, 0.16, 0.02, Color(1.0, 0.46, 0.14, 1.0), 0.6)
			if k < 1.0:
				return
			s._danger(e, at, Vector3.UP, 0.0, 2.2)
			if not a.inside(by, at, 2.3, 2.5).is_empty() or now > LIFE - 1.4:
				e0["boom"] = now + 0.28
				arena.sound("ngoc", at, 1.5)
			return
		var after := now - pop
		if after < 0.0:
			bud.set_instance_shader_parameter("open", 0.5)
			return
		if not e.has("go"):
			e["go"] = true
			e.erase("danger")
			s._boom(at + Vector3(0, 0.7, 0), by, Vector3.UP, 0.0)
			s._linger(by, &"tieu_lien", at, 2.8, 2.0, 3.0)
			for d in a.inside(by, at, R, 4.0):
				if s._strike(d, by, &"tieu_lien", 44.0, (d.global_position - at + Vector3(0, 0.4, 0)).normalized(), true):
					s.ignite(d, by)
		var b := 1.0 - pow(1.0 - clampf(after / 0.3, 0.0, 1.0), 3.0)
		bud.transform = Transform3D(Basis(Vector3.UP, after).scaled(Vector3.ONE * lerpf(0.7, 3.0, b)), at + Vector3(0, 0.1, 0))
		bud.set_instance_shader_parameter("open", b)
		bud.set_instance_shader_parameter("fade", 1.0 - smoothstep(0.3, 0.8, after))
		if after > 0.85:
			e["t"] = LIFE)


# ---------- Khôi Lỗi Thuật ----------

## Rối gỗ: bot tưởng là người thật.
class Puppet extends Dummy:
	var lord: Player
	var left := 70.0

	func alive() -> bool:
		return left > 0.0 and is_inside_tree()

	func hurt(dmg: float, dir: Vector3, _by: Node3D = null, _pierce := 0.0) -> bool:
		left -= dmg
		hp = left
		_vel += Vector3(dir.z, 0, -dir.x) * clampf(dmg * 0.22, 2.0, 9.0)
		return true


func _puppet(by: Player, dir: Vector3) -> void:
	const LIFE := 5.0
	var at := s.ground(by.global_position + s.ults._flat(dir) * 2.6)
	arena.sound("re", at, 1.3)
	var d := Puppet.new()
	d.lord = by
	d.setup(s._solid("oak_wood_planks", 1.2, Color(0.95, 0.80, 0.62)), s._bark)
	d.bar.visible = false
	d.position = at
	d.collision_layer = 0
	s.add_child(d)
	arena.targets.append(d)
	# bot ở gần bị lừa ngay
	for b in arena.targets:
		if b is Bot and b != by and b.global_position.distance_to(at) < 18.0:
			(b as Bot).foe = d
			(b as Bot)._refoe = LIFE * 0.8
	for i in 12:
		s._leaf(at + Vector3(0, randf_range(0.2, 1.8), 0), s._ball(3.0))
	s._dust(at, 0.6, 3)
	s._add(by, [d], LIFE, func(e: Dictionary, _dt: float) -> void:
		var now: float = e["t"]
		d.scale = Vector3.ONE * smoothstep(0.0, 0.25, now) * 1.0 + Vector3.ONE * 0.001
		d.rotation.y = sin(now * 5.0) * 0.8
		if d.left <= 0.0:
			e["t"] = LIFE, func() -> void:
		arena.targets.erase(d)
		if is_instance_valid(d) and d.is_inside_tree():
			# rối vỡ thì nổ mảnh gỗ
			arena.sound("no", at, 1.5)
			s._debris(at, 1.0, 8)
			s._dust(at, 0.9, 4)
			if is_instance_valid(by):
				for x in a.inside(by, at, 3.0, 3.0):
					s._strike(x, by, &"khoi_loi", 24.0, (x.global_position - at + Vector3(0, 0.3, 0)).normalized(), true))
