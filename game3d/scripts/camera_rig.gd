class_name CameraRig
extends Node3D
## Camera sau lưng: xoay, kéo gần xa, tự lùi khi vướng vật, rung khi trúng đòn.

const EYE := 1.52
var target: Node3D
var yaw := 0.0
var pitch := -0.16
var zoom := 5.0
var far := 1.0                     # lùi xa thêm khi ngự kiếm
var tall := 0.0                    # 0..1: đang là thân khổng lồ, camera cao và xa hơn
var long := 0.0                    # 0..1: đang hóa rồng, camera lùi thật xa, nhìn dọc lưng rồng
var _gaze_t := 0.0                 # đang ngước nhìn tuyệt kỹ
var _gaze := 0.0
var _back := 0.85
var _tilt := 0.0
var _side := 0.0                   # bước sang bên bao nhiêu mét khi nhìn tuyệt kỹ
var _sway := 0.0
var _wide := 0.0                   # mở góc nhìn thêm bao nhiêu độ
var _lift := 0.0
var _lean := 0.0                   # độ ngẩng và độ cao đang có, đuổi theo _tilt và _lift để hai nhịp nhìn nối nhau êm
var _high := 0.0
var view := 0.0                    # 1 là đang đứng ngắm cảnh: lùi máy, đặt người lệch sang một bên
var _view := 0.0
var film := Transform3D.IDENTITY   # máy quay đặt sẵn theo cảnh phim (xem DauChieu)
var film_fov := 55.0
var film_k := 0.0                  # 0 là camera sau lưng, 1 là hoàn toàn theo cảnh phim
var cam := Camera3D.new()
var _dist := 5.0
var _zoom := 5.0
var _pos := Vector3.ZERO
var _shake := 0.0
var _fov := 62.0
var _ball := SphereShape3D.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.far = 700.0
	cam.near = 0.08
	cam.fov = _fov
	add_child(cam)
	cam.make_current()
	_ball.radius = 0.2


func look(d: Vector2) -> void:
	if film_k > 0.0:
		return
	yaw = wrapf(yaw - d.x, -PI, PI)
	pitch = clampf(pitch - d.y, -1.15, 0.62)


func add_zoom(d: float) -> void:
	zoom = clampf(zoom + d, 3.0, 7.0)


func shake(v: float) -> void:
	_shake = maxf(_shake, v)


## Lùi ra và ngước lên một lúc để thấy trọn chiêu từ trên trời.
## back: lùi xa thêm bao nhiêu lần; tilt: ngẩng thêm bao nhiêu radian; side: bước sang phải mấy mét để nhìn chéo;
## wide: mở góc nhìn thêm mấy độ; lift: nâng máy thêm mấy mét.
func gaze(t: float, back := 0.85, tilt := 0.0, side := 0.0, wide := 0.0, lift := 0.0) -> void:
	_side = side
	_wide = wide
	_lift = lift
	_tilt = tilt
	_gaze_t = t
	_back = back


func snap() -> void:
	_pos = target.global_position


func forward() -> Vector3:
	return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))


func update(speed: float, dt: float) -> void:
	var p := target.get_global_transform_interpolated().origin
	_pos.x = p.x
	_pos.z = p.z
	_pos.y = lerpf(_pos.y, p.y, 1.0 - exp(-16.0 * dt))
	_gaze_t = maxf(_gaze_t - dt, 0.0)
	_gaze = move_toward(_gaze, 1.0 if _gaze_t > 0.0 else 0.0, dt * 1.9)
	_view = move_toward(_view, view, dt * (0.35 if view > _view else 1.8))
	var see := smoothstep(0.0, 1.0, _view)
	var up := smoothstep(0.0, 1.0, _gaze)
	var ease_ := 1.0 if _gaze < 0.15 else 1.0 - exp(-5.0 * dt)
	_lean = lerpf(_lean, _tilt, ease_)
	_high = lerpf(_high, _lift, ease_)
	_sway = lerpf(_sway, _side * up, 1.0 - exp(-7.0 * dt))
	_zoom = lerpf(_zoom, zoom * far * (1.0 + _back * up * (1.0 - tall) * (1.0 - long)) * (1.0 + 3.5 * tall) * (1.0 + 5.2 * long) * (1.0 + 0.45 * see), 1.0 - exp(-(10.0 if is_equal_approx(far, 1.0) else 4.0) * dt))
	var late := up * up if _side != 0.0 else up          # lùi máy trước rồi mới ngẩng, khỏi cắt mất chân nhân vật
	var b := Basis.from_euler(Vector3(minf(pitch + (clampf(pitch, 0.02, 0.12) + _lean - pitch) * late + 0.30 * tall, 1.2), yaw + _sway * 0.032, 0))
	var from := _pos + Vector3(0, EYE + 3.2 * tall + 6.5 * long, 0)
	var to := from + b * Vector3(0.42 + _sway + 1.15 * see, 0.12 - 0.25 * see, _zoom) + Vector3(0, (2.6 + _high) * up, 0)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _ball
	q.collision_mask = 1
	q.transform.origin = from
	q.motion = to - from
	var free := get_world_3d().direct_space_state.cast_motion(q)
	var want := _zoom * (free[0] if free.size() > 0 else 1.0)
	_dist = want if want < _dist else lerpf(_dist, want, 1.0 - exp(-6.0 * dt))
	var k := clampf(_dist / _zoom, 0.05, 1.0)
	_shake = move_toward(_shake, 0.0, dt * (0.4 + _shake * 5.0))
	var t := Time.get_ticks_msec() * 0.001
	var s := Vector3(sin(t * 61.0), sin(t * 73.0 + 1.0), 0) * _shake * 0.09
	cam.global_transform = Transform3D(b, from.lerp(to, k) + b * s)
	_fov = lerpf(_fov, 62.0 - 6.0 * see + 5.0 * long + _wide * up + 7.0 * smoothstep(5.5, 9.0, speed) + 9.0 * smoothstep(12.0, 22.0, speed), 1.0 - exp(-6.0 * dt))
	cam.fov = _fov
	if film_k > 0.0:
		var shot := film
		shot.basis = film.basis * Basis.from_euler(Vector3(s.y, s.x, s.x * 0.5) * 0.12)
		cam.global_transform = cam.global_transform.interpolate_with(shot, film_k)
		cam.fov = lerpf(_fov, film_fov, film_k)
