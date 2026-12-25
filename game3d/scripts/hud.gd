class_name Hud
extends Control
## Nút bấm trên màn hình: cần ảo trái, 6 nút phải, vùng trống để xoay camera. Mỗi ngón tay theo dõi riêng.

const GOLD := Color(0.86, 0.72, 0.45)
const FONT := preload("res://fonts/BeVietnamPro-SemiBold.ttf")
## tên: [khoảng cách tới góc phải dưới, bán kính, phím]
const BUTTONS := {
	&"attack": [Vector2(145, 135), 72.0, ""],
	&"dash": [Vector2(318, 108), 44.0, "Shift"],
	&"jump": [Vector2(418, 80), 38.0, "Cách"],
	&"skill1": [Vector2(290, 233), 50.0, "Q"],
	&"skill2": [Vector2(190, 315), 50.0, "E"],
	&"skill3": [Vector2(65, 305), 50.0, "R"],
	&"swap": [Vector2(404, 192), 34.0, "X"],
	&"thien": [Vector2(512, 150), 34.0, "F"],
	&"long": [Vector2(404, 300), 40.0, "G"],
	&"form": [Vector2(494, 300), 27.0, "V"],
	&"scan": [Vector2(600, 196), 31.0, "C"],
}
const ICONS := {
	&"attack": preload("res://ui/slash.svg"), &"dash": preload("res://ui/dash.svg"), &"jump": preload("res://ui/jump.svg"),
	&"skill1": preload("res://ui/hoa.svg"), &"skill2": preload("res://ui/kim.svg"), &"skill3": preload("res://ui/cu_chuong.svg"), &"swap": preload("res://ui/doi_bo.svg"), &"thien": preload("res://ui/thien.svg"), &"scan": preload("res://ui/than_thuc.svg"), &"long": preload("res://ui/thanh_long.svg"), &"form": preload("res://ui/bach_ho.svg"),
}
const TITAN := {&"attack": "Nện", &"dash": "Húc", &"jump": "Giậm trời"}
const LOI := preload("res://ui/loi_kiep.svg")
const DRAGON := {&"attack": "Long tức", &"dash": "Lao húc", &"skill3": "Vạn lôi", &"jump": "Bay lên", &"long": "Thu hình"}
const TIGER := {&"attack": "Cào", &"dash": "Vồ", &"skill3": "Hổ khiếu", &"jump": "Nhảy", &"long": "Thu hình"}
const BRUSH := preload("res://fonts/Charm-Bold.ttf")
const QUALITY := ["Thấp", "Vừa", "Cao"]

signal quality_changed(q: int)
signal film_changed(k: int)
signal music_changed(on: bool)
const FILM := ["Đủ", "Ngắn", "Tắt"]

var player: Player
var duel: Match
var panel: BangChieu
var room: BangPhong
var map: BanDo
var cinema: CanhPhim
var cave: BangDongPhu
var lands: DaiLuc
var guide: CamNang
var meter: DoMay
var net: Mang
var music: Nhac
var _hurt := 0.0
var _shown := Player.MAX_HP                # máu hiển thị, tụt chậm hơn máu thật
var _see := {}                     # bot nào đang nhìn thấy được
var _see_t := 0.0
var rig: CameraRig
var touch_mode := false
var quality := 2
var stick := Vector2.ZERO
var _stick_id := -1
var _stick_from := Vector2.ZERO
var _look := {}                 # ngón đang xoay camera -> vị trí
var _held := {}                 # ngón -> nút
var _flash := {}
var _pinch := 0.0
var _note := ""
var near := &""                    # ngọc giản đang đứng cạnh
var _note_t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_mode = DisplayServer.is_touchscreen_available()
	player.wounded.connect(func(d: float) -> void: _hurt = minf(_hurt + 0.35 + d * 0.012, 1.0))


func at(b: StringName) -> Vector2:
	return size - (BUTTONS[b][0] as Vector2)


## Nút Thiền: ẩn khi đấu với bạn, khi đã tới Nguyên Anh và lúc đang độ kiếp.
func _thien() -> bool:
	return not duel.solo and player.realm < 3 and player.kiep.is_empty() and not player.dead


## Nút nào không dùng được lúc này thì giấu đi cho gọn.
func _hidden(b: StringName) -> bool:
	if player.long != null:
		return not DRAGON.has(b)
	if player.ho != null:
		return not TIGER.has(b)
	return (b == &"scan" and duel.solo) or (b == &"thien" and not _thien()) or (b in [&"long", &"form"] and not player.can_long())


func _quality_rect() -> Rect2:
	return Rect2(size.x - 176, 18, 158, 40)


func _match_rect() -> Rect2:
	return Rect2(size.x - 176, 66, 158, 40)


func _panel_rect() -> Rect2:
	return Rect2(size.x - 176, 114, 158, 40)


func _friend_rect() -> Rect2:
	return Rect2(size.x - 176, 162, 158, 40)


func _film_rect() -> Rect2:
	return Rect2(size.x - 176, 210, 158, 40)


func _music_rect() -> Rect2:
	return Rect2(size.x - 176, 258, 158, 40)


func _guide_rect() -> Rect2:
	return Rect2(22, 212, 148, 38)


func _lands_rect() -> Rect2:
	return Rect2(22, 258, 148, 38)


func _cave_rect() -> Rect2:
	return Rect2(size.x - 176, 306, 158, 40)


func next_music() -> void:
	music.turn(not music.on)
	note("Đã bật nhạc nền" if music.on else "Đã tắt nhạc nền")
	music_changed.emit(music.on)


## Màn đấu chiêu quay đủ cảnh, chỉ quay ngang, hay giữ nguyên camera sau lưng.
func next_film() -> void:
	var c := player.arena.spells.clash
	c.film = (c.film + 1) % 3
	note(["Đấu chiêu quay đủ cảnh như phim", "Đấu chiêu chỉ quay góc ngang", "Đấu chiêu giữ camera sau lưng"][c.film], 2.4)
	film_changed.emit(c.film)


## Nút Đấu lại giữa màn hình kết quả.
func again() -> void:
	if duel.solo:
		if net.linked():
			net.set_ready(not net.ready_me)
		else:
			duel.stop()
	else:
		duel.start()
		_curtain(false)


## Kéo màn mở đầu trận.
func _curtain(whole: bool) -> void:
	if cinema != null and DisplayServer.get_name() != "headless":       # chạy thử không màn hình thì vào thẳng trận
		cinema.stop()
		cinema.open(whole)


func toggle_match() -> void:
	if duel.result != "":
		duel.stop()
		note("Đã về bãi tập" + (", hai bạn vẫn ở chung phòng" if net.linked() else ""))
	elif duel.running and duel.result == "":
		duel.stop()
		note("Đã thoát trận, về bãi tập")
	else:
		duel.start()
		_curtain(true)


func fire(b: StringName) -> void:
	_flash[b] = 1.0
	if b == &"form":
		if not _hidden(b):
			player.form = &"ho" if player.form == &"long" else &"long"
			player.arena.sound("ngoc", player.aim(), 1.1)
			note("Bấm nút Hóa hình để thành %s" % ("Bạch Hổ" if player.form == &"ho" else "Thanh Long"))
		return
	if b == &"swap":
		if player.swap_set():
			player.arena.sound("ngoc", player.aim(), 1.2)
			note("Bộ %d: %s, %s, %s" % [2 if player.second else 1, Spells.LIST[player.slots[&"skill1"]]["name"], Spells.LIST[player.slots[&"skill2"]]["name"], Spells.LIST[player.slots[&"skill3"]]["name"]], 1.6)
		return
	if near != &"" and player.can_learn(b, near):
		player.learn(b, near)
		player.arena.sound("ngoc", player.aim())
		note("Đã học %s. Bấm lần nữa để dùng" % Spells.LIST[near]["name"], 2.4)
	else:
		var was := player.flying
		player.hold(b)
		player.press(b)
		if player.flying and not was:
			note("Giữ Nhảy để bay lên, chạm nhẹ để đáp xuống")


