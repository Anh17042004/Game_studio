class_name HoaHo
extends Node3D
## Hóa Bạch Hổ: Nguyên Anh thì biến hẳn thành hổ trắng khổng lồ, nhanh nhất trên mặt đất.
## Đánh: cào ba nhịp. Lướt: chồm vồ. Tuyệt kỹ: hổ khiếu, phá niệm và kéo người đang bay xuống. Áp vào vách thì leo.
## Điểm yếu: không bay được, bị đánh từ trên cao thì đau hơn.

const QI := 100.0
const DRAIN := 4.2
const POUNCE_COST := 6.0
const ROAR_COST := 14.0
const SIZE := 2.3
const RISE := 1.05
const WALK := 10.5
const RUSH := 18.0                 # chạy liền một lúc thì bứt tốc tới đây
const GRAV := 30.0
const LEAP_T := 0.62
const CDS := {&"dash": 2.2, &"skill3": 7.0}
const ID := &"bach_ho"
const ICE := Color(0.72, 0.90, 1.0)
const REACH := 6.4
const CLAW: Array = [[2.30, 2.95, 2.60, 17.0], [3.12, 3.77, 3.42, 17.0], [4.22, 5.10, 4.64, 27.0]]      # dáng đầu, dáng cuối, lúc chạm, sát thương
const SPEED := 1.5                 # cào nhanh hơn dáng gốc bấy nhiêu lần

var by: Player
var arena: Arena
var s: Spells
var qi := QI
var now := 0.0
var out := -1.0
var act := &""
var act_t := 0.0
var step := 0
var climb := 0.0
var _done := false
var _chain := 0.0
var _rush := 0.0
var _go := 0.0
var _pitch := 0.0
var _hurt := 0.0
var _far := Vector3.ZERO           # vận tốc cú vồ
var _kept := {}
var _dust := 0.0
var ho: BachHo
var trail := MeshInstance3D.new()  # vệt vuốt xé gió
var _tail: Array[Dictionary] = []
var _at := 5.75


func _init(p: Player) -> void:
	by = p
	arena = p.arena
	s = arena.spells
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	top_level = true
	ho = BachHo.new(s._noise, by != arena.me or arena.fine < 2)      # bản nhẹ cho máy yếu và cho bot
	ho.scale = Vector3.ONE * SIZE
	add_child(ho)
	for n: MeshInstance3D in [ho.body, ho.mane, ho.shade]:
		n.sorting_offset = 0.0
	ho.moon((arena.sun.global_basis.z + Vector3(0, 0.3, 0)).normalized())
	ho.perk = 0.09
	ho.fade(0.0)
	trail.material_override = s.dao.m["vet_vuot"]
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trail)
	ho.pose(0.4, 0.0)
	_enter()


func _enter() -> void:
	by.hero.stop_act()
	if by.flying:
		by.flying = false
		by.hero.fly(false)
	by.hero.visible = false
	by.rig.far = 1.0
	by.floor_snap_length = 0.6
	by._pending.clear()
	by._lunge_t = 0.0
	by._dash_t = 0.0
	by._aim_t = 0.0
	by.charge = &""
	by.cleanse()
	by.guard(60.0, RISE + 1.0)
	_kept = by.cd.duplicate()
	by.cd[&"dash"] = RISE
	by.cd[&"skill3"] = RISE + 0.4
	var at := s.ground(by.global_position)
	arena.gloom(RISE + 1.0)
	arena.sound("gam", at, 0.62)
	arena.sound("giang", at, 1.2)
	arena._quake(at, 1.4)
	var beam := s._node(s.dao.g["cot"], s.dao.m["cot"], at)
	var sp := s
	s._add(by, [beam], RISE + 1.2, func(e: Dictionary, dt: float) -> void:
		var k := smoothstep(0.0, 0.2, e["t"]) * (1.0 - smoothstep(RISE - 0.2, RISE + 0.8, e["t"]))
		beam.transform = Transform3D(Basis.from_scale(Vector3(4.2, 30.0, 4.2)), at)
		beam.set_instance_shader_parameter("fade", 0.6 * k)
		for i in int(dt * 80.0 * k + randf()):
			var x := randf() * TAU
			var o := Vector3(sin(x), 0, cos(x))
			sp.bit(1, at + o * randf_range(3.0, 7.0) + Vector3(0, randf_range(0.4, 5.0), 0), Vector3(cos(x), 0.25, -sin(x)) * 10.0, 1.0, 1.4, 4.0, Color(0.86, 0.92, 1.0, 0.36), 0.9)
			sp.bit(4, at + o * randf_range(1.0, 4.0), Vector3(0, randf_range(6.0, 14.0), 0), 0.7, 0.4, 0.05, Color(ICE, 1.0), 0.6))
	for i in 2:
		arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 16.0 + 10.0 * i, 0.6 + 0.2 * i, true)
	s._dust(at, 4.0, 18)
	for d: Node3D in s.dao.inside(by, at, 8.0, 8.0):
		_bite(d, 22.0, at, 0.6)
	arena.shout = {"by": by, "text": "Hóa Bạch Hổ", "tint": ICE, "t": 0.0}
	if by == arena.me:
		s.tally = {}
		arena.hint.emit("Áp vào vách đá thì leo lên được. Cẩn thận kẻ đánh từ trên cao")
	else:
		arena.hint.emit("%s hóa Bạch Hổ! Ngự kiếm bay lên cao mà đánh" % by.title)


