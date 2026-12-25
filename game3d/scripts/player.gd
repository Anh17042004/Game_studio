class_name Player
extends CharacterBody3D
## Điều khiển nhân vật. Mọi thao tác (phím, chuột, nút cảm ứng) đều đi qua wish / press().

signal acted(kind: StringName)
signal fallen(who: Player, by: Node3D)
signal wounded(dmg: float)

const MAX_HP := 300.0
const FLOOR := 0.12                # đang chịu phép thử thì máu không tụt dưới mức này

const RUN := 5.0
const SPRINT := 7.6
const JUMP := 6.6
const GRAVITY := 17.0
const DASH_SPEED := 17.0
const DASH_TIME := 0.24
const FLY := 13.0
const FLY_BOOST := 24.0
const CEILING := 26.0            # cao nhất so với mặt đất
const HOLD := 0.20               # giữ Nhảy lâu hơn mức này là bay lên, ngắn hơn là đáp xuống
const MELEE := 3.1
const CD := {&"attack": 0.45, &"dash": 3.0, &"scan": 16.0}      # ô khác thì hỏi full_cd
const BUFFER := 0.18
const AIR := 2.6                   # độ kiếp thì lơ lửng cách đất chừng này
const TITAN := 8.0                # thân khổng lồ cao chừng 14 mét

var hero := Hero.new()
var kc := KhinhCong.new(self)
var title := "Bạn"
var robe := Color.WHITE
var hp := MAX_HP
var power := 1.0                   # hệ số sát thương
var top := MAX_HP                  # máu tối đa, tăng theo cảnh giới
var realm := -1                    # 0 Luyện Khí .. 3 Nguyên Anh, -1 là trận không tính cảnh giới (xem TuLuyen)
var look := 0                      # dấu hiệu cảnh giới hiện quanh người
var rank := 1.0                    # hệ số sát thương theo cảnh giới
var tu := 0.0                      # tu vi đang có
var awe := 0                       # đang bị uy áp của người hơn mình mấy bậc
var sit := false                   # đang ngồi thiền
var kiep := {}                     # đang độ kiếp
var dead := false
var slots := {&"skill1": &"hoa", &"skill2": &"kim", &"skill3": &"thanh_long"}      # ô chiêu -> chiêu đang mang
var shield := 0.0
var shield_t := 0.0
var slow_t := 0.0
var pin_t := 0.0                   # bị tuyệt kỹ khóa: chậm hẳn, không chạy nhanh được, lướt ngắn
var bound_t := 0.0                 # bị trói: không đi, không lướt, vẫn ra chiêu được
var stun_t := 0.0                  # bị hất tung: không làm gì được
var arts: Array[StringName] = []   # truyền thừa nhận được trong Tiểu Thế Giới, theo tới hết trận
var trial := false                 # đang chịu phép thử: máu không tụt dưới một mức
var swift_t := 0.0                 # chạy nhanh hơn
var mute_t := 0.0                  # bị khóa chiêu: chỉ đánh thường, chạy, nhảy, lướt (Hỗn Nguyên Kim Đấu)
var fury_t := 0.0                  # vừa đốt máu: đánh đau hơn (Nhiên Huyết Quyết)
var blind_t := 0.0                 # chỉ thấy địch trong 6 mét
var seen_t := 0.0                  # đang lộ vị trí
var lag_t := 0.0                   # thời gian quanh mình ngưng đọng: đứng hẳn, mọi thứ của mình dừng theo
var rot_t := 0.0                   # hồi máu kém đi một nửa
var ward := 0                      # số đòn còn đỡ được
var ward_t := 0.0
var titan_t := 0.0                 # đang hóa thân khổng lồ
var big := 1.0                     # cỡ thân hiện tại
var _blow := 0
var _ram: Array = []               # thân khổng lồ đang húc trúng những ai
var _leap := false                 # đang nhảy giậm trời
var _stride := 0.0
var long: HoaLong                  # đang hóa Thanh Long (xem HoaLong)
var ho: HoaHo                      # đang hóa Bạch Hổ (xem HoaHo)
var form := &"long"                # nút hóa hình ra rồng (long) hay hổ (ho)
var clash := false                 # đang đấu chiêu: đứng giữa trời, người ngoài không chạm tới
var _firm := 0.0                   # vừa bị khống chế xong thì miễn nhiễm một lúc
var _kneel := false
var _tug := Vector3.ZERO
var _tug_t := 0.0
var storm := false                 # đang ở trong Kiếp Khí: mất máu, chiêu hồi chậm một nửa
var blade := false                 # đang giữ Bổn Mệnh Phi Kiếm
var stones := 0                    # linh thạch nhặt được trong trận
var pill := false                  # còn Hồi Xuân Đan trong người
var herbs := 0                     # linh thảo đã gom để luyện đan
var elixir := false                # đang mang Hoàn Hồn Đan: gục thì sống lại một lần
var fierce := false                # đang giữ Hổ Phách Lệnh: đòn mạnh hơn
var leech := false                 # đang giữ Huyết Phách Châu: đánh trúng thì hút máu
var foot := Vector3.ZERO           # chỗ đất chắc vừa đứng, rơi xuống mây thì về lại đây
var _calm := 0.0                   # thời gian từ lần trúng đòn gần nhất
var _push := Vector3.ZERO
var rig: CameraRig
var arena: Arena
var wish := Vector2.ZERO          # hướng cần ảo, độ dài 0..1
var sprint := false
var hold_attack := false
var hold_b := &""                 # ô chiêu đang được giữ, chỉ dùng cho chiêu phải niệm
var charge := &""                 # ô chiêu đang niệm
var charge_t := 0.0
var niem := 0.0                    # không giữ nút (bot, chạm nhẹ) thì tự niệm tới giây này
const CHANGE := 0.6                # giữa trận đổi chiêu thường thì chờ chừng này
const CHANGE_ULT := 3.0            # đổi tuyệt kỹ
var spare := {&"skill1": &"moc", &"skill2": &"thuy", &"skill3": &"phuong_hoang"}      # bộ dự bị
var second := false                # đang cầm bộ thứ hai
var rest := {}                     # chiêu đang cất -> còn hồi bao lâu
var cd := {&"attack": 0.0, &"dash": 0.0, &"skill1": 0.0, &"skill2": 0.0, &"skill3": 0.0, &"long": 0.0, &"scan": 0.0}
var face := 0.0
var _buffer := &""
var _buffer_t := 0.0
var _coyote := 0.0
var _dash_t := 0.0
var _dash_dir := Vector3.ZERO
var _aim_t := 0.0
var _aim_dir := Vector3.FORWARD
var _was_floor := true
var _fall := 0.0
var _pending: Array = []           # đòn chờ đúng nhịp tay mới bay ra
var _combo := 0
var _combo_t := 0.0
var flying := false
var _fly_t := 0.0
var _hold := -1.0                  # thời gian đang giữ nút Nhảy, âm là không giữ
var _boost := 0.0
var _lunge := Vector3.ZERO
var _lunge_t := 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	floor_max_angle = deg_to_rad(48)
	floor_snap_length = 0.35
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.8
	c.shape = cap
	c.position.y = 0.9
	add_child(c)
	add_child(hero)
	hero.dye(robe)
	hero.rotation.y = face


