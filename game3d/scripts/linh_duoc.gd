class_name LinhDuoc
extends Node3D
## Linh dược ở Cổ Dược Viên: chạm vào là hái được, mỗi loài một công dụng, hái rồi mọc lại.
## Trong trận, gom đủ ba gốc thì tới đan lô luyện một viên Hoàn Hồn Đan, viên đan cứu mạng một lần khi gục.

const NAMES := ["Hồi Xuân Thảo", "Tụ Linh Hoa", "Kim Dương Hoa"]
const DOES := ["hồi máu", "tăng tu vi", "hộ thể"]
const TINT := [Color(0.45, 1.0, 0.62), Color(0.55, 0.72, 1.0), Color(1.0, 0.78, 0.36)]
## Chỗ mọc [x, z, loài]: quanh vườn và ba gốc dọc đường đi.
const SPOTS := [[-9.0, 126.0, 0], [10.0, 128.0, 2], [-16.0, 134.0, 1], [18.5, 137.0, 1], [-12.5, 153.0, 0], [13.0, 153.0, 0], [-31.0, 147.0, 2], [30.0, 146.0, 0],
	[-23.0, 160.0, 1], [20.0, 164.0, 2], [-5.0, 113.0, 1], [-6.4, 66.0, 0], [6.6, 57.0, 1], [-6.0, 47.0, 2]]
const GROW := 38.0                         # hái xong bấy lâu mọc lại
const NEED := 3
const BREW := 5.0                          # đứng cạnh đan lô bấy nhiêu giây
const NEAR := 5.6
const HEAL := 0.22
const POOL := 0.035                        # linh tuyền hồi bấy nhiêu phần máu mỗi giây

var arena: Arena
var s: Spells
var on := false                            # trong trận mới gom và luyện đan
var herbs: Array[Dictionary] = []          # {at, kind, live, wait, size, node}
var brew := 0.0
var cook: Player
var _said := -1
var _beams: Array[MultiMesh] = []
var _rest := 0.0
var _puff := 0.0
var _wet := false


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	var kinds := [arena.duoc._herb(0), arena.duoc._herb(1), arena.duoc._herb(2)]
	var count := [0, 0, 0]
	for e: Array in SPOTS:
		var x := MeshInstance3D.new()
		x.mesh = kinds[e[2]]
		x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		x.visibility_range_end = 64.0
		add_child(x)
		var at := Vector3(e[0], arena.height(e[0], e[1]), e[1])
		x.position = at
		herbs.append({"at": at, "kind": e[2], "live": true, "wait": 0.0, "size": 1.0, "node": x, "no": count[e[2]]})
		count[e[2]] += 1
	for i in 3:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = sp.dao.g["cot"]
		mm.instance_count = count[i]
		var b := MultiMeshInstance3D.new()
		b.multimesh = mm
		b.material_override = sp.than._mat("cot", {"tint": TINT[i] * Color(0.22, 0.22, 0.22), "speed": -0.45, "low": 0.0})
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		b.custom_aabb = AABB(Vector3(-40, -4, 40), Vector3(80, 24, 140))
		add_child(b)
		_beams.append(mm)
	for o in herbs:
		_stand(o)


func open(who: Array) -> void:
	on = true
	brew = 0.0
	cook = null
	_rest = 0.0
	for p: Player in who:
		p.herbs = 0
		p.elixir = false
	for o in herbs:
		o["live"] = true
		o["size"] = 1.0
		_stand(o)


func close() -> void:
	on = false
	cook = null
	brew = 0.0
	arena.me.herbs = 0
	arena.me.elixir = false


func _stand(o: Dictionary) -> void:
	var k: float = smoothstep(0.0, 1.0, o["size"]) if o["live"] else 0.0
	var x: MeshInstance3D = o["node"]
	x.visible = k > 0.0
	x.scale = Vector3.ONE * maxf(2.1 * k, 0.01)
	_beams[o["kind"]].set_instance_transform(o["no"], Transform3D(Basis.from_scale(Vector3(0.75, 5.5, 0.75) * maxf(k, 0.001)), o["at"]))