func _spend(v: float) -> void:
	qi = maxf(qi - v, 0.0)


func fwd() -> Vector3:
	return Vector3(sin(by.face), 0, cos(by.face))


func _bite(d: Node3D, dmg: float, from: Vector3, toss := 0.0) -> bool:
	var to: Vector3 = (d.global_position - from) * Vector3(1, 0, 1)
	to = to.normalized() if to.length() > 0.2 else fwd()
	if not s._strike(d, by, ID, dmg / Spells.TUNE.get(ID, 1.0), (to + Vector3(0, 0.4, 0)).normalized(), true):
		return false
	if toss > 0.0 and d is Player:
		(d as Player).toss(toss)
	return true


# ---------- điều khiển ----------

## Nút bấm lúc đang là hổ. Trả về true nếu đã nhận.
func press(b: StringName) -> bool:
	if now < RISE * 0.8 or out >= 0.0:
		return false
	match b:
		&"attack":
			if act == &"" or (act == &"cao" and act_t > _long() * 0.78):
				step = (step + 1) % 3 if _chain > 0.0 else 0
				var t := arena.pick_target(by.global_position, by.rig.forward(), 13.0, by, 0.2)
				if t != null:
					var to := t.global_position - by.global_position
					by.face = atan2(to.x, to.z)
				_start(&"cao")
				arena.sound("rut_kiem", by.aim(), 0.62)
				return true
		&"dash":
			if by.cd[b] > 0.0 or act == &"vo":
				return false
			by.cd[b] = CDS[b]
			_spend(POUNCE_COST)
			var t := arena.pick_target(by.global_position, by.rig.forward(), 24.0, by, 0.35)
			var to := by._wish_dir() * 13.0 if by.wish.length() > 0.1 else by.rig.forward() * Vector3(1, 0, 1) * 13.0
			if t != null:
				to = t.global_position + ((t as Player).pace() * LEAP_T * 0.7 if t is Player else Vector3.ZERO) - by.global_position
				to -= to.normalized() * 1.6
			var flat := (to * Vector3(1, 0, 1)).limit_length(17.0)
			by.face = atan2(flat.x, flat.z)
			_far = flat / LEAP_T + Vector3.UP * (GRAV * LEAP_T * 0.5 + clampf(to.y, -4.0, 7.0) / LEAP_T)
			by.velocity = _far
			by.floor_snap_length = 0.0
			_start(&"vo")
			arena.sound("dash", by.aim(), 0.6)
			arena.sound("gam", by.aim(), 1.1)
			s._dust(by.global_position, 2.0, 10)
			return true
		&"skill3":
			if by.cd[b] > 0.0 or act == &"vo":
				return false
			by.cd[b] = CDS[b]
			_spend(ROAR_COST)
			_start(&"gam")
			return true
		&"jump":
			if by.is_on_floor() and act != &"vo":
				by.velocity.y = 14.5
				by.floor_snap_length = 0.0
				arena.sound("dash", by.aim(), 0.8)
				return true
		&"long":
			leave()
			return true
	return false


