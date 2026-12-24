class_name HoaLong
extends Node3D
## Hóa Thanh Long: Nguyên Anh thì biến hẳn thành rồng. Người chơi là cái đầu, thân bay theo đúng đường vừa lượn.
## Đánh: long tức. Lướt: lao húc, bổ nhào. Tuyệt kỹ: gọi vạn lôi. Linh lực cạn thì về hình người.
## Điểm yếu: vảy ngược vàng dưới cổ, bị đánh từ phía dưới đủ đau thì vỡ, rồng rơi.

const QI := 100.0                  # linh lực lúc mới hóa rồng
const DRAIN := 4.0                 # mỗi giây chỉ để giữ hình rồng
const BREATH := 7.0                # phun thêm chừng này mỗi giây
const RAM_COST := 7.0
const STORM_COST := 16.0
const REST := 70.0                 # về hình người rồi chờ chừng này mới hóa lại
const SIZE := 0.75
const LONG := ThanhLong.LONG * SIZE
const RISE := 1.5
const CRUISE := 9.0
const FAST := 17.5
const RAM := 44.0
const RAM_TIME := 0.85
const REACH := 36.0
const LOW := 5.0                   # đầu rồng cách đất ít nhất chừng này, bổ nhào thì thấp hơn
const FAR := 112.0                 # bay xa giữa bí cảnh nhất
const SCALE := 85.0                # vảy ngược chịu được chừng này sát thương
const CDS := {&"dash": 2.4, &"skill3": 7.0}
const ID := &"thanh_long"
const JADE := Color(0.42, 1.0, 0.80)

var by: Player
var arena: Arena
var s: Spells
var qi := QI
var scale_hp := SCALE
var way := Vector3.FORWARD         # hướng đang bay
var now := 0.0
var out := -1.0                    # đang tan hình: đã tan được bao lâu
var breath := 0.0                  # còn phun bao lâu
var ram_t := 0.0
var _hit: Array = []
var _slam := false
var _tick := 0.0
var _aim := Vector3.FORWARD
var _open := 0.12
var _look := Vector3.FORWARD
var _side := Vector3.RIGHT
var _kept := {}
var _base := Vector3.ZERO
var _spin := 1.0
var _trail := PackedVector3Array()
var _bits := 0.0
var _hurt := 0.0
var _puff := 0.0                   # độ rõ của luồng long tức
var _len := REACH
var _bolts: Array = []
var rong: ThanhLong
var gem := MeshInstance3D.new()
var jets: Array[MeshInstance3D] = []
var jet_mats: Array[ShaderMaterial] = []
static var _tube: ArrayMesh


static func tube() -> ArrayMesh:
	if _tube != null:
		return _tube
	const NA := 24
	const NV := 22
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in NV + 1:
		for i in NA + 1:
			var a := TAU * i / NA
			st.set_normal(Vector3(cos(a), sin(a), 0))
			st.add_vertex(Vector3(cos(a), sin(a), float(j) / NV))
	for j in NV:
		for i in NA:
			var o := j * (NA + 1) + i
			for k: int in [o, o + NA + 1, o + NA + 2, o, o + NA + 2, o + 1]:
				st.add_index(k)
	_tube = st.commit()
	return _tube


func _init(p: Player) -> void:
	by = p
	arena = p.arena
	s = arena.spells
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	top_level = true
	rong = ThanhLong.new(s._noise)
	rong.resize(SIZE)
	rong.near_cut(7.0 if by == arena.me else 0.0)
	add_child(rong)
	rong.fade(0.0, 0.0)
	rong.day(1.0)
	rong.moon((arena.sun.global_basis.z + Vector3(0, 0.3, 0)).normalized())
	for i in 2:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/long_tuc.gdshader")
		m.set_shader_parameter("noise", s._noise)
		m.set_shader_parameter("core", float(i))
		m.set_shader_parameter("fade", 0.0)
		jet_mats.append(m)
		var n := MeshInstance3D.new()
		n.mesh = tube()
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-6, -6, 0), Vector3(12, 12, REACH))
		n.visible = false
		add_child(n)
		jets.append(n)
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 16
	ball.rings = 8
	gem.mesh = ball
	var gold := ShaderMaterial.new()
	gold.shader = load("res://shaders/vay_nguoc.gdshader")
	gold.set_shader_parameter("noise", s._noise)
	gem.material_override = gold
	gem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gem)
	_enter()


