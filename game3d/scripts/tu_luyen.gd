class_name TuLuyen
extends Node3D
## Cảnh giới trong trận: gom tu vi từ linh châu, linh mạch và chiến đấu, đủ thì độ kiếp để lên cảnh giới mới.
## Đấu tay đôi qua mạng và bãi tập không dùng hệ này (realm = -1); bãi tập chỉ cho xem thử độ kiếp.

signal omen(who: Player, goal: int)        # có người bắt đầu độ kiếp
signal rose(who: Player, goal: int)        # lên cảnh giới
signal broke(who: Player, goal: int)       # độ kiếp thất bại

const NAMES := ["Luyện Khí", "Trúc Cơ", "Kim Đan", "Nguyên Anh"]
const NEED := [260.0, 620.0, 800.0]           # tu vi cần để lên bậc kế tiếp
const TOP := [240.0, 300.0, 350.0, 410.0]  # máu tối đa
const RANK := [0.85, 1.0, 1.12, 1.25]      # hệ số sát thương
const TINT := [Color(0.55, 0.95, 0.75), Color(0.36, 0.72, 1.0), Color(1.0, 0.76, 0.34), Color(0.70, 0.50, 1.0)]
const GIFT := ["", "Đã ngự kiếm được, bấm Nhảy hai lần", "Đã dùng được tuyệt kỹ và đấu chiêu", "Đã hóa rồng, hóa hổ được: nút Hóa hình (G), đổi hình (V)"]
const BOLTS := [3, 6, 9]
const GAP := [0.46, 0.40, 0.34]            # hai tia sét cách nhau bao lâu
const RISE := 1.0
const BLAST := 9.0                         # thiên lôi lan ra chừng này mét
const FRAIL := 0.2                         # mất quá chừng này phần máu vì địch thì độ kiếp hỏng
const ORBS := 36                           # mười viên cuối mọc bên Kiếm Trủng
const WEST := 26
const ORB := 9.0
const SIT := 1.2                           # tu vi mỗi giây khi thiền; linh mạch nhanh gấp năm
const RICH := 6.0
const PEAK := 9.0
const WELL := 4.5                          # bán kính linh mạch
const AWE := 9.0
const SKY := 34.0

var s: Spells
var a: Dao
var arena: Arena
var on := false                            # trận này có tu luyện
var m := {}
var wells: Array[Vector3] = []
var orbs: Array[Dictionary] = []
var _wells: Array[Node3D] = []
var _bank: MultiMeshInstance3D
var _body: Mesh = load("res://assets/skill/nguyen_anh.res")
var _auras := {}
var _tick := 0.0
var _mist := 0.0
var _key := 0


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	arena = sp.arena
	for k: Array in [["vong", "linh_vong", {}], ["mach", "linh_vong", {"well": 1.0}], ["chau", "linh_chau", {}], ["anh", "nguyen_anh", {}], ["cot", "cot", {"tint": Color(0.30, 0.78, 0.92), "speed": -0.35, "low": 0.35}],
			["dan", "linh_chau", {"bob": 0.0, "veins": 0.22, "deep": Color(0.72, 0.24, 0.01), "lit": Color(1.0, 0.62, 0.14)}], ["may", "may_xoay", {"tint": Color(0.46, 0.44, 1.0)}]]:
		m[k[0]] = sp.than._mat(k[1], k[2])
	for i in 3:
		m["cot%d" % i] = sp.than._mat("cot", {"tint": TINT[i + 1], "speed": -1.1, "low": 0.42})
	_bank = _balls(ORBS, m["chau"])
	_bank.visible = false
	for i in 5:                            # linh mạch thứ tư nằm trước cung điện trên Tiên Sơn, mạnh hơn hẳn; thứ năm ở Kiếm Trủng
		var x := i * TAU / 3.0 + 0.5
		var p := s.ground(Vector3(sin(x), 0, cos(x)) * 31.0 if i < 3 else (Vector3(0, 0, -122) if i == 3 else Vector3(KiemTrung.POOL.x, 0, KiemTrung.POOL.y)))
		wells.append(p)
		var pool := s._patch(p, WELL, m["mach"], 1.0, 0.09)
		s._live.pop_back()                 # linh mạch nằm đó mãi, không để bộ dọn chiêu thu đi
		pool.set_instance_shader_parameter("tint", Vector3(0.20, 0.80, 0.92))
		var beam := s._node(a.g["cot"], m["cot"], p)
		beam.scale = Vector3(2.3, 9.0, 2.3) if i != 3 else Vector3(3.4, 26.0, 3.4)
		beam.set_instance_shader_parameter("fade", 0.26)
		_wells.append_array([pool, beam])
	for n in _wells:
		n.visible = false