func note(t: String, long := 1.8) -> void:
	_note = t
	_note_t = long


func next_quality() -> void:
	quality = (quality + 1) % 3
	quality_changed.emit(quality)


func _input(e: InputEvent) -> void:
	if (panel != null and panel.visible) or (room != null and room.visible) or (cave != null and cave.visible) or (guide != null and guide.visible) or (lands != null and lands.visible) or (meter != null and meter.visible):
		if e is InputEventScreenTouch and not e.pressed:
			_up(e.index)                 # nhấc ngón lúc bảng đang mở: vẫn phải thả cần và nút
		return
	if e is InputEventScreenTouch:
		touch_mode = true
		if e.pressed:
			_down(e.index, e.position)
		else:
			_up(e.index)
	elif e is InputEventScreenDrag:
		_drag(e.index, e.position, e.relative)


func _down(id: int, p: Vector2) -> void:
	if player.clash:
		player.press(&"attack")         # đang đấu chiêu: chạm chỗ nào cũng là dồn sức
		return
	if map != null and map.hit(p):
		map.toggle()
		return
	if cinema != null and cinema.on:
		cinema.skip()
		return
	if _quality_rect().has_point(p):
		next_quality()
		return
	if meter != null and Rect2(10, 10, 150, 34).has_point(p) and not duel.solo:
		meter.toggle()
		get_viewport().set_input_as_handled()
		return
	if duel.result != "" and _again_rect().has_point(p):
		again()
		return
	if _match_rect().has_point(p):
		toggle_match()
		return
	if _friend_rect().has_point(p) and room != null and not duel.running:
		room.toggle()
		get_viewport().set_input_as_handled()
		return
	if _film_rect().has_point(p) and not duel.running:
		next_film()
		return
	if _music_rect().has_point(p) and not duel.running:
		next_music()
		return
	if cave != null and _cave_rect().has_point(p) and not duel.running:
		cave.toggle()
		get_viewport().set_input_as_handled()
		return
	if guide != null and _guide_rect().has_point(p) and not duel.running:
		guide.toggle()
		get_viewport().set_input_as_handled()
		return
	if lands != null and _lands_rect().has_point(p) and not duel.running:
		lands.toggle()
		get_viewport().set_input_as_handled()
		return
	if _panel_rect().has_point(p):
		panel.toggle()
		get_viewport().set_input_as_handled()       # đừng để chính cú chạm này đóng bảng lại
		return
	for b: StringName in BUTTONS:
		if _hidden(b):
			continue
		if p.distance_to(at(b)) < BUTTONS[b][1] * 1.12:
			_held[id] = b
			if b == &"attack":
				player.hold_attack = true
			fire(b)
			return
	if p.x < size.x * 0.42 and p.y > size.y * 0.25 and _stick_id < 0:
		_stick_id = id
		_stick_from = p
		stick = Vector2.ZERO
	else:
		_look[id] = p
		_pinch = 0.0


func _up(id: int) -> void:
	if id == _stick_id:
		_stick_id = -1
		stick = Vector2.ZERO
	_look.erase(id)
	if _held.get(id, &"") == &"jump":
		player.release_jump()
	if _held.get(id, &"") == &"attack":
		player.hold_attack = false
	player.release(_held.get(id, &""))
	_held.erase(id)


func _drag(id: int, p: Vector2, rel: Vector2) -> void:
	if id == _stick_id:
		stick = ((p - _stick_from) / 78.0).limit_length(1.35)
	elif _look.has(id):
		_look[id] = p
		if _look.size() == 2:
			var k: Array = _look.values()
			var d: float = (k[0] as Vector2).distance_to(k[1])
			if _pinch > 0.0:
				rig.add_zoom((_pinch - d) * 0.012)
			_pinch = d
		else:
			rig.look(rel * 0.0052)
	elif _held.get(id, &"") == &"attack" or (player.charge != &"" and _held.get(id, &"") == player.charge):
		rig.look(rel * 0.0052)      # giữ nút đánh rồi kéo để vừa đánh vừa xoay


func _process(dt: float) -> void:
	modulate.a = 1.0 - 0.80 * smoothstep(0.2, 1.0, player.hero._view)      # đang ngắm cảnh thì nút lùi về sau
	if map != null:
		map.modulate.a = modulate.a
	for b: StringName in _flash:
		_flash[b] = maxf(_flash[b] - dt * 5.0, 0.0)
	_note_t = maxf(_note_t - dt, 0.0)
	_hurt = maxf(_hurt - dt * 1.8, 0.0)
	_shown = move_toward(_shown, player.hp, dt * 160.0) if _shown > player.hp else player.hp
	near = &""
	for j in player.arena.jades:
		if j.visible and not player.dead and j.global_position.distance_to(player.aim()) < 1.75:
			near = j.id
	_see_t -= dt
	if _see_t <= 0.0:
		_see_t = 0.15
		_look_for_bots()
	if quality > 0 or Engine.get_process_frames() % 2 == 0:      # đồ họa thấp: nút bấm vẽ lại nửa nhịp cho nhẹ
		queue_redraw()


## Linh lực giữ hình rồng và độ lành của vảy ngược.
func _draw_dragon(x: HoaLong) -> void:
	var o := Vector2(size.x / 2 - 150, size.y - 126)
	_text(o + Vector2(150, -8), "Linh lực giữ hình rồng", 17, HoaLong.JADE)
	draw_rect(Rect2(o, Vector2(300, 9)), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(o, Vector2(300.0 * x.qi / HoaLong.QI, 9)), HoaLong.JADE if x.qi > 25.0 or fmod(x.now, 0.5) < 0.3 else Color(1, 0.5, 0.4))
	if x.scale_hp < HoaLong.SCALE - 1.0:
		draw_rect(Rect2(o + Vector2(0, 13), Vector2(300, 5)), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(o + Vector2(0, 13), Vector2(300.0 * maxf(x.scale_hp, 0.0) / HoaLong.SCALE, 5)), GOLD)
		_text(o + Vector2(150, 34), "Vảy ngược bị đánh trúng, bay cao lên!", 15, GOLD)


## Chỉ hiện tên người đang thực sự nhìn thấy, không lộ qua tường.
func _look_for_bots() -> void:
	_see.clear()
	var space := rig.get_world_3d().direct_space_state
	for b: Player in duel.foes():
		if b.alive() and b.global_position.distance_to(rig.cam.global_position) < (6.0 if player.blind_t > 0.0 else 60.0) and space.intersect_ray(PhysicsRayQueryParameters3D.create(rig.cam.global_position, b.aim() + Vector3.UP * 0.4, 1)).is_empty() or (b.alive() and b.seen_t > 0.0):
			_see[b] = true


## Vẽ xen kẽ hình, biểu tượng và chữ thì mỗi lần đổi là một lệnh vẽ riêng, cả màn hình tới hơn trăm lệnh.
## Vì vậy lúc chơi chỉ ghi lại, cuối cùng vẽ hết biểu tượng, rồi tới chữ xếp theo cỡ.
var _late := false
var _icons := []                   # [ảnh, khung, màu]
var _over := []                    # lớp tối phủ trên biểu tượng: [tâm, bán kính, phần còn phải chờ]
var _words := {}                   # cỡ chữ -> [[chỗ, chữ, màu, căn lề]]
var _shapes: ImageTexture
const TILE := 192