func _enter() -> void:
	_base = s.ground(by.global_position)
	if by.global_position.y - _base.y > 12.0 or not arena.solid(by.global_position):
		_base = by.global_position - Vector3(0, 4, 0)
	_spin = 1.0 if randf() < 0.5 else -1.0
	by.hero.stop_act()
	by.hero.visible = false
	by.flying = true
	by._fly_t = 0.0
	by.floor_snap_length = 0.0
	by._pending.clear()
	by._lunge_t = 0.0
	by._dash_t = 0.0
	by._aim_t = 0.0
	by.charge = &""
	by.cleanse()
	by.guard(60.0, RISE + 1.0)
	_kept = by.cd.duplicate()
	by.cd[&"dash"] = RISE
	by.cd[&"skill3"] = RISE + 0.5
	way = (Vector3(sin(by.face), 0, cos(by.face)) + Vector3.UP * 2.0).normalized()
	_look = way
	# thân còn nằm dưới trận mây: chui lên từ dưới đất
	for i in 60:
		_trail.append(_base + Vector3(0, -LONG * 1.05 * (1.0 - i / 60.0), 0))
	arena.gloom(RISE + 1.4)
	arena.sound("rong", by.aim(), 0.62)
	arena.sound("gam", by.aim(), 0.55)
	arena._quake(_base, 1.6)
	var g: Dictionary = s.dao.g
	var beam := s._node(g["cot"], s.dao.m["cot"], _base)
	var b0 := _base
	var sp := s                        # hiệu ứng này có thể sống lâu hơn con rồng nên không được đụng tới self
	var spin := _spin
	s._add(by, [beam], RISE + 1.6, func(e: Dictionary, dt: float) -> void:
		var u: float = e["t"]
		var k := smoothstep(0.0, 0.25, u) * (1.0 - smoothstep(RISE - 0.2, RISE + 0.9, u))
		beam.transform = Transform3D(Basis.from_scale(Vector3(5.0, 34.0, 5.0)), b0)
		beam.set_instance_shader_parameter("fade", 0.55 * k)
		for i in int(dt * 90.0 * k + randf()):
			var x := randf() * TAU
			var o := Vector3(sin(x), 0, cos(x))
			sp.bit(1, b0 + o * randf_range(2.0, 7.0) + Vector3(0, 0.6, 0), (Vector3(cos(x), 0, -sin(x)) * 7.0 + Vector3(0, randf_range(1, 6), 0)), 1.3, 1.8, 4.6, Color(0.66, 0.84, 0.82, 0.45), 1.0)
			# mây xoáy quanh thân bốc theo rồng
			var h := randf_range(4.0, 26.0) * smoothstep(0.0, RISE, u)
			sp.bit(1, b0 + o * randf_range(5.0, 9.0) + Vector3(0, h, 0), Vector3(cos(x), 0.15, -sin(x)) * 8.0 * spin, 1.2, 2.2, 4.8, Color(0.74, 0.82, 0.86, 0.34), 0.8))
	for i in 3:
		var x := TAU * i / 3.0 + randf()
		var o := b0 + Vector3(sin(x), 0, cos(x)) * 7.0
		s.dao.bolt(o + Vector3(randf_range(-6, 6), 34, 0), o, 0.26, s.dao.m["sao"], 0.36, 3)
	arena._ring(b0 + Vector3(0, 0.4, 0), Vector3.UP, 26.0, 0.8, true)
	s._dust(b0, 5.0, 20)
	for d: Node3D in s.dao.inside(by, b0, 8.5, 12.0):
		var to: Vector3 = (d.global_position - b0) * Vector3(1, 0, 1)
		if s._strike(d, by, ID, 22.0, (to + Vector3(0, 0.5, 0)).normalized(), true) and d is Player:
			(d as Player).toss(0.7)
	arena.shout = {"by": by, "text": "Hóa Thanh Long", "tint": JADE, "t": 0.0}
	if by == arena.me:
		s.tally = {}
		arena.hint.emit("Bay cao kẻo bị đánh trúng vảy vàng dưới cổ")
	else:
		arena.hint.emit("%s hóa rồng! Đánh từ phía dưới vào vảy vàng ở cổ" % by.title)


# ---------- điều khiển ----------

