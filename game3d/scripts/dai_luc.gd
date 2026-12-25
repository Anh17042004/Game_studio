class_name DaiLuc
extends Control
## Bản đồ đại lục kiểu tranh thủy mặc: chọn vực rồi vào bí cảnh. Vực chưa dựng thì xem trước, chưa vào được.

const FONT := Hud.FONT
const PIC := preload("res://ui/dai_luc.jpg")
const INK := Color(0.12, 0.10, 0.09)
const RED := Color(0.66, 0.15, 0.11)
const OPEN := 0
const SOON := 1
const SHUT := 2
## mã: [tên, tên tiên cảnh, cảnh giới, lời kể, tình trạng, chỗ đứng trên tranh (0..1), nửa tầm chạm]
const LANDS := {
	&"dong": ["Đông Thổ", "Thanh Vân Tiên Cảnh", "Luyện Khí tới Trúc Cơ", "Núi đá vôi đâm thẳng lên biển mây, nối nhau bằng cầu cổ và xích sắt. Có Thanh Vân Kiếm Trủng, sau màn thác giấu Huyền Thiên Động Phủ.", OPEN, Vector2(0.713, 0.459), Vector2(0.100, 0.174)],
	&"nam": ["Nam Cương", "Vạn Yêu Cổ Lâm", "Trúc Cơ tới Kim Đan", "Tán cổ thụ che kín bầu trời, hoa cỏ phát sáng mang kịch độc. Thế Giới Thụ Tàn Khô đứng giữa rừng, thân rỗng thành hang nhiều tầng.", SOON, Vector2(0.487, 0.720), Vector2(0.165, 0.100)],
	&"tay": ["Tây Mạc", "Hoàng Sa Cổ Phật", "Trúc Cơ tới Kim Đan", "Tượng Phật đá vùi nửa thân trong cát. Tháp chuông đồng Đại Lôi Âm nghiêng giữa sa mạc, bão cát thổi qua thì tự ngân.", SHUT, Vector2(0.269, 0.476), Vector2(0.104, 0.148)],
	&"bac": ["Bắc Nguyên", "Băng Phong Ma Uyên", "Kim Đan tới Nguyên Anh", "Núi băng sắc như răng thú, khe vực bốc hắc khí và dung nham. Cửu U Băng Tháp giam bóng một con cự thú thượng cổ.", SHUT, Vector2(0.478, 0.211), Vector2(0.174, 0.087)],
	&"trung": ["Trung Châu", "Cửu Tiêu Thánh Địa", "Nguyên Anh tới Hóa Thần", "Đảo bay xếp tầng trên biển mây vàng, cung điện ngọc bích. Thiên Đạo Tháp chín mươi chín tầng, đỉnh khuất vào hư không.", SHUT, Vector2(0.496, 0.450), Vector2(0.100, 0.131)],
	&"cam": ["Bất Tử Sơn", "Một trong Thất Đại Cấm Địa", "Hóa Thần trở lên", "Núi đen giữa sương xám bạc, thời gian chảy hỗn loạn. Nơi mọc Bất Tử Dược, có sinh vật bất diệt canh giữ.", SHUT, Vector2(0.722, 0.189), Vector2(0.057, 0.078)],
	&"hai": ["Vô Tận Hải", "Quy Khư Hải Nhãn", "Hóa Thần trở lên", "Biển bao quanh Ngũ Vực. Hố xoáy giữa khơi nuốt mọi dòng chảy, dưới đáy còn Đông Hải Long Cung.", SHUT, Vector2(0.851, 0.707), Vector2(0.057, 0.074)],
}
const SEAL := ["Mở", "Đang dựng", "Chưa mở"]
var hud: Hud
var pick := &"dong"
var _spots := {}
var _t := 0.0
var _in := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	visible = false


func toggle() -> void:
	visible = not visible
	if visible:
		pick = &"dong"
		_in = 0.0
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		hud.player.hold_attack = false
	elif not hud.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func push(k: StringName) -> void:
	match k:
		&"dong_lai":
			toggle()
		&"vao":
			if LANDS[pick][4] == OPEN:
				toggle()
				hud.toggle_match()
			else:
				hud.player.arena.sound("fail", hud.player.aim())
		_:
			pick = k


func _gui_input(e: InputEvent) -> void:
	accept_event()
	var p := Vector2.INF
	if e is InputEventScreenTouch and e.pressed:
		p = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		p = e.position
	if p == Vector2.INF:
		return
	_layout()
	for k: StringName in _spots:
		if (_spots[k] as Rect2).has_point(p):
			push(k)
			return


func _process(dt: float) -> void:
	if visible:
		_t += dt
		_in = minf(_in + dt * 2.2, 1.0)
		_layout()
		queue_redraw()


## Tranh phủ kín màn, giữ tỉ lệ.
func _sheet() -> Rect2:
	var k := maxf(size.x / PIC.get_width(), size.y / PIC.get_height())
	var s := Vector2(PIC.get_width(), PIC.get_height()) * k
	return Rect2((size - s) / 2.0, s)


func _layout() -> void:
	_spots.clear()
	var s := _sheet()
	_spots[&"dong_lai"] = Rect2(size.x - 128, 18, 108, 42)
	_spots[&"vao"] = Rect2(size.x - 248, size.y - 86, 216, 58)
	for k: StringName in [&"cam", &"hai", &"trung", &"dong", &"tay", &"bac", &"nam"]:
		var e: Array = LANDS[k]
		_spots[k] = Rect2(s.position + (e[5] - e[6]) * s.size, e[6] * 2.0 * s.size)