func aim() -> Vector3:
	return global_position + Vector3(0, 1.2, 0)


func alive() -> bool:
	return not dead


## Vận tốc thật và đang chạm đất không. Bóng của đối thủ lấy theo tin báo nên làm lại hai hàm này.
func pace() -> Vector3:
	return get_real_velocity()


func grounded() -> bool:
	return is_on_floor()


## Trả về false nếu né được (đang lướt) hoặc đã gục.
func hurt(dmg: float, dir: Vector3, by: Node3D = null, pierce := 0.0) -> bool:
	if dead or clash or _dash_t > 0.0:
		return false
	if ward > 0 and dmg >= 6.0:
		ward -= 1
		return false
	if titan_t > 0.0:
		dmg *= 0.5
	elif long != null:
		dmg = long.armor(dmg, by)
	elif ho != null:
		dmg = ho.armor(dmg, by)
	if arts.has(&"bat_diet"):
		dmg *= 0.85
	var stop := minf(shield, dmg * (1.0 - pierce))
	shield -= stop
	hp = maxf(hp - dmg + stop, top * FLOOR if trial else 0.0)
	_calm = 0.0
	if sit:
		settle()
	_push += Vector3(dir.x, 0, dir.z).normalized() * clampf(dmg * 0.16, 0.8, 6.0)
	hero.flash()
	if pill and hp > 0.0 and hp < top * 0.3:
		pill = false
		hp = minf(hp + top * 0.45, top)
		arena.sound("ngoc", aim(), 0.8)
		arena.hint.emit("Hồi Xuân Đan đã tan, máu hồi gần một nửa")
		for i in 24:
			arena.spells.bit(4, aim() + arena.spells._ball(0.8), Vector3(0, randf_range(1, 4), 0), 0.9, 0.30, 0.03, Color(0.50, 1.0, 0.62, 1.0), 0.6)
	if dmg >= 7.0 and _pending.is_empty() and _aim_t <= 0.0:
		hero.act("Hit_Chest", 1.3)
	wounded.emit(dmg)
	if hp <= 0.0:
		_die(by)
	elif not kiep.is_empty():
		arena.tu.shaken(self, dmg - stop)
	return true


## Đang ngồi thiền hay độ kiếp thì đứng dậy, trở lại bình thường.
func settle() -> void:
	if not sit and kiep.is_empty():
		return
	sit = false
	kiep = {}
	hero.bare = false
	hero.lift = 0.0
	hero.stop_full()


func enter_kiep(k: Dictionary) -> void:
	settle()
	kiep = k
	charge = &""
	_buffer = &""
	_pending.clear()
	_dash_t = 0.0
	_lunge_t = 0.0
	_aim_t = 0.0
	_push = Vector3.ZERO
	cleanse()
	hero.bare = true
	hero.stop_act()
	hero.full("Thien", 1.0)


## Thân quá lớn: không bị hất, trói, kéo hay đè.
func giant() -> bool:
	return titan_t > 0.0 or beast()


## Đang mang hình thú.
func beast() -> bool:
	return long != null or ho != null


## Hóa Thanh Long: mở ở Nguyên Anh; ở bãi tập thì ai cũng thử được.
func can_long() -> bool:
	return arena.wire == null and (realm == 3 or (realm < 0 and not arena.live))


func _become() -> bool:
	if not can_long() or giant() or big > 1.0 or cd.get(&"long", 0.0) > 0.0 or bound_t > 0.0 or charge != &"" or not hero.visible:
		return false
	rig.far = 1.0
	if form == &"ho":
		ho = HoaHo.new(self)
		arena.spells.add_child(ho)
		return true
	long = HoaLong.new(self)
	arena.spells.add_child(long)
	return true