## Nút bấm lúc đang là rồng. Trả về true nếu đã nhận.
func press(b: StringName) -> bool:
	if now < RISE * 0.8 or out >= 0.0:
		return false
	match b:
		&"attack":
			breath = maxf(breath, 0.55)
			return true
		&"dash":
			if by.cd[b] > 0.0:
				return false
			by.cd[b] = CDS[b]
			_spend(RAM_COST)
			ram_t = RAM_TIME
			_hit.clear()
			_slam = false
			var t := _target(46.0, 0.62)
			_aim = (t.aim() - by.global_position).normalized() if t != null else _view()
			arena.sound("rong", by.aim(), 0.95)
			arena.sound("dash", by.aim(), 0.6)
			by.rig.shake(0.5)
			return true
		&"skill3":
			if by.cd[b] > 0.0:
				return false
			by.cd[b] = CDS[b]
			_spend(STORM_COST)
			_storm()
			return true
		&"long":
			leave()
			return true
		&"jump":
			by._hold = 0.0
			return true
	return true


## Mặt đất bên dưới; ngoài biển mây thì coi như ngang mép bí cảnh, để không chui xuống gầm đảo.
func _under(p: Vector3) -> float:
	return arena.height(p.x, p.z) if arena.solid(p) else 2.0


func _spend(v: float) -> void:
	qi = maxf(qi - v, 0.0)


func _view() -> Vector3:
	var cam := by.rig.cam
	if not cam.is_inside_tree() or by != arena.me:
		return by.rig.forward()
	return (cam.global_position + by.rig.forward() * 70.0 - by.global_position).normalized()


func _target(reach: float, cone: float) -> Node3D:
	return arena.pick_target(by.global_position, by.rig.forward(), reach, by, cone)


## Mỗi nhịp vật lý: đổi hướng từ từ nên lúc nào cũng lượn vòng, không đứng khựng được.
func steer(dt: float) -> void:
	now += dt
	var p := by.global_position
	var floor_y := _under(p)
	if now < RISE:
		# cuộn vòng chui lên khỏi trận mây
		var x := now * 4.6 * _spin
		way = (Vector3(cos(x), 0, -sin(x)) * _spin * 0.75 + Vector3.UP * 1.0).normalized()
		by.velocity = way * 17.0
		return
	# nhìn trước hai nhịp: phía trước là vách đảo hay sườn đồi thì ngóc đầu lên từ sớm
	for k: float in [9.0, 20.0, 32.0]:
		floor_y = maxf(floor_y, _under(p + way * Vector3(1, 0, 1) * k * (1.4 if ram_t > 0.0 else 1.0)) - k * 0.25)
	var bump := Vector3.ZERO
	for i in by.get_slide_collision_count():
		var n := by.get_slide_collision(i).get_normal()
		if way.dot(n) < 0.1:
			bump = (way - n * way.dot(n) + n * 0.45 + Vector3.UP * 0.1).normalized()      # chạm vách thì trượt ra, không đâm đầu đứng lại
	qi = maxf(qi - DRAIN * dt, 0.0)
	scale_hp = minf(scale_hp + 6.0 * dt, SCALE)
	breath = maxf(breath - dt, 0.0)
	if breath > 0.0:
		_spend(BREATH * dt)
	if qi <= 0.0 and ram_t <= 0.0:
		leave()
		return
	var turn := 2.1
	var pace := CRUISE
	var want := way * Vector3(1, 0.4, 1)
	var low := LOW
	if ram_t > 0.0:
		ram_t -= dt
		pace = RAM
		want = _aim
		turn = 7.0
		low = 2.6
		_ram()
	else:
		var flat := by._wish_dir()
		if flat.length() > 0.1:
			pace = lerpf(CRUISE, FAST, minf(flat.length(), 1.0))
			var tilt := by.rig.pitch + 0.16
			tilt = signf(tilt) * maxf(absf(tilt) - 0.10, 0.0) * 1.3
			want = flat.normalized() + Vector3.UP * sin(tilt) * -by.wish.y * 1.2
		if by._hold > Player.HOLD:
			want.y += 0.9
	if by.pin_t > 0.0 or by.slow_t > 0.0:
		pace *= 0.75
	var roof := maxf(arena.roof(p.x, p.z), floor_y + 26.0) + 6.0
	var sink := maxf(-by.velocity.y, 0.0) * 0.13      # rơi càng nhanh càng phải ngóc đầu sớm
	if p.y - sink < floor_y + low + 2.0:
		want.y = maxf(want.y, (floor_y + low - p.y) * 0.35)
		if ram_t > 0.0 and p.y - sink < floor_y + low + 1.2 and _aim.y < -0.12:
			_crash(Vector3(p.x, floor_y, p.z))
			_aim.y = 0.22
		if way.y < 0.0:
			turn = maxf(turn, 7.0)                 # đang cắm xuống sát đất thì ngóc đầu gấp
			if ram_t <= 0.0:
				want.y = maxf(want.y, 0.6)
	if p.y > roof:
		want.y = minf(want.y, (roof - p.y) * 0.3)
	var r := Vector2(p.x, p.z).length()
	if r > FAR - 14.0:
		var home := Vector3(-p.x, 0, -p.z) / maxf(r, 0.1)
		want = want.lerp(home, smoothstep(FAR - 14.0, FAR, r))
		if r > FAR:
			_aim = _aim.slerp(home, 0.2) if _aim.dot(home) > -0.95 else home
		if way.dot(home) < 0.0:                    # đang lao ra ngoài thì hãm lại
			pace = lerpf(pace, CRUISE, smoothstep(FAR - 14.0, FAR + 4.0, r))
			turn = maxf(turn, 4.0)
	if bump != Vector3.ZERO:
		want = bump
		_aim = bump
		turn = 9.0
	if want.length() < 0.05:
		want = way
	want = want.normalized()
	var gap := way.angle_to(want)
	if gap > 0.001:
		var axis := way.cross(want)
		axis = axis.normalized() if axis.length() > 0.01 else Vector3.UP
		way = way.rotated(axis, minf(gap, turn * dt)).normalized()
	by.velocity = by.velocity.move_toward(way * pace, 70.0 * dt)
	if by.velocity.length() > 1.0:
		by.velocity = by.velocity.length() * way
	by.face = atan2(way.x, way.z)
	if breath > 0.0:
		_blow(dt)
	_thunder(dt)


