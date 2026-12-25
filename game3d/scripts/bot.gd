class_name Bot
extends Player
## Tu sĩ do máy điều khiển. Dùng đúng thân và chiêu của người chơi, chỉ khác chỗ ai bấm nút.

## Mắt của bot: cùng cách xoay như camera nhưng không vẽ gì.
class Eyes extends CameraRig:
	func shake(_v: float) -> void:
		pass

var skill := 0.5                   # 0 non tay, 1 lão luyện
var near := 0.5                    # 0 thích áp sát, 1 thích đánh xa
var foe: Node3D
var dodges := 0
var _tick := 0.0
var _refoe := 0.0
var _side := 1.0
var _side_t := 0.0
var _rest_t := 1.0
var _burst_n := 0
var _flee := 0.0
var _fly_left := 0.0
var _fly_wait := 4.0
var _seen := {}                    # đòn đã phản ứng
var _dodge_t := -1.0
var _dodge_dir := 1.0
var _clear := true
var _turn := 0.0
var solo_ := false                 # bài kiểm tra muốn bot đánh ngay như trận ngắn
var _idle := false                 # địch còn xa, đang lo việc của mình
var quest := false                 # có ý sang Kiếm Trủng lấy Phi Kiếm
var thirst := false                # có ý sang Huyết Trì lấy Huyết Phách Châu
var hunter := false                # có ý lên Tiên Sơn săn hổ, mở Bí Tàng
var alchemy := false               # có ý sang Cổ Dược Viên luyện đan
var delver := false                # biết lối vào Thủy Liêm Động, nghe chuông thì tìm tới Tiểu Thế Giới
var den := false                   # đang ở trong Thủy Liêm Động
var _want := Vector3.INF           # linh châu, linh mạch, dị bảo hay Phi Kiếm đang đi tới
var _pick := 0.0
var _far_isle := false             # đang phải bay qua lại giữa bí cảnh và Tiên Sơn
var _aim_y := 0.0
var _jam := 0                     # mấy nhịp liền không nhích được
var _free_at := Vector3.INF        # chỗ thoáng gần nhất vừa đi qua
var _mark := Vector3.INF           # chỗ đứng lần xem trước, để biết mình có đang vướng không
var _mark_n := 0
var _detour := 0.0
var _detour_t := 0.0
var _plan := 0                     # đang rảnh thì làm gì: 0 nhặt linh châu, 1 tới linh mạch, 2 săn báo, 3 dạo chơi
var _plan_t := 0.0
var _stroll := Vector3.INF


var twin := false                  # Tâm Ma trong Tiểu Thế Giới: chỉ biết đánh, không đi đâu


func _init() -> void:
	rig = Eyes.new()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(rig):
		rig.cam.free()
		rig.free()


func _physics_process(dt: float) -> void:
	if lag_t > 0.0 or clash:
		wish = Vector2.ZERO
	elif not dead and (arena.live or twin):
		_think(dt)
	else:
		wish = Vector2.ZERO
	super(dt)


func _roams() -> bool:
	return wish.length() > 0.4 and not sit and stun_t <= 0.0 and bound_t <= 0.0 and pin_t <= 0.0 and kiep.is_empty() and charge == &""


## Cách bao xa thì mới tìm tới đánh. Đầu trận ai nấy lo tu luyện, càng về cuối càng hiếu chiến.
func eager() -> float:
	var su := arena.su
	if not su.on or solo_ or su.phase > 2:
		return INF
	var want: float = [11.0, 13.0, 15.0, 22.0][su.phase + 1]
	if su.phase < 0:                       # mới vào bí cảnh ai cũng còn dò đường, rồi mới dần để ý nhau
		want = lerpf(4.5, want, clampf((su.t - 60.0) / 240.0, 0.0, 1.0))
	return want if hp > top * 0.55 else want * 0.45      # đang bị thương thì tránh đánh nhau


