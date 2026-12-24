class_name BangDongPhu
extends Control
## Động Phủ: xem linh thạch đã mang về, đổi đan phù cho trận sau, cơ duyên lâu dài và y phục.

const FONT := Hud.FONT
const GOLD := Hud.GOLD
const JADE := Color(0.52, 1.0, 0.86)
var home: DongPhu
var hud: Hud
var player: Player
var says := ""
var _spots := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func toggle() -> void:
	visible = not visible
	if visible:
		says = ""
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		player.hold_attack = false
	elif not hud.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func push(k: String) -> void:
	if k == "dong":
		toggle()
		return
	var had := home.stones
	says = home.buy(StringName(k))
	player.robe = DongPhu.ROBES[home.robe][2]
	player.hero.dye(player.robe)
	player.arena.sound("ngoc" if home.stones < had or says.begins_with("Đã khoác") else "fail", player.aim())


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
	var s := Vector2(minf(size.x - 40.0, 980.0), minf(size.y - 20.0, 668.0))
	return Rect2((size - s) / 2.0, s)


func _layout() -> void:
	_spots.clear()
	var b := _box()
	_spots["dong"] = Rect2(b.end.x - 118, b.position.y + 14, 100, 38)
	var row := func(keys: Array, y: float, h: float) -> void:
		var w := (b.size.x - 40.0 - 12.0 * (keys.size() - 1)) / keys.size()
		for i in keys.size():
			_spots[String(keys[i])] = Rect2(b.position.x + 20 + i * (w + 12.0), b.position.y + y, w, h)
	row.call(DongPhu.PACK.keys(), 138.0, 158.0)
	row.call(DongPhu.LUCK.keys(), 344.0, 104.0)
	row.call(DongPhu.ROBES.keys(), 496.0, 92.0)


func _text(p: Vector2, t: String, w: float, s: int, c: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(FONT, p, t, align, w, s, c)


func _card(k: String, on: bool, dim: bool, hue: Color) -> Rect2:
	var r: Rect2 = _spots[k]
	var f := StyleBoxFlat.new()
	f.bg_color = Color(hue, 0.26 if on else 0.07)
	f.border_color = Color(hue, 0.95 if on else (0.25 if dim else 0.50))
	f.set_border_width_all(2 if on else 1)
	f.set_corner_radius_all(10)
	draw_style_box(f, r)
	return r


## Viên linh thạch nhỏ cạnh con số.
func _gem(p: Vector2, k: float) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -9) * k, p + Vector2(6, -3) * k, p + Vector2(4, 8) * k, p + Vector2(-4, 8) * k, p + Vector2(-6, -3) * k]), JADE)
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -9) * k, p + Vector2(6, -3) * k, p + Vector2(0, 0) * k]), Color(0.9, 1.0, 0.97))


func _price(r: Rect2, k: StringName, y: float) -> void:
	var c := home.cost(k)
	var t := str(c)
	var p := Vector2(r.get_center().x - 12, r.position.y + y)
	_gem(p + Vector2(-10, -7), 1.0)
	draw_string(FONT, p + Vector2(4, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, JADE if home.stones >= c else Color(1.0, 0.62, 0.52))


func _draw() -> void:
	if _spots.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45))
	var b := _box()
	var f := StyleBoxFlat.new()
	f.bg_color = Color(0.05, 0.07, 0.09, 0.95)
	f.border_color = Color(GOLD, 0.6)
	f.set_border_width_all(2)
	f.set_corner_radius_all(12)
	draw_style_box(f, b)
	var d := _card("dong", false, false, GOLD)
	_text(Vector2(d.position.x, d.get_center().y + 6), "Đóng", d.size.x, 17, Color.WHITE)
	_text(b.position + Vector2(20, 52), "Động Phủ", 300, 34, Color(1, 0.92, 0.75), HORIZONTAL_ALIGNMENT_LEFT)
	_gem(b.position + Vector2(212, 40), 1.6)
	_text(b.position + Vector2(232, 50), "%d linh thạch" % home.stones, 300, 26, JADE, HORIZONTAL_ALIGNMENT_LEFT)
	_text(b.position + Vector2(20, 84), "Đã vào bí cảnh %d lần   ·   thắng %d   ·   thoát qua cổng %d   ·   tổng cộng %d linh thạch" % [home.games, home.wins, home.exits, home.total], b.size.x - 40, 15, Color(1, 1, 1, 0.62), HORIZONTAL_ALIGNMENT_LEFT)
	_text(b.position + Vector2(20, 124), "Đan phù mang vào trận sau, dùng một lần", 600, 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for k: StringName in DongPhu.PACK:
		var e: Array = DongPhu.PACK[k]
		var on := home.has(k)
		var r := _card(String(k), on, home.stones < e[1], JADE if on else GOLD)
		_text(r.position + Vector2(8, 32), e[0], r.size.x - 16, 20, Color.WHITE)
		draw_multiline_string(FONT, r.position + Vector2(12, 60), e[2], HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 24, 15, 3, Color(1, 1, 1, 0.75))
		if on:
			_text(r.position + Vector2(8, 142), "Đã sẵn sàng", r.size.x - 16, 18, JADE)
		else:
			_price(r, k, 143.0)
	_text(b.position + Vector2(20, 330), "Cơ duyên, đổi một lần dùng mãi", 600, 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for k: StringName in DongPhu.LUCK:
		var e: Array = DongPhu.LUCK[k]
		var on := home.has(k)
		var r := _card(String(k), on, home.stones < e[1], JADE if on else GOLD)
		_text(r.position + Vector2(8, 30), e[0], r.size.x - 16, 20, Color.WHITE)
		_text(r.position + Vector2(8, 56), e[2], r.size.x - 16, 15, Color(1, 1, 1, 0.75))
		if on:
			_text(r.position + Vector2(8, 90), "Đã có", r.size.x - 16, 18, JADE)
		else:
			_price(r, k, 91.0)
	_text(b.position + Vector2(20, 482), "Y phục, chỉ đổi màu áo", 600, 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for k: StringName in DongPhu.ROBES:
		var e: Array = DongPhu.ROBES[k]
		var worn := home.robe == k
		var r := _card(String(k), worn, home.stones < e[1] and not home.has(k), JADE if worn else GOLD)
		draw_circle(r.position + Vector2(28, 30), 13, e[2], true, -1.0, true)
		draw_arc(r.position + Vector2(28, 30), 13, 0, TAU, 32, Color(0, 0, 0, 0.5), 1.5, true)
		_text(r.position + Vector2(46, 37), e[0], r.size.x - 52, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		if worn or home.has(k):
			_text(r.position + Vector2(8, 76), "Đang mặc" if worn else "Bấm để mặc", r.size.x - 16, 16, JADE if worn else Color(1, 1, 1, 0.75))
		else:
			_price(r, k, 77.0)
	_text(Vector2(b.position.x + 20, b.end.y - 22), says if says != "" else "Linh thạch nhặt trong bí cảnh. Thắng trận hoặc thoát qua Cổng Truyền Tống thì mang về đủ, gục thì mất phần lớn", b.size.x - 40, 16, Color(1.0, 0.86, 0.62) if says != "" else Color(1, 1, 1, 0.6))