# ---------- đánh ----------

## Hướng phun: về phía địch gần tâm nhìn, không quá lệch so với mặt rồng.
func _blow(dt: float) -> void:
	var t := _target(REACH + 4.0, 0.60)
	var from := rong.maw
	var to: Vector3 = (t.aim() - from).normalized() if t != null else _view()
	var off := way.angle_to(to)
	if off > 1.35:
		to = way.slerp(to, 1.35 / off)
	_aim = _aim.slerp(to, 1.0 - exp(-10.0 * dt)).normalized() if _aim.dot(to) > -0.95 else to
	_len = REACH
	for i in 14:
		var q := from + _aim * REACH * (i + 1) / 14.0
		if arena.solid(q) and q.y < arena.height(q.x, q.z):
			_len = REACH * (i + 0.6) / 14.0
			break
	_tick -= dt
	if _tick > 0.0:
		return
	_tick = 0.22
	for d: Node3D in s._others(by):
		var o: Vector3 = d.aim() - from
		var z := o.dot(_aim)
		if z > 0.0 and z < _len + 4.0 and (o - _aim * z).length() < 1.8 + z * 0.10:
			s._strike(d, by, ID, 9.0, _aim, false, true)
	if _len < REACH - 0.5:
		var g := s.ground(from + _aim * _len)
		if randf() < 0.30:
			s._patch(g, randf_range(2.4, 3.4), s._mats["nut"], 3.0)
		s._lamp(g + Vector3(0, 1.5, 0), JADE, 2.6, 0.3)
		for i in 5:
			var x := randf() * TAU
			s.bit(1, g + Vector3(0, 0.4, 0), Vector3(sin(x) * randf_range(3, 9), randf_range(1, 4), cos(x) * randf_range(3, 9)), 0.8, 1.0, 3.2, Color(0.62, 0.86, 0.80, 0.45), 1.6)
	if int(now * 4.5) % 6 == 0:
		arena.sound("lua", from, 0.6)


func _ram() -> void:
	for d: Node3D in s._others(by):
		if _hit.has(d) or (d.aim() - by.global_position).length() > 5.6:
			continue
		_hit.append(d)
		if s._strike(d, by, ID, 40.0, (way + Vector3(0, 0.4, 0)).normalized(), true) and d is Player:
			(d as Player).toss(0.7)


