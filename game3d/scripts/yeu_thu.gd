class_name YeuThu
extends StaticBody3D
## Hắc Diệm Hổ canh Bí Tàng ở Tiên Sơn: nằm phục, có người bước vào sân thì gầm lên rồi đuổi cào, vồ, thét sóng âm.
## Dùng khung xương của Bạch hổ, đổi sang lông đen vằn lửa. Mọi đòn đều báo trước để người chơi né.

enum {REST, WAKE, HUNT, CLAW, POUND, HOWL, FALL}
const SIZE := 1.55
const YARD := 11.5                         # chỉ quanh quẩn trong sân này
const SEE := 15.0
const HP := 340.0
const PACE := 6.4
const TITLE := "Hắc Diệm Hổ"
const LEO := "Kim Tiền Báo"

var leo := false                           # báo nhỏ rải rác khắp bí cảnh (xem BayThu), không phải hổ canh Bí Tàng
var title := TITLE
var size := SIZE
var full := HP
var yard := YARD
var see := SEE
var pace := PACE
var k := 1.0                               # tầm đòn và cỡ hiệu ứng so với hổ
var bite := 1.0                            # sức cắn so với hổ
var hp := 0.0
var arena: Arena
var s: Spells
var home := Vector3.ZERO
var state := REST
var foe: Player
var lag := 0.0                             # bị ngưng đọng thời gian
var _t := 0.0                              # đã ở trạng thái này bao lâu
var _step := 0
var _rest := 0.0
var _howl := 5.0
var _yaw := 0.0
var _clock := 0.0
var _hot := 0.0                            # mức hung dữ, để vằn lửa rực dần
var _hurt := 0.0
var _near := Vector3.ZERO                  # điểm trên thân gần người đánh nhất
var _go := 0.0
var _slot := {}
var ho: BachHo
var _close := true
var _nap := 0.0


func setup(sp: Spells, at: Vector3) -> void:
	s = sp
	arena = sp.arena
	home = at
	if leo:
		title = LEO
		size = 0.86
		full = 95.0
		yard = 13.0
		see = 9.5
		pace = 6.0
		k = 0.62
		bite = 0.42
	collision_mask = 0
	collision_layer = 0
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.62 * (0.75 if leo else 1.0)
	cap.height = 4.0 * size / SIZE
	c.shape = cap
	c.rotation.x = PI / 2.0
	c.position = Vector3(0, 1.75 * size / SIZE, -0.2)
	add_child(c)
	ho = BachHo.new(sp._noise, true, leo)
	ho.mane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ho.scale = Vector3.ONE * size if not leo else Vector3(0.80, 0.92, 1.0) * size
	add_child(ho)
	for n: MeshInstance3D in [ho.body, ho.mane]:
		var a: ShaderMaterial = n.material_override
		if not leo:
			a.set_shader_parameter("night", 1.0)
		n.sorting_offset = 0.0
		n.visibility_range_end = 58.0 if leo else 95.0
	ho.shade.sorting_offset = 0.0
	ho.shade.visibility_range_end = 40.0 if leo else 60.0
	ho.moon(Vector3(0.4, 0.7, -0.5))
	sleep()


## Trở về nằm phục giữa sân, đầy máu.
func sleep() -> void:
	hp = full
	state = REST
	foe = null
	lag = 0.0
	_t = 0.0
	_rest = 0.0
	_howl = 5.0
	_hot = 0.0
	_yaw = PI                              # mặt quay về phía nam, nơi có người tới
	position = home
	rotation.y = _yaw
	_near = home + Vector3(0, 1.7 * k, 0)
	visible = true
	collision_layer = 4
	ho.fade(1.0)
	ho.power(0.0)
	ho.pose(0.4, 0.0)
	if is_inside_tree():
		reset_physics_interpolation()


func leave() -> void:
	hp = 0.0
	visible = false
	collision_layer = 0
	state = FALL
	_t = 9.0


func aim() -> Vector3:
	return _near


func alive() -> bool:
	return hp > 0.0


func awake() -> bool:
	return alive() and state != REST


func freeze(t: float) -> void:
	lag = maxf(lag, t)