func _balls(n: int, mat: Material) -> MultiMeshInstance3D:
	var q := QuadMesh.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = n
	for i in n:
		mm.set_instance_custom_data(i, Color(randf(), 0.0, 0, 0))
	var x := MultiMeshInstance3D.new()
	x.multimesh = mm
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.custom_aabb = AABB(Vector3(-190, -20, -70), Vector3(260, 60, 140)) if n > 1 else AABB(Vector3.ONE * -3.0, Vector3.ONE * 6.0)
	add_child(x)
	return x


# ---------- vào trận, ra trận ----------

func open(who: Array) -> void:
	close()
	on = true
	for p: Player in who:
		set_realm(p, 0)
		p.hp = p.top
		p.tu = 0.0
	orbs.clear()
	for i in ORBS:
		orbs.append({"at": Vector3.ZERO, "wait": 0.0, "size": 0.0, "live": false, "i": i})
		_sow(orbs[i])
	_bank.visible = true
	for n in _wells:
		n.visible = true


func close() -> void:
	on = false
	_bank.visible = false
	for n in _wells:
		n.visible = false
	var all: Array = arena.targets.duplicate()
	all.append(arena.me)
	for p: Variant in all:
		if p is Player:
			p.settle()
			p.realm = -1
			p.look = 0
			p.top = Player.MAX_HP
			p.hp = minf(p.hp, p.top)
			p.rank = 1.0
			p.tu = 0.0
			p.awe = 0


func set_realm(p: Player, r: int) -> void:
	p.realm = r
	p.look = r
	p.top = TOP[r]
	p.rank = RANK[r]


func full(p: Player) -> bool:
	return p.realm >= 0 and p.realm < 3 and p.tu >= NEED[p.realm]


func gain(p: Player, v: float) -> void:
	if not on or p.dead or p.realm < 0 or p.realm > 2 or full(p) or not p.kiep.is_empty():
		return
	if p is Bot:                           # bot không biết mệt, bớt đi cho ngang người chơi
		v *= lerpf(0.42, 0.72, (p as Bot).skill)
	p.tu = minf(p.tu + v, NEED[p.realm])
	if full(p):
		if p == arena.me:
			arena.sound("ngoc", p.aim(), 0.8)
			arena.hint.emit("Tu vi viên mãn. Tìm chỗ vắng rồi bấm Độ kiếp để lên %s" % NAMES[p.realm + 1])
		if p.sit:
			p.settle()


## Hạ người thì đoạt một nửa tu vi của họ.
func slain(who: Player, by: Node3D) -> void:
	if on and by is Player and by != who:
		gain(by, 90.0 + who.tu * 0.5)
	who.tu = 0.0


# ---------- linh châu và linh mạch ----------

func _sow(o: Dictionary) -> void:
	var space := get_world_3d().direct_space_state
	for i in 12:
		var x := randf() * TAU
		var r := sqrt(randf_range(0.03, 1.0)) * 46.0
		var p := s.ground(Vector3(sin(x) * r, 0, cos(x) * r) if o["i"] < WEST else Vector3(KiemTrung.C.x + sin(x) * r * 0.72, 0, KiemTrung.C.y + cos(x) * r * 0.72))
		if arena.su.room(p) < 2.0:         # chỗ đã bị Kiếp Khí nuốt
			continue
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 25, 0), p + Vector3(0, -1, 0), 1)
		var h := space.intersect_ray(q)
		if h.is_empty() or (h["position"] as Vector3).y < p.y + 0.35:      # không mọc trong đá hay trên mái
			o["at"] = p + Vector3(0, 0.95, 0)
			o["live"] = true
			o["size"] = 0.0
			return
	o["wait"] = 2.0