## Tuyệt kỹ chỉ mở từ Kim Đan.
func locked(b: StringName) -> bool:
	return b == &"skill3" and realm >= 0 and realm < 2


## Thân khổng lồ thì chiêu khác cũng mạnh hơn.
func might() -> float:
	return 1.3 if titan_t > 0.0 else 1.0


## Hồi chiêu đầy đủ của một nút.
func full_cd(b: StringName) -> float:
	if b == &"jump" and titan_t > 0.0:
		return 3.0
	if b == &"long":
		return HoaLong.REST if arena.live else 3.0
	if long != null and HoaLong.CDS.has(b):
		return HoaLong.CDS[b]
	if ho != null and HoaHo.CDS.has(b):
		return HoaHo.CDS[b]
	if not slots.has(b):
		return CD.get(b, 0.0)
	# ở bãi tập thì mọi chiêu hồi nhanh để thử cho đã
	if not arena.live:
		return 4.0 if b == &"skill3" else 2.0
	return Spells.LIST[slots[b]]["cd"] * (0.8 if realm == 3 else 1.0) * (0.85 if arts.has(&"thuy_van") else 1.0)


## Học chiêu vào một ô. Nếu ô kia đang mang chiêu đó thì hai ô đổi chỗ.
func can_learn(b: StringName, id: StringName) -> bool:
	return not beast() and slots.has(b) and slots[b] != id and Spells.LIST[id].has("ult") == (b == &"skill3")


func learn(b: StringName, id: StringName) -> void:
	if charge != &"":
		return                         # đang niệm dở thì không đổi
	var next := slots.duplicate()
	for o: StringName in next:
		if o != b and next[o] == id:
			next[o] = next[b]
	next[b] = id
	_carry(next)


## Đổi cả bộ ba chiêu đang mang lấy bộ dự bị.
func swap_set() -> bool:
	if dead or clash or beast() or charge != &"" or stun_t > 0.0 or lag_t > 0.0:
		return false
	var old := slots.duplicate()
	_carry(spare)
	spare = old
	second = not second
	return true


## Mỗi chiêu nhớ thời gian hồi của riêng nó, cất đi rồi lấy ra vẫn còn. Giữa trận chiêu mới cần một nhịp vận công.
func _carry(next: Dictionary) -> void:
	for o: StringName in slots:
		rest[slots[o]] = cd[o]
	for o: StringName in next:
		if slots.get(o, &"") != next[o]:
			var slow := CHANGE_ULT if o == &"skill3" else CHANGE
			if not arena.live or (o == &"skill3" and arena.spells.hop.waiting(self, next[o])):
				slow = 0.0                 # đang chờ hợp kỹ thì lấy ra là tung được ngay
			cd[o] = maxf(rest.get(next[o], 0.0), slow)
	slots = next.duplicate()


func guard(v: float, t: float) -> void:
	shield = maxf(shield, v)
	shield_t = t


func pin(t: float) -> void:
	if not dead and kiep.is_empty() and not giant():
		pin_t = maxf(pin_t, t)


## Thời gian ngưng đọng.
func freeze(t: float) -> void:
	if dead or not kiep.is_empty():
		return
	lag_t = maxf(lag_t, t)
	_dash_t = 0.0                      # đang lướt dở thì mất luôn thế né


func slow(t: float) -> void:
	slow_t = maxf(slow_t, t)


## Gỡ mọi hiệu ứng xấu.
func cleanse() -> void:
	mute_t = 0.0
	slow_t = 0.0
	pin_t = 0.0
	bound_t = 0.0
	rot_t = 0.0
	blind_t = 0.0


## Khóa chiêu: thân khổng lồ và người đang độ kiếp thì không dính.
func mute(t: float) -> void:
	if not dead and not giant() and kiep.is_empty():
		mute_t = maxf(mute_t, t)


func bind(t: float) -> void:
	if _firm <= 0.0 and not dead and not giant() and kiep.is_empty():
		bound_t = t
		_firm = t + 1.5


func toss(t: float) -> void:
	if _firm > 0.0 or dead or giant() or not kiep.is_empty():
		return
	settle()
	if flying:
		_land()
	stun_t = t
	_firm = t + 1.5
	velocity.y = 5.2
	_lunge_t = 0.0
	_pending.clear()
	hero.full("Jump_Start", 1.0)


## Bị trấn áp: đè khuỵu xuống đất, đang bay thì rơi.
func press_down(t: float) -> void:
	if dead or giant() or not kiep.is_empty():
		return
	settle()
	if flying:
		_land()
	velocity.y = minf(velocity.y, -16.0) if not is_on_floor() else 0.0
	stun_t = maxf(stun_t, t)
	_firm = t + 1.5
	_lunge_t = 0.0
	_pending.clear()
	_kneel = true
	hero.stop_act()
	hero.full("Crouch_Idle", 1.0)


## Vào và ra khỏi thế đấu chiêu. Trong lúc đó chỗ đứng do DauChieu đặt.
func enter_clash() -> void:
	if flying:
		_land()
	settle()
	clash = true
	charge = &""
	hold_b = &""
	hold_attack = false
	_buffer = &""
	_pending.clear()
	_dash_t = 0.0
	kc.tidy()
	_lunge_t = 0.0
	_tug_t = 0.0
	_aim_t = 0.0
	_push = Vector3.ZERO
	stun_t = 0.0
	_kneel = false
	cleanse()
	velocity = Vector3.ZERO
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	hero.stop_act()