func hurt(dmg: float, dir: Vector3, by: Node3D = null, _pierce := 0.0) -> bool:
	if hp <= 0.0:
		return false
	if by != null and not leo and by.global_position.distance_to(global_position) > 30.0:
		dmg *= 0.25                        # đứng thật xa bắn vào thì da hổ gần như không xước
	hp -= dmg
	_hurt = 1.0
	arena._dot(aim(), dir * 3.0 + Vector3(0, 2, 0), 0.5, 0.2, Color(1.0, 0.62, 0.25, 0.9), 2.0)
	if by is Player and (by as Player).alive() and (foe == null or randf() < 0.3):
		foe = by
	if state == REST:
		_to(WAKE)
	if hp <= 0.0:
		hp = 0.0
		collision_layer = 0
		_to(FALL)
		arena.sound("gam", global_position, 0.52 if not leo else 1.25)
	return true


func _to(k: int) -> void:
	state = k
	_t = 0.0
	_step = 0


## Người đang ở trong tầm để mắt.
func _seek() -> void:
	foe = null
	var best := INF
	for d: Node3D in arena.targets + ([] if arena.live else [arena.me]):
		if d is Player and (d as Player).alive() and not (d as Player).clash and d.global_position.distance_to(home) < see + 6.0 and absf(d.global_position.y - home.y) < 16.0:
			var far: float = d.global_position.distance_to(global_position)
			if far < best:
				best = far
				foe = d


func _good(p: Player) -> bool:
	return p != null and is_instance_valid(p) and p.alive() and not p.clash and p.global_position.distance_to(home) < (32.0 if not leo else 24.0)


func _physics_process(dt: float) -> void:
	if not visible or arena.me == null:
		return
	if not is_instance_valid(foe):             # người đó đã rời trận
		foe = null
	if lag > 0.0:
		lag -= dt
		return
	_t += dt
	_clock += dt
	_rest -= dt
	_howl -= dt
	_hurt = maxf(_hurt - dt * 4.0, 0.0)
	var mad := hp < full * 0.4
	_hot = move_toward(_hot, 0.0 if state == REST else 1.0 if mad else 0.55, dt * 0.8)
	_track()
	if state == FALL:
		if _t > 2.4:
			visible = false
		elif _t > 0.5 and randf() < 0.6:
			s.bit(4, global_position + Vector3(0, 1.4, 0) + s._ball(1.8), Vector3(0, randf_range(1.5, 4.0), 0), 1.1, 0.34, 0.03, Color(1.0, 0.52, 0.16, 1.0), 0.4)
		return
	if state == REST:
		if hp < full:
			hp = minf(hp + full * 0.08 * dt, full)
		_nap -= dt
		if leo and _nap > 0.0:             # đang ngủ thì thỉnh thoảng mới dỏng tai
			return
		_nap = 0.2
		_seek()
		if foe != null and foe.global_position.distance_to(home) < see:
			_to(WAKE)
		return
	if not _good(foe):
		_seek()
	if foe == null and state == HUNT:          # không còn ai: thong thả về chỗ, liếm vết thương
		if _walk(home, pace * 0.45, dt) < 0.6:
			_to(REST)
		return
	match state:
		WAKE: _roar(dt, 1.0)
		HUNT: _hunt(dt, mad)
		CLAW: _claws(dt)
		POUND: _pound(dt)
		HOWL: _roar(dt, 1.0)


## Điểm trên sống lưng gần người đánh nhất: đứng ở sườn hay ở đầu đều chém trúng.
func _track() -> void:
	var p := foe if foe != null and is_instance_valid(foe) else arena.me
	var f := _fwd()
	var a := global_position - f * 1.5 * k
	var b := global_position + f * 2.1 * k
	_near = Geometry3D.get_closest_point_to_segment(p.global_position, a, b) + Vector3(0, 1.5 * k, 0)


func _fwd() -> Vector3:
	return Vector3(-sin(_yaw), 0, -cos(_yaw))


func _face(to: Vector3, dt: float, rate: float) -> void:
	var d := to - global_position
	if Vector2(d.x, d.z).length() > 0.3:
		_yaw = rotate_toward(_yaw, atan2(-d.x, -d.z), rate * dt)
	rotation.y = _yaw


## Bước về phía một chỗ, không ra khỏi sân. Trả về quãng còn lại.
func _walk(to: Vector3, v: float, dt: float) -> float:
	var goal := home + ((to - home) * Vector3(1, 0, 1)).limit_length(yard)
	var d := (goal - global_position) * Vector3(1, 0, 1)
	_face(goal, dt, 4.2)
	_go = 0.0
	if d.length() > 0.5:
		var turn := clampf(_fwd().dot(d.normalized()), 0.0, 1.0)
		var way := _fwd()
		if leo:                            # rừng có cây có đá: vướng thì lách sang bên, trước mặt là vực thì đứng lại
			var eye := global_position + Vector3(0, 0.7, 0)
			var space := get_world_3d().direct_space_state
			for a: float in [0.0, 0.9, -0.9, 1.6, -1.6]:
				way = _fwd().rotated(Vector3.UP, a)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + way * 1.7, 1)).is_empty() and arena.solid(global_position + way * 1.7):
					break
				way = Vector3.ZERO
		var p := global_position + way * v * turn * dt
		p.y = arena.height(p.x, p.z)
		position = p
		_go = v * turn / pace if way != Vector3.ZERO else 0.0
	return d.length()