func _flush() -> void:
	_late = false
	for i: Array in _icons:
		draw_texture_rect(i[0], i[1], false, i[2])
	for o: Array in _over:
		if o[2] > 0.0:
			draw_arc(o[0], o[1], -PI / 2, -PI / 2 + TAU * o[2], 40, Color(0, 0, 0, 0.5), 9.0, true)
		else:
			_disc(o[0], o[1], Color(0.03, 0.04, 0.06, 0.55))
	for s: int in _words:
		for w: Array in _words[s]:
			draw_string_outline(FONT, w[0], w[1], w[3], 900.0, s, 5, Color(0, 0, 0, 0.55 * w[2].a))
		for w: Array in _words[s]:
			draw_string(FONT, w[0], w[1], w[3], 900.0, s, w[2])
	_icons.clear()
	_over.clear()
	_words.clear()


## Một tờ ảnh gồm hình tròn đặc và ba vòng tròn nét mảnh, vừa, dày: vẽ bao nhiêu nút cũng gộp được một lệnh.
const WIDE := [0.0, 0.035, 0.065, 0.11]
func _sheet() -> ImageTexture:
	if _shapes == null:
		var im := Image.create(TILE * 4, TILE, false, Image.FORMAT_RGBA8)
		for k in 4:
			for y in TILE:
				for x in TILE:
					var d := Vector2(x + 0.5 - TILE * 0.5, y + 0.5 - TILE * 0.5).length()
					var r := TILE * 0.5 / 1.1            # chừa lề cho nét vẽ
					var a := clampf(r - d + 0.5, 0.0, 1.0) if k == 0 else clampf(r * WIDE[k] * 0.5 - absf(d - r) + 0.5, 0.0, 1.0)
					im.set_pixel(k * TILE + x, y, Color(1, 1, 1, a))
		_shapes = ImageTexture.create_from_image(im)
	return _shapes


func _disc(p: Vector2, r: float, c: Color) -> void:
	draw_texture_rect_region(_sheet(), Rect2(p - Vector2.ONE * r * 1.1, Vector2.ONE * r * 2.2), Rect2(0, 0, TILE, TILE), c)


func _hoop(p: Vector2, r: float, c: Color, wide: float) -> void:
	var k := 1 if wide / r < 0.05 else (2 if wide / r < 0.088 else 3)
	draw_texture_rect_region(_sheet(), Rect2(p - Vector2.ONE * r * 1.1, Vector2.ONE * r * 2.2), Rect2(k * TILE, 0, TILE, TILE), c)


