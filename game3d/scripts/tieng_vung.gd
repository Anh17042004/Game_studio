class_name TiengVung
extends Node
## Tiếng nền của từng vùng: rừng gió, Kiếm Trủng ngân thép, Huyết Trì ù trầm, Cổ Dược Viên suối chảy, hang đá nhỏ giọt.
## Đi sang vùng nào thì tiếng vùng đó lớn dần. Thác ầm từ xa vọng lại, thỉnh thoảng có đôi hạc gọi nhau.

const LOUD := -17.0
const FILES := ["nen_rung", "nen_kiem", "nen_huyet", "nen_duoc", "nen_hang"]
## chỗ thác đổ: vị trí, to nhỏ
const FALLS := [[Vector3(0, 6, -103), 0.0], [Vector3(-50, 4, -36), -5.0]]

var player: Player
var now := PackedFloat32Array([0, 0, 0, 0, 0])
var _v: Array[AudioStreamPlayer] = []
var _f: Array[AudioStreamPlayer3D] = []
var _crane := 9.0                  # còn mấy giây nữa hạc kêu
var _pair := Vector3.INF           # con thứ hai đáp lời từ đâu


func _ready() -> void:
	for n: String in FILES:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://sounds/%s.wav" % n)
		p.volume_db = -60.0
		add_child(p)
		_v.append(p)
	for e: Array in FALLS:
		var p := AudioStreamPlayer3D.new()
		p.stream = load("res://sounds/thac.wav")
		p.unit_size = 11.0
		p.max_distance = 125.0
		p.volume_db = -7.0 + float(e[1])
		p.attenuation_filter_cutoff_hz = 3200.0        # càng xa càng trầm
		p.position = e[0]
		add_child(p)
		_f.append(p)


## Tỷ lệ của từng tiếng tại một chỗ, tổng bằng 1.
static func mix(x: float, z: float) -> PackedFloat32Array:
	if z > 500.0 and z < 800.0:
		return PackedFloat32Array([0, 0, 0, 0, 1])
	var k := smoothstep(70.0, 100.0, -x)
	var h := smoothstep(70.0, 100.0, x) * float(absf(z) < 60.0)
	var d := smoothstep(66.0, 96.0, z)
	return PackedFloat32Array([maxf(1.0 - k - h - d, 0.0), k, h, d, 0.0])


func _process(dt: float) -> void:
	var at := player.global_position
	var w := mix(at.x, at.z)
	for i in FILES.size():
		now[i] = move_toward(now[i], w[i], dt / 1.5)
		if now[i] > 0.001:
			if not _v[i].playing:
				_v[i].play(randf() * 8.0)
			_v[i].volume_db = LOUD + linear_to_db(sqrt(now[i])) - (4.0 if player.clash else 0.0)
		elif _v[i].playing:
			_v[i].stop()                  # vùng ở xa thì tắt hẳn cho nhẹ máy
	for p in _f:
		var near := p.position.distance_to(at) < p.max_distance
		if near and not p.playing:
			p.play(randf() * 8.0)
		elif not near and p.playing:
			p.stop()
	_cranes(dt, at)


## Hạc gọi đôi: con trống một tiếng dài, con mái đáp tiếng cao hơn. Lúc giao tranh thì im.
func _cranes(dt: float, at: Vector3) -> void:
	_crane -= dt
	if _crane > 0.0:
		return
	if _pair != Vector3.INF:
		player.arena.sound("hac", _pair, 1.18)
		_pair = Vector3.INF
		_crane = randf_range(16.0, 38.0)
		return
	if player._calm < 6.0 or player.clash or now[0] + now[3] < 0.5 or at.z > 500.0:
		_crane = 6.0
		return
	var a := randf() * TAU
	var from := at + Vector3(sin(a) * 26.0, 16.0, cos(a) * 26.0)
	player.arena.sound("hac", from, 1.0)
	_crane = randf_range(16.0, 38.0)
	if randf() < 0.6:
		_pair = from + Vector3(6, 3, -4)
		_crane = 1.5