func _physics_process(dt: float) -> void:
	if arena.me == null or arena.wire != null:      # đấu với bạn thì không có linh dược, hai máy khỏi lệch nhau
		return
	var alive: Array = arena.targets.filter(func(t: Node3D) -> bool: return t is Player and t.alive())
	if not alive.has(arena.me) and arena.me.alive():
		alive.append(arena.me)
	alive = alive.filter(func(p: Player) -> bool: return p.global_position.z > 38.0 and absf(p.global_position.x) < 60.0 and not p.clash)
	for o in herbs:
		if not o["live"]:
			o["wait"] -= dt
			if o["wait"] <= 0.0:
				o["live"] = true
				o["size"] = 0.0
			continue
		if o["size"] < 1.0:
			o["size"] = minf(o["size"] + dt * 0.5, 1.0)
			_stand(o)
			continue
		for p: Player in alive:
			if p.global_position.distance_to(o["at"]) < 1.7:
				_pluck(p, o)
				break
	_soak(dt, alive)
	_brew(dt, alive)


func _pluck(p: Player, o: Dictionary) -> void:
	var kind: int = o["kind"]
	o["live"] = false
	o["wait"] = GROW if on else 8.0
	_stand(o)
	match kind:
		0: p.hp = minf(p.hp + p.top * HEAL, p.top)
		1:
			if p.realm >= 0 and p.realm < 3:
				arena.tu.gain(p, TuLuyen.NEED[p.realm] * 0.30)
		2: p.guard(maxf(p.shield, 45.0), 20.0)
	var c: Color = TINT[kind]
	for i in 16:
		var a := randf() * TAU
		s.bit(4, (o["at"] as Vector3) + Vector3(sin(a) * 0.5, 0.3 + randf(), cos(a) * 0.5), Vector3(sin(a) * 1.6, randf_range(1.5, 4.0), cos(a) * 1.6), 0.9, 0.26, 0.03, c, 1.2)
	if on:
		p.herbs = mini(p.herbs + 1, NEED)
	if p != arena.me:
		return
	arena.sound("ngoc", p.aim(), 1.2 + 0.15 * kind)
	var more := ""
	if on and not p.elixir:
		more = "  ·  linh thảo %d/%d" % [p.herbs, NEED] if p.herbs < NEED else "  ·  đủ ba gốc, tới đan lô luyện đan"
	arena.hint.emit("%s: %s%s" % [NAMES[kind], DOES[kind], more])


## Đứng trong linh tuyền thì vết thương liền lại dần.
func _soak(dt: float, alive: Array) -> void:
	_puff -= dt
	var drip := _puff <= 0.0
	if drip:
		_puff = 0.10
	for p: Player in alive:
		var in_: bool = not p.flying and arena.duoc.wade(p.global_position)
		if p == arena.me:
			if in_ and not _wet:
				arena.hint.emit("Linh tuyền: đứng trong nước thì hồi máu")
			_wet = in_
		if not in_:
			continue
		p.hp = minf(p.hp + p.top * POOL * dt, p.top)
		if drip and p.hp < p.top:
			var a := randf() * TAU
			s.bit(4, p.global_position + Vector3(sin(a) * 0.8, 0.5, cos(a) * 0.8), Vector3(0, randf_range(1.0, 2.2), 0), 0.9, 0.22, 0.04, Color(0.50, 1.0, 0.82, 0.9), 0.0)


# ---------- đan lô ----------

func pot() -> Vector3:
	return s.ground(Vector3(DuocVien.C.x, 0, DuocVien.C.y - 3.6))