func _text(p: Vector2, t: String, s: int, c: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	if _late:
		var at_ := p - Vector2(450.0 if align == HORIZONTAL_ALIGNMENT_CENTER else 0.0, 0)
		if not _words.has(s):
			_words[s] = []
		_words[s].append([at_, t, c, align])
		return
	var w := 900.0
	var o := p - Vector2(w / 2 if align == HORIZONTAL_ALIGNMENT_CENTER else 0.0, 0)
	draw_string_outline(FONT, o, t, align, w, s, 5, Color(0, 0, 0, 0.55 * c.a))
	draw_string(FONT, o, t, align, w, s, c)


func _draw() -> void:
	var fight := player.arena.spells.clash
	if fight.on:
		_draw_clash(fight)
		return
	if cinema != null and cinema.on and cinema.rig.film_k >= 1.0:
		_draw_curtain()
		return
	if duel.result != "":
		_draw_result()
		var g := _match_rect()
		draw_style_box(_box(), g)
		_text(g.get_center() + Vector2(0, 6), "Về bãi tập" + ("" if touch_mode else "  (B)"), 16, Color(1, 0.90, 0.68, 0.95))
		return
	_late = true
	if not duel.running:                   # ở bãi tập cũng cần dấu chỉ đường khi đang trong Tiểu Thế Giới
		_draw_marks(player.arena.dong.marks() if player.arena.dong.guest == player else player.arena.tg.marks() + player.arena.dong.marks())
	for b: StringName in BUTTONS:
		if _hidden(b):
			continue
		var p := at(b)
		var r: float = BUTTONS[b][1]
		var f: float = _flash.get(b, 0.0)
		var on := _held.values().has(b)
		_disc(p, r, Color(0.05, 0.07, 0.09, 0.55 if on else 0.42))
		_hoop(p, r, Color(GOLD, 0.55 + 0.45 * f), 2.0 + 2.0 * f)
		if b == &"skill3" and player.cd[b] <= 0.0:
			_hoop(p, r + 4.0, Color(GOLD, 0.35 + 0.25 * sin(Time.get_ticks_msec() * 0.004)), 5.0)
		var k := r * (0.98 - 0.08 * f)
		var icon: Texture2D = ICONS[b]
		var hue := Color.WHITE
		if b == &"long":
			var tiger: bool = player.ho != null or (player.long == null and player.form == &"ho")
			var glow: Color = HoaHo.ICE if tiger else HoaLong.JADE
			icon = ICONS[&"form"] if tiger else ICONS[b]
			hue = glow.lerp(Color.WHITE, 0.25)
			if player.cd[b] <= 0.0 and not player.beast():
				_hoop(p, r + 4.0, Color(glow, 0.40 + 0.30 * sin(Time.get_ticks_msec() * 0.005)), 5.0)
		if b == &"form":
			icon = ICONS[&"long"] if player.form == &"ho" else ICONS[b]
			hue = Color(1, 1, 1, 0.8)
		if player.beast() and b == &"skill3":
			icon = LOI if player.long != null else ICONS[&"form"]
			hue = Color(0.72, 0.95, 1.0)
		elif player.slots.has(b):
			icon = Spells.LIST[player.slots[b]]["icon"]
			hue = (Spells.LIST[player.slots[b]]["color"] as Color).lerp(Color.WHITE, 0.25)
			if near != &"" and player.can_learn(b, near):
				var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
				_hoop(p, r + 6.0 + beat * 4.0, Color(Spells.LIST[near]["color"], 0.9 - beat * 0.4), 4.0)
		var cooling: bool = player.full_cd(b) > 1.0 and player.cd.get(b, 0.0) > 0.0
		_icons.append([icon, Rect2(p - Vector2.ONE * k / 2, Vector2.ONE * k), Color(hue, 0.18 if cooling else 0.95)])
		if b == &"thien":
			var ripe := player.arena.tu.full(player)
			if ripe:
				var glow := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.007)
				var c: Color = TuLuyen.TINT[player.realm + 1]
				_disc(p, r + 4.0, Color(c, 0.14 + 0.18 * glow))
				_hoop(p, r + 6.0 + 4.0 * glow, Color(c, 0.95 - 0.4 * glow), 4.0)
			_text(p + Vector2(0, r + 18), ("Xem độ kiếp" if player.realm < 0 else ("Độ kiếp" if ripe else ("Đứng dậy" if player.sit else "Thiền"))) + ("" if touch_mode else "  F"), 14, Color(1, 1, 1, 0.9 if ripe else 0.75))
			continue
		if not player.beast() and player.locked(b):
			_over.append([p, r, 0.0])
			_text(p + Vector2(0, 6), "Kim Đan", 15, Color(1.0, 0.82, 0.50, 0.95))
			continue
		if b == &"swap":
			_text(p + Vector2(0, r + 18 if not touch_mode else r + 16), ("Bộ %d" % (2 if player.second else 1)) + ("" if touch_mode else "  X"), 14, Color(1, 1, 1, 0.75))
			continue
		var full := player.full_cd(b)
		var left: float = player.cd.get(b, 0.0)
		if left > 0.0 and full > 1.0:
			_over.append([p, r - 5, left / full])
			_text(p + Vector2(0, 9), "%.1f" % left, 24, Color.WHITE)
		elif player.long != null:
			_text(p + Vector2(0, r + 18), DRAGON[b], 15, HoaLong.JADE)
		elif player.ho != null:
			_text(p + Vector2(0, r + 18), TIGER[b], 15, HoaHo.ICE)
		elif b == &"scan":
			_text(p + Vector2(0, r + 18), "Thần Thức" + ("" if touch_mode else "  C"), 13, Color(1, 1, 1, 0.8))
		elif b == &"form":
			_text(p + Vector2(0, r + 18), "Đổi hình" + ("" if touch_mode else "  V"), 13, Color(1, 1, 1, 0.75))
		elif b == &"long":
			_text(p + Vector2(0, r + 18), ("Hóa hổ" if player.form == &"ho" else "Hóa rồng") + ("" if touch_mode else "  G"), 14, HoaHo.ICE if player.form == &"ho" else HoaLong.JADE)
		elif player.titan_t > 0.0 and TITAN.has(b):
			_text(p + Vector2(0, r + 18), TITAN[b], 15, GOLD)
		elif not touch_mode and BUTTONS[b][2] != "":
			_text(p + Vector2(0, r + 18), BUTTONS[b][2], 14, Color(1, 1, 1, 0.65))
	_draw_fuse()
	if player.charge != &"":
		_draw_charge(at(player.charge), BUTTONS[player.charge][1])
	if touch_mode:
		var c := _stick_from if _stick_id >= 0 else Vector2(165, size.y - 165)
		_disc(c, 78, Color(0.05, 0.07, 0.09, 0.28))
		_hoop(c, 78, Color(GOLD, 0.9 if stick.length() > 0.95 else 0.4), 2.0)
		_disc(c + stick.limit_length(1.0) * 62, 30, Color(1, 1, 1, 0.45))
	_draw_match()
	var q := _quality_rect()
	draw_style_box(_box(), q)
	_text(q.get_center() + Vector2(0, 6), "Đồ họa: " + QUALITY[quality], 16, Color(1, 1, 1, 0.9))
	_text(Vector2(20, 34), ("%d hình/giây" + ("" if duel.solo else ("  ·  Đo máy" if touch_mode else "  ·  Đo máy (F4)"))) % Engine.get_frames_per_second(), 16, Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_LEFT)
	var g := _match_rect()
	draw_style_box(_box(), g)
	_text(g.get_center() + Vector2(0, 6), ("Thoát trận" if duel.running and duel.result == "" else ("Về bãi tập" if duel.solo or duel.result != "" else "Đấu với bot")) + ("" if touch_mode else "  (B)"), 16, Color(1, 0.90, 0.68, 0.95))
	var w := _panel_rect()
	draw_style_box(_box(), w)
	_text(w.get_center() + Vector2(0, 6), "Chọn chiêu" + ("" if touch_mode else "  (Tab)"), 16, Color(1, 0.90, 0.68, 0.95))
	if room != null and not duel.running:
		var fr := _friend_rect()
		draw_style_box(_box(), fr)
		_text(fr.get_center() + Vector2(0, 6), ("Phòng đấu" if net.linked() else ("Phòng " + net.code if net.state == Mang.OPEN else "Đấu với bạn")) + ("" if touch_mode else "  (P)"), 16, Color(1, 0.90, 0.68, 0.95))
		var fi := _film_rect()
		draw_style_box(_box(), fi)
		_text(fi.get_center() + Vector2(0, 6), "Phim đấu chiêu: " + FILM[fight.film], 14, Color(1, 1, 1, 0.9))
	if music != null and not duel.running:
		var mu := _music_rect()
		draw_style_box(_box(), mu)
		_text(mu.get_center() + Vector2(0, 6), "Nhạc nền: " + ("Bật" if music.on else "Tắt"), 14, Color(1, 1, 1, 0.9))
	if cave != null and not duel.running:
		var ca := _cave_rect()
		draw_style_box(_box(), ca)
		_text(ca.get_center() + Vector2(0, 6), "Động Phủ  ·  %d" % cave.home.stones + ("" if touch_mode else "  (O)"), 15, Color(0.62, 1.0, 0.88))
	if guide != null and not duel.running:
		draw_style_box(_box(), _guide_rect())
		_text(_guide_rect().get_center() + Vector2(0, 6), "Cẩm nang" + ("" if touch_mode else "  (H)"), 15, Color(1, 0.90, 0.68, 0.95))
	if lands != null and not duel.running:
		draw_style_box(_box(), _lands_rect())
		_text(_lands_rect().get_center() + Vector2(0, 6), "Đại lục" + ("" if touch_mode else "  (N)"), 15, Color(1, 0.90, 0.68, 0.95))
	_flush()
	if fight.white > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 0.92, minf(fight.white, 1.0)))
	_draw_chance(fight.chance())
	if _note_t > 0.0 and duel.wait <= 0.0 and player.arena.shout.is_empty():
		_text(Vector2(size.x / 2, 130), _note, 24, Color(1, 0.92, 0.75, minf(_note_t * 2.0, 1.0)))


## Đoạn mở màn: hai dải đen, tên từng vùng.
func _draw_curtain() -> void:
	var band := size.y * 0.10
	draw_rect(Rect2(0, 0, size.x, band), Color.BLACK)
	draw_rect(Rect2(0, size.y - band, size.x, band), Color.BLACK)
	var t := cinema.title()
	if not t.is_empty():
		var a := smoothstep(0.08, 0.30, t[1]) * (1.0 - smoothstep(0.86, 1.0, t[1]))
		var o := Vector2(size.x * 0.06 + 14.0 * float(t[1]), size.y * 0.82)
		draw_string_outline(BRUSH, o, t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 64, 12, Color(0.05, 0.03, 0.02, 0.6 * a))
		draw_string(BRUSH, o, t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 64, Color(1.0, 0.93, 0.76, a))
		_text(Vector2(size.x - 110, size.y - band * 0.38), "Chạm để bỏ qua", 15, Color(1, 1, 1, 0.55))
	else:
		var a := 1.0 - smoothstep(0.55, 1.0, (cinema.t - cinema.long() + CanhPhim.DROP) / (CanhPhim.DROP * 0.62))
		var w := BRUSH.get_string_size("Bí cảnh khai mở", HORIZONTAL_ALIGNMENT_LEFT, -1, 78).x
		var o := Vector2(size.x / 2 - w / 2, size.y * 0.30)
		draw_string_outline(BRUSH, o, "Bí cảnh khai mở", HORIZONTAL_ALIGNMENT_LEFT, -1, 78, 14, Color(0.05, 0.03, 0.02, 0.6 * a))
		draw_string(BRUSH, o, "Bí cảnh khai mở", HORIZONTAL_ALIGNMENT_LEFT, -1, 78, Color(1.0, 0.90, 0.66, a))
	var k := cinema.dark()
	if k > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, minf(k, 1.0)))