## Bổ nhào chạm đất: đất nứt, sóng lan.
func _crash(at: Vector3) -> void:
	if _slam:
		return
	_slam = true
	arena.sound("giang", at, 0.9)
	arena._quake(at, 1.7)
	arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 20.0, 0.6, true)
	s._patch(at, 9.0, s._mats["nut"], 5.0)
	s._dust(at, 5.0, 18)
	s._debris(at, 4.0, 16)
	s._lamp(at + Vector3(0, 2, 0), JADE, 4.5, 0.5)
	for d: Node3D in s.dao.inside(by, at, 7.0, 6.0):
		if not _hit.has(d):
			_hit.append(d)
			var to: Vector3 = d.global_position - at
			if s._strike(d, by, ID, 34.0, (to + Vector3(0, 0.6, 0)).normalized(), true) and d is Player:
				(d as Player).toss(0.6)
	s._wave(by, ID, at, 14.0, 16.0)


## Gọi mây giông: mỗi địch trong tầm ăn hai tia, còn lại giáng loạn quanh đó. Vòng báo hiện trước gần một giây.
func _storm() -> void:
	arena.gloom(3.6)
	arena.sound("rong", by.aim(), 0.7)
	arena.sound("sam", by.aim())
	var spots: Array[Vector3] = []
	for d: Node3D in s._others(by):
		if d.global_position.distance_to(by.global_position) < 48.0 and spots.size() < 8:
			spots.append(d.global_position)
			var v: Vector3 = (d as Player).pace() * 0.7 if d is Player else s._ball(3.0)
			spots.append(d.global_position + v * Vector3(1, 0, 1) + s._ball(1.5) * Vector3(1, 0, 1))
	var mid := by.global_position + way * Vector3(1, 0, 1) * 14.0
	while spots.size() < 9:
		spots.append(mid + s._ball(22.0) * Vector3(1, 0, 1))
	for i in spots.size():
		var g := s.ground(spots[i])
		if arena.solid(g):
			s.dao.warn(by, g, 3.4, 0.85 + i * 0.11)
			_bolts.append([0.85 + i * 0.11, g])


func _thunder(dt: float) -> void:
	for b: Array in _bolts.duplicate():
		b[0] -= dt
		if b[0] > 0.0:
			continue
		_bolts.erase(b)
		var g: Vector3 = b[1]
		s.dao.bolt(g + Vector3(randf_range(-5, 5), 46, randf_range(-5, 5)), g, 0.34, s.dao.m["sao"], 0.34, 3)
		arena.sound("loi", g, randf_range(0.8, 1.05))
		arena._quake(g, 0.7)
		s._lamp(g + Vector3(0, 2, 0), Color(0.62, 0.95, 1.0), 4.0, 0.3)
		s._patch(g, 3.8, s._mats["nut"], 4.0)
		arena._ring(g + Vector3(0, 0.3, 0), Vector3.UP, 9.0, 0.4, true)
		s._dust(g, 1.6, 6)
		for d: Node3D in s.dao.inside(by, g, 3.4, 40.0):
			var to: Vector3 = d.global_position - g
			s._strike(d, by, ID, 30.0, (to + Vector3(0, 0.6, 0)).normalized(), true)


## Vảy rồng cản nửa đòn. Đánh từ dưới lên, gần cổ thì trúng vảy ngược.
func armor(dmg: float, from: Node3D) -> float:
	if now < RISE:
		return dmg * 0.3
	if from != null and is_instance_valid(from) and from is Node3D and dmg >= 5.0:
		var to := by.global_position - from.global_position
		if to.y > 2.5 and Vector2(to.x, to.z).length() < maxf(to.y * 1.3, 9.0):
			scale_hp -= dmg
			_hurt = 1.0
			if scale_hp <= 0.0:
				_shatter.call_deferred(from)
			return dmg * 1.15
	_hurt = maxf(_hurt, 0.35)
	return dmg * 0.55


func _shatter(from: Node3D) -> void:
	if out >= 0.0 or by.dead:
		return
	arena.sound("fail", gem.global_position, 0.8)
	arena.sound("rong", gem.global_position, 1.15)
	for i in 26:
		s.bit(4, gem.global_position, s._ball(12.0), 1.0, 0.5, 0.05, Color(1.0, 0.78, 0.32, 1.0), 1.2, 5.0)
	arena._ring(gem.global_position, way, 9.0, 0.5)
	if by == arena.me:
		arena.hint.emit("Vảy ngược vỡ, rơi khỏi hình rồng!")
	elif from == arena.me:
		arena.hint.emit("Đánh vỡ vảy ngược, rồng rơi!")
	leave(true)


