class_name KhinhCong
extends RefCounted
## Khinh công và độn thuật: đạp không hai bước, chạy dựng trên vách, đạp nước, đạp thân trúc, lướt đi thì hóa khói hay hóa sét.
## Không có nút riêng: nhảy, chạy và lướt như thường, gặp vách hay mặt nước thì tự nhiên làm được.

const STEPS := 2                   # số bước đạp không trước khi phải chạm đất
const HOP := 7.6
const CLIMB := 5.2                 # chạy dựng trên vách nhanh chừng này
const BREATH := 2.6                # một hơi chạy được mấy giây
const SKIM := 5.6                  # chạy nhanh hơn mức này thì mặt nước đỡ được

var p: Player
var used := 0
var breath := 1.0
var wall := Vector3.ZERO           # hướng ra khỏi vách đang bám, ZERO là không bám
var wet := false                   # đang chạy trên mặt nước
var glide := false                 # đã đạp không: rơi chậm lại
var _rest := 0.0
var _step := 0.0
var _hidden := false
var _from := Vector3.ZERO
var _ray := PhysicsRayQueryParameters3D.new()


func _init(who: Player) -> void:
	p = who


func ground() -> void:
	used = 0
	glide = false
	breath = 1.0


## Bấm Nhảy lúc đang ở trên không. Trả về true nếu khinh công lo được, false thì để ngự kiếm.
func hop() -> bool:
	if wall != Vector3.ZERO:           # đạp vách bật ra
		var out := wall
		_drop()
		_rest = 0.35
		p.velocity = out * 7.2 + Vector3.UP * HOP
		p.face = atan2(out.x, out.z)
		_burst(-out)
		return true
	if p.realm != 0 and p.awe < 2:
		return false
	if used >= STEPS:
		return false
	used += 1
	glide = true
	var d := p._wish_dir()
	p.velocity.y = HOP
	if d.length() > 0.2:
		p.velocity.x = d.x * 8.4
		p.velocity.z = d.z * 8.4
	_burst(Vector3.DOWN)
	return true


func _burst(way: Vector3) -> void:
	var a := p.arena
	p.hero.stop_act()
	p.hero.full("NinjaJump_Start", 1.7)
	a._ring(p.global_position + way * 0.1 + Vector3(0, 0.05, 0), Vector3.UP if absf(way.y) > 0.5 else -way, 2.6, 0.4, true)
	for i in 7:
		var v := p.arena.spells._ball(1.6)
		a.spells.bit(1, p.global_position + v * 0.2, v - way * -0.6, 0.55, 0.30, 0.75, Color(0.92, 0.96, 1.0, 0.34), 2.5)
	a.sound("gio", p.global_position, 1.7)


func _drop() -> void:
	wall = Vector3.ZERO
	p.hero.tilt = 0.0


## Gọi mỗi nhịp khi không bay, không lướt, không bị khống chế. Trả về true nếu đã tự đặt vận tốc.
func move(d: Vector3, on: bool, dt: float) -> bool:
	_rest = maxf(_rest - dt, 0.0)
	_step -= dt
	wet = false
	if on:
		ground()
	if p is Bot or p.titan_t > 0.0 or p.pin_t > 0.0 or p.slow_t > 0.0:
		if wall != Vector3.ZERO:
			_drop()
		return false
	if _cling(d, on, dt):
		return true
	return _skim(d)


func _hit(from: Vector3, way: Vector3) -> Dictionary:
	_ray.from = from
	_ray.to = from + way
	_ray.collision_mask = 1
	return p.get_world_3d().direct_space_state.intersect_ray(_ray)