func leave_clash() -> void:
	if not clash:
		return
	clash = false
	velocity = Vector3.ZERO
	_fall = 0.0
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	reset_physics_interpolation()


## Bị kéo đi với vận tốc cho trước, phải gọi liên tục.
func drag(v: Vector3) -> void:
	if _dash_t <= 0.0 and not giant() and kiep.is_empty():
		_tug = v
		_tug_t = 0.08


func _calm_down() -> void:
	if long != null:
		long.leave(false, true)
	if ho != null:
		ho.leave(true)
	cleanse()
	fury_t = 0.0
	settle()
	awe = 0
	_leap = false
	titan_t = 0.0
	charge = &""
	hold_b = &""
	lag_t = 0.0
	seen_t = 0.0
	ward = 0
	shield = 0.0
	shield_t = 0.0
	slow_t = 0.0
	pin_t = 0.0
	bound_t = 0.0
	stun_t = 0.0
	_firm = 0.0
	_tug_t = 0.0


func _die(by: Node3D) -> void:
	if elixir and arena.wire == null:
		elixir = false
		arena.ld.rebirth(self)
		return
	dead = true
	_calm_down()
	if flying:
		_land()
	_pending.clear()
	_buffer = &""
	hold_attack = false
	_dash_t = 0.0
	_lunge_t = 0.0
	collision_layer = 0
	hero.collapse()
	fallen.emit(self, by)
	await get_tree().create_timer(2.6).timeout
	if dead and is_inside_tree():
		arena.dissolve(global_position)
		hero.visible = false


func revive(at: Vector3, yaw: float) -> void:
	if flying:
		_land()
	dead = false
	_calm_down()
	hp = top
	global_position = at
	velocity = Vector3.ZERO
	_push = Vector3.ZERO
	face = yaw
	collision_layer = 2
	hero.visible = true
	hero.rise()
	for k: StringName in cd:
		cd[k] = 0.0
	rest.clear()
	reset_physics_interpolation()


## Nhận một lệnh; bấm sớm trước khi hồi xong một chút vẫn được nhớ.
func press(kind: StringName) -> void:
	if dead:
		return
	if clash:
		if kind == &"attack":
			arena.spells.clash.tap(self)
		return
	_buffer = kind
	_buffer_t = BUFFER
	_try()


func _try() -> void:
	if lag_t > 0.0 or stun_t > 0.0 or not kiep.is_empty() or (bound_t > 0.0 and _buffer in [&"jump", &"dash"]):
		return
	if mute_t > 0.0 and slots.has(_buffer):
		return
	if sit and not _buffer in [&"thien", &"scan"]:
		settle()
	var ok := false
	if long != null:
		if long.press(_buffer):
			acted.emit(_buffer)
			_buffer = &""
		return
	if ho != null:
		if ho.press(_buffer):
			acted.emit(_buffer)
			_buffer = &""
		return
	match _buffer:
		&"long": ok = _become()
		&"thien": ok = arena.tu.tap(self)
		&"scan": ok = arena.ky.sweep(self)
		&"jump": ok = _jump()
		&"dash": ok = _dash()
		&"attack", &"skill1", &"skill2", &"skill3": ok = slots.has(_buffer) and _strike(_buffer) if _buffer != &"attack" else _strike(_buffer)
	if ok:
		acted.emit(_buffer)
		_buffer = &""


## Nhấn giữ và nhả một ô chiêu. Chiêu thường bỏ qua việc này.
func hold(b: StringName) -> void:
	if charge == &"" and slots.has(b) and not clash:
		hold_b = b


func release(b: StringName) -> void:
	if hold_b == b:
		hold_b = &""


## Nhả nút Nhảy: chạm nhẹ lúc đang bay thì đáp xuống.
func release_jump() -> void:
	if flying and long == null and _hold >= 0.0 and _hold < HOLD and _fly_t > 0.35:
		_land()
	_hold = -1.0


func _take_off() -> bool:
	if _dash_t > 0.0:
		return false
	if realm == 0 or awe >= 2:
		if self == arena.me:
			arena.hint.emit("Bị uy áp đè xuống, không ngự kiếm được" if awe >= 2 else "Lên Trúc Cơ mới ngự kiếm được")
		return false
	flying = true
	_fly_t = 0.0
	velocity.y = 6.0
	floor_snap_length = 0.0
	_pending.clear()
	hero.fly(true)
	rig.far = 1.4
	arena.sound("sword", global_position, 0.75)
	arena.ground_ring(global_position, 5.0)
	return true


func _land() -> void:
	if long != null:
		return                         # đang là rồng thì uy áp không kéo xuống được
	flying = false
	floor_snap_length = 0.35
	hero.fly(false)
	rig.far = 1.0
	_fall = 0.0


func _jump() -> bool:
	_hold = 0.0
	if charge != &"":
		return false
	if titan_t > 0.0:
		return _titan_leap()
	if flying:
		return true
	if _coyote <= 0.0 and _dash_t <= 0.0:
		kc.reeds()
		return kc.hop() or _take_off()
	if _coyote <= 0.0 or _dash_t > 0.0:
		return false
	velocity.y = JUMP
	_coyote = 0.0
	hero.full("Jump_Start", 1.5)
	arena.puff(global_position, 5)
	return true