func _brew(dt: float, alive: Array) -> void:
	if not on or not arena.live:
		return
	_rest -= dt
	var one: Player = null
	for p: Player in alive:
		if p.herbs >= NEED and not p.elixir and not p.flying and p.kiep.is_empty() and Vector2(p.global_position.x, p.global_position.z).distance_to(DuocVien.C) < NEAR:
			if one == null or p == cook:
				one = p
	if one != cook:
		brew = 0.0
		_said = -1
	cook = one
	if one == null or _rest > 0.0:
		return
	if one._calm < 0.5:                    # bị đánh trúng thì lửa đan tắt, phải nhóm lại
		if brew > 0.5 and one == arena.me:
			arena.hint.emit("Bị quấy nhiễu, lửa đan tắt mất")
		brew = 0.0
		_said = -1
		return
	brew += dt
	var o := s.ground(Vector3(DuocVien.C.x, 0, DuocVien.C.y)) + Vector3(0, 0.5, 0)
	if _puff >= 0.09:
		for i in 3:
			var a := randf() * TAU
			s.bit(4, o + Vector3(sin(a) * 1.1, 0.1, cos(a) * 1.1), Vector3(-sin(a) * 0.4, randf_range(1.4, 2.6), -cos(a) * 0.4), 0.6, 0.50, 0.08, Color(1.0, 0.56, 0.18, 1.0), 0.0)
		var w := randf() * TAU
		s.bit(4, o + Vector3(sin(w) * 0.5, 4.6, cos(w) * 0.5), Vector3(sin(w) * 0.4, randf_range(1.5, 3.0), cos(w) * 0.4), 1.4, 0.30, 0.70, Color(0.62, 1.0, 0.74, 0.5), 0.6)
	var n := int(brew)
	if n != _said:
		_said = n
		if one == arena.me:
			arena.hint.emit("Đang luyện Hoàn Hồn Đan  %d/%d" % [n, int(BREW)])
		arena.sound("ngoc", o, 0.6 + 0.12 * n)
	if brew < BREW:
		return
	_rest = 6.0
	brew = 0.0
	cook = null
	one.herbs = 0
	one.elixir = true
	arena.sound("chuong", o, 1.1)
	arena._ring(o + Vector3(0, 0.3, 0), Vector3.UP, 14.0, 0.8, true)
	for i in 34:
		var a := randf() * TAU
		s.bit(4, o + Vector3(0, 4.4, 0), Vector3(sin(a) * randf_range(1, 5), randf_range(4, 10), cos(a) * randf_range(1, 5)), 1.3, 0.38, 0.03, Color(1.0, 0.86, 0.46, 1.0) if i % 2 else Color(0.55, 1.0, 0.70, 1.0), 1.4, 5.0)
	arena.shout = {"by": one, "text": "Hoàn Hồn Đan xuất lô", "tint": Color(0.66, 1.0, 0.72), "t": 0.0}
	if one == arena.me:
		arena.hint.emit("Viên đan sẽ cứu mạng một lần khi gục")


## Viên đan tan ra đúng lúc sinh tử.
func rebirth(p: Player) -> void:
	p.hp = p.top * 0.45
	p.cleanse()
	p.stun_t = 0.0
	p.guard(70.0, 4.0)
	var at := p.global_position
	arena.sound("chuong", at, 0.9)
	arena.sound("ngoc", at, 0.6)
	arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 13.0, 0.7, true)
	for i in 40:
		var a := randf() * TAU
		s.bit(4, at + Vector3(sin(a) * 1.2, randf() * 0.6, cos(a) * 1.2), Vector3(-sin(a) * 0.5, randf_range(3, 9), -cos(a) * 0.5), 1.2, 0.40, 0.03, Color(0.55, 1.0, 0.66, 1.0) if i % 3 else Color(1.0, 0.90, 0.55, 1.0), 0.8)
	arena.shout = {"by": p, "text": "Hoàn Hồn Đan cứu mạng", "tint": Color(0.66, 1.0, 0.72), "t": 0.0}
	if p == arena.me:
		arena.hint.emit("Đan dược đã tan, lần sau gục là gục thật")


# ---------- chỉ đường ----------

## Bot có ý luyện đan thì sang vườn hái đủ ba gốc rồi tới lô; bot bị thương ở gần thì ghé hái Hồi Xuân Thảo.
func lure(b: Bot, far: float) -> Vector3:
	if not on:
		return Vector3.INF
	if b.alchemy and not b.elixir and far > 10.0:
		if b.herbs >= NEED:
			return pot() if arena.su.room(pot()) > 20.0 else Vector3.INF
		return _closest(b.global_position, 200.0, -1)
	if b.hp < b.top * 0.6 and far > 7.0:
		return _closest(b.global_position, 26.0, 0)
	return Vector3.INF


func _closest(from: Vector3, reach: float, kind: int) -> Vector3:
	var best := reach
	var at := Vector3.INF
	for o in herbs:
		var d: float = (o["at"] as Vector3).distance_to(from)
		if o["live"] and (kind < 0 or o["kind"] == kind) and d < best and arena.su.room(o["at"]) > 8.0:
			best = d
			at = o["at"]
	return at


func marks() -> Array:
	if not on or arena.me.elixir or arena.su.outside(pot()):
		return []
	return [[pot() + Vector3(0, 7.0, 3.6), "Đan lô" if arena.me.herbs == 0 else "Đan lô  %d/%d" % [arena.me.herbs, NEED], Color(0.60, 1.0, 0.70)]]


func warm(at: Vector3) -> void:
	for i in 3:
		(herbs[i]["node"] as Node3D).position = at + Vector3(i * 1.5, 0, 0)
		_beams[herbs[i]["kind"]].set_instance_transform(herbs[i]["no"], Transform3D(Basis.IDENTITY, at))


func unwarm() -> void:
	for i in 3:
		(herbs[i]["node"] as Node3D).position = herbs[i]["at"]
		_stand(herbs[i])