func _hunt(dt: float, mad: bool) -> void:
	var q := foe.global_position
	var far := Vector2(q.x - global_position.x, q.z - global_position.z).length()
	var up := q.y - global_position.y
	var ahead := _fwd().dot(((q - global_position) * Vector3(1, 0, 1)).normalized())
	_walk(q if far > 3.4 * k else global_position + (q - global_position).normalized() * 0.4, pace * (1.3 if mad else 1.0), dt)
	if far <= 3.4 * k:
		_face(q, dt, 3.4)
	if _rest > 0.0:
		return
	if far < 4.6 * k and up < 3.6 * k and ahead > 0.55:
		_to(POUND if randf() < (0.5 if mad else 0.32) else CLAW)
	elif not leo and _howl <= 0.0 and ahead > 0.8 and (far > 6.0 or up > 3.6):
		_howl = 6.0 if mad else 9.0
		_to(HOWL)


func _calm(sec: float) -> void:
	_to(HUNT)
	_rest = sec * (0.65 if hp < full * 0.4 else 1.0) * (1.5 if leo else 1.0)


## Gầm: hít vào rồi thét ra sóng âm hình quạt, bay trên trời cũng dính.
func _roar(dt: float, _k: float) -> void:
	if _t < 0.45:
		_face(foe.global_position if foe != null else global_position + _fwd(), dt, 3.0)
	if _step == 0 and _t > 0.62:
		_step = 1
		var f := _fwd()
		var m := ho.global_transform * ho.maw
		arena.sound("gam", m, 0.78 if not leo else 1.6)
		if not leo:
			arena._quake(global_position, 0.9)
		for i in 3 if not leo else 1:
			arena._ring(m + f * (1.0 + i * 2.6) * k, f, (5.0 + i * 5.0) * k, 0.55 + i * 0.12)
		for i in 26 if not leo else 0:
			var v := (f + s._ball(0.55)).normalized() * randf_range(12.0, 22.0)
			s.bit(4 if i % 2 else 1, m, v, 0.7, 0.4 if i % 2 else 1.4, 0.05 if i % 2 else 3.0, Color(1.0, 0.55, 0.20, 0.9) if i % 2 else Color(0.35, 0.28, 0.30, 0.5), 1.5)
		if state == HOWL:
			for p in _prey():
				var d := p.global_position + Vector3(0, 1, 0) - m
				if d.length() < 22.0 and d.normalized().dot((f + Vector3(0, clampf(d.y / 22.0, 0.0, 0.7), 0)).normalized()) > 0.62:
					_bite(p, 11.0, d.normalized(), false)
					p.slow(1.2)
	if _t > 1.15:
		_calm(0.35)


func _claws(dt: float) -> void:
	if _t < 0.45:
		_face(foe.global_position if foe != null else global_position + _fwd(), dt, 2.6)
	# bảng dáng của Bạch hổ: cào phải chạm ở 2.60, cào trái ở 3.42
	for i in 2:
		if _step == i and _t > [0.62, 1.44][i]:
			_step += 1
			_sweep(i)
			if i == 0 and (foe == null or not _good(foe) or foe.global_position.distance_to(global_position) > 6.5):
				_calm(0.8)
				return
	if _t > 1.85:
		_calm(0.85)


func _sweep(i: int) -> void:
	var f := _fwd()
	var at := global_position + (f * 3.0 + Vector3(0, 1.2, 0)) * k
	arena.sound("rut_kiem", at, 0.6)
	for k in 12:
		var a := lerpf(-0.9, 0.9, k / 11.0) * (1.0 if i == 0 else -1.0)
		s.bit(4, global_position + (f.rotated(Vector3.UP, a) * 3.9 + Vector3(0, 1.5 - absf(a) * 0.5, 0)) * k, f.rotated(Vector3.UP, a + 1.2) * 4.0, 0.35, 0.55 * k, 0.05, Color(1.0, 0.50, 0.16, 1.0) if not leo else Color(0.55, 1.0, 0.82, 1.0), 2.0)
	for p in _prey():
		var d := p.global_position - global_position
		if absf(d.y) < 2.6 and Vector2(d.x, d.z).length() < 5.3 * k and f.dot((d * Vector3(1, 0, 1)).normalized()) > 0.35:
			_bite(p, 21.0, (f + _right(f) * (0.6 if i == 0 else -0.6)).normalized(), true)