## Linh châu gần nhất cho bot đi nhặt.
func seek(p: Player, reach: float) -> Vector3:
	var best := reach
	var at := Vector3.INF
	for o in orbs:
		var d: float = (o["at"] as Vector3).distance_to(p.global_position)
		if o["live"] and d < best and not s.hot(o["at"], p):
			best = d
			at = o["at"]
	return at


func at_well(p: Player) -> bool:
	for w in wells:
		if Vector2(p.global_position.x - w.x, p.global_position.z - w.z).length() < WELL and p.global_position.y > w.y - 2.0:
			return true
	return false


## Linh mạch này có người khác đang ngồi.
func taken(w: Vector3, but: Player) -> bool:
	return arena.targets.any(func(q: Node3D) -> bool: return q is Player and q != but and q.alive() and q.global_position.distance_to(w) < WELL + 3.0)


func on_peak(p: Player) -> bool:
	return at_well(p) and p.global_position.z < -90.0


func _physics_process(dt: float) -> void:
	if not on:
		return
	var who: Array = arena.targets.filter(func(t: Node3D) -> bool: return t is Player and (t as Player).realm >= 0 and t.alive())
	for o in orbs:
		if not o["live"]:
			o["wait"] -= dt
			if o["wait"] <= 0.0:
				_sow(o)
			continue
		if o["size"] < 1.0:
			o["size"] = minf(o["size"] + dt * 1.6, 1.0)
		if arena.live:
			for p: Player in who:
				var to := p.aim() - Vector3(0, 0.3, 0) - (o["at"] as Vector3)
				var far := to.length()
				if far < 1.3:
					_eat(p, o)
					break
				if far < 3.6 and p.realm < 3 and not full(p):
					o["at"] += to.normalized() * dt * 9.0
	if not arena.live:
		return
	_mist -= dt
	for p: Player in who:
		gain(p, dt * 0.12)
		if p.sit:
			var rich := at_well(p)
			gain(p, dt * (PEAK if on_peak(p) else RICH if rich else SIT))
			if _mist <= 0.0:
				var way := Vector3(randf_range(-1, 1), randf_range(-0.1, 0.8), randf_range(-1, 1)).normalized()
				s.bit(4, p.aim() + way * 3.4, -way * 3.6, 0.85, 0.30 if rich else 0.20, 0.04, Color(0.35, 0.95, 1.0, 1.0) if rich else Color(0.55, 1.0, 0.85, 0.9), 0.0)
	if _mist <= 0.0:
		_mist = 0.07
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.2
		_press(who)


## Uy áp: đứng gần người có cảnh giới cao hơn thì nặng chân, kém hai bậc thì không giữ nổi kiếm dưới chân.
func _press(who: Array) -> void:
	for p: Player in who:
		var gap := 0
		for q: Player in who:
			if q != p and q.realm > p.realm and q.global_position.distance_to(p.global_position) < AWE:
				gap = maxi(gap, q.realm - p.realm)
		if gap > p.awe and p == arena.me:
			arena.hint.emit("Uy áp của cao thủ %s đè xuống, thân nặng như chì" % NAMES[p.realm + gap])
		p.awe = gap
		if gap >= 2 and p.flying:
			p._land()


func _eat(p: Player, o: Dictionary) -> void:
	if p.realm > 2 or full(p):
		return
	o["live"] = false
	o["wait"] = randf_range(40.0, 70.0)
	gain(p, ORB)
	if p == arena.me:
		arena.sound("ngoc", o["at"], randf_range(1.35, 1.6))
	for i in 7:
		s.bit(4, o["at"], s._ball(3.4), 0.5, 0.26, 0.03, Color(0.45, 1.0, 0.95, 1.0), 2.0)


# ---------- thiền và độ kiếp ----------