## Màn đấu chiêu: hai dải đen như phim, tên hai chiêu, thanh giằng co và nút dồn sức.
func _draw_clash(c: DauChieu) -> void:
	if c.white > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 0.92, minf(c.white, 1.0)))
	var band := size.y * 0.085 * (smoothstep(0.0, 0.3, c.t - (0.0 if c._long else DauChieu.FACE)) if c.film < 2 else 0.0) * (1.0 - smoothstep(DauChieu.DONE - 0.4, DauChieu.DONE, c.t))
	if band > 0.0:
		draw_rect(Rect2(0, 0, size.x, band), Color.BLACK)
		draw_rect(Rect2(0, size.y - band, size.x, band), Color.BLACK)
	var me: int = c._me
	var lean: float = c.bal if me == 0 else -c.bal
	# tên chiêu hai bên
	var a := smoothstep(DauChieu.FACE, DauChieu.FACE + 0.3, c.t) * (1.0 - smoothstep(DauChieu.CRUSH, DauChieu.BREAK, c.t))
	for i in 2:
		var k := me if i == 0 else 1 - me
		var hue: Color = (Spells.LIST[c.ids[k]]["color"] as Color).lerp(Color.WHITE, 0.25)
		var o := Vector2(size.x * (0.03 if i == 0 else 0.50) - 30.0 * (1.0 - a) * (1 if i == 0 else -1), size.y * 0.165)
		var way := HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT
		var name: String = Spells.LIST[c.ids[k]]["name"]
		draw_string_outline(BRUSH, o, name, way, size.x * 0.47, 46, 10, Color(0.05, 0.02, 0.02, 0.7 * a))
		draw_string(BRUSH, o, name, way, size.x * 0.47, 46, Color(hue, a))
		draw_string(FONT, Vector2(size.x * (0.03 if i == 0 else 0.50), o.y + 28), "Bạn" if i == 0 else c.who[k].title, way, size.x * 0.47, 17, Color(1, 1, 1, 0.9 * smoothstep(DauChieu.FACE, DauChieu.FACE + 0.3, c.t) * (1.0 - smoothstep(DauChieu.DONE - 0.3, DauChieu.DONE, c.t))))
	# máu hai bên, hiện suốt phim để thấy ngay ai mất bao nhiêu
	var life := smoothstep(DauChieu.FACE, DauChieu.FACE + 0.3, c.t) * (1.0 - smoothstep(DauChieu.DONE - 0.3, DauChieu.DONE, c.t))
	for i in 2:
		var k := me if i == 0 else 1 - me
		if life <= 0.0 or not is_instance_valid(c.who[k]):
			continue
		var w := size.x * 0.32
		var r := Rect2(size.x * 0.03 if i == 0 else size.x * 0.97 - w, size.y * 0.165 + 40, w, 11)
		var full := clampf(c.who[k].hp / c.who[k].top, 0.0, 1.0)
		var late := clampf(c.ghost[k] / c.who[k].top, full, 1.0)
		draw_rect(r.grow(2), Color(0, 0, 0, 0.6 * life))
		for b: Array in [[late, Color(1.0, 0.93, 0.72)], [full, Color(0.42, 0.80, 0.55) if i == 0 else Color(0.90, 0.32, 0.26)]]:
			var x := r.position.x if i == 0 else r.end.x - w * float(b[0])
			draw_rect(Rect2(x, r.position.y, w * float(b[0]), r.size.y), Color(b[1], life))
		var gone := c.lost(k)
		if gone >= 1.0:
			var pop := 1.0 + 0.5 * exp(-maxf(c.t - DauChieu.LAND, 0.0) * 7.0)
			_text(Vector2(r.position.x if i == 0 else r.end.x - 900.0, r.end.y + 44), "−%d" % roundi(gone), int(40 * pop), Color(1.0, 0.45, 0.36, life), HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT)
	# thanh giằng co
	var show := smoothstep(DauChieu.HIT, DauChieu.PUSH, c.t) * (1.0 - smoothstep(DauChieu.CRUSH + 0.2, DauChieu.BREAK, c.t))
	if show > 0.0:
		var w := minf(size.x * 0.46, 620.0)
		var r := Rect2(size.x / 2 - w / 2, size.y * 0.855, w, 12)
		var mid := r.position.x + w * (0.5 + 0.5 * lean)
		draw_rect(r.grow(3), Color(0, 0, 0, 0.55 * show))
		draw_rect(Rect2(r.position, Vector2(mid - r.position.x, r.size.y)), Color(c._tint(me), show))
		draw_rect(Rect2(Vector2(mid, r.position.y), Vector2(r.end.x - mid, r.size.y)), Color(c._tint(1 - me), show))
		draw_line(Vector2(size.x / 2, r.position.y - 5), Vector2(size.x / 2, r.end.y + 5), Color(1, 1, 1, 0.5 * show), 2.0)
		draw_circle(Vector2(mid, r.get_center().y), 11.0 + 4.0 * c._pulse[me], Color(1, 0.97, 0.9, show), true, -1.0, true)
		if c.pushing():
			var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.022)
			_text(Vector2(size.x / 2, r.position.y - 22), "Chạm liên tục để dồn linh lực" if touch_mode else "Bấm chuột trái liên tục để dồn linh lực", 22, Color(1, 0.94, 0.80, 0.70 + 0.30 * beat))
			if touch_mode:
				var p := at(&"attack")
				var big: float = BUTTONS[&"attack"][1] * (1.05 + 0.10 * beat - 0.12 * c._pulse[me])
				draw_circle(p, big, Color(c._tint(me), 0.35 + 0.35 * c._pulse[me]), true, -1.0, true)
				draw_arc(p, big, 0, TAU, 56, Color(1, 0.95, 0.85, 0.9), 4.0, true)
				draw_texture_rect(ICONS[&"attack"], Rect2(p - Vector2.ONE * big / 2, Vector2.ONE * big), false)
	if c.verdict != null and c.t > DauChieu.BREAK + 0.15:
		var won: int = c.verdict * (1 if me == 0 else -1)
		var b := smoothstep(0.0, 0.2, c.t - DauChieu.BREAK - 0.15) * (1.0 - smoothstep(DauChieu.DONE - 0.6, DauChieu.DONE - 0.1, c.t))
		var say: String = ["Bị áp đảo", "Bất phân thắng bại", "Áp đảo"][won + 1]
		var mid := Vector2(size.x / 2, size.y * 0.86)
		draw_string_outline(FONT, mid - Vector2(450, 0), say, HORIZONTAL_ALIGNMENT_CENTER, 900, 46, 16, Color(0.05, 0.01, 0.01, 0.55 * b))
		_text(mid, say, 46, Color([Color(1.0, 0.78, 0.70), Color(1, 0.94, 0.84), Color(1.0, 0.88, 0.56)][won + 1], b))


## Địch vừa tung chiêu lớn mà mình chặn được: nhắc bấm nút tuyệt kỹ.
func _draw_chance(k: float) -> void:
	if k <= 0.0:
		return
	var id: StringName = player.slots[&"skill3"]
	var c: Color = Spells.LIST[id]["color"]
	var p := at(&"skill3")
	var r: float = BUTTONS[&"skill3"][1]
	var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.02)
	draw_circle(p, r + 5.0, Color(c, 0.18 + 0.22 * beat), true, -1.0, true)
	draw_arc(p, r + 9.0, -PI / 2, -PI / 2 + TAU * k, 56, Color(c, 0.95), 6.0 + 2.0 * beat, true)
	var o := Vector2(size.x / 2, size.y * 0.32)
	_text(o, "Đối chiêu!", 34, c)
	_text(o + Vector2(0, 30), "Tung %s%s để đấu lại" % [Spells.LIST[id]["name"], "" if touch_mode else " (R)"], 18, Color.WHITE)