func _dash() -> bool:
	if cd[&"dash"] > 0.0:
		return false
	charge = &""                      # lướt là bỏ chiêu đang niệm
	if flying:
		cd[&"dash"] = 1.5
		_boost = 0.7
		arena.sound("dash", global_position)
		rig.shake(0.2)
		return true
	cd[&"dash"] = CD[&"dash"] * (0.55 if arts.has(&"thai_hu") else 1.0) if titan_t <= 0.0 else 2.2
	_ram.clear()
	_lunge_t = 0.0
	var d := _wish_dir()
	_dash_dir = d if d.length() > 0.1 else Vector3(sin(face), 0, cos(face))
	_dash_dir = _dash_dir.normalized()
	face = atan2(_dash_dir.x, _dash_dir.z)
	_dash_t = DASH_TIME
	_aim_t = 0.0
	_pending.clear()
	hero.stop_act()
	arena.sound("dash", global_position)
	arena.puff(global_position, 8)
	kc.dash_in()
	if titan_t > 0.0:
		_dash_t = TITAN_RAM
		hero.full("Jump_Start", 1.0)
		arena.sound("gam", global_position, 1.2)
		arena._quake(global_position, 0.9)
	return true


const TITAN_RAM := 0.36
const LEAP := 13.0                 # thân khổng lồ nhảy cao chừng 5 mét

## Giậm trời: nhảy vọt tới chỗ địch rồi giáng cả hai chân xuống.
func _titan_leap() -> bool:
	if not is_on_floor() or _leap or cd.get(&"jump", 0.0) > 0.0:
		return false
	cd[&"jump"] = 3.0
	_leap = true
	_pending.clear()
	hero.stop_act()
	hero.full("Jump_Start", 1.2)
	velocity.y = LEAP
	var fly := LEAP / GRAVITY + LEAP / GRAVITY / sqrt(1.25)
	var t := arena.pick_target(global_position + Vector3.UP, rig.forward(), 24.0, self, 0.3)
	var way := _wish_dir() * 12.0
	if t != null:
		way = t.global_position - global_position
		way.y = 0.0
		_aim_dir = way.normalized()
		_aim_t = fly
	_lunge = way.limit_length(20.0) / fly
	_lunge_t = fly + 0.3
	arena.sound("gio", global_position, 0.6)
	arena.puff(global_position, 16)
	return true


func _strike(kind: StringName) -> bool:
	if cd[kind] > 0.0 or _dash_t > 0.0 or charge != &"":
		return false
	if locked(kind):
		if self == arena.me:
			arena.hint.emit("Kết Kim Đan mới dùng được tuyệt kỹ")
			_buffer = &""
		return false
	cd[kind] = full_cd(kind)
	cd[&"attack"] = maxf(cd[&"attack"], 0.45)
	var t := arena.pick_target(global_position + Vector3.UP, rig.forward(), 26.0, self)
	if t == null and kind == &"skill3" and arena.spells.aid:
		t = arena.pick_target(global_position + Vector3.UP, rig.forward(), 32.0, self, 0.45)      # tuyệt kỹ bắt mục tiêu rộng và xa hơn
	_aim_dir = rig.forward()
	if t != null:
		_aim_dir = (t.aim() - global_position - Vector3(0, 1.2, 0)).normalized()
	else:
		var eye := rig.cam.global_position if rig.cam.is_inside_tree() else aim()
		_aim_dir = (eye + rig.forward() * 40.0 - global_position - Vector3(0, 1.2, 0)).normalized()
	_aim_t = 0.55
	match kind:
		&"attack":
			if titan_t > 0.0:
				_smash(t)
			elif flying:
				# kiếm đang ở dưới chân nên dùng chưởng
				hero.act("Spell_Simple_Shoot", 1.75)
				_pending.append([0.10, kind, t])
			else:
				_slash(t)
		_:
			var id: StringName = slots[kind]
			if kind == &"skill3":
				hero.act("Spell_Simple_Shoot", 0.42)
				_aim_t = 1.2
			elif id == &"kim" and not flying:
				hero.act("Sword_Regular_A", 1.2)
			else:
				hero.act("Spell_Simple_Shoot", 1.15)
			_pending.append([{&"kim": 0.05, &"tho": 0.06, &"cu_chuong": 0.02, &"thien_kiem": 0.02, &"van_tinh": 0.02}.get(id, 0.18), &"spell", t, id])
	return true


## Thân khổng lồ: hai cú nện rồi một cú giậm chân.
## Địch ở xa thì bước một bước dài tới, nên không còn đánh hụt vì với không tới.
func _smash(t: Node3D) -> void:
	_blow = (_blow + 1) % 3
	var foot := _blow == 0
	hero.stop_act()
	hero.full("Giam" if foot else "Nen", 1.75)
	cd[&"attack"] = 0.74
	_aim_t = 0.6
	var hit := 0.28 if foot else 0.32
	if t != null:
		var to := t.global_position - global_position
		to.y = 0.0
		var gap := to.length() - (3.0 if foot else 7.5)
		if gap > 0.5:
			_lunge = to.normalized() * minf(gap, 11.0) / hit
			_lunge_t = hit
	arena.sound("gio", global_position + Vector3(0, 5, 0), 0.9)
	_pending.append([hit, &"titan", t, foot])