## Chưa có ai đáng đánh thì đi làm việc của mình.
func _errand() -> Vector3:
	_plan_t -= 0.3
	if _plan_t <= 0.0 or _stroll.distance_to(global_position) < 4.0:
		_plan_t = randf_range(18.0, 34.0)
		_plan = [0, 0, 1, 1, 2, 2, 3].pick_random() if realm < 3 else 3
		for i in 12:
			var a := randf() * TAU
			var p := arena.spells.ground(Vector3(sin(a), 0, cos(a)) * randf_range(16.0, 64.0))
			if arena.su.room(p) > 12.0 and arena.solid(p):
				_stroll = p
				break
	var to := Vector3.INF
	match _plan:
		0: to = arena.tu.seek(self, 70.0)
		1:
			var best := 170.0
			for i in arena.tu.wells.size():
				var w := arena.tu.wells[i]
				if (i == 3 and realm == 0) or arena.su.room(w) < 10.0:
					continue               # chưa ngự kiếm thì không lên được Tiên Sơn
				var d := w.distance_to(global_position) + (25.0 if arena.tu.taken(w, self) else 0.0)
				if d < best:
					best = d
					to = w
		2: to = arena.bay.nearest(self, 130.0)
	return to if to != Vector3.INF else _stroll


func _choose() -> void:
	if den:
		foe = arena.dong.prey(self)
		return
	var best := INF
	var pick: Node3D = null
	for t in arena.targets:
		if arena.mine(t, self) or not t.alive() or (t is Player and (t as Player).clash):
			continue
		var s := t.global_position.distance_to(global_position) + randf() * 7.0
		# ở xa quá thì chưa để ý, cho người chơi thời gian quan sát
		if t == arena.me:
			s += 6.0
		if blind_t > 0.0 and t.global_position.distance_to(global_position) > 6.0:
			continue
		# không để cả đám cùng xúm vào một người
		for o in arena.targets:
			if o is Bot and o != self and o.alive() and (o as Bot).foe == t:
				s += 16.0
		if t == foe:
			s -= 5.0
		if not t is Player:                # trụ trận: chỉ đánh khi đã tới gần và không vướng ai
			s += 4.0
			if t.global_position.distance_to(global_position) > 13.0:
				continue
		if t is Player and not (t as Player).kiep.is_empty() and skill > 0.35:
			s -= 16.0                      # có người đang độ kiếp: tới phá
		if arena.tg.inside(t) or arena.dong.guest == t or arena.dong.mate == t:             # đã bước sang tiểu thế giới, không cảm nhận được nữa
			continue
		if s < best:
			best = s
			pick = t
	foe = pick


func _think(dt: float) -> void:
	_refoe -= dt
	if _refoe <= 0.0 or foe == null or not is_instance_valid(foe) or not foe.alive():
		_refoe = randf_range(1.5, 3.0)
		_choose()
	if not kiep.is_empty():
		wish = Vector2.ZERO
		return
	if foe == null:                        # đối thủ cuối cùng đang ở trong hang hay tiểu thế giới: đi làm việc của mình
		if not arena.su.on or solo_ or sit or long != null or ho != null:
			wish = Vector2.ZERO
			return
		_tick -= dt
		if _tick <= 0.0:
			_tick = 0.3
			_want = arena.dong.task(self) if den else _errand()
			_steer(rig.forward() * 30.0)
		return
	var to: Vector3 = foe.aim() - aim()
	var far := to.length()
	_idle = not twin and not den and foe is Player and (far > eager() or _flee > 0.0) and _calm > 3.0
	rig.yaw = lerp_angle(rig.yaw, atan2(-to.x, -to.z), 1.0 - exp(-lerpf(5.0, 12.0, skill) * dt))
	rig.pitch = lerpf(rig.pitch, asin(clampf(to.y / maxf(far, 0.1), -1.0, 1.0)), 1.0 - exp(-8.0 * dt))
	_side_t -= dt
	if _side_t <= 0.0:
		_side_t = randf_range(0.7, 2.0)
		_side = -_side if randf() < 0.7 else _side
	_flee -= dt
	_pick -= dt
	if den and _pick <= 0.0:
		_pick = 0.3
		_want = arena.dong.task(self)
	elif _pick <= 0.0 and not twin:
		_pick = 0.3
		if _cultivate(far):
			return
		var job := arena.su.lure(self, far)
		if job != Vector3.INF:
			_want = job
		elif _idle and _want == Vector3.INF:
			_want = _errand()
	if sit:
		wish = Vector2.ZERO
		return
	if long != null:
		_as_dragon(dt, to, far)
		return
	if ho != null:
		_as_tiger(dt, to, far)
		return
	_watch(dt)
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.15
		_clear = _open(aim(), foe.aim())
		_steer(to)
		if not den:
			_soar_choice(to)
	if not _idle:
		_fight(far, dt)
	if not _idle and not den and realm == 3 and cd[&"long"] <= 0.0 and far < 40.0 and (hp < top * 0.7 or randf() < 0.1 * dt) and is_on_floor():
		form = &"long" if randf() < 0.5 else &"ho"
		press(&"long")