## Nhắc hợp kỹ: nút cần bấm sáng rực, vòng ngoài ngắn dần theo thời gian còn lại.
func _draw_fuse() -> void:
	var h := player.arena.spells.hop.hint(player)
	if h.is_empty():
		return
	var c: Color = Spells.LIST[h["id"]]["color"]
	var p := at(h["at"])
	var r: float = BUTTONS[h["at"]][1]
	var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)
	draw_circle(p, r + 5.0, Color(c, 0.12 + 0.16 * beat), true, -1.0, true)
	draw_arc(p, r + 9.0, -PI / 2, -PI / 2 + TAU * h["left"], 56, Color(c, 0.95), 5.0 + 2.0 * beat, true)
	var o := Vector2(size.x / 2, size.y * 0.32)
	var key: String = {&"swap": "Đổi bộ" + ("" if touch_mode else " (X)"), &"skill3": Spells.LIST[h["with"]]["name"] + ("" if touch_mode else " (R)")}[h["at"]]
	_text(o, "Hợp kỹ: " + Spells.LIST[h["id"]]["name"], 26, c)
	_text(o + Vector2(0, 26), "Bấm %s%s" % [key, "" if h["early"] else ", sức còn bảy phần"], 17, Color(1, 1, 1, 0.9))


## Vòng niệm quanh nút: ba mốc 1, 3, 5 giây; giữa màn hình ghi đang ở mức mấy.
func _draw_charge(p: Vector2, r: float) -> void:
	var t := player.charge_t
	var lv := int(t >= VanTinh.STEP[0]) + int(t >= VanTinh.STEP[1]) + int(t >= VanTinh.STEP[2])
	var c: Color = [Color(0.70, 0.78, 0.90), Color(0.56, 0.80, 1.0), Color(0.72, 0.66, 1.0), Color(1.0, 0.86, 0.52)][lv]
	draw_arc(p, r + 8.0, 0, TAU, 64, Color(0.03, 0.05, 0.10, 0.6), 9.0, true)
	draw_arc(p, r + 8.0, -PI / 2, -PI / 2 + TAU * minf(t / VanTinh.STEP[2], 1.0), 64, c, 7.0, true)
	for k: float in VanTinh.STEP:
		var d := Vector2.UP.rotated(TAU * k / VanTinh.STEP[2])
		draw_line(p + d * (r + 2.0), p + d * (r + 13.0), Color.WHITE if t >= k else Color(1, 1, 1, 0.55), 3.0, true)
	var o := Vector2(size.x * 0.34, size.y - 150)
	_text(o, "Đang tụ sao" if lv == 0 else "Mức %d" % lv, 26, c)
	_text(o + Vector2(0, 26), "Thả nút để giáng, lướt để hủy", 16, Color(1, 1, 1, 0.8))


func _bar(r: Rect2, k: float, lag: float, c: Color) -> void:
	draw_rect(r.grow(2), Color(0.03, 0.04, 0.05, 0.65))
	draw_rect(Rect2(r.position, Vector2(r.size.x * lag, r.size.y)), Color(1, 0.85, 0.6, 0.7))
	draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), c)


## Tên tuyệt kỹ viết kiểu thư pháp: của mình thì lớn giữa trời, của địch thì nhỏ và đỏ.
func _draw_shout() -> void:
	var s: Dictionary = player.arena.shout
	if s.is_empty() or not is_instance_valid(s["by"]):
		return
	s["t"] += get_process_delta_time()
	var t: float = s["t"]
	if t > 2.0:
		player.arena.shout = {}
		return
	var mine: bool = s["by"] == player
	var name: String = s["text"] if s.has("text") else Spells.LIST[s["id"]]["name"]
	var a := smoothstep(0.0, 0.18, t) * (1.0 - smoothstep(1.4, 2.0, t))
	var big := int((78 if mine else 34) * (1.0 + 0.5 * pow(1.0 - smoothstep(0.0, 0.22, t), 2.0)))
	var y := size.y * (0.24 if mine else 0.17)
	var c: Color = (s["tint"] if s.has("tint") else Spells.LIST[s["id"]]["color"]) if mine else Color(1.0, 0.42, 0.34)
	if not mine:
		name = (s["by"] as Player).title + ": " + name
	var o := Vector2(0, y)
	draw_string_outline(BRUSH, o, name, HORIZONTAL_ALIGNMENT_CENTER, size.x, big, 14 if mine else 8, Color(0.05, 0.03, 0.02, 0.62 * a))
	draw_string(BRUSH, o, name, HORIZONTAL_ALIGNMENT_CENTER, size.x, big, Color(c, a))