# ---------- về hình người ----------

## fell: bị đánh rơi. quiet: gục hoặc hết trận, về ngay hình người đứng đất.
func leave(fell := false, quiet := false) -> void:
	if out >= 0.0:
		return
	out = 0.0
	if by.long == self:
		by.long = null
	for k: StringName in _kept:
		by.cd[k] = maxf((_kept[k] as float) - now, 0.0)
	by.cd[&"long"] = REST * (1.2 if fell else 1.0) if arena.live else 3.0
	by.rig.long = 0.0
	by.hero.visible = true
	if by.dead or quiet:
		by.flying = false
		by.floor_snap_length = 0.35
		by.rig.far = 1.0
		return
	by.velocity = way * 6.0
	by._fall = 0.0
	s._dust(by.global_position, 1.5, 8)
	arena._ring(by.aim(), way, 7.0, 0.5, true)
	if fell and arena.solid(by.global_position):
		by.flying = false
		by.hero.fly(false)
		by.rig.far = 1.0
		by.floor_snap_length = 0.35
		by.velocity = way * 4.0 + Vector3(0, -6, 0)
		by._firm = 0.0
		by.toss(1.4)
	else:
		by.flying = true
		by._fly_t = 0.0
		by.hero.fly(true)
		by.rig.far = 1.4


func _process(dt: float) -> void:
	if not is_instance_valid(by) or not by.is_inside_tree():
		queue_free()
		return
	if out < 0.0 and by.lag_t > 0.0:
		return
	if out >= 0.0:
		out += dt
		if out > 1.1:
			queue_free()
			return
	var head := by.get_global_transform_interpolated().origin if out < 0.0 else _trail[_trail.size() - 1] + way * 9.0 * dt
	if _trail[_trail.size() - 1].distance_to(head) > 0.45:
		_trail.append(head)
		if _trail.size() > 700:
			_trail = _trail.slice(_trail.size() - 420)
	_pose(head)
	var on := out < 0.0
	_hurt = move_toward(_hurt, 0.0, dt * 2.5)
	rong.fade(smoothstep(0.0, 0.45, now) * (1.0 - smoothstep(0.0, 1.0, out)), 0.25 + 0.75 * maxf(_puff, smoothstep(0.0, 0.3, ram_t)) + 0.5 * _hurt)
	if on:
		by.rig.long = smoothstep(0.0, RISE, now)
	# miệng há, long tức
	_puff = move_toward(_puff, 1.0 if breath > 0.0 and on else 0.0, dt * 5.0)
	var roar := smoothstep(RISE - 0.5, RISE - 0.1, now) * (1.0 - smoothstep(RISE + 0.5, RISE + 0.9, now))
	_open = lerpf(_open, maxf(0.10 + 0.05 * sin(now * 2.0), maxf(_puff, maxf(roar, 0.7 * smoothstep(0.0, 0.2, ram_t)))), 1.0 - exp(-12.0 * dt))
	for i in 2:
		jets[i].visible = _puff > 0.02
		if jets[i].visible:
			jets[i].transform = Transform3D(Basis.looking_at(-_aim, Vector3.UP if absf(_aim.y) < 0.95 else Vector3.RIGHT), rong.maw)
			jet_mats[i].set_shader_parameter("fade", _puff)
			jet_mats[i].set_shader_parameter("len", _len + 1.0)
			jet_mats[i].set_shader_parameter("wide", 1.6 + _len * 0.125)
	# vảy ngược
	var up := rong.sides[4].cross((rong.pts[3] - rong.pts[5]).normalized())
	gem.global_position = rong.pts[4] - up * ThanhLong.GIRTH * SIZE * 0.98
	var beat := 1.0 + 0.16 * sin(now * 6.0) + 0.8 * _hurt
	gem.visible = on and now > 0.4
	var along := (rong.pts[3] - rong.pts[5]).normalized()
	gem.global_basis = Basis(rong.sides[4], up, along).orthonormalized() * Basis.from_scale(Vector3(0.62, 0.20, 0.86) * beat)
	var gold := gem.material_override as ShaderMaterial
	gold.set_shader_parameter("beat", 1.2 * _hurt)
	gold.set_shader_parameter("crack", 1.0 - clampf(scale_hp / SCALE, 0.0, 1.0))
	if on:
		_shed(dt)