func _start(k: StringName) -> void:
	act = k
	act_t = 0.0
	_done = false


func _long() -> float:
	return (CLAW[step][1] - CLAW[step][0]) / SPEED


## Mỗi nhịp vật lý, thay cho cách đi của người.
func steer(dt: float) -> void:
	now += dt
	act_t += dt
	_chain = maxf(_chain - dt, 0.0)
	_hurt = maxf(_hurt - dt * 3.0, 0.0)
	var on := by.is_on_floor()
	if now < RISE:
		by.velocity = Vector3(0, by.velocity.y - GRAV * dt, 0)
		return
	qi = maxf(qi - DRAIN * dt, 0.0)
	if qi <= 0.0 and act == &"":
		leave()
		return
	var v := by.velocity
	var d := by._wish_dir()
	climb = move_toward(climb, 0.0, dt * 4.0)
	if act == &"vo":
		v = Vector3(_far.x, v.y - GRAV * dt, _far.z)
		if act_t > 0.12 and (on or act_t > LEAP_T + 0.5) or (act_t > 0.25 and by.is_on_wall()):
			_land()
			v = Vector3(0, minf(v.y, 0.0), 0)
	else:
		_rush = move_toward(_rush, 1.0 if d.length() > 0.8 and act == &"" else 0.0, dt * (0.9 if d.length() > 0.8 else 3.0))
		var pace := lerpf(WALK, RUSH, smoothstep(0.25, 1.0, _rush)) * minf(d.length(), 1.0)
		if act == &"cao":
			pace = 5.0
		elif act == &"gam":
			pace = 0.0
		if by.pin_t > 0.0 or by.slow_t > 0.0:
			pace *= 0.75
		if d.length() > 0.05 and act != &"gam":
			by.face = rotate_toward(by.face, atan2(d.x, d.z), lerpf(11.0, 6.0, _rush) * dt * (0.4 if act == &"cao" else 1.0))
		var f := fwd()
		var go := f * pace * clampf(f.dot(d.normalized()) if d.length() > 0.05 else 0.0, 0.25, 1.0)
		var flat := Vector3(v.x, 0, v.z).move_toward(go, (75.0 if on else 25.0) * dt)
		v.x = flat.x
		v.z = flat.z
		v.y -= GRAV * dt
		if by.is_on_wall() and d.length() > 0.3 and by.get_wall_normal().dot(d) < -0.35:
			v.y = 10.0                     # cắm vuốt vào vách mà leo
			climb = 1.0
			by.floor_snap_length = 0.0
		elif on:
			by.floor_snap_length = 0.6
	by.velocity = v
	match act:
		&"cao":
			if not _done and CLAW[step][0] + act_t * SPEED >= CLAW[step][2]:
				_done = true
				_swipe()
			if act_t >= _long():
				_chain = 0.6
				act = &""
		&"gam":
			if not _done and act_t > 0.42:
				_done = true
				_roar()
			if act_t > 1.0:
				act = &""
		&"dap":
			if act_t > 0.34:
				act = &""


# ---------- đánh ----------

func _swipe() -> void:
	var f := fwd()
	var c := by.global_position
	var way := 1.0 if step == 0 else -1.0
	arena.sound("sword", c, 0.55)
	arena._quake(c, 0.35 if step < 2 else 0.8)
	var g0 := s.ground(c + f * 3.6)
	s.dao._gouge(g0, f.rotated(Vector3.UP, 0.9 * way if step < 2 else 0.0), 5.0 if step < 2 else 6.5)
	for j in 18:
		s.bit(4, c + f * 3.4 + Vector3(0, randf_range(0.4, 2.4), 0), (f + f.cross(Vector3.UP) * way * (0.9 if step < 2 else 0.0) + s._ball(0.5)) * randf_range(7.0, 16.0), randf_range(0.25, 0.55), 0.34, 0.04, Color(ICE, 1.0), 1.4, 7.0)
	if step == 2:
		var g := s.ground(c + f * 3.8)
		s._patch(g, 4.2, s._mats["nut"], 3.0)
		s._dust(g, 2.6, 10)
		arena._ring(g + Vector3(0, 0.3, 0), Vector3.UP, 9.0, 0.4)
	var n := 0
	for d: Node3D in s._others(by):
		var to: Vector3 = d.global_position - c
		var l := Vector2(to.x, to.z).length()
		if l < REACH + (0.8 if step == 2 else 0.0) and absf(to.y) < 3.8 and (l < 1.8 or f.dot((to * Vector3(1, 0, 1)).normalized()) > 0.25):
			n += int(_bite(d, CLAW[step][3], c, 0.5 if step == 2 else 0.0))
	if n > 0 and by == arena.me:
		by.rig.shake(0.35)


