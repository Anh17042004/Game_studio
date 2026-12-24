class_name BangChieu
extends Control
## Bảng chọn chiêu để thử: bấm một chiêu là mang ngay vào ô, không cần chạy tới ngọc giản.

const FONT := Hud.FONT
const GOLD := Hud.GOLD
const COLS := 10
var player: Player
var hud: Hud
var slot := &"skill1"               # chiêu thường bấm vào sẽ vào ô này
var over := &""
var _cells := {}                    # chiêu -> khung


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func toggle() -> void:
	if not visible and player.dead:
		return
	visible = not visible
	over = &""
	if visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		player.hold_attack = false
	elif not hud.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func put(id: StringName, b: StringName) -> void:
	if Spells.LIST[id].has("ult"):
		b = &"skill3"
	elif b == &"skill3":
		return
	if player.can_learn(b, id):
		player.learn(b, id)
	player.arena.sound("ngoc", player.aim())
	if player.arena.live:              # đang đánh nhau: chọn xong là quay lại ngay
		hud.note("Đã đổi sang %s" % Spells.LIST[id]["name"])
		if visible:
			toggle()
	else:
		player.cd[b] = 0.0


func _box() -> Rect2:
	var w := minf(size.x - 40.0, 1160.0)
	var h := minf(size.y - 24.0, 690.0)
	return Rect2((size - Vector2(w, h)) / 2.0, Vector2(w, h))


func _pill(i: int) -> Rect2:
	var b := _box()
	return Rect2(b.position.x + 300 + i * 96, b.position.y + 14, 88, 34)


func _close() -> Rect2:
	var b := _box()
	return Rect2(b.end.x - 118, b.position.y + 14, 100, 34)


func _layout() -> void:
	_cells.clear()
	var b := _box()
	var w := (b.size.x - 36.0) / COLS
	var ults := Spells.ORDER.filter(func(id: StringName) -> bool: return Spells.LIST[id].has("ult")).size()
	var rows := ceilf(ults / float(COLS)) + ceilf((Spells.ORDER.size() - ults) / float(COLS))
	var h := (b.size.y - 172.0) / rows
	var y := b.position.y + 82.0
	for ult: bool in [false, true]:
		var i := 0
		for id in Spells.ORDER:
			if Spells.LIST[id].has("ult") == ult:
				_cells[id] = Rect2(b.position.x + 18 + i % COLS * w, y + i / COLS * h, w - 6, h - 6)
				i += 1
		y += ceilf(i / float(COLS)) * h + 28.0


func _gui_input(e: InputEvent) -> void:
	accept_event()
	if e is InputEventScreenTouch:       # điện thoại: chạm như bấm chuột trái
		if not e.pressed:
			return
		var m := InputEventMouseButton.new()
		m.button_index = MOUSE_BUTTON_LEFT
		m.pressed = true
		m.position = e.position
		e = m
	if e is InputEventMouse:
		over = &""
		for id: StringName in _cells:
			if (_cells[id] as Rect2).has_point(e.position):
				over = id
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT and (_close().has_point(e.position) or not _box().has_point(e.position)):
			toggle()
		elif _pill(0).has_point(e.position):
			slot = &"skill1"
		elif _pill(1).has_point(e.position):
			slot = &"skill2"
		elif over != &"" and e.button_index == MOUSE_BUTTON_LEFT:
			put(over, slot)
		elif over != &"" and e.button_index == MOUSE_BUTTON_RIGHT:
			put(over, &"skill2")


func _process(_dt: float) -> void:
	if visible and player.dead:
		toggle()
	if visible:
		queue_redraw()


func _say(p: Vector2, t: String, s: int, c: Color, w := -1.0, mid := false) -> void:
	draw_string(FONT, p, t, HORIZONTAL_ALIGNMENT_CENTER if mid else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)


func _frame(r: Rect2, fill: Color, line: Color, thick := 1) -> void:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = line
	b.set_border_width_all(thick)
	b.set_corner_radius_all(8)
	draw_style_box(b, r)


