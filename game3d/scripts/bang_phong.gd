class_name BangPhong
extends Control
## Bảng đấu với bạn: mở phòng lấy mã, hoặc nhập mã của bạn; nối được rồi thì cả hai bấm Sẵn sàng.

const FONT := Hud.FONT
const GOLD := Hud.GOLD
const KEYS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Xóa", "0", "Vào"]
var net: Mang
var hud: Hud
var player: Player
var typing := false
var digits := ""
var says := ""                     # dòng báo lỗi gần nhất
var _spots := {}                   # tên nút -> khung


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	net.news.connect(func(t: String) -> void:
		says = t
		hud.note(t, 4.0))
	net.changed.connect(_changed)


var _was := Mang.OFF
var _you := false

func _changed() -> void:
	if net.duel.solo and net.duel.running and net.duel.result == "":
		if visible:
			toggle()
		if hud.panel.visible:
			hud.panel.toggle()
		return
	if net.state != _was:
		_addr = ""
		if net.state == Mang.ROOM:
			says = ""
			typing = false
			digits = ""
			player.arena.sound("ngoc", player.aim())
			hud.note("Đã nối với bạn. Xếp chiêu xong thì bấm Sẵn sàng", 4.0)
		_was = net.state
	if net.ready_you and not _you and not visible:
		hud.note("Đối thủ đã sẵn sàng", 3.0)
	_you = net.ready_you


func toggle() -> void:
	visible = not visible
	if visible:
		says = ""
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		player.hold_attack = false
	elif not hud.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Một nút của bảng, bấm bằng ngón tay, chuột hay phím đều về đây.
func push(k: String) -> void:
	match k:
		"dong": toggle()
		"mo":
			says = ""
			net.open()
		"nhap":
			says = ""
			digits = ""
			typing = true
		"lui": typing = false
		"roi":
			typing = false
			net.leave()
		"san": net.set_ready(not net.ready_me)
		"Xóa": digits = digits.left(-1)
		"Vào":
			if digits.length() == 5:
				says = ""
				net.join(digits)
			else:
				says = "Mã phòng gồm năm chữ số"
		_:
			if typing and net.state == Mang.OFF and k.length() == 1 and k.is_valid_int() and digits.length() < 5:
				digits += k


func key(e: InputEventKey) -> void:
	if e.keycode == KEY_ESCAPE or e.keycode == KEY_P:
		toggle()
	elif typing and net.state == Mang.OFF:
		if e.keycode == KEY_BACKSPACE:
			push("Xóa")
		elif e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER:
			push("Vào")
		elif e.unicode >= 48 and e.unicode <= 57:
			push(String.chr(e.unicode))


func _gui_input(e: InputEvent) -> void:
	accept_event()
	var p := Vector2.INF
	if e is InputEventScreenTouch and e.pressed:
		p = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		p = e.position
	if p == Vector2.INF:
		return
	for k: String in _spots:
		if (_spots[k] as Rect2).has_point(p):
			push(k)
			return
	if not _box().has_point(p):
		toggle()


func _process(_dt: float) -> void:
	if visible:
		_layout()
		queue_redraw()


func _box() -> Rect2:
	var s := Vector2(minf(size.x - 40.0, 640.0), minf(size.y - 24.0, 600.0))
	return Rect2((size - s) / 2.0, s)


func _layout() -> void:
	_spots.clear()
	var b := _box()
	var mid := b.get_center().x
	_spots["dong"] = Rect2(b.end.x - 118, b.position.y + 14, 100, 38)
	match net.state:
		Mang.OFF:
			if typing:
				var w := 128.0
				var h := minf((b.size.y - 226.0) / 4.0, 82.0)
				for i in 12:
					_spots[KEYS[i]] = Rect2(mid - w * 1.5 + i % 3 * w + 5, b.position.y + 172 + i / 3 * h + 4, w - 10, h - 8)
				_spots["lui"] = Rect2(b.position.x + 18, b.position.y + 14, 100, 38)
			else:
				_spots["mo"] = Rect2(mid - 190, b.position.y + 190, 380, 84)
				_spots["nhap"] = Rect2(mid - 190, b.position.y + 296, 380, 84)
		Mang.OPEN, Mang.SEEK:
			_spots["roi"] = Rect2(mid - 110, b.end.y - 110, 220, 56)
		Mang.ROOM:
			_spots["san"] = Rect2(mid - 190, b.position.y + 290, 380, 84)
			_spots["roi"] = Rect2(mid - 110, b.end.y - 110, 220, 56)


