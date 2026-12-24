class_name TiengVung
extends Node
## Tiếng nền của từng vùng: rừng gió, Kiếm Trủng ngân thép, Huyết Trì ù trầm, Cổ Dược Viên suối chảy. Đi sang vùng nào thì tiếng vùng đó lớn dần.

const LOUD := -17.0
const FILES := ["nen_rung", "nen_kiem", "nen_huyet", "nen_duoc"]

var player: Player
var now := PackedFloat32Array([0, 0, 0, 0])
var _v: Array[AudioStreamPlayer] = []


func _ready() -> void:
	for n: String in FILES:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://sounds/%s.wav" % n)
		p.volume_db = -60.0
		add_child(p)
		_v.append(p)


## Tỷ lệ của từng tiếng tại một chỗ, tổng bằng 1.
static func mix(x: float, z: float) -> PackedFloat32Array:
	var k := smoothstep(70.0, 100.0, -x)
	var h := smoothstep(70.0, 100.0, x) * float(absf(z) < 60.0)
	var d := smoothstep(66.0, 96.0, z)
	return PackedFloat32Array([maxf(1.0 - k - h - d, 0.0), k, h, d])


func _process(dt: float) -> void:
	var w := mix(player.global_position.x, player.global_position.z)
	for i in 4:
		now[i] = move_toward(now[i], w[i], dt / 1.5)
		if now[i] > 0.001:
			if not _v[i].playing:
				_v[i].play(randf() * 8.0)
			_v[i].volume_db = LOUD + linear_to_db(sqrt(now[i])) - (4.0 if player.clash else 0.0)
		elif _v[i].playing:
			_v[i].stop()                  # vùng ở xa thì tắt hẳn cho nhẹ máy