func _right(f: Vector3) -> Vector3:
	return Vector3(-f.z, 0, f.x)


## Chồm dậy vồ xuống: vòng đỏ dưới đất báo trước gần một giây.
func _pound(dt: float) -> void:
	if _step == 0:
		if _t < 0.30:
			_face(foe.global_position if foe != null else global_position + _fwd(), dt, 3.4)
			return
		_step = 1
		_slot = {"at": s.ground(global_position + _fwd() * 3.4 * k)}
		var a := s._patch(_slot["at"], 5.0 * k, s._mats["bao"], 0.66, 0.07)
		a.set_instance_shader_parameter("hue", Vector3(1.0, 0.16, 0.10))
	if _step == 1 and _t > 0.95:
		_step = 2
		var at: Vector3 = _slot["at"]
		arena.sound("giang" if not leo else "strike", at, 1.15)
		arena._quake(at, 1.3 * k * k)
		arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, 13.0 * k, 0.55)
		if not leo:
			s._patch(at, 5.2, s._mats["nut"], 4.0)
			s._debris(at, 2.4, 9)
		s._dust(at, 3.6 * k, 14 if not leo else 6)
		for p in _prey():
			var d := p.global_position - at
			if d.y < 1.6 and Vector2(d.x, d.z).length() < 5.0 * k:
				_bite(p, 34.0, (d * Vector3(1, 0, 1)).normalized() + Vector3(0, 0.5, 0), true)
				if p.alive():
					p.slow(1.0)
	if _t > 1.95:
		_calm(1.0)


func _prey() -> Array[Player]:
	var o: Array[Player] = []
	for d: Node3D in arena.targets + ([] if arena.targets.has(arena.me) else [arena.me]):
		if d is Player and (d as Player).alive():
			o.append(d)
	return o


func _bite(p: Player, dmg: float, dir: Vector3, heavy: bool) -> void:
	dmg *= bite
	if not p.hurt(dmg, dir, self):
		return
	arena.sound("strike" if heavy else "hit", p.aim())
	if p == arena.me:
		arena.number(p, dmg, Color(1.0, 0.36, 0.30), heavy, false)


func _process(dt: float) -> void:
	if not visible or lag > 0.0:
		return
	var cam := arena.rig.cam if arena.rig != null else null
	if cam != null and cam.is_inside_tree():
		var far := cam.global_position.distance_to(global_position)
		if far > (100.0 if not leo else 60.0):
			return                         # xa quá thì khỏi dựng dáng cho nhẹ máy
		if _close != (far < (30.0 if _close else 26.0) * (1.0 if not leo else 0.55)):
			_close = not _close
			ho.near(_close)
	var walk := 0.0
	var at := 5.75
	match state:
		REST: at = 0.4
		WAKE: at = 0.90 + _t * 1.0 if _t < 1.06 else 1.96
		HOWL: at = 0.90 + _t * 1.0 if _t < 1.06 else 1.96
		CLAW: at = 1.98 + _t
		POUND: at = 3.69 + _t
		FALL: at = 0.4
		HUNT: walk = _go
	ho.walk = move_toward(ho.walk, walk, dt * 5.0)
	ho.gait += dt * 8.6 * ho.walk
	ho.pose(at, _clock if state != REST else _clock * 0.35)
	ho.power(clampf(_hot + _hurt * 0.5 + (0.6 if state == HOWL or state == WAKE else 0.0), 0.0, 1.3))
	if state == FALL:
		ho.rotation.z = smoothstep(0.0, 0.7, _t) * 1.25
		ho.position.y = -0.25 * smoothstep(0.0, 0.7, _t)
		ho.fade(1.0 - smoothstep(0.8, 2.2, _t))
	else:
		ho.rotation.z = 0.0
		ho.position.y = 0.0
	if not leo and state != REST and randf() < dt * 14.0:      # tàn lửa bay khỏi lưng
		s.bit(4, global_position + _fwd() * randf_range(-1.8, 1.6) + Vector3(randf_range(-0.4, 0.4), 2.3, randf_range(-0.4, 0.4)), Vector3(0, randf_range(0.8, 2.0), 0), 0.8, 0.20, 0.03, Color(1.0, 0.50, 0.16, 0.9), 0.4)
