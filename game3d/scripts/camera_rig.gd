class_name CameraRig
extends Node3D
## Camera sau lưng: xoay, kéo gần xa, tự lùi khi vướng vật, rung khi trúng đòn.

const EYE := 1.52
var target: Node3D
var yaw := 0.0
var pitch := -0.16
var zoom := 4.4
var far := 1.0                     # lùi xa thêm khi ngự kiếm
var _gaze_t := 0.0                 # đang ngước nhìn tuyệt kỹ
var _gaze := 0.0
var _back := 0.85
var _tilt := 0.0
var cam := Camera3D.new()
var _dist := 4.4
var _zoom := 4.4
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
	yaw = wrapf(yaw - d.x, -PI, PI)
	pitch = clampf(pitch - d.y, -1.15, 0.62)


func add_zoom(d: float) -> void:
	zoom = clampf(zoom + d, 3.0, 7.0)


func shake(v: float) -> void:
	_shake = maxf(_shake, v)


## Lùi ra và ngước lên một lúc để thấy trọn chiêu từ trên trời.
## back: lùi xa thêm bao nhiêu lần; tilt: ngẩng thêm bao nhiêu radian.
func gaze(t: float, back := 0.85, tilt := 0.0) -> void:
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
	var up := smoothstep(0.0, 1.0, _gaze)
	_zoom = lerpf(_zoom, zoom * far * (1.0 + _back * up), 1.0 - exp(-(10.0 if is_equal_approx(far, 1.0) else 4.0) * dt))
	var b := Basis.from_euler(Vector3(pitch + (clampf(pitch, 0.02, 0.12) + _tilt - pitch) * up, yaw, 0))
	var from := _pos + Vector3(0, EYE, 0)
	var to := from + b * Vector3(0.42, 0.12, _zoom) + Vector3(0, 2.6 * up, 0)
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
	_fov = lerpf(_fov, 62.0 + 7.0 * smoothstep(5.5, 9.0, speed) + 9.0 * smoothstep(12.0, 22.0, speed), 1.0 - exp(-6.0 * dt))
	cam.fov = _fov
