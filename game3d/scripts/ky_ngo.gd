class_name KyNgo
extends Node3D
## Thần Thức và kỳ ngộ. Mỗi trận năm thanh kiếm gãy cắm lẻ loi ở những chỗ vắng, dưới mỗi thanh là động phủ của một vị tiền bối.
## Tỏa Thần Thức ở gần thì cấm chế hiện ra, đứng yên trong vòng ba giây thì nhận được cơ duyên.

const REACH := 55.0                        # thần thức quét xa chừng này
const SENSE := 24.0                        # phát hiện kỳ ngộ trong khoảng này
const SHOW := 6.0                          # dấu hiện trên màn hình bao lâu
const HOLD := 3.0
const MANY := 5
const TINT := Color(0.56, 1.0, 0.86)
const GIFTS := [["Tàn Hồn Truyền Công", "tu vi tăng vọt"], ["Hộ Thân Ngọc Bội", "hộ thể 90 trong 40 giây"], ["Tiền Bối Di Tàng", "thêm 18 linh thạch"], ["Cửu Chuyển Linh Tửu", "máu đầy lại, mọi chiêu hồi ngay"], ["Đạp Vân Hài", "chạy nhanh hơn trong 90 giây"]]
const WORDS := ["Kiếm còn đây, người đã hóa mây trời", "Trăm năm chờ một kẻ hữu duyên", "Đạo của ta, nay trao lại cho ngươi", "Kiếp này chưa tới được bờ kia", "Đừng tìm tên ta, hãy tìm đạo của ngươi"]

var arena: Arena
var s: Spells
var on := false
var spots: Array[Dictionary] = []          # {at, open, done, gift, node, pad, beam}
var turn := 0.0
var _seen: Array = []                      # [vật, tên, màu] thần thức vừa quét trúng
var _seen_t := 0.0
var _hint := {}
var _said := -1
var _wave: MeshInstance3D
var _wave_t := 9.0


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	var steel: ShaderMaterial = arena.trung._steel
	var pad_m := sp.than._mat("linh_vong", {"well": 1.0})
	var beam_m := sp.than._mat("cot", {"tint": TINT, "speed": -0.6, "low": 0.35})
	for i in MANY:
		var n := MeshInstance3D.new()
		n.mesh = KiemTrung.sword(300 + i * 7, i % 3, 7, i % 2 == 1)
		n.material_override = steel
		n.visibility_range_end = 75.0
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(n)
		var pad := sp._patch(Vector3.ZERO, 2.6, pad_m, 1.0, 0.09)
		sp._live.pop_back()                # nằm đó cả trận, đừng để bộ dọn chiêu thu đi
		pad.set_instance_shader_parameter("tint", Vector3(0.30, 0.95, 0.74))
		var beam := sp._node(sp.dao.g["cot"], beam_m, Vector3.ZERO)
		beam.scale = Vector3(1.3, 13.0, 1.3)
		beam.set_instance_shader_parameter("fade", 0.30)
		spots.append({"at": Vector3.ZERO, "open": false, "done": true, "gift": 0, "node": n, "pad": pad, "beam": beam})
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 40
	ball.rings = 20
	_wave = sp._node(ball, sp.than._mat("ket_gioi", {"tint": TINT, "solid": 0.0}), Vector3.ZERO)
	_wave.visible = false
	close()


func open() -> void:
	close()
	on = true
	var gifts := range(GIFTS.size())
	gifts.shuffle()
	for i in MANY:
		var o := spots[i]
		var at := _nook(i)
		o["gift"] = gifts[i]
		o["done"] = at == Vector3.INF
		if o["done"]:
			continue
		o["at"] = at
		var n: Node3D = o["node"]
		n.visible = true
		n.transform = Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, randf_range(0.14, 0.34)) * Basis.from_scale(Vector3.ONE * 0.36), at + Vector3(0, 0.25, 0))
		(o["pad"] as MeshInstance3D).position = Vector3.ZERO


func close() -> void:
	on = false
	turn = 0.0
	_seen.clear()
	_seen_t = 0.0
	_hint.clear()
	for o in spots:
		o["done"] = true
		o["open"] = false
		for k: String in ["node", "pad", "beam"]:
			(o[k] as Node3D).visible = false


