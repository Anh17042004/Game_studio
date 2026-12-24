class_name Khach
extends Player
## Bóng của đối thủ ở máy bên kia. Không tự quyết điều gì: chỗ đứng, máu, động tác đều nghe theo máy đó.
## Chiêu của đối thủ được diễn lại trên máy này, nên người chơi ở đây trúng hay né là do chính máy này xét.

const LATE := 0.07                 # vẽ chậm lại chừng này giây để đường đi liền mạch
const WIDE := 0.9                  # nhát chém của đối thủ với xa thêm chút, bù quãng mạng trễ

var pace_v := Vector3.ZERO
var on_ground := true
var loosed: Array = []             # [mức, tâm]: đối thủ vừa thả chiêu đang niệm
var _line: Array = []              # các mốc vị trí vừa nhận
var _gap := INF                    # giờ máy này trừ giờ máy kia
var _none := {}                    # trạng thái nào đang báo hết, được bao lâu
var _seen := true
var _dashing := false
var felt := 0.0                    # tổng sát thương máy này đoán là đã trúng, để so với máu thật bên kia


func _init() -> void:
	rig = Bot.Eyes.new()
	title = "Đối thủ"


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(rig):
		rig.cam.free()
		rig.free()


func _ready() -> void:
	super()
	hero.held = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Gói trạng thái của người chơi máy này để gửi đi, ba mươi lần mỗi giây.
static func pack(p: Player) -> PackedFloat32Array:
	var v := p.pace() if p._dash_t <= 0.0 else p.velocity
	var bits := int(p.grounded()) | int(p._dash_t > 0.0) << 1 | int(p.flying) << 2 | int(p.lag_t > 0.0) << 3 | int(p.hero.visible) << 4
	var at := p.global_position
	return PackedFloat32Array([Time.get_ticks_msec() % 8000000, at.x, at.y, at.z, v.x, v.y, v.z, p.face, p.rig.yaw, p.rig.pitch, p.hp, p.shield, p.shield_t, p.titan_t, p.ward, bits])


func take(d: PackedFloat32Array) -> void:
	if d.size() != 16:
		return
	for x in d:
		if not is_finite(x):
			return
	var t := d[0] / 1000.0
	if not _line.is_empty() and t <= _line[-1][0]:
		return                         # tin tới sau tin mới hơn
	var here := Time.get_ticks_msec() / 1000.0
	_gap = minf(_gap + 0.0004, here - t)
	_line.append([t, Vector3(d[1], d[2], d[3]), Vector3(d[4], d[5], d[6]), d[7]])
	while _line.size() > 12:
		_line.pop_front()
	rig.yaw = d[8]
	rig.pitch = d[9]
	var bits := int(d[15])
	if not dead:
		hp = clampf(d[10], 0.0, MAX_HP)
	shield = maxf(d[11], 0.0)
	shield_t = d[12]
	_state("titan", d[13])
	_state("ward", d[14])
	on_ground = bits & 1
	var dash := bool(bits & 2)
	_dash_t = 0.1 if dash else 0.0
	if dash and not _dashing:
		_ram.clear()
		arena.sound("dash" if titan_t <= 0.0 else "gam", global_position)
		arena.puff(global_position, 8)
	_dashing = dash
	if flying != bool(bits & 4):
		flying = not flying
		if flying:
			arena.sound("sword", global_position, 0.75)
	lag_t = 0.1 if bits & 8 else 0.0
	_seen = bits & 16


## Chiêu diễn lại ở máy này có thể bật trạng thái sớm hơn tin báo một chút, nên báo hết liên tục một lúc mới tin.
func _state(k: String, v: float) -> void:
	if v > 0.0:
		_none.erase(k)
	elif not _none.has(k):
		_none[k] = Time.get_ticks_msec()
	if v <= 0.0 and Time.get_ticks_msec() - _none[k] < 350:
		return
	if k == "titan":
		titan_t = v
	else:
		ward = int(v)


func pace() -> Vector3:
	return pace_v


func grounded() -> bool:
	return on_ground


## Chỉ đoán trúng hay không để tóe lửa cho kịp mắt. Máu thật do máy bên kia trừ.
func hurt(dmg: float, _dir: Vector3, _by: Node3D = null, _pierce := 0.0) -> bool:
	if dead or clash or _dash_t > 0.0 or (ward > 0 and dmg >= 6.0):
		return false
	felt += dmg
	return true