## Chuỗi ba nhát. Địch gần thì lao tới chém, địch xa thì phóng kiếm khí.
func _slash(t: Node3D) -> void:
	_combo = (_combo + 1) % 3 if _combo_t > 0.0 else 0
	var hit := hero.slash(_combo, wish.length() > 0.1)
	cd[&"attack"] = [0.38, 0.42, 0.66][_combo]
	_combo_t = cd[&"attack"] + 0.55
	_aim_t = cd[&"attack"] + 0.12
	arena.sound("sword", global_position + Vector3.UP, [1.25, 1.4, 0.95][_combo])
	var near := false
	if t != null:
		var to := t.global_position - global_position
		to.y = 0.0
		near = to.length() < 6.5
		if near and to.length() > 1.7:
			_lunge_t = maxf(hit * 0.85, 0.12)
			_lunge = to.normalized() * (to.length() - 1.6) / _lunge_t
	_pending.append([hit, &"slash", t, _combo, near])


func _wish_dir() -> Vector3:
	return Basis(Vector3.UP, rig.yaw) * Vector3(wish.x, 0, wish.y)


func _physics_process(dt: float) -> void:
	if dead:
		velocity = Vector3(0, velocity.y - GRAVITY * dt, 0)
		move_and_slide()
		return
	if clash:
		return
	if lag_t > 0.0:
		lag_t = maxf(lag_t - dt, 0.0)
		_push = _push.limit_length(12.0)
		return
	_calm += dt
	if arts.has(&"truong_xuan") and hp < top:
		hp = minf(hp + top * 0.012 * dt, top)
	if _calm > 5.0 and hp < top:
		hp = minf(hp + (7.0 if rot_t > 0.0 else 14.0) * dt, top)
	for k: StringName in cd:
		cd[k] = maxf(cd[k] - (dt * 0.5 if storm else dt), 0.0)
	for k: StringName in rest:
		rest[k] = maxf(rest[k] - dt, 0.0)
	_aim_t = maxf(_aim_t - dt, 0.0)
	slow_t = maxf(slow_t - dt, 0.0)
	pin_t = maxf(pin_t - dt, 0.0)
	swift_t = maxf(swift_t - dt, 0.0)
	fury_t = maxf(fury_t - dt, 0.0)
	mute_t = maxf(mute_t - dt, 0.0)
	titan_t = maxf(titan_t - dt, 0.0)
	blind_t = maxf(blind_t - dt, 0.0)
	seen_t = maxf(seen_t - dt, 0.0)
	rot_t = maxf(rot_t - dt, 0.0)
	ward_t = maxf(ward_t - dt, 0.0)
	if ward_t <= 0.0:
		ward = 0
	bound_t = maxf(bound_t - dt, 0.0)
	stun_t = maxf(stun_t - dt, 0.0)
	if _kneel and stun_t <= 0.0:
		_kneel = false
		hero.stop_full()
	_firm = maxf(_firm - dt, 0.0)
	_tug_t = maxf(_tug_t - dt, 0.0)
	shield_t = maxf(shield_t - dt, 0.0)
	if shield_t <= 0.0:
		shield = 0.0
	_combo_t = maxf(_combo_t - dt, 0.0)
	_boost = maxf(_boost - dt, 0.0)
	if _hold >= 0.0:
		_hold += dt
	if hold_attack and _buffer == &"" and cd[&"attack"] <= 0.0:
		press(&"attack")
	if _buffer != &"":
		_buffer_t -= dt
		_try()
		if _buffer_t <= 0.0:
			_buffer = &""
	var on := is_on_floor()
	_coyote = 0.12 if on else _coyote - dt
	if sit and (wish.length() > 0.2 or not on):
		settle()
	hero.lift = lerpf(hero.lift, 0.42 + 0.05 * sin(Time.get_ticks_msec() * 0.002) if sit else 0.0, 1.0 - exp(-5.0 * dt))
	var held := bound_t > 0.0 or stun_t > 0.0 or sit or not kiep.is_empty()
	var d := Vector3.ZERO if held else _wish_dir()
	if held:
		_lunge_t = 0.0
	if _leap and on and velocity.y <= 0.0 and cd.get(&"jump", 0.0) < 2.7:
		_leap = false
		_lunge_t = 0.0
		if titan_t > 0.0:
			hero.full("Giam", 2.4)
			arena.tell(self, "giam_troi", [global_position])
			_leap_down(global_position)
	if not kiep.is_empty():
		_push = Vector3.ZERO
		velocity = (((kiep["base"] as Vector3) + Vector3(0, AIR, 0) - global_position) * 5.0).limit_length(5.0)
		_fall = 0.0
	elif long != null:
		long.steer(dt)
	elif ho != null:
		ho.steer(dt)
	elif flying:
		_soar(dt)
	elif _lunge_t > 0.0:
		_lunge_t -= dt
		velocity.x = _lunge.x
		velocity.z = _lunge.z
		velocity.y -= GRAVITY * dt
		if _lunge_t <= 0.0:
			velocity.x *= 0.1
			velocity.z *= 0.1
	elif _dash_t > 0.0:
		_dash_t -= dt
		if _dash_t <= 0.0:
			kc.dash_out()
		var quick := DASH_SPEED * (0.6 if pin_t > 0.0 else (2.2 if titan_t > 0.0 else 1.0))
		if titan_t > 0.0:
			arena.spells.than.ram(self, _ram)
		velocity.x = _dash_dir.x * quick
		velocity.z = _dash_dir.z * quick
		velocity.y = maxf(velocity.y - GRAVITY * dt * 0.3, -2.0)
		arena.trail(global_position)
	elif not held and kc.move(d, on, dt):
		pass
	else:
		var fast := SPRINT if sprint and _aim_t <= 0.0 and pin_t <= 0.0 else RUN
		if titan_t > 0.0:
			fast *= 1.9
		if pin_t > 0.0:
			fast *= 0.5
		elif slow_t > 0.0:
			fast *= 0.65
		if swift_t > 0.0:
			fast *= 1.25
		fast *= 1.0 - 0.10 * awe
		var want := d * fast
		var flat := Vector3(velocity.x, 0, velocity.z)
		var rate := (34.0 if d.length() > 0.05 else 26.0) * (2.2 if titan_t > 0.0 else 1.0) if on else 9.0
		if on and titan_t <= 0.0 and arena.spells.tinh.slick(global_position):
			rate = 6.5 if flat.length() < fast * 1.25 else 20.0       # mặt thủy tinh trơn: khó lấy đà, khó đổi hướng, khó dừng
		flat = flat.move_toward(want, rate * dt)
		velocity.x = flat.x
		velocity.z = flat.z
		if not on:
			velocity.y -= GRAVITY * dt * (1.25 if velocity.y < 0.0 else 1.0)
			if kc.glide:                   # đề khí: áo bay, rơi thong thả
				velocity.y = maxf(velocity.y, -7.5)
	var yaw: float = face
	if not kiep.is_empty():
		yaw = kiep["yaw"]
	elif _aim_t > 0.0:
		yaw = atan2(_aim_dir.x, _aim_dir.z)
	elif d.length() > 0.05:
		yaw = atan2(d.x, d.z)
	if beast():
		yaw = face
	face = lerp_angle(face, yaw, 1.0 - exp(-(20.0 if _aim_t > 0.0 else 12.0) * dt))
	hero.rotation.y = face
	_fall = minf(velocity.y, _fall) if not on else _fall
	var extra := _push + (_tug if _tug_t > 0.0 else Vector3.ZERO)
	velocity += extra
	move_and_slide()
	velocity -= extra
	_unstick(dt)
	_push = _push.move_toward(Vector3.ZERO, 22.0 * dt)
	if flying and long == null and is_on_floor() and _fly_t > 0.5:
		_land()
		_was_floor = true
		arena.puff(global_position, 8)
	if is_on_floor() and not _was_floor:
		if _fall < -5.0:
			hero.full("Jump_Land", 1.7)
			arena.puff(global_position, 10)
			rig.shake(clampf(-_fall * 0.02, 0.0, 0.4))
		_fall = 0.0
	_was_floor = is_on_floor()
	if long == null:
		arena.keep_inside(self)
	for p: Array in _pending.duplicate():
		p[0] -= dt
		if p[0] <= 0.0:
			_pending.erase(p)
			_release(p)


