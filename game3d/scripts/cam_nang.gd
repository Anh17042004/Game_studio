class_name CamNang
extends Control
## Cẩm nang: cách chơi một trận, các vùng đất, nút bấm, và ghi công người làm tài nguyên (bắt buộc với mẫu CC-BY). Mở bằng phím H hoặc nút dưới bản đồ nhỏ.

const FONT := Hud.FONT
const BRUSH := preload("res://fonts/Charm-Bold.ttf")
const GOLD := Hud.GOLD
const PAGES := ["Một trận đấu", "Các vùng đất", "Nút bấm", "Ghi công"]
const PLAY := [
	["1. Khám phá, gom tu vi", "Năm phút đầu yên ổn. Săn Kim Tiền Báo lấy nội đan, thiền ở linh mạch, bấm Thần Thức để dò báo, địch và kỳ ngộ ẩn cạnh kiếm gãy."],
	["2. Độ kiếp", "Đủ tu vi thì tìm chỗ vắng, bấm Độ kiếp rồi né sét. Trúc Cơ được ngự kiếm, Kim Đan được dùng tuyệt kỹ, Nguyên Anh được hóa rồng, hóa hổ."],
	["3. Chạy Kiếp Khí", "Từ phút thứ 6, vòng sấm khép dần năm đợt. Đứng ngoài mất máu liên tục, vòng sau đau hơn vòng trước."],
	["4. Tranh báu vật", "Cột sáng vàng báo dị bảo sắp hạ. Mỗi vùng đất còn có một báu vật riêng, xem trang bên."],
	["5. Tiểu Thế Giới", "Khoảng phút thứ 7, ba hồi chuông vang, không gian nứt ở chân Tiên Sơn. Qua phép thử của tàn hồn thì được truyền thừa. Sau rừng trúc phía tây còn một hang ẩn sau thác."],
	["6. Khinh công", "Nhảy thêm trên không để đạp gió, chạy thẳng vào vách để leo, chạy nhanh thì đạp được mặt nước. Không cần nút riêng."],
	["7. Đấu chiêu và hợp kỹ", "Hai tuyệt kỹ tung vào nhau thì đấu sức, bấm Đánh liên tục để đẩy. Tung hai tuyệt kỹ hợp nhau trong 6 giây thì chúng nhập làm một."],
	["8. Mang linh thạch về", "Linh thạch dùng ở Động Phủ. Thắng trận thì mang về, hoặc đứng 6 giây trong Cổng Truyền Tống để rút lui."]]
const LANDS := [
	[Vector2(-141, 0), "Kiếm Trủng", "phía tây", "Đứng 5 giây trên đàn kiếm để thu phục Bổn Mệnh Phi Kiếm: đòn thường mạnh hơn, phi kiếm tự bay ra giết địch."],
	[Vector2(141, 0), "Huyết Trì", "phía đông", "Tắm trong hồ máu thì tu vi tăng nhanh nhưng mất máu. Đứng 4 giây trên tế đàn để lấy Huyết Phách Châu: đánh trúng địch là hút máu."],
	[Vector2(0, 141), "Cổ Dược Viên", "phía nam", "Hái linh dược để hồi máu, tăng tu vi, hộ thể. Đủ ba gốc thì tới đan lô luyện Hoàn Hồn Đan, viên đan cứu mạng một lần."],
	[Vector2(0, -150), "Tiên Sơn", "phía bắc", "Hắc Diệm Hổ canh Bí Tàng. Hạ hổ rồi mở rương để lấy Hổ Phách Lệnh: mọi đòn mạnh thêm 18% và 25 linh thạch."]]
const KEYS := [
	["Đi, chạy", "W A S D", "Cần ảo bên trái"], ["Đánh", "Chuột trái", "Nút kiếm lớn"], ["Lướt né", "Shift", "Nút Lướt"],
	["Nhảy, bấm hai lần để ngự kiếm", "Phím cách", "Nút Nhảy"], ["Hai chiêu thường", "Q và E", "Nút Q, nút E"], ["Tuyệt kỹ", "R", "Nút R"],
	["Đổi bộ chiêu", "X", "Nút Bộ"], ["Thiền, độ kiếp", "F", "Nút Thiền"], ["Tỏa Thần Thức", "C", "Nút Thần Thức"], ["Hóa hình, đổi rồng hay hổ", "G, V", "Nút Hóa hình, Đổi hình"],
	["Chọn chiêu", "Tab", "Nút Chọn chiêu"], ["Bản đồ", "M", "Chạm bản đồ nhỏ"], ["Động Phủ (ngoài trận)", "O", "Nút Động Phủ"],
	["Đấu với bot", "B", "Nút Đấu với bot"], ["Đấu với bạn chung wifi", "P", "Nút Đấu với bạn"], ["Đồ họa, toàn màn hình", "F1, F11", "Nút Đồ họa"]]

