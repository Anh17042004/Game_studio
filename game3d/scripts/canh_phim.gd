class_name CanhPhim
extends Node
## Mở màn: máy quay lướt qua bốn vùng của bí cảnh rồi hạ xuống sau lưng người chơi. Kết thúc: quay chậm quanh người thắng.
## Chạm hoặc bấm phím bất kỳ thì bỏ qua đoạn mở màn.

## Mỗi cảnh: tên, máy quay từ đâu tới đâu, nhìn từ đâu tới đâu, vùng.
const SHOTS := [
	["Cổ Dược Viên", Vector3(-3.0, 5.2, 101), Vector3(1.5, 6.2, 112), Vector3(0, 9.5, 160), Vector3(0, 13.0, 166), "duoc"],
	["Huyết Trì", Vector3(103, 5.0, 3.5), Vector3(112, 6.6, -2.0), Vector3(160, 10.0, 0), Vector3(160, 12.0, 0), "chi"],
	["Kiếm Trủng", Vector3(-99, 4.6, -2.6), Vector3(-109, 7.4, 2.0), Vector3(-141, 9.0, 0), Vector3(-142, 14.0, 0), "trung"],
	["Tiên Sơn Phù Đảo", Vector3(-9.0, 15.0, -50), Vector3(0.0, 21.0, -66), Vector3(2.0, 14.5, -110), Vector3(0.0, 24.0, -140), ""]]
const EACH := 1.75
const DROP := 2.4                          # đoạn hạ máy xuống sau lưng người chơi
const COUNT := 3.0

var arena: Arena
var player: Player
var duel: Match
var rig: CameraRig
var on := false                            # đang chiếu đoạn mở màn
var t := 0.0
var whole := true
var region := ""
var _win := 0.0
var _turn := 0.0


func long() -> float:
	return (SHOTS.size() * EACH if whole else 0.0) + DROP


## Bắt đầu mở màn cho trận vừa vào. full: chiếu cả bốn vùng, không thì chỉ hạ máy.
func open(full: bool) -> void:
	if not duel.running or duel.solo:
		return
	whole = full
	on = true
	t = 0.0
	duel.wait = long() + COUNT - 0.6
	_show()


func skip() -> void:
	if on and t < long() - DROP:
		t = long() - DROP
		duel.wait = DROP + COUNT - 0.6


func stop() -> void:
	if on or _win > 0.0:
		rig.film_k = 0.0
	on = false
	_win = 0.0
	_mood("")


## Đang chiếu cảnh nào: [tên, đã qua bao nhiêu phần], rỗng nếu đang hạ máy.
func title() -> Array:
	if not on or not whole or t >= SHOTS.size() * EACH:
		return []
	var i := int(t / EACH)
	return [SHOTS[i][0], fposmod(t, EACH) / EACH]


## Mức tối của màn lúc chuyển cảnh.
func dark() -> float:
	if not on:
		return 0.0
	var n := SHOTS.size() * EACH if whole else 0.0
	if t > n + 0.35:
		return 0.0
	var q := t - n if t >= n else fposmod(t, EACH)
	return maxf(1.0 - q / 0.22, (q - EACH + 0.18) / 0.18 if t < n else 0.0)


func _mood(name: String) -> void:
	if name == region:
		return
	region = name
	for k: Array in [["trung", arena.trung, arena.mood], ["chi", arena.chi, arena.bleed], ["duoc", arena.duoc, arena.bloom]]:
		k[1]._near = 0.95 if k[0] == name else 0.0       # cắt cảnh thì màu trời đổi ngay, không loang dần
		(k[2] as Callable).call(k[1]._near)


func _show() -> void:
	var n := SHOTS.size() * EACH if whole else 0.0
	if t < n:
		var i := int(t / EACH)
		var s: Array = SHOTS[i]
		var k := fposmod(t, EACH) / EACH
		_mood(s[5])
		var at := (s[1] as Vector3).lerp(s[2], k)
		rig.film = Transform3D(Basis.looking_at((s[3] as Vector3).lerp(s[4], k) - at), at)
		rig.film_fov = 60.0
		rig.film_k = 1.0
		return
	_mood("")
	var k := clampf((t - n) / DROP, 0.0, 1.0)
	var c := player.global_position + Vector3(0, 1.4, 0)
	var back := Vector3(sin(rig.yaw), 0, cos(rig.yaw))
	var e := smoothstep(0.0, 1.0, k)
	var turn := back.rotated(Vector3.UP, lerpf(1.5, 0.0, e))
	var at := c + turn * lerpf(30.0, 5.0, e) + Vector3(0, lerpf(24.0, 1.2, e), 0)
	rig.film = Transform3D(Basis.looking_at(c + Vector3(0, 0.4, 0) - at), at)
	rig.film_fov = lerpf(66.0, 62.0, e)
	rig.film_k = 1.0 - smoothstep(0.62, 1.0, k)


func _process(dt: float) -> void:
	if on:
		if not duel.running or duel.result != "":
			stop()
			return
		t += dt
		if t >= long():
			on = false
			_mood("")
			rig.film_k = 0.0
			return
		_show()
		return
	# cảnh kết: chỉ khi thắng hoặc rời bí cảnh an toàn
	var done := duel.running and duel.result != "" and not duel.solo and not player.dead and not player.clash
	if not done:
		if _win > 0.0:
			_win = 0.0
			rig.film_k = 0.0
		return
	if _win == 0.0:
		_turn = rig.yaw + 0.5
	_win = minf(_win + dt / 1.6, 1.0)
	_turn += dt * 0.28
	var c := player.global_position + Vector3(0, 1.25, 0)
	var d := Vector3(sin(_turn), 0.22, cos(_turn)).normalized()
	var far := 4.6
	var hit := player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c, c + d * (far + 0.4), 1))
	if hit:
		far = maxf((hit["position"] as Vector3).distance_to(c) - 0.4, 1.4)
	rig.film = Transform3D(Basis(Vector3.UP, 0.30) * Basis.looking_at(-d), c + d * far)      # người đứng lệch sang phải, bên trái là bảng kết quả
	rig.film_fov = 52.0
	rig.film_k = smoothstep(0.0, 1.0, _win)
	if randf() < dt * 16.0:                # linh quang bay lên quanh người
		var a := randf() * TAU
		arena.spells.bit(4, player.global_position + Vector3(sin(a) * randf_range(0.6, 2.2), 0.1, cos(a) * randf_range(0.6, 2.2)), Vector3(0, randf_range(0.8, 2.2), 0), 1.6, 0.22, 0.03, Color(1.0, 0.86, 0.48, 1.0), 0.2)