func _draw_match() -> void:
	_draw_shout()
	if _hurt > 0.0:
		for i in 5:
			draw_rect(Rect2(Vector2.ONE * i * 9.0, size - Vector2.ONE * i * 18.0), Color(0.85, 0.12, 0.08, _hurt * (0.34 - i * 0.06)), false, 10.0)
	var low := player.hp < player.top * 0.3
	_bar(Rect2(size.x / 2 - 170, size.y - 40, 340, 14), player.hp / player.top, minf(_shown / player.top, 1.0), Color(0.90, 0.30, 0.24) if low else Color(0.42, 0.80, 0.55))
	if player.shield > 0.0:
		draw_rect(Rect2(size.x / 2 - 170, size.y - 47, 340.0 * player.shield / player.top, 5), Color(1.0, 0.82, 0.48))
	_text(Vector2(size.x / 2, size.y - 54), "%d" % ceili(player.hp) + ("  +%d" % ceili(player.shield) if player.shield > 0.0 else ""), 18, Color.WHITE)
	if player.realm >= 0:
		_draw_realm()
	if player.titan_t > 0.0:
		var o := Vector2(size.x / 2 - 110, size.y - 122)
		_text(o + Vector2(110, -8), "Pháp thân còn %.0f giây" % ceilf(player.titan_t), 17, GOLD)
		draw_rect(Rect2(o, Vector2(220, 6)), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(o, Vector2(220.0 * minf(player.titan_t / ThanThong.TITAN_LIFE, 1.0), 6)), GOLD)
	if player.long != null:
		_draw_dragon(player.long)
	if player.ho != null:
		var o := Vector2(size.x / 2 - 150, size.y - 126)
		_text(o + Vector2(150, -8), "Linh lực giữ hình hổ", 17, HoaHo.ICE)
		draw_rect(Rect2(o, Vector2(300, 9)), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(o, Vector2(300.0 * player.ho.qi / HoaHo.QI, 9)), HoaHo.ICE if player.ho.qi > 25.0 or fmod(player.ho.now, 0.5) < 0.3 else Color(1, 0.5, 0.4))
	_draw_beast()
	_draw_lock()
	_draw_tally()
	var bad := "Bị hất tung" if player.stun_t > 0.0 else ("Bị trói" if player.bound_t > 0.0 else ("Thời gian ngưng đọng" if player.lag_t > 0.0 else ("Bị khóa mục tiêu" if player.pin_t > 0.0 else ("Bị che mắt" if player.blind_t > 0.0 else ("Bị làm chậm" if player.slow_t > 0.0 else "")))))
	if bad != "":
		_text(Vector2(size.x / 2, size.y - 84), bad, 18, Color(1.0, 0.70, 0.55))
	if near != &"":
		var k: Dictionary = Spells.LIST[near]
		_text(Vector2(size.x / 2, size.y * 0.24), k["name"], 30, k["color"])
		_text(Vector2(size.x / 2, size.y * 0.24 + 30), "%s  ·  %s" % [("Hệ " if not k.has("ult") else "") + k["he"], k["say"]], 18, Color.WHITE)
		var have: bool = player.slots.values().has(near)
		_text(Vector2(size.x / 2, size.y * 0.24 + 58), "Bấm ô chiêu đang sáng để %s" % (("đang mang" if k.has("ult") else "chuyển sang ô đó") if have else "học") + ("" if touch_mode else (" (R)" if k.has("ult") else " (Q hoặc E)")), 17, GOLD)
	if not duel.running:
		return
	var tags: Array[Rect2] = []
	for k in _see:
		if not is_instance_valid(k):
			continue
		var b: Player = k
		if not b.alive() or rig.cam.is_position_behind(b.aim()):
			continue
		var p := rig.cam.unproject_position(b.global_position + Vector3(0, 2.25, 0)) * size / get_viewport_rect().size
		var tag := Rect2(p.x - 46, p.y - 24, 92, 34) if b.realm < 0 else Rect2(p.x - 84, p.y - 24, 168, 34)
		for i in 5:   # các bảng tên không đè lên nhau
			for o in tags:
				if tag.intersects(o):
					tag.position.y = o.position.y - 35
		tags.append(tag)
		p.y = tag.position.y + 24
		_text(p - Vector2(0, 8), b.title + ("  " + TuLuyen.NAMES[b.realm] if b.realm >= 0 else ""), 15, Color(1, 0.86, 0.80, 0.95).lerp(TuLuyen.TINT[maxi(b.realm, 0)], 0.55 if b.realm > 0 else 0.0))
		if b.shield > 0.0:
			draw_rect(Rect2(p.x - 34, p.y + 8, 68.0 * minf(b.shield / Spells.SHIELD, 1.0), 3), Color(1.0, 0.82, 0.48))
		_bar(Rect2(p.x - 34, p.y, 68, 6), b.hp / b.top, b.hp / b.top, Color(0.90, 0.32, 0.26))
	if duel.solo:
		var r := duel.rival
		_text(Vector2(size.x / 2, 34), "Đối thủ   %d" % ceili(r.hp) + ("  +%d" % ceili(r.shield) if r.shield > 0.0 else ""), 18, Color(1, 0.86, 0.80))
		_bar(Rect2(size.x / 2 - 150, 44, 300, 10), r.hp / Player.MAX_HP, r.hp / Player.MAX_HP, Color(0.90, 0.32, 0.26))
		var weak := net.quiet > 0.8
		_text(Vector2(size.x / 2, 76), "Mạng đang chập chờn" if weak else "Trễ %d ms" % net.ping, 14, Color(1.0, 0.66, 0.50) if weak else Color(1, 1, 1, 0.55))
	else:
		_text(Vector2(size.x / 2, 40), "Còn %d người   ·   Hạ %d" % [duel.left(), duel.kills] + ("   ·   Linh thạch %d" % player.stones if player.arena.lt.on else ""), 20, Color(1, 0.94, 0.80))
		_draw_realm_events()
	for i in duel.feed.size():
		var f: Array = duel.feed[i]
		_text(Vector2(20, 230 + i * 24), f[0], 16, Color(1, 1, 1, minf(f[1], 1.0) * 0.9), HORIZONTAL_ALIGNMENT_LEFT)
	if duel.wait > 0.0 and duel.wait <= 3.0:
		_text(Vector2(size.x / 2, size.y * 0.40), str(ceili(duel.wait)), 90, GOLD)
		_text(Vector2(size.x / 2, size.y * 0.40 + 44), "Hạ đối thủ trước thì thắng" if duel.solo else "Ai trụ lại cuối cùng thì thắng", 22, Color.WHITE)


func _again_rect() -> Rect2:
	return Rect2(size.x * 0.26 - 140, size.y * 0.64, 280, 58)


## Bảng kết quả nằm bên trái, bên phải để trống cho cảnh quay nhân vật.
func _draw_result() -> void:
	var c := size.x * 0.26
	var box := Rect2(c - 250, size.y * 0.17, 500, size.y * 0.60)
	draw_rect(box, Color(0.03, 0.04, 0.06, 0.66))
	for e: float in [0.0, 6.0]:
		draw_rect(box.grow(-6.0 - e), Color(GOLD, 0.75 - e * 0.08), false, 2.0 - e * 0.15)
	var good := duel.won()
	var head := "Hòa" if duel.solo and duel.outcome == 0 else ("Rời bí cảnh" if duel.escaped else "Thắng trận" if good else "Bại trận")
	var w := BRUSH.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 82).x
	var o := Vector2(c - w / 2, size.y * 0.17 + 104)
	draw_string_outline(BRUSH, o, head, HORIZONTAL_ALIGNMENT_LEFT, -1, 82, 12, Color(0, 0, 0, 0.6))
	draw_string(BRUSH, o, head, HORIZONTAL_ALIGNMENT_LEFT, -1, 82, Color(1.0, 0.86, 0.52) if good else Color(0.85, 0.80, 0.76))
	var lines := duel.result.split("\n")
	var y := size.y * 0.17 + 152
	_text(Vector2(c, y), lines[0], 22, Color.WHITE)
	if not duel.solo:
		_text(Vector2(c, y + 40), "Trụ được %d:%02d" % [int(duel.time) / 60, int(duel.time) % 60] + ("  ·  tu tới " + TuLuyen.NAMES[player.realm] if player.realm >= 0 else ""), 17, Color(1, 1, 1, 0.85))
		var got: Array[String] = []
		for g: Array in [[player.blade, "Phi Kiếm"], [player.leech, "Huyết Phách Châu"], [player.fierce, "Hổ Phách Lệnh"]]:
			if g[0]:
				got.append(g[1])
		got.append_array(player.arena.tg.names(player))
		if not got.is_empty():
			_text(Vector2(c, y + 70), "Bảo vật: " + ", ".join(got), 16, Color(1.0, 0.84, 0.52))
	if lines.size() > 1:
		_text(Vector2(c, y + 108), lines[1], 18, Color(0.62, 1.0, 0.88))
	var r := _again_rect()
	draw_style_box(_box(), r)
	var t := "Đấu lại" + ("" if touch_mode else "  (Enter)")
	if duel.solo:
		t = "Về bãi tập" if not net.linked() else ("Chờ đối thủ..." if net.ready_me else ("Đấu lại (họ đã sẵn sàng)" if net.ready_you else t))
	_text(r.get_center() + Vector2(0, 8), t, 24 if t.length() < 20 else 18, GOLD)


## Giờ Kiếp Khí khép, dấu chỉ đường tới Phi Kiếm, dị bảo và vùng an toàn.
func _draw_realm_events() -> void:
	var su := player.arena.su
	if player.arena.dong.guest == player and duel.result == "":
		_draw_marks(player.arena.dong.marks())
		return
	if player.arena.tg.guest == player and duel.result == "":
		_draw_marks(player.arena.tg.marks())
		return
	if not su.on or duel.wait > 0.0 or duel.result != "":
		return
	var hot := su.closing or player.storm
	_text(Vector2(size.x / 2, 66), su.word(), 17, Color(0.86, 0.74, 1.0) if hot else Color(1, 1, 1, 0.75))
	var gap := su.room(player.global_position)
	if player.storm:
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.010)
		_text(Vector2(size.x / 2, 92), "Kiếp Khí đang ăn mòn thân thể, chạy vào trong %d m" % ceili(-gap), 20, Color(1.0, 0.50, 0.46, 0.7 + 0.3 * beat))
	elif su.closing and gap < 16.0:
		_text(Vector2(size.x / 2, 92), "Kiếp Khí cách %d m" % ceili(gap), 17, Color(0.86, 0.74, 1.0))
	var gear: Array[String] = []           # những thứ đang mang trong trận
	if player.blade:
		gear.append("Phi Kiếm")
	if player.leech:
		gear.append("Huyết Phách Châu")
	if player.fierce:
		gear.append("Hổ Phách Lệnh")
	gear.append_array(player.arena.tg.names(player))
	if player.elixir:
		gear.append("Hoàn Hồn Đan")
	elif player.herbs > 0:
		gear.append("Linh thảo %d/%d" % [player.herbs, LinhDuoc.NEED])
	if not gear.is_empty() and not player.sit and player.kiep.is_empty():
		_text(Vector2(size.x / 2, size.y - 86), "  ·  ".join(gear), 15, Color(1.0, 0.92, 0.70, 0.9))
	_draw_marks(su.marks())