## Chỗ vắng: hai trong rừng sát mép bí cảnh, mỗi vùng tây, đông, nam một chỗ.
func _nook(i: int) -> Vector3:
	var space := get_world_3d().direct_space_state
	for n in 60:
		var a := randf() * TAU
		var q := Vector2(sin(a), cos(a)) * randf_range(48.0, 67.0)
		if i >= 2:
			var mid: Vector2 = [KiemTrung.C, HuyetTri.C, DuocVien.C][i - 2]
			q = mid + Vector2(sin(a), cos(a)) * randf_range(24.0, 36.0)
		if (absf(q.y) < 10.0 and i != 4) or (absf(q.x) < 10.0 and i in [0, 1, 4]):      # đường đá chạy theo hai trục: kỳ ngộ phải khuất trong rừng
			continue
		var p := s.ground(Vector3(q.x, 0, q.y))
		if not arena.solid(p) or p.y < -1.0 or absf(arena.height(q.x + 1.5, q.y) - p.y) + absf(arena.height(q.x, q.y + 1.5) - p.y) > 1.1:
			continue
		if (i == 3 and arena.chi.wade(p)) or (i == 4 and arena.duoc.wade(p)):
			continue
		var clear := spots.all(func(o: Dictionary) -> bool: return o["done"] or (o["at"] as Vector3).distance_to(p) > 40.0)
		clear = clear and arena.tu.wells.all(func(w: Vector3) -> bool: return w.distance_to(p) > 12.0)
		for j in 7:
			var o := p if j == 0 else p + Vector3(sin(j * TAU / 6.0), 0, cos(j * TAU / 6.0)) * 1.7
			clear = clear and space.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, 7, 0), o + Vector3(0, 0.6, 0), 1)).is_empty()
		if clear:
			return p
	return Vector3.INF


# ---------- Thần Thức ----------

func sweep(p: Player) -> bool:
	if arena.wire != null or p.cd[&"scan"] > 0.0:
		return false
	p.cd[&"scan"] = Player.CD[&"scan"] if arena.live else 3.0
	arena.sound("chuong", p.aim(), 1.7)
	if p != arena.me:
		return true
	_wave.position = p.global_position
	_wave_t = 0.0
	arena._ring(p.global_position + Vector3(0, 0.5, 0), Vector3.UP, REACH * 1.2, 1.1, true)
	_seen.clear()
	_seen_t = SHOW
	var men := 0
	var foxes := 0
	for d: Node3D in arena.targets:
		if d == p or not d.has_method("alive") or not d.alive() or d.global_position.distance_to(p.global_position) > REACH:
			continue
		if d is Player:
			men += 1
			d.seen_t = SHOW
			var r: int = (d as Player).realm
			_seen.append([d, "%s  ·  %s" % [d.title, TuLuyen.NAMES[r]] if r >= 0 else d.title, Color(1.0, 0.52, 0.44)])
			if d is Bot and r > p.realm:       # người cảnh giới cao hơn cảm nhận ngược lại được
				p.seen_t = SHOW
				if d.global_position.distance_to(p.global_position) < 40.0:
					(d as Bot).foe = p
					(d as Bot)._refoe = 6.0
				arena.hint.emit("%s cảnh giới cao hơn, đã nhận ra thần thức của ngươi" % d.title)
		elif d is YeuThu:
			foxes += 1
			_seen.append([d, (d as YeuThu).title, Color(1.0, 0.80, 0.42)])
	var found := 0
	for o in spots:
		if not o["done"] and not o["open"] and (o["at"] as Vector3).distance_to(p.global_position) < SENSE:
			found += 1
			_unveil(o)
	if not arena.dong.known and arena.dong.mouth().distance_to(p.global_position) < REACH * 0.7:
		arena.dong.known = true
		arena.hint.emit("Thần thức xuyên qua màn thác, phía sau có hang động")
		return true
	if found > 0:
		arena.shout = {"by": p, "text": "Phát hiện kỳ ngộ", "tint": TINT, "t": 0.0}
		arena.hint.emit("Cấm chế của tiền bối đã hiện, tới đứng trong vòng sáng")
	elif men + foxes == 0:
		arena.hint.emit("Thần thức quét qua, quanh đây vắng lặng")
	return true


func _unveil(o: Dictionary) -> void:
	o["open"] = true
	var at: Vector3 = o["at"]
	var old: MeshInstance3D = o["pad"]
	var pad := s._patch(at, 2.6, old.material_override, 1.0, 0.09)      # mặt vòng phải ôm theo đất ở đúng chỗ này
	s._live.pop_back()
	pad.set_instance_shader_parameter("tint", Vector3(0.30, 0.95, 0.74))
	old.queue_free()
	o["pad"] = pad
	(o["beam"] as Node3D).position = at
	(o["beam"] as Node3D).visible = true
	arena.sound("rut_kiem", at, 0.7)
	for i in 24:
		var a := randf() * TAU
		s.bit(4, at + Vector3(sin(a) * 2.4, 0.2, cos(a) * 2.4), Vector3(0, randf_range(2, 6), 0), 1.2, 0.34, 0.03, Color(TINT, 1.0), 0.8)