func _cling(d: Vector3, on: bool, dt: float) -> bool:
	var was := wall != Vector3.ZERO
	if on or _rest > 0.0 or breath <= 0.0 or d.length() < 0.4 or p._aim_t > 0.0 or (not was and not p.is_on_wall()):
		if was:
			_drop()
			_rest = 0.2
		return false
	var way := -wall if was else d.normalized()
	var h := _hit(p.global_position + Vector3(0, 0.55, 0), way * 0.95)
	if h.is_empty():
		if was:                        # hết vách: đã tới mép trên, bước lên
			p.velocity = -wall * 5.4 + Vector3.UP * 5.0
			_drop()
			_rest = 0.3
			p.hero.full("NinjaJump_Land", 1.6)
			return true
		return false
	var n: Vector3 = h["normal"]
	var flat := Vector3(n.x, 0, n.z)
	if absf(n.y) > 0.62 or flat.length() < 0.3 or d.dot(-flat.normalized()) < 0.45:
		if was:
			_drop()
		return false
	flat = flat.normalized()
	if not was:
		p.arena.sound("gio", p.global_position, 1.5)
	wall = flat
	glide = true
	used = 0
	breath -= dt / BREATH
	var side := d - flat * d.dot(flat)
	p.velocity = Vector3.UP * CLIMB + side * 3.4 - flat * 2.0
	p.hero.tilt = -1.12
	if _step <= 0.0:
		_step = 0.17
		p.arena.spells.bit(1, p.global_position - flat * 0.25, flat * 0.9 + Vector3(0, -0.6, 0), 0.5, 0.16, 0.48, Color(0.90, 0.94, 0.98, 0.30), 2.0)
	return true


## Chạy nhanh qua hồ thì chân không chìm.
func _skim(d: Vector3) -> bool:
	var top := p.arena.water(p.global_position.x, p.global_position.z)
	if top == -INF or not p.sprint or d.length() < 0.6 or p.velocity.y > 0.5:
		return false
	var y := p.global_position.y
	var v := Vector3(p.velocity.x, 0, p.velocity.z)
	if v.length() < SKIM or y < top - 0.45 or y > top + 0.35:
		return false
	wet = true
	ground()
	v = v.move_toward(d * Player.SPRINT * 1.12, 30.0 * p.get_physics_process_delta_time())
	p.velocity = Vector3(v.x, clampf((top + 0.16 - y) * 14.0, -4.0, 6.0), v.z)
	if _step <= 0.0:
		_step = 0.21
		var at := Vector3(p.global_position.x, top + 0.03, p.global_position.z)
		p.arena._ring(at, Vector3.UP, 1.7, 0.55, true)
		for i in 5:
			p.arena.spells.bit(2, at, Vector3(randf_range(-1.2, 1.2), randf_range(1.4, 3.0), randf_range(-1.2, 1.2)) - v * 0.12, 0.5, 0.10, 0.03, Color(0.85, 0.95, 1.0, 0.7), 0.6, 9.0)
	return true


## Trong rừng trúc thì đạp vào thân cây mà đi, không giới hạn số bước, tới ngọn thì thôi.
func reeds() -> void:
	if used > 0 and p.global_position.y < p.arena.height(p.global_position.x, p.global_position.z) + 9.5 and p.arena.trung.grove(p.global_position.x, p.global_position.z):
		used = 0


# ---------- độn thuật ----------

func dash_in() -> void:
	_from = p.aim()
	wall = Vector3.ZERO
	p.hero.tilt = 0.0
	if p.titan_t <= 0.0 and p.hero.visible and not p is Khach:
		p.hero.visible = false
		_hidden = true
	_cloud(_from, 9)


func dash_out() -> void:
	if _hidden:
		_hidden = false
		if not p.beast():
			p.hero.visible = true
	_cloud(p.aim(), 6)
	if p.realm >= 2:                   # Kim Đan trở lên thì hóa sét
		var dao := p.arena.spells.dao
		dao.bolt(_from, p.aim(), 0.07, dao.m["sao" if p.realm == 2 else "set"], 0.22, 2)
		p.arena.sound("sword", p.global_position, 1.8)


## Cú lướt bị cắt ngang (gục, đấu chiêu, bị trói) thì cũng phải hiện người ra lại.
func tidy() -> void:
	if _hidden and p._dash_t <= 0.0:
		dash_out()
	if wall != Vector3.ZERO and (p.flying or p.dead or p.clash or p.stun_t > 0.0 or p.bound_t > 0.0 or p.is_on_floor()):
		_drop()


func _cloud(at: Vector3, n: int) -> void:
	for i in n:
		var v := p.arena.spells._ball(1.0)
		p.arena.spells.bit(1, at + v * Vector3(0.3, 0.8, 0.3), v * 1.4, randf_range(0.45, 0.75), 0.45, 1.05, Color(0.94, 0.97, 1.0, 0.42), 2.2)