func _draw() -> void:
	_layout()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.35 if player.arena.live else 0.0, 0, 0, 0.35))
	var b := _box()
	_frame(b, Color(0.05, 0.07, 0.09, 0.93), Color(GOLD, 0.6), 2)
	_say(b.position + Vector2(20, 40), "Bảng chọn chiêu", 24, Color(1, 0.92, 0.75))
	_say(b.position + Vector2(510, 37), "Trận vẫn đang chạy! Chọn nhanh một chiêu" if player.arena.live else "Đang xếp bộ %d. Nút Đổi bộ để xếp bộ kia" % (2 if player.second else 1), 15, Color(1.0, 0.62, 0.45) if player.arena.live else Color(1, 1, 1, 0.75))
	for i in 2:
		var on: bool = slot == [&"skill1", &"skill2"][i]
		_frame(_pill(i), Color(GOLD, 0.28 if on else 0.05), Color(GOLD, 0.95 if on else 0.35), 2 if on else 1)
		_say(_pill(i).position + Vector2(0, 23), ["Vào ô Q", "Vào ô E"][i], 15, Color(1, 1, 1, 1.0 if on else 0.6), 88, true)
	_frame(_close(), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.35))
	_say(_close().position + Vector2(0, 23), "Đóng", 15, Color.WHITE, 100, true)
	var head := {false: "Chiêu thường", true: "Tuyệt kỹ (luôn vào ô R)"}
	var seen := {}
	for id: StringName in _cells:
		var info: Dictionary = Spells.LIST[id]
		var r: Rect2 = _cells[id]
		var c: Color = info["color"]
		var ult := info.has("ult")
		if not seen.has(ult):
			seen[ult] = true
			_say(r.position + Vector2(2, -8), head[ult], 15, Color(GOLD, 0.95))
		var key := ""
		for k: Array in [[&"skill1", "Q"], [&"skill2", "E"], [&"skill3", "R"]]:
			if player.slots[k[0]] == id:
				key = k[1]
		_frame(r, Color(c, 0.24 if id == over else (0.16 if key != "" else 0.06)), Color(c, 1.0 if key != "" else (0.8 if id == over else 0.28)), 2 if key != "" else 1)
		var side := minf(r.size.y - 34.0, 46.0)
		draw_texture_rect(info["icon"], Rect2(r.position + Vector2((r.size.x - side) / 2.0, 7), Vector2.ONE * side), false, c.lerp(Color.WHITE, 0.25))
		var fs := 13
		while fs > 9 and FONT.get_string_size(info["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 6.0:
			fs -= 1
		_say(Vector2(r.position.x, r.end.y - 9), info["name"], fs, Color(1, 1, 1, 0.92), r.size.x, true)
		var wait: float = player.rest.get(id, 0.0) if key == "" else player.cd[player.slots.find_key(id)]
		if wait > 0.0:
			_say(r.position + Vector2(0, 19), "%.0f giây" % ceilf(wait), 13, Color(1.0, 0.62, 0.45), r.size.x - 6, false) if key == "" else _say(r.position + Vector2(28, 19), "%.0f giây" % ceilf(wait), 13, Color(1.0, 0.62, 0.45))
		if key != "":
			draw_circle(r.position + Vector2(14, 14), 10, Color(GOLD, 0.95))
			_say(r.position + Vector2(4, 19), key, 13, Color(0.08, 0.06, 0.03), 20, true)
	var line := "Bấm chiêu để mang vào ô" + ("" if hud.touch_mode else ", bấm chuột phải để vào thẳng ô E. Phím Tab để đóng bảng rồi thử.")
	if over != &"":
		line = "%s (%s): %s" % [Spells.LIST[over]["name"], Spells.LIST[over]["he"], Spells.LIST[over]["say"]]
		var kin := HopKy.partner(over)
		if not kin.is_empty():
			line += ". Hợp kỹ với " + Spells.LIST[kin[0]]["name"]
	_say(Vector2(b.position.x + 20, b.end.y - 14), line, 16, Color(1, 0.95, 0.85), b.size.x - 40)