var _hang_t := 0.0
var _jam_t := 0.0
var _jam_at := Vector3.INF


## Lọt vào khe đá thì tự thoát: đang rơi mà không xuống được, hoặc (với bot) muốn đi mà không nhích nổi.
func _unstick(dt: float) -> void:
	_hang_t = _hang_t + dt if not flying and long == null and velocity.y < -9.0 and get_real_velocity().y > -1.0 else 0.0
	var flat := global_position * Vector3(1, 0, 1)
	if flat.distance_to(_jam_at) > 0.7 or not _roams():
		_jam_at = flat
		_jam_t = 0.0
	_jam_t += dt
	if _hang_t < 0.5 and _jam_t < 3.0:
		return
	_hang_t = 0.0
	_jam_t = 0.0
	var body := CapsuleShape3D.new()
	body.radius = 0.45
	body.height = 1.7
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = body
	ask.collision_mask = 1 | 4
	ask.exclude = [get_rid()]
	var way := _wish_dir()
	var first := atan2(way.x, way.z)
	for far: float in [2.5, 4.0, 6.0, 9.0]:
		for i in 8:
			var a := first + ceilf(i / 2.0) * (PI / 4.0) * (1.0 if i % 2 == 0 else -1.0)
			var p := arena.spells.ground(global_position + Vector3(sin(a), 0, cos(a)) * far)
			if not arena.solid(p) or arena.su.room(p) < 1.0:
				continue
			ask.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 1.15, 0))
			if not get_world_3d().direct_space_state.intersect_shape(ask, 1).is_empty():
				continue
			global_position = p + Vector3(0, 0.2, 0)
			velocity = Vector3.ZERO
			reset_physics_interpolation()
			return


## Bot đang thật sự muốn đi đâu đó; người chơi đứng tì vào tường thì không tính là kẹt.
func _roams() -> bool:
	return false


func _leap_down(at: Vector3) -> void:
	arena.spells.than._impact(self, at, 8.5, 32.0, 1.8)
	arena.spells._wave(self, &"phap_thien", at, 14.0, 20.0)


## Ngự kiếm: đẩy cần theo hướng nhìn, ngước camera lên thì bay lên, giữ Nhảy để lên thẳng.
func _soar(dt: float) -> void:
	_fly_t += dt
	var tilt := rig.pitch + 0.16
	tilt = signf(tilt) * maxf(absf(tilt) - 0.12, 0.0) * 1.3
	var flat := _wish_dir()
	var want := flat + Vector3.UP * (sin(tilt) * -wish.y)
	if _hold > HOLD:
		want.y += 0.75
	if _fly_t < 0.45:
		want.y += 0.5
	want = want.limit_length(1.0) * (FLY_BOOST if _boost > 0.0 else FLY) * (0.5 if pin_t > 0.0 else (0.65 if slow_t > 0.0 else 1.0))
	if _boost > 0.0 and want.length() < 1.0:
		want = Vector3(sin(face), 0, cos(face)) * FLY_BOOST
	var room := arena.roof(global_position.x, global_position.z) - global_position.y
	want.y = minf(want.y, room * 2.0)
	if bound_t > 0.0:
		want = Vector3.ZERO
	velocity = velocity.move_toward(want, (70.0 if _boost > 0.0 else 36.0) * dt)
	if velocity.length() > 9.0:
		arena.streak(global_position, velocity)