## Đang là hổ: lao tới, vồ khi vừa tầm, cào khi sát, gầm khi địch bay hoặc đang niệm.
func _as_tiger(dt: float, to: Vector3, far: float) -> void:
	wish = Vector2(_side * (0.25 if far > 9.0 else 0.6), -1.0 if far > 3.5 else -0.3)
	_rest_t -= dt
	if far < HoaHo.REACH and _rest_t < 0.55:
		press(&"attack")
	if _rest_t <= 0.0:
		_rest_t = _pause() * 1.2
		if far < 18.0 and (randf() < 0.3 or (foe is Player and ((foe as Player).flying or (foe as Player).charge != &""))):
			press(&"skill3")
		elif far > 7.0 and far < 22.0:
			press(&"dash")


## Đang là rồng: lượn vòng quanh địch, phun khi mặt hướng về nó, thỉnh thoảng bổ nhào hoặc gọi sét.
func _as_dragon(dt: float, to: Vector3, far: float) -> void:
	var high := global_position.y - arena.height(global_position.x, global_position.z)
	wish = Vector2(_side * 0.9, -0.35) if far < 20.0 else Vector2(_side * 0.25, -1.0)
	if high < 11.0:
		_hold = 1.0
		rig.pitch = 0.3
	else:
		_hold = -1.0
		if high < 18.0:
			rig.pitch = maxf(rig.pitch, -0.16)
	_rest_t -= dt
	if far < 34.0 and long.way.dot(to.normalized()) > 0.35 and _rest_t < 0.9:
		press(&"attack")
	if _rest_t <= 0.0:
		_rest_t = _pause() * 1.5
		if far < 40.0 and randf() < 0.55:
			press(&"skill3" if cd[&"skill3"] <= 0.0 else &"dash")


## Tu luyện: nhặt linh châu khi địch còn xa, đủ tu vi thì tìm chỗ vắng độ kiếp. Trả về true nếu vừa ngồi xuống hay bắt đầu độ kiếp.
func _cultivate(far: float) -> bool:
	_want = Vector3.INF
	if realm < 0 or realm > 2:
		return false
	var tl := arena.tu
	if sit:
		if far < 11.0:
			settle()
		return false
	if tl.full(self):
		if far > 11.0 and hp > top * 0.45 and is_on_floor() and not flying:
			press(&"thien")
			return not kiep.is_empty()
		if _flee < -6.0 and randf() < 0.12 + 0.25 * skill:
			_flee = randf_range(2.0, 3.4)      # rút ra xa để độ kiếp
		return false
	if far > 14.0 and tl.at_well(self) and is_on_floor() and not flying:
		press(&"thien")
		return sit
	if far > (9.0 if realm == 0 else 13.0) and _flee <= 0.0:
		_want = tl.seek(self, 24.0)
		if _want == Vector3.INF and far > 18.0:
			for w in tl.wells:
				if w.distance_to(global_position) < 26.0:
					_want = w
	return false