func _physics_process(dt: float) -> void:
	_seen_t = maxf(_seen_t - dt, 0.0)
	if not on or not arena.live:
		return
	var p := arena.me
	if not p.alive() or p.clash or p.flying:
		turn = 0.0
		return
	var here: Dictionary = {}
	for i in MANY:
		var o := spots[i]
		if o["done"]:
			continue
		var far := (o["at"] as Vector3).distance_to(p.global_position)
		if o["open"] and far < 2.5:
			here = o
		elif not o["open"] and far < 13.0 and not _hint.has(i):
			_hint[i] = true
			arena.hint.emit("Thanh kiếm gãy này có linh khí lạ, thử tỏa Thần Thức")
	if here.is_empty() or p._calm < 0.5:
		turn = 0.0
		_said = -1
		return
	turn += dt
	var n := int(turn)
	if n != _said:
		_said = n
		arena.sound("ngoc", p.aim(), 0.7 + 0.12 * n)
		arena.hint.emit("Đang cảm ngộ di niệm tiền bối  %d/%d" % [n, int(HOLD)])
	if randf() < dt * 16.0:
		var a := randf() * TAU
		s.bit(4, (here["at"] as Vector3) + Vector3(sin(a) * 2.0, 0.2, cos(a) * 2.0), Vector3(-sin(a) * 1.4, 2.2, -cos(a) * 1.4), 0.9, 0.24, 0.03, Color(TINT, 1.0), 0.0)
	if turn >= HOLD:
		_grant(p, here)


func _grant(p: Player, o: Dictionary) -> void:
	turn = 0.0
	_said = -1
	o["done"] = true
	(o["pad"] as Node3D).visible = false
	(o["beam"] as Node3D).visible = false
	match o["gift"]:
		0: arena.tu.gain(p, TuLuyen.NEED[p.realm] * 0.45 if p.realm < 3 else 0.0)
		1: p.guard(maxf(p.shield, 90.0), 40.0)
		2: p.stones += 18
		3:
			p.hp = p.top
			for b: StringName in p.cd:
				p.cd[b] = 0.0
			p.rest.clear()
		4: p.swift_t = maxf(p.swift_t, 90.0)
	var at: Vector3 = o["at"]
	arena.sound("chuong", at, 1.2)
	arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 15.0, 0.8, true)
	for i in 36:
		var a := randf() * TAU
		s.bit(4, at + Vector3(sin(a), 0.3 + randf(), cos(a)), Vector3(sin(a) * randf_range(1, 4), randf_range(3, 9), cos(a) * randf_range(1, 4)), 1.3, 0.36, 0.03, Color(TINT, 1.0) if i % 3 else Color(1.0, 0.88, 0.5, 1.0), 1.0, 2.0)
	var g: Array = GIFTS[o["gift"]]
	arena.shout = {"by": p, "text": g[0], "tint": TINT, "t": 0.0}
	arena.hint.emit("“%s”  ·  %s" % [WORDS[o["gift"]], g[1]])


## Dấu trên màn hình: thứ thần thức vừa thấy và kỳ ngộ đã lộ ra.
func marks() -> Array:
	var o := []
	if _seen_t > 0.0:
		for e: Array in _seen:
			if is_instance_valid(e[0]) and e[0].alive():
				o.append([e[0].aim() + Vector3(0, 1.6, 0), e[1], Color(e[2], minf(_seen_t, 1.0))])
	for k in spots:
		if k["open"] and not k["done"] and not arena.su.outside(k["at"]):
			o.append([(k["at"] as Vector3) + Vector3(0, 3.2, 0), "Kỳ ngộ", TINT])
	return o


## Ở bãi tập không vào trận thì bản đồ vẫn hiện thứ vừa quét được.
func dots() -> Array:
	var o := []
	if _seen_t > 0.0 and not arena.su.on:
		for e: Array in _seen:
			if is_instance_valid(e[0]):
				o.append([Vector2(e[0].global_position.x, e[0].global_position.z), e[2], false, ""])
	return o


func _process(dt: float) -> void:
	if _wave_t > 1.2:
		return
	_wave_t += dt
	var k := clampf(_wave_t / 1.1, 0.0, 1.0)
	_wave.visible = k < 1.0
	_wave.scale = Vector3.ONE * lerpf(1.0, REACH, 1.0 - pow(1.0 - k, 2.0))