## Địa chỉ máy này trong wifi, để khi không thấy nhau thì so hai máy có chung mạng không.
func _here() -> String:
	if _addr == "":
		var at := Mang.homes()
		_addr = "Địa chỉ máy này: " + at[0] if not at.is_empty() else "Máy không cho đọc địa chỉ wifi, hai máy sẽ tự dò nhau"
	return _addr


var _addr := ""

func _say(y: float, t: String, s: int, c: Color) -> void:
	var b := _box()
	draw_string(FONT, Vector2(b.position.x + 20, b.position.y + y), t, HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 40, s, c)


func _button(k: String, t: String, s: int, on := false) -> void:
	var r: Rect2 = _spots[k]
	var f := StyleBoxFlat.new()
	f.bg_color = Color(GOLD, 0.30 if on else 0.08)
	f.border_color = Color(GOLD, 0.95 if on else 0.45)
	f.set_border_width_all(2 if on else 1)
	f.set_corner_radius_all(10)
	draw_style_box(f, r)
	draw_string(FONT, Vector2(r.position.x, r.get_center().y + s * 0.36), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, s, Color.WHITE)


func _draw() -> void:
	if _spots.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.40))
	var b := _box()
	var f := StyleBoxFlat.new()
	f.bg_color = Color(0.05, 0.07, 0.09, 0.95)
	f.border_color = Color(GOLD, 0.6)
	f.set_border_width_all(2)
	f.set_corner_radius_all(12)
	draw_style_box(f, b)
	_button("dong", "Đóng", 17)
	_say(92, "Đấu với bạn", 32, Color(1, 0.92, 0.75))
	var soft := Color(1, 1, 1, 0.72)
	match net.state:
		Mang.OFF:
			if typing:
				_button("lui", "Quay lại", 17)
				var show := ""
				for i in 5:
					show += (digits[i] if i < digits.length() else "_") + ("  " if i < 4 else "")
				_say(148, show, 40, GOLD)
				for k: String in KEYS:
					_button(k, k, 26, k == "Vào" and digits.length() == 5)
			else:
				_say(134, "Hai máy phải vào chung một wifi", 18, soft)
				_button("mo", "Tạo phòng", 28)
				_button("nhap", "Nhập mã vào phòng", 28)
		Mang.OPEN:
			_say(150, "Mã phòng", 20, soft)
			_say(250, "  ".join(net.code.split("")), 76, GOLD)
			_say(318, "Đọc mã này cho bạn của bạn", 20, Color.WHITE)
			_say(350, "Đang chờ" + ".".repeat(1 + Time.get_ticks_msec() / 500 % 3), 18, soft)
			_say(392, _here(), 15, Color(1, 1, 1, 0.5))
			_button("roi", "Hủy phòng", 20)
		Mang.SEEK:
			_say(230, "Đang tìm phòng " + net.code + ".".repeat(1 + Time.get_ticks_msec() / 500 % 3), 24, Color.WHITE)
			_button("roi", "Thôi", 20)
		Mang.ROOM:
			_say(134, "Đã nối với bạn, trễ %d ms" % net.ping, 18, soft)
			for i in 2:
				var on: bool = [net.ready_me, net.ready_you][i]
				_say(190 + i * 36, ["Bạn", "Đối thủ"][i] + (": đã sẵn sàng" if on else ": chưa sẵn sàng"), 22, Color(0.55, 0.95, 0.65) if on else Color.WHITE)
			_button("san", "Đã sẵn sàng, chờ đối thủ" if net.ready_me else "Sẵn sàng", 26, net.ready_me)
			_say(408, "Muốn xếp chiêu thì đóng bảng này rồi bấm Chọn chiêu", 17, soft)
			_button("roi", "Rời phòng", 20)
	if says != "":
		draw_string(FONT, Vector2(b.position.x + 20, b.end.y - 18), says, HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 40, 17, Color(1.0, 0.66, 0.50))