## Đi đâu: áp sát, vờn quanh hoặc rút lui, tránh vật cản trước mặt.
func _steer(to: Vector3) -> void:
	var far := Vector2(to.x, to.z).length()
	var like := lerpf(2.4, 11.0, near)
	var frail := 0.45 if arena.su.on and not solo_ and arena.su.phase < 3 else 0.3      # đầu trận còn dài, thua thế thì rút sớm và rút xa
	if hp < top * frail and _flee < (-9.0 if frail < 0.4 else -3.0) and randf() < (0.25 if frail < 0.4 else 0.6):
		_flee = randf_range(1.8, 3.2) if frail < 0.4 else randf_range(5.0, 8.0)
	var w: Vector2
	if _flee > 0.0:
		w = Vector2(_side * 0.5, 1.0)
	elif not _clear or far > like + 2.0:
		w = Vector2(_side * 0.25, -1.0)
	elif far < like - 1.5:
		w = Vector2(_side, 0.7)
	else:
		w = Vector2(_side, 0.0)
	sprint = far > like + 5.0 or _flee > 0.0
	w = w.normalized()
	var way := Basis(Vector3.UP, rig.yaw) * Vector3(w.x, 0, w.y)
	if foe == null and _want == Vector3.INF:      # không địch, cũng chưa biết đi đâu: đứng chờ
		wish = Vector2.ZERO
		return
	var goal := _want if _want != Vector3.INF else foe.global_position
	if _want != Vector3.INF:
		way = (_want - global_position) * Vector3(1, 0, 1)
		way = way.normalized() if way.length() > 1.2 else Vector3.ZERO
		sprint = true
	if arena.su.room(global_position) < 5.0:         # Kiếp Khí tới sát: chạy vào trong trước đã
		goal = arena.su.safe()
		way = ((goal - global_position) * Vector3(1, 0, 1)).normalized()
		sprint = true
	_far_isle = arena.wire == null and (goal.z < -88.0) != (global_position.z < -88.0 and arena.solid(global_position)) and absf(goal.x) < 76.0
	_aim_y = arena.height(goal.x, goal.z) if goal.z < -88.0 else 6.0
	if _far_isle and flying:
		way = ((goal - global_position) * Vector3(1, 0, 1)).normalized()
		sprint = true
	if not flying:
		var via := arena.way(global_position, goal)
		if via != Vector3.INF:             # khác bờ thì phải qua cầu
			way = ((via - global_position) * Vector3(1, 0, 1)).normalized()
			sprint = true
	if way == Vector3.ZERO:
		wish = Vector2.ZERO
		return
	var run := arena.spells.way_out(self)
	if run != Vector3.ZERO:
		way = run
		sprint = true
	elif not flying and arena.spells.hot(global_position + way * 2.2, self):
		way = way.rotated(Vector3.UP, 1.7 * _side)       # phía trước còn cháy: đi vòng
	var from := global_position + Vector3(0, 0.7, 0)
	if not _open(from, from + way * 2.4):
		if _turn == 0.0:
			_turn = 1.1 if _open(from, from + way.rotated(Vector3.UP, 1.1) * 2.4) else -1.1
		way = way.rotated(Vector3.UP, _turn)
		if get_real_velocity().length() < 0.8 and is_on_floor():
			press(&"jump")
			release_jump()
	else:
		_turn = 0.0
	# đá thấp hơn tầm dò thì không thấy: muốn đi mà không nhích được là đang vướng, nhảy lên và đi vòng
	_mark_n += 1
	if _mark_n >= 5:
		_mark_n = 0
		if _mark.distance_to(global_position) < 0.6 and wish.length() > 0.5 and bound_t <= 0.0 and stun_t <= 0.0 and not flying:
			_detour = (1.3 if randf() < 0.5 else -1.3) * randf_range(0.8, 1.3)
			_detour_t = randf_range(0.7, 1.3)
			if is_on_floor():
				press(&"jump")
				release_jump()
			_jam += 1
			if _jam >= 4 and _free_at.distance_to(global_position) < 12.0:        # vướng hơn ba giây: lọt vào kẽ đá rồi, về chỗ thoáng gần nhất
				_jam = 0
				arena.puff(global_position, 8)
				global_position = _free_at + Vector3(0, 0.3, 0)
				velocity = Vector3.ZERO
				reset_physics_interpolation()
		elif _mark.distance_to(global_position) > 2.0:
			_jam = 0
			if _mark.distance_to(global_position) > 14.0:    # vừa bị đưa đi chỗ khác, chỗ cũ không còn dùng được
				_free_at = Vector3.INF
			elif is_on_floor():
				_free_at = _mark
		_mark = global_position
	_detour_t -= 0.15
	if _detour_t > 0.0:
		way = way.rotated(Vector3.UP, _detour)
	var l := way.rotated(Vector3.UP, -rig.yaw)
	wish = Vector2(l.x, l.z)