## Thân nằm trên đúng đường đầu đã đi, thêm chút sóng lượn cho sống.
func _pose(head: Vector3) -> void:
	var step := LONG / (ThanhLong.N - 1)
	var i := _trail.size() - 1
	var last := head
	var left := 0.0
	rong.pts[0] = head
	for n in range(1, ThanhLong.N):
		var need := step
		while i > 0:
			var d := last.distance_to(_trail[i])
			if d >= need:
				break
			need -= d
			last = _trail[i]
			i -= 1
		var to := _trail[i] - last
		if to.length() > 0.001:
			last += to.normalized() * minf(need, to.length())
		else:
			left += need
			last += Vector3.DOWN * need
		rong.pts[n] = last
	var calm := smoothstep(RISE * 0.6, RISE + 0.8, now)
	for n in range(1, ThanhLong.N):
		var run := rong.pts[maxi(n - 1, 0)] - rong.pts[mini(n + 1, ThanhLong.N - 1)]
		var x := run.cross(Vector3.UP)
		x = x.normalized() if x.length() > 0.1 else Vector3.RIGHT
		var k := smoothstep(0.0, 8.0, n) * calm * (0.45 if ram_t > 0.0 else 1.0)
		rong.pts[n] += (x * sin(n * 0.58 - now * 3.6) * 1.35 + Vector3(0, cos(n * 0.47 - now * 2.9) * 0.8, 0)) * k
	_side = (rong.pts[0] - rong.pts[2]).cross(Vector3.UP)
	_side = _side.normalized() if _side.length() > 0.1 else Vector3.RIGHT
	var run0 := (rong.pts[0] - rong.pts[1]).normalized()
	var stare := (run0 + _aim * 1.4 * _puff + (way - run0) * 0.5 + _side * 0.10 * sin(now * 1.9)).normalized()
	_look = _look.slerp(stare, 0.35).normalized() if _look.dot(stare) > -0.95 else stare
	rong.lay(_side, _look, _open * (1.0 + 0.05 * sin(now * 55.0) * _puff), now)


## Mây quấn, tàn ngọc, tia sét nhỏ chạy dọc thân, lửa vàng trong mắt.
func _shed(dt: float) -> void:
	_bits += dt * (30.0 + 34.0 * _puff)
	while _bits > 1.0:
		_bits -= 1.0
		var x := randf()
		if x < 0.34:
			s.bit(1, rong.pts[randi() % 26] + s._ball(2.0), s._ball(1.2) + Vector3(0, 0.4, 0), 1.2, 1.6, 3.8, Color(0.80, 0.92, 0.94, 0.30), 0.8)
		elif x < 0.70 or _puff < 0.3:
			s.bit(4, rong.pts[randi() % 28] + s._ball(2.0), s._ball(1.8), 0.8, 0.34, 0.04, Color(0.45, 0.98, 0.86, 0.9), 0.5)
		else:
			s.bit(4, rong.maw + _aim * randf() * _len * 0.6, (_aim + s._ball(0.16)) * randf_range(26.0, 42.0), 0.5, 0.55, 0.06, Color(0.60, 1.0, 0.86, 1.0), 0.4)
	if randf() < dt * 14.0:
		s.bit(4, gem.global_position + s._ball(0.5), s._ball(0.8), 0.6, 0.40, 0.04, Color(1.0, 0.76, 0.30, 0.9), 0.8)
	if randf() < dt * 6.0:
		for q in rong.eyes:
			s.bit(4, q, -_look * 2.0 + Vector3(0, 1.0, 0), 0.3, 0.30, 0.05, Color(1.0, 0.72, 0.26, 0.6), 0.6)
	if randf() < dt * (2.2 + 9.0 * smoothstep(0.0, 0.3, ram_t)):
		var j := randi_range(1, 24)
		s.dao.bolt(rong.pts[j] + s._ball(1.0).normalized() * 2.1, rong.pts[j + randi_range(2, 4)] + s._ball(1.0).normalized() * 2.1, 0.05, s.dao.m["sao"], 0.16, 1)