func _text(p: Vector2, t: String, w: float, s: int, c: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(FONT, p, t, align, w, s, c)


func _plate(r: Rect2, bg: Color, edge: Color, w := 2) -> void:
	var f := StyleBoxFlat.new()
	f.bg_color = bg
	f.border_color = edge
	f.set_border_width_all(w)
	f.set_corner_radius_all(5)
	f.shadow_color = Color(0, 0, 0, 0.35)
	f.shadow_size = 6
	draw_style_box(f, r)


func _draw() -> void:
	if _spots.is_empty():
		return
	var s := _sheet()
	draw_texture_rect(PIC, s, false)
	for k: StringName in LANDS:                 # thẻ tên như dải lụa đề chữ
		var e: Array = LANDS[k]
		var on := k == pick
		var c: Vector2 = s.position + (e[5] as Vector2) * s.size + Vector2(0, (e[6] as Vector2).y * s.size.y * 0.72)
		var w := FONT.get_string_size(e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24 if on else 20).x + 38.0
		var r := Rect2(c.x - w / 2.0, c.y - 19, w, 38)
		if on:
			var q := 0.5 + 0.5 * sin(_t * 2.6)
			_plate(r.grow(3.0 + 3.0 * q), Color(1.0, 0.86, 0.45, 0.20 + 0.18 * q), Color(1.0, 0.86, 0.45, 0.0), 0)
		_plate(r, Color(0.96, 0.92, 0.82, 0.96 if e[4] == OPEN or on else 0.80), RED if on else Color(INK, 0.55))
		_text(Vector2(r.position.x, r.get_center().y + (9 if on else 7)), e[0], w, 24 if on else 20, INK if e[4] != SHUT or on else Color(INK, 0.72))
		var t: String = SEAL[e[4]]
		var tw := FONT.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 16.0
		var z := Rect2(c.x - tw / 2.0, r.end.y - 3, tw, 21)
		_plate(z, RED if e[4] == OPEN else Color(0.30, 0.27, 0.24, 0.90), Color(0, 0, 0, 0), 0)
		_text(Vector2(z.position.x, z.position.y + 15), t, tw, 13, Color(1, 0.95, 0.86))
	for q: Vector2 in [Vector2(2, 2), Vector2(-1, 1)]:
		_text(Vector2(30, 52) + q, "Ngũ Vực Đại Lục", 520, 34, Color(0, 0, 0, 0.45), HORIZONTAL_ALIGNMENT_LEFT)
	_text(Vector2(30, 52), "Ngũ Vực Đại Lục", 520, 34, Color(1.0, 0.95, 0.82), HORIZONTAL_ALIGNMENT_LEFT)
	_text(Vector2(30, 80), "Chạm vào một vực để xem", 520, 17, Color(1.0, 0.95, 0.82, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
	var d: Rect2 = _spots[&"dong_lai"]
	_plate(d, Color(0.96, 0.92, 0.82, 0.95), Color(INK, 0.6))
	_text(Vector2(d.position.x, d.get_center().y + 6), "Đóng", d.size.x, 18, INK)
	# cuộn giấy kể về vực đang chọn
	var e: Array = LANDS[pick]
	var b := Rect2(18, size.y - 112, size.x - 36, 98)
	_plate(b, Color(0.965, 0.925, 0.83, 0.96), Color(0.46, 0.32, 0.16, 0.9))
	for x: float in [b.position.x + 5, b.end.x - 5]:
		draw_line(Vector2(x, b.position.y - 6), Vector2(x, b.end.y + 6), Color(0.33, 0.19, 0.10), 9.0, true)
	_text(b.position + Vector2(28, 36), e[0], 250, 27, RED, HORIZONTAL_ALIGNMENT_LEFT)
	_text(b.position + Vector2(28, 60), e[1], 260, 17, INK, HORIZONTAL_ALIGNMENT_LEFT)
	_text(b.position + Vector2(28, 83), e[2], 260, 15, Color(INK, 0.72), HORIZONTAL_ALIGNMENT_LEFT)
	draw_line(b.position + Vector2(292, 16), b.position + Vector2(292, 82), Color(INK, 0.28), 1.5)
	draw_multiline_string(FONT, b.position + Vector2(312, 38), e[3], HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 312 - 262, 18, 3, INK)
	var v: Rect2 = _spots[&"vao"]
	var go: bool = e[4] == OPEN
	_plate(v, RED if go else Color(0.45, 0.41, 0.36, 0.75), Color(1.0, 0.84, 0.48, 0.9) if go else Color(INK, 0.3))
	_text(Vector2(v.position.x, v.get_center().y + 8), "Vào bí cảnh" if go else SEAL[e[4]], v.size.x, 23, Color(1, 0.95, 0.84))
	if _in < 1.0:                                # mở ra như trải cuộn tranh
		var k := 1.0 - pow(1.0 - _in, 3.0)
		var half := size.x * 0.5 * k
		for q: Rect2 in [Rect2(0, 0, size.x * 0.5 - half, size.y), Rect2(size.x * 0.5 + half, 0, size.x * 0.5 - half, size.y)]:
			draw_rect(q, Color(0.07, 0.055, 0.05))
		for x: float in [size.x * 0.5 - half, size.x * 0.5 + half]:
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.33, 0.19, 0.10), 22.0)
			draw_line(Vector2(x - 4, 0), Vector2(x - 4, size.y), Color(0.62, 0.42, 0.24), 4.0)