func _open(a: Vector3, b: Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty()


## Khi nào lên kiếm: đuổi địch đang bay, hoặc thoát thân.
func _soar_choice(to: Vector3) -> void:
	_fly_wait -= 0.15
	if _far_isle:                          # Tiên Sơn chỉ có bậc đá cheo leo: ngự kiếm bay thẳng cho chắc
		if flying:
			_fly_left = 0.6
			_hold = 1.0 if global_position.y < _aim_y + 4.0 else 0.0 if global_position.y < _aim_y + 9.0 else -1.0
		elif is_on_floor():
			press(&"jump")
		elif velocity.y < 3.0:
			press(&"jump")
		return
	if flying:
		_fly_left -= 0.15
		if _want != Vector3.INF and Vector2(_want.x - global_position.x, _want.z - global_position.z).length() < 2.5:
			_fly_left = 0.0                # đã ở ngay trên chỗ cần tới: đáp xuống lấy
		_hold = 1.0 if to.y > 1.5 or global_position.y - arena.height(global_position.x, global_position.z) < 2.5 else -1.0
		if _fly_left <= 0.0 and not arena.solid(global_position):
			_hold = 1.0                    # dưới chân là vực mây: bay tiếp, đừng đáp
		elif _fly_left <= 0.0:
			_hold = -1.0
			_fly_wait = randf_range(7.0, 14.0)
			_land()
	elif _fly_wait <= 0.0:
		var chase: bool = to.y > 3.5
		if chase or (_flee > 0.0 and randf() < 0.2) or randf() < 0.01:
			if is_on_floor():
				press(&"jump")
			elif velocity.y < 3.0:
				press(&"jump")
				_fly_left = randf_range(4.0, 8.0)


## Thấy đòn bay tới thì né, nhanh hay chậm tùy tay nghề.
func _watch(dt: float) -> void:
	if _dodge_t >= 0.0:
		_dodge_t -= dt
		if _dodge_t < 0.0 and cd[&"dash"] <= 0.0:
			wish = Vector2(_dodge_dir, 0.15)
			press(&"dash")
			dodges += 1
		return
	for s in arena.threats(self):
		if _seen.has(s):
			continue
		_seen[s] = true
		if randf() < lerpf(0.15, 0.6, skill):
			_dodge_t = lerpf(0.28, 0.10, skill) * randf_range(0.7, 1.3)
			_dodge_dir = 1.0 if randf() < 0.5 else -1.0
			break
	if _seen.size() > 60:
		_seen.clear()


## Đánh từng loạt rồi nghỉ, để người chơi có nhịp phản công.
func _fight(far: float, dt: float) -> void:
	_rest_t -= dt
	if _rest_t > 0.0 or _flee > 0.0 or not _clear or far > 22.0 or cd[&"attack"] > 0.0:
		return
	for b: StringName in slots:
		var fit: Array = Spells.LIST[slots[b]]["bot"]
		if cd[b] <= 0.0 and not locked(b) and far >= fit[0] and far <= fit[1] and randf() < 0.38:
			niem = [1.0, 3.0, 3.0, 5.0].pick_random()
			press(b)
			_rest_t = _pause()
			return
	if far > 0.0:
		if _burst_n <= 0:
			_burst_n = randi_range(1, 3) if far < 7.0 else randi_range(1, 2)
		press(&"attack")
		_burst_n -= 1
		if _burst_n <= 0:
			_rest_t = _pause()


func _pause() -> float:
	return randf_range(0.7, 1.3) * lerpf(2.1, 0.9, skill)
