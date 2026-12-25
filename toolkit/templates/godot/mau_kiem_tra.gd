extends SceneTree
## godot --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/luat.gd

var tran: Node                         # cảnh trận thật của game
var hong := 0
var xong := false


func _initialize() -> void:
	_canh_gio()
	_chay()


## Lỗi script giữa một hàm có await làm hàm ngừng mà không thoát: tự thoát sau số khung đã định.
func _canh_gio() -> void:
	for i in 60 * 60 * 10:
		await physics_frame
	if not xong:
		print("HỎNG | bài kiểm tra ngừng giữa chừng")
		quit(1)


func muc(ten: String, dung: bool, so: Variant = "") -> void:
	if not dung:
		hong += 1
	print("%s | %s | %s" % ["ĐẠT" if dung else "HỎNG", ten, so])


func cho(giay: float) -> void:
	for i in int(giay * 60.0):
		await physics_frame


func phim(ma: Key, xuong: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = ma
	e.physical_keycode = ma
	e.pressed = xuong
	Input.parse_input_event(e)


func cham(ngon: int, cho_nao: Vector2, xuong: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = ngon
	e.position = root.get_final_transform() * cho_nao      # --headless luôn mở cửa sổ 64x64, phải đổi tọa độ
	e.pressed = xuong
	Input.parse_input_event(e)


func _chay() -> void:
	tran = load("res://tran.tscn").instantiate()
	root.add_child(tran)
	await cho(0.2)
	# Mỗi mục: đặt lại trạng thái, làm, đo, in con số.
	tran.bat_dau()
	var truoc: float = tran.gio
	await cho(1.0)
	muc("Trận chạy", tran.gio > truoc, "%.2f giây" % (tran.gio - truoc))
	xong = true
	quit(0 if hong == 0 else 1)