## Hết cú vồ: hai vuốt dập xuống.
func _land() -> void:
	_start(&"dap")
	var at := s.ground(by.global_position + fwd() * 1.6)
	arena.sound("giang", at, 1.05)
	arena._quake(at, 1.4)
	arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, 14.0, 0.5, true)
	s._patch(at, 5.4, s._mats["nut"], 4.0)
	s._dust(at, 3.6, 14)
	s._debris(at, 2.8, 10)
	for d: Node3D in s.dao.inside(by, at, 5.4, 4.0):
		_bite(d, 34.0, at, 0.7)


## Hổ khiếu: sóng âm hình cầu, ai đang niệm thì đứt, ai đang bay thì rơi.
func _roar() -> void:
	var m := ho.global_transform * ho.maw
	var f := fwd()
	arena.sound("gam", m, 0.6)
	arena.sound("no", m, 1.3)
	arena._quake(by.global_position, 1.8)
	for i in 4:
		arena._ring(m + f * i * 2.4, f, 8.0 + i * 7.0, 0.5 + i * 0.12, true)
	arena._ring(by.global_position + Vector3(0, 0.4, 0), Vector3.UP, 40.0, 0.8, true)
	s._dust(by.global_position, 6.0, 16)
	for i in 34:
		s.bit(4 if i % 2 else 1, m, (f + s._ball(0.8)).normalized() * randf_range(16.0, 30.0), 0.7, 0.45 if i % 2 else 1.8, 0.05 if i % 2 else 4.0, Color(ICE, 1.0) if i % 2 else Color(0.86, 0.92, 1.0, 0.4), 1.4)
	for d: Node3D in s._others(by):
		var l := d.global_position.distance_to(by.global_position)
		if l > 20.0 or not _bite(d, lerpf(30.0, 18.0, l / 20.0), by.global_position):
			continue
		if d is Player:
			var p := d as Player
			p.mute(1.4)
			p.slow(1.4)
			if p.flying and p.long == null:
				p.press_down(0.5)


## Da hổ cản bớt đòn đánh ngang, nhưng hở lưng.
func armor(dmg: float, from: Node3D) -> float:
	_hurt = 1.0
	if now < RISE:
		return dmg * 0.3
	if from != null and is_instance_valid(from) and from.global_position.y - by.global_position.y > 3.5:
		return dmg * 1.1
	return dmg * 0.55


# ---------- về hình người ----------

func leave(quiet := false) -> void:
	if out >= 0.0:
		return
	out = 0.0
	if by.ho == self:
		by.ho = null
	for k: StringName in _kept:
		by.cd[k] = maxf((_kept[k] as float) - now, 0.0)
	by.cd[&"long"] = HoaLong.REST if arena.live else 3.0
	by.rig.long = 0.0
	by.hero.visible = true
	by.floor_snap_length = 0.35
	if by.dead or quiet:
		return
	by.velocity = Vector3(by.velocity.x * 0.3, minf(by.velocity.y, 3.0), by.velocity.z * 0.3)
	s._dust(by.global_position, 2.0, 10)
	arena._ring(by.aim(), Vector3.UP, 9.0, 0.5, true)


# ---------- hình ----------