const THANKS := [
	["Vách đá", "\"Cliff 1\" và \"Rockcliff\" của DJMaesen", "CC BY 4.0, đã chỉnh sửa"],
	["Bạch Hổ", "\"Running Tiger\" của Amil (francescolima74)", "CC BY 4.0, đã chỉnh sửa"],
	["Tùng cổ", "\"Bonsai\" của Vermos", "CC BY 4.0, đã chỉnh sửa"],
	["Phong Nhật", "\"Japanese Maple Tree\" của OliverMatheGames", "CC BY 4.0, đã chỉnh sửa"],
	["Liễu rủ", "\"Willow\" của evolveduk", "CC BY 4.0, đã chỉnh sửa"],
	["Đèn đá", "\"Japanese Toro\" của André Bernardo", "CC BY 4.0, đã chỉnh sửa"],
	["Sư tử đá", "\"stone_chinese_lion_small\" của Game industry veteran", "CC BY 4.0, đã chỉnh sửa"],
	["Đá tảng", "Mossy Rock Environment Pack, OpenGameArt", "CC0"],
	["Cây, động tác, nhân vật phụ", "Quaternius", "CC0"],
	["Đất, vải, trời", "Poly Haven", "CC0"],
	["Khuôn mặt nhân vật phụ", "MakeHuman Community", "CC0"],
	["Nhạc nền", "\"Lotus Pond\", \"Dragon Dance\" của BiteMe Games", "CC0"],
	["Phông chữ Charm", "The Charm Project Authors", "SIL Open Font License"],
	["Phần mềm làm game", "Godot Engine", "MIT, godotengine.org/license"],
	["Giấy phép CC BY 4.0", "creativecommons.org/licenses/by/4.0", "Nguyên văn giấy phép"]]

var player: Player
var hud: Hud
var page := 0
var _pic: Texture2D = BanDo.PIC


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func toggle() -> void:
	visible = not visible
	if visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		player.hold_attack = false
		queue_redraw()
	elif not hud.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func turn(i: int) -> void:
	page = posmod(i, PAGES.size())
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	accept_event()
	var p := Vector2.INF
	if e is InputEventScreenTouch and e.pressed:
		p = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		p = e.position
	if p == Vector2.INF:
		return
	for i in PAGES.size():
		if tab(i).has_point(p):
			turn(i)
			return
	if close().has_point(p) or not _box().has_point(p):
		toggle()


func _box() -> Rect2:
	var s := Vector2(minf(size.x - 40.0, 1060.0), minf(size.y - 24.0, 640.0))
	return Rect2((size - s) / 2.0, s)


func tab(i: int) -> Rect2:
	var b := _box()
	return Rect2(b.position.x + 210 + i * 178, b.position.y + 18, 168, 42)


func close() -> Rect2:
	var b := _box()
	return Rect2(b.end.x - 118, b.position.y + 18, 98, 42)


func _frame(r: Rect2, fill: Color, line: Color, w := 1) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = line
	s.set_border_width_all(w)
	s.set_corner_radius_all(9)
	draw_style_box(s, r)


func _say(p: Vector2, t: String, s: int, c: Color, w := -1.0, mid := false, font: Font = FONT) -> void:
	draw_string(font, p, t, HORIZONTAL_ALIGNMENT_CENTER if mid else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)