## Nút Thiền: đủ tu vi thì độ kiếp, chưa đủ thì ngồi xuống hoặc đứng lên.
func tap(p: Player) -> bool:
	if p.sit:
		p.settle()
		return true
	if p.realm < 0:
		return not arena.live and arena.wire == null and begin(p)      # bãi tập: xem thử lần lượt ba lần độ kiếp
	if p.realm > 2 or not arena.live:
		return false
	if full(p):
		return begin(p)
	if p.flying or not p.is_on_floor() or p.titan_t > 0.0 or p.charge != &"":
		return false
	p.sit = true
	p.velocity = Vector3.ZERO
	p._pending.clear()
	p.hero.bare = true
	p.hero.stop_act()
	p.hero.full("Thien", 1.0)
	arena.sound("ngoc", p.aim(), 0.65)
	return true


## Địch đánh trúng lúc đang độ kiếp.
func shaken(p: Player, lost: float) -> void:
	p.kiep["lost"] += lost
	if p.kiep["lost"] <= p.top * FRAIL or p.dead:
		return
	var goal: int = p.kiep["goal"]
	p.settle()
	p.tu = NEED[goal - 1] * 0.6
	p.press_down(1.2)
	arena.sound("fail", p.aim())
	if p == arena.me:
		arena.hint.emit("Độ kiếp thất bại: bị đánh trúng quá nặng, tu vi hao tổn")
	broke.emit(p, goal)


func begin(p: Player) -> bool:
	if not p.kiep.is_empty() or p.dead or p.clash or p.beast() or p.stun_t > 0.0 or p.lag_t > 0.0 or p.titan_t > 0.0 or p.big > 1.0 or p.charge != &"":
		return false
	var goal := (p.realm if p.realm >= 0 else p.look % 3) + 1
	if p.flying:
		p._land()
	var base := p.global_position if p.is_on_floor() else s.ground(p.global_position)
	var way := base - a._eye_at()
	way.y = 0.0
	way = way.normalized() if way.length() > 0.5 else Vector3.FORWARD
	_key += 1
	var n: int = BOLTS[goal - 1]
	p.enter_kiep({"goal": goal, "lost": 0.0, "base": base, "yaw": atan2(-way.x, -way.z), "key": _key})
	omen.emit(p, goal)
	_heaven(p, goal, n, base, way)
	return true