## Dấu chỉ đường: [chỗ, tên, màu, có hiện cả khi đứng gần không].
func _draw_marks(list: Array) -> void:
	var zoom := size / get_viewport_rect().size
	for m: Array in list:
		var at: Vector3 = m[0]
		var far := at.distance_to(player.global_position)
		if far < 9.0 and m.size() < 4:
			continue
		var p := rig.cam.unproject_position(at) * zoom
		if rig.cam.is_position_behind(at):
			p = Vector2(size.x - p.x, size.y * 0.5)
			p.x = 70.0 if p.x < size.x / 2 else size.x - 70.0
		p = p.clamp(Vector2(70, 172), Vector2(size.x - 70, size.y * (0.62 if p.x < size.x - 330 else 0.40)))      # đừng đè lên nút chiêu
		var hue: Color = m[2]
		var q := PackedVector2Array([p + Vector2(0, -9), p + Vector2(7, 0), p + Vector2(0, 9), p + Vector2(-7, 0)])
		draw_colored_polygon(q, hue)
		draw_polyline(PackedVector2Array([q[0], q[1], q[2], q[3], q[0]]), Color(0, 0, 0, 0.55), 1.5, true)
		_text(p + Vector2(0, -16), m[1], 14, hue)
		if m.size() < 4:
			_text(p + Vector2(0, 26), "%d m" % roundi(far), 13, Color(1, 1, 1, 0.8))


## Thanh máu của yêu thú khi đang đối mặt với nó.
func _draw_beast() -> void:
	var y := player.arena.bt.beast
	if not player.arena.bt.here or not y.awake() or y.global_position.distance_to(player.global_position) > 34.0:
		y = player.arena.bay.close_()
	if y == null or not y.awake() or y.global_position.distance_to(player.global_position) > 34.0:
		return
	var o := Vector2(size.x / 2, 156.0)
	_text(o, y.title, 20, Color(1.0, 0.72, 0.40))
	_bar(Rect2(o.x - 190, o.y + 8, 380, 11), y.hp / y.full, y.hp / y.full, Color(0.95, 0.42, 0.16))


## Thanh tu vi dưới thanh máu, bên trái ghi cảnh giới.
func _draw_realm() -> void:
	var r := player.realm
	var c: Color = TuLuyen.TINT[r]
	var box := Rect2(size.x / 2 - 170, size.y - 20, 340, 7)
	draw_string_outline(FONT, Vector2(box.position.x - 312, size.y - 24), TuLuyen.NAMES[r], HORIZONTAL_ALIGNMENT_RIGHT, 300, 19, 5, Color(0, 0, 0, 0.55))
	draw_string(FONT, Vector2(box.position.x - 312, size.y - 24), TuLuyen.NAMES[r], HORIZONTAL_ALIGNMENT_RIGHT, 300, 19, c.lerp(Color.WHITE, 0.25))
	if r > 2:
		return
	var k := clampf(player.tu / TuLuyen.NEED[r], 0.0, 1.0)
	_bar(box, k, k, TuLuyen.TINT[r + 1])
	if player.sit:
		_text(Vector2(size.x / 2, size.y - 84), "Đang hấp thu linh mạch Tiên Sơn, nhanh gấp năm" if player.arena.tu.on_peak(player) else "Đang hấp thu linh mạch" if player.arena.tu.at_well(player) else "Đang thiền, tới linh mạch thì nhanh gấp ba", 18, Color(0.70, 1.0, 0.92))
	elif not player.kiep.is_empty():
		var left := maxf(1.0 - player.kiep["lost"] / (player.top * TuLuyen.FRAIL), 0.0)
		_text(Vector2(size.x / 2, size.y - 92), "Đang độ kiếp, đừng để địch đánh gãy", 18, c.lerp(Color.WHITE, 0.4))
		_bar(Rect2(size.x / 2 - 110, size.y - 84, 220, 6), left, left, Color(1.0, 0.80, 0.42))


## Một chiêu trúng từ hai người trở lên thì báo giữa màn hình.
func _draw_tally() -> void:
	var sp: Spells = player.arena.spells
	var n: int = (sp.tally.get("who", {}) as Dictionary).size()
	var t: float = sp._now - sp.tally.get("t", -9.0)
	if n < 2 or t > 1.6:
		return
	_text(Vector2(size.x / 2, size.y * 0.36), "Trúng %d người" % n, 26, Color(1.0, 0.84, 0.46, 1.0 - smoothstep(1.0, 1.6, t)))


var _b: StyleBoxFlat

func _box() -> StyleBoxFlat:
	if _b == null:
		_b = StyleBoxFlat.new()
		_b.bg_color = Color(0.05, 0.07, 0.09, 0.45)
		_b.set_corner_radius_all(20)
	return _b


## Khung khóa mục tiêu của tuyệt kỹ: bốn góc khép lại quanh địch, có vòng đếm tới lúc giáng.
func _draw_lock() -> void:
	var sp: Spells = player.arena.spells
	var k: Dictionary = sp.lock
	if k.is_empty():
		return
	if sp._now > k["till"] or not is_instance_valid(k["to"]) or not k["to"].alive():
		sp.lock = {}
		return
	var at: Vector3 = k["to"].aim()
	if rig.cam.is_position_behind(at):
		return
	var zoom := size / get_viewport_rect().size
	var p := rig.cam.unproject_position(at) * zoom
	var tall := absf(rig.cam.unproject_position(at + Vector3(0, 1.0, 0)).y * zoom.y - p.y)
	var u: float = sp._now - k["from"]
	var left: float = 1.0 - u / (k["till"] - k["from"])
	var r := clampf(tall * 1.25, 20.0, 90.0) * lerpf(2.2, 1.0, smoothstep(0.0, 0.22, u))
	var c := Color(1.0, 0.80, 0.42, 0.95 * smoothstep(0.0, 0.1, u))
	for i in 4:
		var x := Vector2(1 if i % 2 else -1, 1 if i > 1 else -1)
		var q := p + x * r
		draw_polyline(PackedVector2Array([q - Vector2(x.x * r * 0.45, 0), q, q - Vector2(0, x.y * r * 0.45)]), Color(0, 0, 0, c.a * 0.5), 5.0, true)
		draw_polyline(PackedVector2Array([q - Vector2(x.x * r * 0.45, 0), q, q - Vector2(0, x.y * r * 0.45)]), c, 2.5, true)
	draw_arc(p, r * 0.62, -PI / 2.0, -PI / 2.0 + TAU * left, 40, Color(1.0, 0.42, 0.24, c.a * 0.85), 2.5, true)