func _para(p: Vector2, t: String, s: int, w: float) -> void:
	draw_multiline_string(FONT, p, t, HORIZONTAL_ALIGNMENT_LEFT, w, s, 6, Color(1, 1, 1, 0.86))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.5))
	var b := _box()
	_frame(b, Color(0.05, 0.07, 0.09, 0.95), Color(GOLD, 0.6), 2)
	_say(b.position + Vector2(24, 52), "Cẩm nang", 38, Color(1, 0.92, 0.75), -1.0, false, BRUSH)
	for i in PAGES.size():
		_frame(tab(i), Color(GOLD, 0.30 if i == page else 0.04), Color(GOLD, 0.95 if i == page else 0.35), 2 if i == page else 1)
		_say(tab(i).position + Vector2(0, 27), PAGES[i], 17, Color(1, 0.94, 0.8, 1.0 if i == page else 0.65), 168, true)
	_frame(close(), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.35))
	_say(close().position + Vector2(0, 27), "Đóng", 16, Color.WHITE, 98, true)
	var o := b.position + Vector2(22, 80)
	var room := Vector2(b.size.x - 44, b.size.y - 102)
	match page:
		0: _play(o, room)
		1: _lands(o, room)
		2: _keys(o, room)
		3: _thanks(o, room)


func _play(o: Vector2, room: Vector2) -> void:
	var c := Vector2((room.x - 14) / 2.0, (room.y - 42) / 4.0)
	for i in PLAY.size():
		var r := Rect2(o + Vector2(i % 2 * (c.x + 14), i / 2 * (c.y + 14)), c)
		_frame(r, Color(GOLD, 0.05), Color(GOLD, 0.28))
		_say(r.position + Vector2(18, 28), PLAY[i][0], 19, Color(1.0, 0.88, 0.60))
		_para(r.position + Vector2(18, 54), PLAY[i][1], 16, c.x - 36)


## Mỗi vùng một mảnh cắt từ bản đồ lớn.
func _lands(o: Vector2, room: Vector2) -> void:
	var c := Vector2(room.x, (room.y - 36) / 4.0)
	for i in LANDS.size():
		var e: Array = LANDS[i]
		var r := Rect2(o + Vector2(0, i * (c.y + 12)), c)
		_frame(r, Color(GOLD, 0.05), Color(GOLD, 0.28))
		var px := _pic.get_width() / (BanDo.HALF * 2.0)
		var wide := 88.0
		var cut := Vector2(wide, wide * (c.y - 16) / 176.0) * px
		draw_texture_rect_region(_pic, Rect2(r.position + Vector2(8, 8), Vector2(176, c.y - 16)), Rect2(((e[0] as Vector2) + Vector2.ONE * BanDo.HALF) * px - cut / 2.0, cut))
		_say(r.position + Vector2(204, 40), e[1], 30, Color(1.0, 0.88, 0.60), -1.0, false, BRUSH)
		_say(r.position + Vector2(204, 64), e[2], 15, Color(1, 1, 1, 0.6))
		_para(r.position + Vector2(380, 34), e[3], 17, c.x - 400)


func _keys(o: Vector2, room: Vector2) -> void:
	var x := [18.0, room.x * 0.42, room.x * 0.70]
	_say(o + Vector2(x[1], 16), "Máy tính", 16, Color(1.0, 0.88, 0.60))
	_say(o + Vector2(x[2], 16), "Điện thoại", 16, Color(1.0, 0.88, 0.60))
	var h := (room.y - 28) / KEYS.size()
	for i in KEYS.size():
		var y := o.y + 28 + i * h
		if i % 2 == 0:
			draw_rect(Rect2(o.x, y, room.x, h), Color(GOLD, 0.06))
		for k in 3:
			_say(Vector2(o.x + float(x[k]), y + h / 2.0 + 6), KEYS[i][k], 17, Color(1, 1, 1, 0.92) if k == 0 else Color(0.80, 0.92, 1.0, 0.92))


func _thanks(o: Vector2, room: Vector2) -> void:
	var h := room.y / THANKS.size()
	for i in THANKS.size():
		var y := o.y + i * h
		if i % 2 == 0:
			draw_rect(Rect2(o.x, y, room.x, h), Color(GOLD, 0.06))
		_say(Vector2(o.x + 18, y + 30), THANKS[i][0], 17, Color(1.0, 0.88, 0.60))
		_say(Vector2(o.x + room.x * 0.27, y + 30), THANKS[i][1], 17, Color(1, 1, 1, 0.92))
		_para(Vector2(o.x + room.x * 0.735, y + 30), THANKS[i][2], 15, room.x * 0.26)
