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


func _init() -> void:
	rig = Eyes.new()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(rig):
		rig.cam.free()
		rig.free()


func _physics_process(dt: float) -> void:
	if lag_t > 0.0 or clash:
		wish = Vector2.ZERO
	elif not dead and arena.live:
		_think(dt)
	else:
		wish = Vector2.ZERO
	super(dt)


func _choose() -> void:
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
		if s < best:
			best = s
			pick = t
	foe = pick


func _think(dt: float) -> void:
	_refoe -= dt
	if _refoe <= 0.0 or foe == null or not is_instance_valid(foe) or not foe.alive():
		_refoe = randf_range(1.5, 3.0)
		_choose()
	if foe == null:
		wish = Vector2.ZERO
		return
	var to: Vector3 = foe.aim() - aim()
	var far := to.length()
	rig.yaw = lerp_angle(rig.yaw, atan2(-to.x, -to.z), 1.0 - exp(-lerpf(5.0, 12.0, skill) * dt))
	rig.pitch = lerpf(rig.pitch, asin(clampf(to.y / maxf(far, 0.1), -1.0, 1.0)), 1.0 - exp(-8.0 * dt))
	_side_t -= dt
	if _side_t <= 0.0:
		_side_t = randf_range(0.7, 2.0)
		_side = -_side if randf() < 0.7 else _side
	_flee -= dt
	_watch(dt)
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.15
		_clear = _open(aim(), foe.aim())
		_steer(to)
		_soar_choice(to)
	_fight(far, dt)


## Đi đâu: áp sát, vờn quanh hoặc rút lui, tránh vật cản trước mặt.
func _steer(to: Vector3) -> void:
	var far := Vector2(to.x, to.z).length()
	var like := lerpf(2.4, 11.0, near)
	if hp < MAX_HP * 0.3 and _flee < -9.0 and randf() < 0.25:
		_flee = randf_range(1.8, 3.2)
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
	var l := way.rotated(Vector3.UP, -rig.yaw)
	wish = Vector2(l.x, l.z)


func _open(a: Vector3, b: Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty()


## Khi nào lên kiếm: đuổi địch đang bay, hoặc thoát thân.
func _soar_choice(to: Vector3) -> void:
	_fly_wait -= 0.15
	if flying:
		_fly_left -= 0.15
		_hold = 1.0 if to.y > 1.5 or global_position.y - arena.height(global_position.x, global_position.z) < 2.5 else -1.0
		if _fly_left <= 0.0:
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
		if cd[b] <= 0.0 and far >= fit[0] and far <= fit[1] and randf() < 0.38:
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