## Thiên kiếp: mây xoáy và cột sáng cả bí cảnh đều thấy, sét giáng từng tia, hư ảnh sau lưng rõ dần rồi nhập thể.
func _heaven(p: Player, goal: int, n: int, base: Vector3, way: Vector3) -> void:
	var mine := p == arena.me
	var key := _key
	var gap: float = GAP[goal - 1]
	var last := RISE + gap * n
	var hue: Color = TINT[goal]
	var tall: float = [15.0, 20.0, 26.0][goal - 1]
	var nodes: Array = []
	var cloud := s._node(s._meshes["may"], m["may"], base + Vector3(0, SKY, 0))
	cloud.scale = Vector3(1.5 + 0.35 * goal, 1.0, 1.5 + 0.35 * goal)
	var beam := s._node(a.g["cot"], m["cot%d" % (goal - 1)], base)
	var ghost := s._node(_body, m["anh"], base)
	ghost.set_instance_shader_parameter("tint", Vector3(hue.r, hue.g, hue.b))
	nodes.append_array([cloud, beam, ghost])
	var scr: ShaderMaterial = null
	var flow: ShaderMaterial = null
	var core: MultiMeshInstance3D = null
	if mine:
		scr = a._screen(nodes)
		scr.set_shader_parameter("cast", Vector3(0.40, 0.44, 0.66).lerp(Vector3(hue.r, hue.g, hue.b), 0.25))
		scr.set_shader_parameter("fire_c", Vector3(0.62, 0.66, 0.74).lerp(Vector3(hue.r, hue.g, hue.b), 0.4))
		scr.set_shader_parameter("flash_tint", Vector3(0.34, 0.40, 0.62))
		flow = (s.than.m["hut"] as ShaderMaterial).duplicate()
		flow.set_shader_parameter("base", base)
		flow.set_shader_parameter("wide", 8.0)
		nodes.append(s.than._swarm_node(s.than.g["hut"], flow, base, 40.0))
		p.rig.gaze(last + 0.9, 1.75, 0.27, 0.0, 14.0, -0.6)
		arena.gloom(last + 0.8)
	if goal == 2:
		core = _balls(1, m["dan"])
		nodes.append(core)
	arena.sound("sam", p.aim(), 0.8)
	arena.sound("gio", p.aim(), 0.6)
	a.warn(p, base, BLAST, last)
	var e0 := {"hit": 0, "end": INF, "won": false, "out": 0.0, "run": 0.0, "flash": 0.0}
	s._add(p, nodes, last + 1.9, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var at := p.aim()
		var held: bool = p.kiep.get("key", -1) == key
		if not held and e0["end"] == INF:
			e0["end"] = now                    # gục hoặc bị phá ngang
		var gone := clampf((now - float(e0["end"])) / 1.1, 0.0, 1.0) if e0["end"] != INF else 0.0
		var k := smoothstep(0.0, 0.6, now) * (1.0 - smoothstep(0.0, 1.0, gone))
		e0["flash"] = maxf(e0["flash"] - dt * 4.5, 0.0)
		cloud.rotation.y = -now * 0.5
		cloud.set_instance_shader_parameter("fade", k)
		var pop := sin(clampf(gone * 1.6, 0.0, 1.0) * PI) if e0["won"] else 0.0
		beam.transform = Transform3D(Basis.from_scale(Vector3(1.0 + 0.4 * goal + 3.5 * pop, SKY + 4.0, 1.0 + 0.4 * goal + 3.5 * pop)), base)
		beam.set_instance_shader_parameter("fade", k * (0.42 + 0.4 * e0["flash"]) + 0.32 * pop)
		# hư ảnh ngồi sau lưng, thành công thì thu nhỏ lại nhập vào thân
		var part := smoothstep(0.0, 0.55, gone) if e0["won"] else 0.0
		var spot := (base + way * (tall * 0.45 + 5.0) + Vector3(0, 0.6, 0)).lerp(p.global_position, part)
		ghost.transform = Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.z)).scaled(Vector3.ONE * lerpf(tall, 1.2, part)), spot)
		ghost.set_instance_shader_parameter("fade", smoothstep(0.2, 1.0, now) * (0.62 + 0.60 * e0["hit"] / n) * (1.0 - (smoothstep(0.45, 0.7, gone) if e0["won"] else smoothstep(0.0, 0.5, gone))))
		ghost.set_instance_shader_parameter("hot", minf(e0["flash"] + part, 1.5))
		if core != null:
			var grow: float = e0["hit"] / float(n)
			core.position = (at + Vector3(0, 3.4, 0)).lerp(at, part)
			core.multimesh.set_instance_custom_data(0, Color(0.3, (1.0 + 2.2 * grow) * smoothstep(0.3, 1.0, now) * (1.0 - 0.75 * part) * (1.0 - smoothstep(0.5, 0.7, gone)), 0, 0))
		if mine:
			scr.set_shader_parameter("storm", 0.74 * k)
			scr.set_shader_parameter("flash", e0["flash"] * 0.55)
			scr.set_shader_parameter("fire", Vector4(at.x, at.y, at.z, 5.0))
			scr.set_shader_parameter("fire_k", k * (0.9 + 0.8 * e0["flash"]))
			e0["run"] += dt * (0.9 + 0.12 * goal)
			flow.set_shader_parameter("run", e0["run"])
			flow.set_shader_parameter("pull", 1.1 * k)
			flow.set_shader_parameter("mouth", at + Vector3(0, 0.4, 0))
			arena.ember(at - way * 3.0 + Vector3(0, 1.0, 0), (2.6 + 2.2 * e0["flash"]) * k, 18.0, hue.lerp(Color(0.85, 0.90, 1.0), 0.6))
		if not held:
			e.erase("danger")
			return
		s._danger(e, base, Vector3.UP, 0.0, BLAST)
		e0["out"] += dt * 22.0
		while e0["out"] > 1.0:
			e0["out"] -= 1.0
			var x := randf() * TAU
			var r := randf_range(1.0, 6.0)
			s.bit(4, base + Vector3(sin(x) * r, 0.1, cos(x) * r), Vector3(cos(x) * 1.5, randf_range(3.0, 8.0), -sin(x) * 1.5), 1.1, 0.30, 0.03, Color(hue.lerp(Color.WHITE, 0.25), 1.0), 0.4)
		while e0["hit"] < n and now >= RISE + gap * e0["hit"]:
			e0["flash"] = 1.0
			_thunder(p, base, at, e0["hit"], n, goal)
			e0["hit"] += 1
			if p.dead:
				return
		if now >= last + 0.15:
			e0["won"] = true
			e0["end"] = now
			_raise(p, goal, base), func() -> void:
		if mine:
			arena.ember(Vector3.ZERO, 0.0))