func _release(p: Array) -> void:
	var h := hero.hand()
	var t: Node3D = p[2] if is_instance_valid(p[2]) else null
	if t != null and not t.alive():
		t = null
	var dir: Vector3 = _aim_dir
	if t != null:
		dir = (t.aim() - h).normalized()
	if p[1] == &"spell":
		arena.spells.hop.play(p[3], self, dir, t)
		return
	var step := int(p[3]) if p.size() > 3 else 0
	var close: bool = p[4] if p.size() > 4 else false
	arena.tell(self, "don", [global_position, face, p[1], h, dir, step, close, arena.whom(t)])
	_deal(p[1], h, dir, step, close, t, MELEE)


## Đòn đánh thường bay ra: chém, chưởng, hoặc cú nện của thân khổng lồ.
func _deal(kind: StringName, h: Vector3, dir: Vector3, step: int, close: bool, t: Node3D, reach: float) -> void:
	match kind:
		&"slash":
			var flat := Vector3(sin(face), 0, cos(face))
			var n := arena.melee(global_position + Vector3.UP, flat, reach, [12.0, 12.0, 24.0][step], step, self)
			if n > 0:
				hero.hitstop(0.10 if step == 2 else 0.055)
			if not close or step == 2:
				arena.shoot(self, &"wave", global_position + Vector3(0, 1.15, 0) + flat * 1.2, dir if not close else flat, t if n == 0 else null, [0.35, -0.35, 1.45][step])
		&"attack": arena.shoot(self, &"palm", h + dir * 0.4, dir, t)
		&"titan": arena.spells.than.smash(self, Vector3(sin(face), 0, cos(face)), step > 0, t)


func _process(dt: float) -> void:
	kc.tidy()
	if lag_t > 0.0 and not dead:
		hero.hitstop(0.1)
		return
	if clash:
		hero.pace(0.0, true, dt)
		hero.drive(Vector3.ZERO, true, dt)
		return
	if titan_t > 0.0 or big > 1.0:
		_grow(dt)
	if self == arena.me:
		_gaze_out(dt)
	if self != arena.me:
		var to := global_position - rig_eye()
		hero.pace(to.length() if arena.fine < 2 and big <= 1.0 else 0.0, to.dot(rig_look()) > -2.0, dt)
	if kc.wall != Vector3.ZERO:            # chạy dựng trên vách: chân vẫn guồng như chạy đất bằng
		hero.drive(-kc.wall * SPRINT, true, dt)
		return
	hero.drive((pace() if _dash_t <= 0.0 else velocity) / lerpf(1.0, big, 0.40), grounded() or _coyote > 0.0 or flying or kc.wet, dt)


## Đứng yên một lúc nơi vắng địch thì cất kiếm, chắp tay sau lưng ngắm cảnh. Động vào là thôi ngay.
const GAZE := 5.0
var still := 0.0
var dawn := 0.0                    # vừa mở game: đứng sẵn trong dáng ngắm cảnh, chờ chân chạm đất
func _gaze_out(dt: float) -> void:
	var free := wish == Vector2.ZERO and is_on_floor() and velocity.length() < 0.4 and not flying and not dead and not sit and not hold_attack
	free = free and kiep.is_empty() and charge == &"" and hold_b == &"" and _buffer == &"" and _pending.is_empty() and _aim_t <= 0.0 and titan_t <= 0.0 and big <= 1.0 and long == null and ho == null and _calm > 0.3 and stun_t <= 0.0 and bound_t <= 0.0
	if free and still > GAZE - 1.0:
		for t: Node3D in arena.targets:
			if t is Player and t != self and not (t as Player).dead and t.global_position.distance_to(global_position) < 26.0:
				free = false
	dawn = maxf(dawn - dt, 0.0) if wish == Vector2.ZERO and _buffer == &"" and not hold_attack else 0.0
	still = still + dt if free or dawn > 0.0 else 0.0
	hero.view = 1.0 if still > GAZE else 0.0
	rig.view = hero.view


func rig_eye() -> Vector3:
	return arena.rig.cam.global_position


func rig_look() -> Vector3:
	return -arena.rig.cam.global_basis.z


## Thân lớn dần, camera lùi theo, mỗi bước chân rung đất.
func _grow(dt: float) -> void:
	var goal := TITAN if titan_t > 0.0 else 1.0
	big = move_toward(big, goal, dt * (10.9 if goal > 1.0 else 17.0))
	var k := (big - 1.0) / (TITAN - 1.0)
	hero.scale = Vector3.ONE * lerpf(1.0, TITAN, smoothstep(0.0, 1.0, k))
	rig.tall = smoothstep(0.0, 1.0, k)
	var v := pace()
	if k > 0.9 and grounded() and Vector2(v.x, v.z).length() > 2.0:
		_stride += Vector2(v.x, v.z).length() * dt
		if _stride > 6.4:
			_stride = 0.0
			arena.spells.than.stomp(self, global_position)
			arena.puff(global_position + Vector3(randf_range(-1, 1), 0.1, randf_range(-1, 1)), 12)
			arena.sound("boom", global_position, 1.5)
			arena._quake(global_position, 0.35)