func _process(dt: float) -> void:
	if not is_instance_valid(by) or not by.is_inside_tree():
		queue_free()
		return
	if out < 0.0 and by.lag_t > 0.0:
		return
	if out >= 0.0:
		out += dt
		ho.fade(1.0 - smoothstep(0.0, 0.5, out))
		trail.visible = false
		if out > 0.55:
			queue_free()
		return
	var q := by.get_global_transform_interpolated().origin
	var f := fwd()
	var on := by.is_on_floor()
	var v := by.pace() * Vector3(1, 0, 1)
	# người nghiêng theo dốc, leo vách thì dựng đứng, vồ thì theo đường bay
	var lean := 0.0
	if climb > 0.05:
		lean = 1.15 * climb
	elif act == &"vo":
		lean = clampf(by.velocity.y * 0.035, -0.5, 0.5)
	elif on:
		var a := q + f * 2.0
		var b := q - f * 2.0
		lean = clampf(atan2(arena.height(a.x, a.z) - arena.height(b.x, b.z), 4.0), -0.55, 0.55)
	else:
		lean = clampf(by.velocity.y * 0.025, -0.4, 0.4)
	_go = move_toward(_go, clampf(v.length() / 8.0, 0.0, 1.0) if on or climb > 0.0 else 0.25, dt * 6.0)
	var fast := smoothstep(11.0, RUSH, v.length())
	ho.walk = _go * (1.0 + 0.55 * fast)
	ho.gait += dt * (1.5 + minf(v.length(), 13.0) * 0.86) * _go
	_pitch = lerpf(_pitch, lean + sin(ho.gait) * 0.10 * fast, 1.0 - exp(-14.0 * dt))
	ho.global_transform = Transform3D((Basis(Vector3.UP, by.face + PI) * Basis(Vector3.RIGHT, _pitch)).scaled(Vector3.ONE * SIZE), q + Vector3(0, 0.12 * absf(sin(ho.gait)) * fast * SIZE, 0))
	var at := 5.75
	match act:
		&"cao": at = minf(CLAW[step][0] + act_t * SPEED, CLAW[step][1])
		&"vo": at = lerpf(3.95, 4.50, clampf(act_t / LEAP_T, 0.0, 1.0))
		&"dap": at = 4.64 + act_t * 1.4
		&"gam": at = 1.06 + act_t * 0.95
	if now < RISE + 0.5:
		at = lerpf(0.95, 1.90, clampf(now / (RISE + 0.5), 0.0, 1.0))
	# chia nhỏ nhịp vung để vệt vuốt cong mượt dù máy chạy chậm
	if act == &"cao" or act == &"dap":
		var hit: float = CLAW[step if act == &"cao" else 2][2]
		var x := maxf(_at, at - 0.16)
		while x < at:
			x = minf(x + 0.012, at)
			if x < hit - 0.14 or x > hit + 0.16:
				continue
			ho.pose(x, now)
			var pts: Array[Vector3] = []
			for side: int in s.dao._hands(step if act == &"cao" else 2):
				for p: Vector3 in ho.tips[side]:
					pts.append(ho.global_transform * p)
			_tail.append({"t": now - (at - x) / SPEED, "h": step if act == &"cao" else 2, "p": pts})
	_at = at
	ho.pose(at, now)
	s.dao._streaks(trail, _tail, now, 0.34)
	var qk := 0.35 + 0.5 * _hurt + (0.8 if act == &"gam" or now < RISE + 0.4 else 0.0) + 0.25 * fast
	ho.power(minf(qk, 1.3))
	ho.fade(smoothstep(0.15, 0.55, now) * (1.0 if qi > 12.0 or fmod(now, 0.4) < 0.28 else 0.7))
	by.rig.long = 0.34 * smoothstep(0.0, RISE, now)
	# bụi dưới vuốt, gió rẽ hai bên khi bứt tốc
	_dust += dt * (4.0 + 16.0 * fast) * _go * float(on)
	while _dust > 1.0:
		_dust -= 1.0
		s.bit(1, q + s._ball(1.2) * Vector3(1, 0, 1) - f * 2.0 + Vector3(0, 0.2, 0), -f * 1.5 + Vector3(0, 0.8, 0), 0.8, 0.7, 2.2, Color(0.80, 0.78, 0.74, 0.35), 1.2)
	if fast > 0.3 and randf() < dt * 26.0:
		var side := f.cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0)
		s.bit(4, q + side * randf_range(1.4, 2.4) + f * 2.0 + Vector3(0, randf_range(0.6, 3.2), 0), -f * 9.0, 0.35, 0.5, 0.04, Color(ICE, 0.8), 0.2)