func _thunder(p: Player, base: Vector3, at: Vector3, i: int, n: int, goal: int) -> void:
	var big := (i + 1.0) / n
	var mat: Material = a.m[["sao", "loi_vang", "set"][goal - 1]] if i == n - 1 else a.m["sao" if goal < 3 else "set"]
	a.bolt(base + Vector3(0, SKY, 0) + s._ball(4.0), at, 0.20 + 0.34 * big, mat, 0.34 + 0.16 * big, 4)
	for j in 1 + int(big * 2.0):
		var x := randf() * TAU
		var off := Vector3(sin(x), 0, cos(x))
		if off.dot((a._eye_at() - base).normalized()) > 0.25:
			off = -off                     # đừng đánh sát ống kính
		var g := s.ground(base + off * randf_range(3.5, BLAST))
		a.bolt(base + Vector3(0, SKY, 0) + s._ball(7.0), g, 0.13, a.m["sao"], 0.26, 2)
		s._dust(g, 0.5, 3)
	arena.sound("loi", at, 1.25 - 0.35 * big)
	arena._quake(at, 0.35 + 0.65 * big)
	for j in 10:
		s.bit(4, at, s._ball(9.0), 0.5, 0.34, 0.03, Color(0.75, 0.88, 1.0, 1.0), 2.5)
	# sét rèn thân: đau nhưng không chết được vì nó
	if p.realm >= 0:
		p.hp = maxf(p.hp - p.top * 0.03, 1.0)
		p._calm = 0.0
	p.hero.flash()
	for d in a.inside(p, base, BLAST, 30.0):
		if arena._hit(d, {"by": p, "kind": &"kiep", "dmg": 12.0 + 3.0 * goal, "dir": (d.global_position - base).normalized(), "tint": Color(0.70, 0.84, 1.0), "heavy": false, "quiet": false}) and d is Player:
			(d as Player).slow(1.0)


func _raise(p: Player, goal: int, base: Vector3) -> void:
	p.settle()
	if p.realm >= 0:
		set_realm(p, goal)
		p.tu = 0.0
		p.hp = minf(p.hp + p.top * 0.35, p.top)
		p.cleanse()
	else:
		p.look = goal
	var hue: Color = TINT[goal]
	arena.sound("chuong", p.aim(), 1.15 - 0.15 * goal)
	arena.sound("giang", p.aim(), 1.1)
	arena._quake(base, 1.1)
	s._lamp(base + Vector3(0, 3, 0), hue, 3.2, 0.9)
	arena._ring(base + Vector3(0, 0.4, 0), Vector3.UP, 22.0, 0.7, goal != 2)
	arena._ring(base + Vector3(0, 1.6, 0), Vector3.UP, 34.0, 1.0, goal != 2)
	s._dust(base, 5.0, 22)
	for i in 46:
		var x := randf() * TAU
		s.bit(4, base + Vector3(sin(x), 0.6 + randf() * 1.6, cos(x)), Vector3(sin(x) * randf_range(6, 16), randf_range(1, 9), cos(x) * randf_range(6, 16)), 1.2, 0.42, 0.03, Color(hue.lerp(Color.WHITE, 0.3), 1.0), 1.6, 3.0)
	for d in a.inside(p, base, 10.0, 12.0):
		var out: Vector3 = (d.global_position - base) * Vector3(1, 0, 1)
		if arena._hit(d, {"by": p, "kind": &"kiep", "dmg": 14.0 + 6.0 * goal, "dir": out.normalized(), "tint": hue, "heavy": true, "quiet": false}) and d is Player:
			(d as Player).toss(0.55)
	arena.shout = {"by": p, "text": ["", "Trúc Cơ viên mãn", "Kim Đan đại thành", "Nguyên Anh xuất thế"][goal], "tint": hue, "t": 0.0}
	p.cd[&"long"] = 0.0
	if p == arena.me:
		arena.hint.emit(GIFT[goal] if p.realm >= 0 else "Bấm lần nữa để xem lần độ kiếp kế tiếp")
	rose.emit(p, goal)