func pin(_t: float) -> void: pass
func freeze(_t: float) -> void: pass
func slow(_t: float) -> void: pass
func bind(_t: float) -> void: pass
func toss(_t: float) -> void: pass
func press_down(_t: float) -> void: pass
func drag(_v: Vector3) -> void: pass
func guard(_v: float, _t: float) -> void: pass
func press(_kind: StringName) -> void: pass


func _land() -> void:
	pass


func leave_clash() -> void:
	super()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _physics_process(dt: float) -> void:
	for k: StringName in [&"stun_t", &"slow_t", &"pin_t", &"bound_t", &"blind_t", &"seen_t", &"rot_t", &"swift_t", &"fury_t", &"mute_t"]:
		set(k, maxf(get(k) - dt, 0.0))
	if _dashing and not dead and not clash:
		arena.trail(global_position)
		if titan_t > 0.0:
			_dash_dir = Vector3(pace_v.x, 0, pace_v.z).normalized()
			arena.spells.than.ram(self, _ram)
	if flying and pace_v.length() > 9.0:
		arena.streak(global_position, pace_v)


func _process(dt: float) -> void:
	if not clash:
		_follow()
	super(dt)


## Đi dọc các mốc đã nhận, chậm hơn hiện tại một nhịp; thiếu mốc mới thì đi tiếp theo đà một chút.
func _follow() -> void:
	if _line.is_empty():
		return
	var t := Time.get_ticks_msec() / 1000.0 - _gap - LATE
	var a: Array = _line[0]
	var b: Array = _line[-1]
	for i in range(_line.size() - 1, 0, -1):
		if _line[i - 1][0] <= t:
			a = _line[i - 1]
			b = _line[i]
			break
	var p: Vector3 = b[1]
	var f: float = b[3]
	if t >= b[0]:
		p += (b[2] as Vector3) * minf(t - b[0], 0.12) if not dead else Vector3.ZERO
	elif (a[1] as Vector3).distance_to(b[1]) < 5.0:      # xa hơn thế là dịch chuyển tức thời
		var k := clampf((t - a[0]) / maxf(b[0] - a[0], 0.001), 0.0, 1.0)
		p = (a[1] as Vector3).lerp(b[1], k)
		f = lerp_angle(a[3], b[3], k)
	pace_v = b[2]
	velocity = pace_v
	global_position = p
	face = f
	hero.rotation.y = f
	if not dead:
		hero.visible = _seen


## Mục tiêu mà đối thủ nhắm: 1 là người chơi máy này, 2 là khôi lỗi của người chơi máy này.
func _whom(k: int) -> Node3D:
	if k == 2:
		for d in arena.targets:
			if d is Phap.Puppet and (d as Phap.Puppet).lord == arena.me and d.alive():
				return d
	return arena.me if k > 0 and arena.me.alive() else null


## Làm lại một đòn của đối thủ, từ đúng chỗ họ đứng lúc ra đòn.
func _from(at: Vector3, yaw: float, f: Callable) -> void:
	var was := global_position
	global_position = at
	face = yaw
	f.call()
	global_position = was


func hear(kind: String, a: Array) -> void:
	match kind:
		"dong_tac":
			if Mang.fit(a, "sa"):
				if a[0] == "slash":
					arena.sound("sword", global_position + Vector3.UP, 1.2)
				hero.play(a[0], a[1])
		"don":
			if Mang.fit(a, "vfsvvibi") and not dead:
				_from(a[0], a[1], func() -> void: _deal(StringName(a[2]), a[3], a[4], clampi(a[5], 0, 2), a[6], _whom(a[7]), MELEE + WIDE))
		"chieu":
			if Mang.fit(a, "sbfivvfffi") and Spells.LIST.has(StringName(a[0])) and not dead:
				rig.yaw = a[7]
				rig.pitch = a[8]
				loosed = []
				_from(a[4], a[6], func() -> void: arena.spells.hop.perform(StringName(a[0]), self, a[5], _whom(a[9]), a[1], clampf(a[2], 0.0, 1.0), a[3]))
		"giam_troi":
			if Mang.fit(a, "v") and not dead:
				_leap_down(a[0])
		"tha":
			if Mang.fit(a, "iv"):
				loosed = [clampi(a[0], 1, 3), a[1]]
		"gay":
			charge = &""
		"trung":
			if Mang.fit(a, "fcbb"):
				arena.number(self, a[0], a[1], a[2], a[3])
