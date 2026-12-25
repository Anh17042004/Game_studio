class_name BayThu
extends Node3D
## Kim Tiền Báo rải rác khắp bí cảnh. Hạ một con thì nội đan rơi ra, ai nhặt được người ấy nuốt: tu vi tăng nhanh, hồi chút máu.
## Chỉ có trong trận với bot.

const MOST := 7
const PILL := 60.0                         # tu vi trong một viên nội đan
const HEAL := 0.15
const BACK := 95.0                         # hạ rồi bao lâu có con khác tới ở
const TINT := Color(1.0, 0.78, 0.36)

var arena: Arena
var s: Spells
var on := false
var beasts: Array[YeuThu] = []
var pills: Array[Dictionary] = []          # {at, t, fly}
var _wait: Array[float] = []
var _down: Array[bool] = []
var _bank: MultiMeshInstance3D


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	for i in MOST:
		var x := YeuThu.new()
		x.leo = true
		add_child(x)
		x.setup(sp, Vector3.ZERO)
		x.leave()
		beasts.append(x)
		_wait.append(0.0)
		_down.append(true)
	_bank = arena.tu._balls(MOST, arena.tu.m["dan"])
	_bank.custom_aabb = AABB(Vector3(-200, -30, -200), Vector3(400, 110, 400))
	_bank.visible = false


func open() -> void:
	close()
	on = true
	for i in MOST:
		_settle(i, true)


func close() -> void:
	on = false
	pills.clear()
	_bank.visible = false
	for x in beasts:
		arena.targets.erase(x)
		x.leave()


## Bốn con trong rừng quanh sân, ba vùng tây, đông, nam mỗi nơi một con.
func _den(i: int) -> Vector3:
	var space := get_world_3d().direct_space_state
	for n in 50:
		var a := randf() * TAU
		var q := Vector2(sin(a), cos(a)) * randf_range(30.0, 62.0)
		if i >= 4:
			var mid: Vector2 = [KiemTrung.C, HuyetTri.C, DuocVien.C][i - 4]
			q = mid + Vector2(sin(a), cos(a)) * randf_range(14.0, 32.0)
		var p := s.ground(Vector3(q.x, 0, q.y))
		if not arena.solid(p) or p.y < -1.0 or arena.su.room(p) < 14.0 or absf(arena.height(q.x + 1.5, q.y) - p.y) > 1.0 or absf(arena.height(q.x, q.y + 1.5) - p.y) > 1.0:
			continue
		if (i == 5 and arena.chi.wade(p)) or (i == 6 and arena.duoc.wade(p)):
			continue
		if beasts.any(func(x: YeuThu) -> bool: return x.alive() and x.home.distance_to(p) < 24.0):
			continue
		if arena.targets.any(func(x: Node3D) -> bool: return x is Player and x.global_position.distance_to(p) < 16.0):
			continue
		var clear := true
		for j in 6:
			var o := p + Vector3(sin(j * TAU / 6.0), 0, cos(j * TAU / 6.0)) * 1.8
			clear = clear and space.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, 7, 0), o + Vector3(0, 0.6, 0), 1)).is_empty()
		if clear:
			return p
	return Vector3.INF


func _settle(i: int, first := false) -> void:
	var at := _den(i)
	if at == Vector3.INF:
		_wait[i] = 12.0
		_down[i] = true
		return
	var x := beasts[i]
	x.home = at
	x.sleep()
	x._yaw = randf() * TAU
	x.rotation.y = x._yaw
	_down[i] = false
	if not arena.targets.has(x):
		arena.targets.append(x)
	if not first:
		s._dust(at, 1.4, 6)


func _physics_process(dt: float) -> void:
	if not on or not arena.live:
		return
	for i in MOST:
		var x := beasts[i]
		if x.alive():
			if not x.awake() and arena.su.room(x.home) < 2.0:      # Kiếp Khí tới thì thú bỏ đi
				x.leave()
				arena.targets.erase(x)
				_down[i] = true
				_wait[i] = 15.0
			continue
		if not _down[i]:
			_down[i] = true
			_wait[i] = BACK / BiCanh.rush
			arena.targets.erase(x)
			drop(x.global_position)
			continue
		_wait[i] -= dt
		if _wait[i] <= 0.0 and arena.su.phase < 3:
			_settle(i)
	for o in pills.duplicate():
		_pill(o, dt)


func drop(at: Vector3) -> void:
	if pills.size() >= MOST:
		pills.pop_front()
	pills.append({"at": at + Vector3(0, 0.9, 0), "t": 0.0, "fly": 5.0})
	arena.sound("ngoc", at, 0.75)


func _pill(o: Dictionary, dt: float) -> void:
	o["t"] += dt
	var low := arena.height(o["at"].x, o["at"].z) + 1.0
	o["fly"] -= 13.0 * dt
	o["at"].y = maxf(o["at"].y + o["fly"] * dt, low)
	if o["at"].y <= low:
		o["fly"] = 0.0
	if o["t"] < 0.5:
		return
	for p: Node3D in arena.targets:
		if not (p is Player and (p as Player).alive()):
			continue
		var way: Vector3 = (p as Player).aim() - o["at"]
		var far := way.length()
		if far < 1.3:
			_swallow(p, o)
			return
		if far < 4.0:
			o["at"] += way / far * dt * 8.5
			return


func _swallow(p: Player, o: Dictionary) -> void:
	pills.erase(o)
	arena.tu.gain(p, PILL)
	p.hp = minf(p.hp + p.top * HEAL, p.top)
	p.stones += 3
	for i in 18:
		s.bit(4, o["at"], s._ball(5.0), 0.7, 0.32, 0.03, Color(TINT, 1.0), 1.6)
	if p == arena.me:
		arena.sound("ngoc", p.aim(), 1.0)
		arena.hint.emit("Nuốt nội đan Kim Tiền Báo: %shồi máu, thêm 3 linh thạch" % ("thêm %d tu vi, " % int(PILL) if p.realm < 3 else ""))


## Con đang gầm ghè với người chơi, để hiện thanh máu.
func close_() -> YeuThu:
	var best := 20.0
	var one: YeuThu = null
	if on:
		for x in beasts:
			var d := x.global_position.distance_to(arena.me.global_position)
			if x.awake() and x.foe == arena.me and d < best:
				best = d
				one = x
	return one


## Con báo gần nhất cho bot đi săn.
func nearest(p: Player, reach: float) -> Vector3:
	var best := reach
	var at := Vector3.INF
	for x in beasts:
		var d := x.global_position.distance_to(p.global_position)
		if x.alive() and d < best and arena.su.room(x.global_position) > 8.0:
			best = d
			at = x.global_position
	return at


## Bot thấy nội đan rơi gần đó thì chạy tới nhặt.
func lure(b: Bot, far: float) -> Vector3:
	if not on or far < 7.0 or b.realm > 2:
		return Vector3.INF
	for o in pills:
		if (o["at"] as Vector3).distance_to(b.global_position) < 18.0:
			return o["at"]
	return Vector3.INF


func _process(_dt: float) -> void:
	_bank.visible = on and not pills.is_empty()
	if not _bank.visible:
		return
	var now := Time.get_ticks_msec() * 0.001
	var mm := _bank.multimesh
	mm.visible_instance_count = pills.size()
	for i in pills.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, (pills[i]["at"] as Vector3) + Vector3(0, 0.10 * sin(now * 2.2 + i), 0)))
		mm.set_instance_custom_data(i, Color(0.3, 0.95 * smoothstep(0.0, 0.3, pills[i]["t"]), 0, 0))