# ---------- dấu hiệu cảnh giới quanh người ----------

func _process(dt: float) -> void:
	if _bank.visible:
		var mm := _bank.multimesh
		for o in orbs:
			mm.set_instance_transform(o["i"], Transform3D(Basis(), o["at"]))
			mm.set_instance_custom_data(o["i"], Color(o["i"] / float(ORBS), 1.55 * smoothstep(0.0, 1.0, o["size"]) if o["live"] else 0.0, 0, 0))
	var seen := {}
	var all: Array = arena.targets.duplicate()
	if not all.has(arena.me):
		all.append(arena.me)
	for p: Variant in all:
		if p is Player and p.look > 0:
			seen[p] = true
			_aura(p)
	for p: Variant in _auras.keys():
		if not is_instance_valid(p) or not seen.has(p):
			for n: Node in _auras[p].values():
				n.queue_free()
			_auras.erase(p)


func _aura(p: Player) -> void:
	if not _auras.has(p):
		_auras[p] = {}
	var x: Dictionary = _auras[p]
	var t := Time.get_ticks_msec() * 0.001 + (p.get_instance_id() % 97)
	var hue: Color = TINT[p.look]
	var show := not p.dead and p.hero.visible and p.big <= 1.0 and not p.clash
	var at := p.get_global_transform_interpolated().origin
	if not x.has("feet"):
		var q := PlaneMesh.new()
		q.size = Vector2.ONE * 2.0
		x["feet"] = s._node(q, m["vong"], at)
	var feet: MeshInstance3D = x["feet"]
	feet.visible = show
	if show:
		var slope := Vector3(arena.height(at.x - 0.6, at.z) - arena.height(at.x + 0.6, at.z), 1.2, arena.height(at.x, at.z - 0.6) - arena.height(at.x, at.z + 0.6)).normalized()
		feet.transform = Transform3D(Basis(Quaternion(Vector3.UP, slope)).scaled(Vector3.ONE * (1.0 + 0.15 * p.look)), at + Vector3(0, 0.13, 0))
		feet.set_instance_shader_parameter("tint", Vector3(hue.r * hue.r, hue.g * hue.g, hue.b * hue.b))
		feet.set_instance_shader_parameter("fade", 0.75 + 0.15 * sin(t * 2.0))
	if p.look >= 2:
		if not x.has("dan"):
			x["dan"] = _balls(1, m["dan"])
		var core: MultiMeshInstance3D = x["dan"]
		core.visible = show and p.kiep.is_empty()
		core.position = at + Vector3(sin(t * 1.5) * 0.85, 1.35 + 0.18 * sin(t * 2.3), cos(t * 1.5) * 0.85)
		core.multimesh.set_instance_custom_data(0, Color(0.3, 0.52, 0, 0))
	if p.look >= 3:
		if not x.has("anh"):
			x["anh"] = s._node(_body, m["anh"], at)
		var soul: MeshInstance3D = x["anh"]
		soul.visible = show and p.kiep.is_empty()
		soul.set_instance_shader_parameter("tint", Vector3(hue.r, hue.g, hue.b))
		soul.set_instance_shader_parameter("fade", 1.15)
		var back := Vector3(sin(p.face), 0, cos(p.face)) * -0.75
		soul.transform = Transform3D(Basis(Vector3.UP, p.face).scaled(Vector3.ONE * 0.85), at + back + Vector3(0, 1.75 + 0.07 * sin(t * 1.7), 0))
