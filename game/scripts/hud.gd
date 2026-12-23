class_name Hud
extends Control
## Cần ảo, nút chiêu, thông tin trận và các màn hình bắt đầu / kết thúc.

signal start_pressed

const JOY_R := 88.0
const INK := Color(0.05, 0.085, 0.085, 0.72)
const PAPER := Color("f3ead2")
const GOLD := Color("f2c14e")

var world: World
var me: Fighter
var screen := "menu"          ## menu | play | over
var paused := false
var font: Font = ThemeDB.fallback_font
var joy_id := -1
var joy_from := Vector2.ZERO
var joy_at := Vector2.ZERO
var held := {}                ## ngón tay -> tên nút
var feed: Array[Dictionary] = []
var banner := ""
var banner_t := 0.0
var over_t := 0.0
var clock := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func reset(w: World, f: Fighter) -> void:
	world = w
	me = f
	feed.clear()
	held.clear()
	joy_id = -1
	over_t = 0.0
	banner = ""


func say(s: String) -> void:
	banner = s
	banner_t = 2.6


func handle(ev: Dictionary) -> void:
	match ev["e"]:
		"death":
			var f: Fighter = ev["f"]
			var s: String
			if ev["src"] != null:
				s = "%s hạ %s" % [ev["src"].name, f.name]
			else:
				s = "%s bị kết giới nuốt" % f.name
			feed.append({"s": s, "t": 0.0, "me": f == me or ev["src"] == me})
			if ev["src"] == me and f != me:
				say("Đã hạ %s!" % f.name)
		"zone":
			say("Kết giới đang thu hẹp!")
		"pickup":
			if ev["f"] == me and ev["kind"] in ["treasure", "manual"] and me.treasure != "" and me.manual != "":
				say("Ghép thành chiêu: %s!" % GameData.SKILLS[me.skill()][0])


# ---------- Nhập liệu ----------

func buttons() -> Dictionary:
	var s := size
	var out := {
		"attack": {"p": s - Vector2(125, 125), "r": 72.0},
		"skill": {"p": s - Vector2(285, 95), "r": 56.0},
		"dash": {"p": s - Vector2(255, 235), "r": 46.0},
	}
	if me != null and me.can_break() and me.channel < 0.0:
		out["break"] = {"p": s - Vector2(110, 285), "r": 56.0}
	if world != null and me != null and me.channel < 0.0 and not world.swap_candidate(me).is_empty():
		out["swap"] = {"p": Vector2(s.x / 2.0, s.y - 175.0), "r": 44.0}
	return out


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if screen != "play" or not me.alive:
			if event.physical_keycode in [KEY_SPACE, KEY_ENTER]:
				_tap_screen()
			return
		match event.physical_keycode:
			KEY_K: me.in_skill = true
			KEY_L, KEY_SHIFT: me.in_dash = true
			KEY_E: me.in_break = true
			KEY_F: me.in_swap = true
			KEY_ESCAPE, KEY_P: paused = not paused
	elif event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		else:
			held.erase(event.index)
			if event.index == joy_id:
				joy_id = -1
	elif event is InputEventScreenDrag and event.index == joy_id:
		joy_at = event.position
		var off := joy_at - joy_from
		if off.length() > JOY_R * 1.5:
			joy_from = joy_at - off.normalized() * JOY_R * 1.5


func _press(index: int, at: Vector2) -> void:
	if screen != "play" or not me.alive:
		_tap_screen()
		return
	if paused:
		paused = false
		return
	if at.distance_to(Vector2(size.x / 2.0, 34)) < 40.0:
		paused = true
		return
	var b := buttons()
	for id: String in b:
		if at.distance_to(b[id]["p"]) < b[id]["r"] + 12.0:
			held[index] = id
			match id:
				"skill": me.in_skill = true
				"dash": me.in_dash = true
				"break": me.in_break = true
				"swap": me.in_swap = true
			return
	if at.x < size.x * 0.5 and joy_id < 0:
		joy_id = index
		joy_from = at
		joy_at = at


func _tap_screen() -> void:
	if screen == "menu" or over_t > 1.0:
		start_pressed.emit()


## Gọi mỗi bước trước khi World chạy.
func feed_input() -> void:
	var v := Vector2.ZERO
	if joy_id >= 0:
		v = (joy_at - joy_from) / JOY_R
		if v.length() < 0.15:
			v = Vector2.ZERO
	var key := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	var k := Vector2(key.call(KEY_D, KEY_RIGHT) - key.call(KEY_A, KEY_LEFT), key.call(KEY_S, KEY_DOWN) - key.call(KEY_W, KEY_UP))
	me.in_move = (v + k).limit_length(1.0)
	me.in_attack = held.values().has("attack") or Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_SPACE)


# ---------- Vẽ ----------

func _process(dt: float) -> void:
	clock += dt
	banner_t = maxf(banner_t - dt, 0.0)
	if screen == "over":
		over_t += dt
	for m in feed:
		m["t"] += dt
	feed = feed.filter(func(m: Dictionary) -> bool: return m["t"] < 5.0)
	queue_redraw()


func _text(p: Vector2, s: String, z: int, c: Color, align := 0.5, outline := 6) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
	var at := p - Vector2(w * align, 0)
	if outline > 0:
		draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, outline, Color(0.04, 0.06, 0.06, c.a * 0.8))
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c)


func _draw() -> void:
	if world == null:
		return
	if screen == "menu":
		_draw_menu()
		return
	_draw_status()
	_draw_map()
	if me.alive and screen == "play":
		_draw_controls()
		_draw_hint()
	if banner_t > 0.0 and screen == "play":
		_text(Vector2(size.x / 2.0, 150), banner, 30, Color(GOLD.lightened(0.3), minf(1.0, banner_t * 2.0)))
	if screen == "over":
		_draw_over()
	elif paused:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
		_text(size / 2.0, "TẠM DỪNG", 48, PAPER)
		_text(size / 2.0 + Vector2(0, 44), "Chạm để tiếp tục", 22, PAPER)


func _draw_status() -> void:
	var realm: Dictionary = GameData.REALMS[me.realm]
	draw_rect(Rect2(20, 18, 316, 92), INK)
	draw_rect(Rect2(20, 18, 5, 92), realm["color"])
	_text(Vector2(40, 46), realm["name"], 23, (realm["color"] as Color).lightened(0.25), 0.0, 0)
	_text(Vector2(322, 46), "%d / %d" % [ceili(me.hp), roundi(me.max_hp())], 18, PAPER, 1.0, 0)
	draw_rect(Rect2(40, 55, 282, 14), Color(0, 0, 0, 0.5))
	var k := clampf(me.hp / me.max_hp(), 0, 1)
	draw_rect(Rect2(40, 55, 282 * k, 14), Color("6fe08a") if k > 0.3 else Color("ef6a5b"))
	View.draw_icon(self, "stone", Vector2(49, 90), 0.85, Color("6fe3cf"))
	if me.break_cost() > 0:
		_text(Vector2(64, 96), "Linh thạch %d / %d để đột phá" % [me.stones, me.break_cost()], 16, Color("bff5e6"), 0.0, 0)
	else:
		_text(Vector2(64, 96), "Đã đạt cảnh giới cao nhất", 16, Color("bff5e6"), 0.0, 0)

	var c := size.x / 2.0
	draw_rect(Rect2(c - 24, 14, 48, 40), INK)
	draw_rect(Rect2(c - 8, 24, 5, 20), PAPER)
	draw_rect(Rect2(c + 3, 24, 5, 20), PAPER)
	_text(Vector2(c, 84), "Còn %d tu sĩ" % world.alive_count(), 22, PAPER)
	var z := "Kết giới đứng yên"
	if world.stage < GameData.ZONES.size():
		z = ("Kết giới đang thu hẹp: %ds" if world.shrinking else "Kết giới thu hẹp sau %ds") % ceili(world.zone_left())
	_text(Vector2(c, 110), z, 17, Color("f0b8ff") if world.shrinking else Color("cfdcd4"))
	var y := 142.0
	for m in feed:
		_text(Vector2(22, y), m["s"], 16, Color(GOLD if m["me"] else PAPER, minf(1.0, 5.0 - m["t"])), 0.0, 5)
		y += 23.0

	if me.alive and me.pos.distance_to(world.zone_c) > world.zone_r:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.7, 0.2, 0.75, 0.10 + 0.05 * sin(clock * 6.0)))
		var d := (world.zone_c - me.pos).normalized()
		var at := size / 2.0 + d * 150.0
		draw_colored_polygon(PackedVector2Array([at + d * 28, at + d.orthogonal() * 17, at - d.orthogonal() * 17]), Color("f0b8ff"))
		_text(size / 2.0 + Vector2(0, -110), "Ngoài kết giới! Chạy theo mũi tên", 24, Color("f7d3ff"))


func _draw_map() -> void:
	var r := 78.0
	var c := Vector2(size.x - r - 22, r + 20)
	var k := r * 2.0 / World.SIZE
	var o := c - Vector2(r, r)
	draw_rect(Rect2(o, Vector2(r, r) * 2.0), INK)
	draw_arc(c + (world.zone_c - Vector2.ONE * World.SIZE / 2.0) * k, minf(world.zone_r * k, r), 0, TAU, 48, Color("e29bff"), 2.0)
	if world.next_r > 5.0:
		draw_arc(o + world.next_c * k, world.next_r * k, 0, TAU, 40, Color(1, 1, 1, 0.7), 1.5)
	for f in world.fighters:
		if f != me and f.alive and f.pos.distance_to(me.pos) < 700.0:
			draw_circle(o + f.pos * k, 3.5, Color("ef6a5b"))
	if me.alive:
		draw_circle(o + me.pos * k, 4.5, Color("8ff0a4"))


func _button(id: String, b: Dictionary, label: String, color: Color, cd := 0.0, cd_max := 1.0) -> void:
	var p: Vector2 = b["p"]
	var r: float = b["r"]
	var down := held.values().has(id)
	draw_circle(p, r, Color(color.darkened(0.55), 0.9) if down else INK)
	draw_arc(p, r, 0, TAU, 56, Color(color, 0.95 if cd <= 0.0 else 0.35), 3.0)
	if cd > 0.0:
		draw_arc(p, r - 5.0, -PI / 2, -PI / 2 + TAU * (1.0 - cd / cd_max), 48, Color(color, 0.8), 6.0)
	_text(p + Vector2(0, r + 20), label, 15, PAPER)


func _draw_controls() -> void:
	if joy_id >= 0:
		draw_circle(joy_from, JOY_R, Color(1, 1, 1, 0.08))
		draw_arc(joy_from, JOY_R, 0, TAU, 56, Color(1, 1, 1, 0.35), 2.0)
		draw_circle(joy_from + (joy_at - joy_from).limit_length(JOY_R), 34.0, Color(1, 1, 1, 0.4))
	else:
		var jp := Vector2(150, size.y - 150)
		draw_arc(jp, JOY_R, 0, TAU, 56, Color(1, 1, 1, 0.22), 2.0)
		draw_circle(jp, 34.0, Color(1, 1, 1, 0.16))

	var b := buttons()
	var ec: Color = GameData.ELEMENT_COLOR[me.manual]
	_button("attack", b["attack"], "Chưởng", ec)
	View.draw_hand(self, b["attack"]["p"] + Vector2(0, 8), Vector2.UP, 42.0, ec)
	if me.treasure == "":
		_button("skill", b["skill"], "Chưa có pháp bảo", Color("77807c"))
	else:
		_button("skill", b["skill"], GameData.SKILLS[me.skill()][0], ec, me.cd_skill, GameData.SKILL_COOLDOWN[me.treasure])
		View.draw_icon(self, me.treasure, b["skill"]["p"], 1.5, ec if me.manual != "" else Color("f0cf7a"))
		if me.cd_skill > 0.0:
			_text(b["skill"]["p"] + Vector2(0, 9), str(ceili(me.cd_skill)), 28, Color.WHITE)
	_button("dash", b["dash"], "Lướt", Color("cfe9de"), me.cd_dash, GameData.DASH_COOLDOWN)
	for i in 2:
		var q: Vector2 = b["dash"]["p"] + Vector2(-9 + i * 15, 0)
		draw_polyline(PackedVector2Array([q + Vector2(-6, -12), q + Vector2(6, 0), q + Vector2(-6, 12)]), Color("cfe9de"), 5.0)
	if b.has("break"):
		var glow := 0.5 + 0.5 * sin(clock * 6.0)
		draw_circle(b["break"]["p"], 60.0 + glow * 8.0, Color(GOLD, 0.25))
		_button("break", b["break"], ("Đứng yên %.1f giây" % GameData.BREAK_TIME).replace(".", ","), GOLD)
		_text(b["break"]["p"] + Vector2(0, -3), "ĐỘT", 22, GOLD)
		_text(b["break"]["p"] + Vector2(0, 21), "PHÁ", 22, GOLD)
	if b.has("swap"):
		var it := world.swap_candidate(me)
		var t: String = it["id"] if it["kind"] == "treasure" else me.treasure
		var m: String = it["id"] if it["kind"] == "manual" else me.manual
		var key := GameData.skill_key(t, m)
		_button("swap", b["swap"], "Đổi sang %s" % GameData.item_name(it["kind"], it["id"]), GOLD)
		_text(b["swap"]["p"] + Vector2(0, 8), "Đổi", 24, GOLD)
		if key != "":
			_text(b["swap"]["p"] + Vector2(0, -58), "Ghép thành %s: %s" % [GameData.SKILLS[key][0], GameData.SKILLS[key][1]], 18, PAPER)

	# Hai ô trang bị
	var c := Vector2(size.x / 2.0, size.y - 58)
	for i in 2:
		var id := me.treasure if i == 0 else me.manual
		var q2 := c + Vector2(-34 + i * 68, 0)
		draw_rect(Rect2(q2 - Vector2(27, 27), Vector2(54, 54)), INK)
		draw_rect(Rect2(q2 - Vector2(27, 27), Vector2(54, 54)), Color(PAPER, 0.5 if id != "" else 0.2), false, 2.0)
		if id != "":
			View.draw_icon(self, id, q2, 1.15, Color("f0cf7a") if i == 0 else GameData.ELEMENT_COLOR[id])
		else:
			_text(q2 + Vector2(0, 5), "Pháp bảo" if i == 0 else "Bí kíp", 12, Color(PAPER, 0.55), 0.5, 0)
	_text(c + Vector2(0, 8), "+", 24, PAPER)
	if me.treasure != "":
		_text(c + Vector2(0, 47), GameData.SKILLS[me.skill()][1], 15, PAPER)


func _draw_hint() -> void:
	var s := ""
	if me.channel >= 0.0:
		s = "Đang đột phá, đừng di chuyển!"
	elif world.time < 45.0:
		if me.treasure == "":
			s = "Tìm pháp bảo: vật phẩm trong vòng tròn vàng"
		elif me.manual == "":
			s = "Tìm bí kíp (sách màu) để ghép thành chiêu mạnh"
	if s == "" and me.can_break() and me.channel < 0.0 and me.realm == 0:
		s = "Đủ linh thạch rồi! Tìm chỗ vắng và bấm Đột phá"
	if s != "" and (me.channel >= 0.0 or world.swap_candidate(me).is_empty()):
		_text(Vector2(size.x / 2.0, size.y - 112), s, 19, Color("fff1c2"))


func _draw_menu() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.06, 0.06, 0.72))
	var c := size.x / 2.0
	_text(Vector2(c, 105), "BÍ CẢNH TRANH PHONG", 58, GOLD, 0.5, 10)
	_text(Vector2(c, 145), "Bản thử số 2 · 6 tu sĩ vào, 1 người ra", 21, PAPER)
	var x := c - 390.0
	for i in 3:
		var m: String = GameData.MANUALS.keys()[i]
		_text(Vector2(x + 250 + i * 225, 208), GameData.MANUALS[m], 20, GameData.ELEMENT_COLOR[m])
	for j in GameData.TREASURES.size():
		var t: String = GameData.TREASURES.keys()[j]
		var y := 250.0 + j * 69.0
		View.draw_icon(self, t, Vector2(x - 8, y), 1.3, Color("f0cf7a"))
		_text(Vector2(x + 20, y + 7), GameData.TREASURES[t], 20, Color("f0cf7a"), 0.0)
		for i in 3:
			var m2: String = GameData.MANUALS.keys()[i]
			var sk: Array = GameData.SKILLS[t + "+" + m2]
			var q := Vector2(x + 250 + i * 225, y)
			draw_rect(Rect2(q - Vector2(108, 30), Vector2(216, 60)), INK)
			draw_rect(Rect2(q - Vector2(108, 30), Vector2(4, 60)), GameData.ELEMENT_COLOR[m2])
			_text(q + Vector2(2, -4), sk[0], 18, PAPER, 0.5, 0)
			_text(q + Vector2(2, 19), sk[1], 13, Color("b9c7be"), 0.5, 0)
	_text(Vector2(c, 536), "Nhặt 1 pháp bảo + 1 bí kíp để có chiêu. Gom linh thạch rồi đứng yên để đột phá.", 20, PAPER)
	_text(Vector2(c, 568), "Phím:  WASD di chuyển · J hoặc Cách đánh · K chiêu · L lướt · E đột phá · F đổi đồ · Esc dừng", 17, Color("b9c7be"))
	var glow := 0.65 + 0.35 * sin(clock * 3.5)
	_text(Vector2(c, 640), "Chạm hoặc bấm phím Cách để bắt đầu", 30, Color(GOLD.lightened(0.2), glow))


func _draw_over() -> void:
	var k := clampf(over_t * 2.0, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.05, 0.05, 0.66 * k))
	var c := size / 2.0
	var win := me.place == 1
	_text(c + Vector2(0, -110), "ĐỘC BÁ BÍ CẢNH" if win else "ĐẠO TIÊU", 62, Color(GOLD if win else Color("ef8a7b"), k), 0.5, 10)
	_text(c + Vector2(0, -50), "Hạng %d / %d" % [me.place, world.fighters.size()], 32, Color(PAPER, k))
	var skill_name: String = "chưa có chiêu" if me.skill() == "" else GameData.SKILLS[me.skill()][0]
	_text(c + Vector2(0, -8), "Hạ gục %d   ·   %s   ·   %s" % [me.kills, GameData.REALMS[me.realm]["name"], skill_name], 22, Color(PAPER, k))
	if over_t > 1.0:
		_text(c + Vector2(0, 90), "Chạm hoặc bấm phím Cách để chơi lại", 26, Color(GOLD.lightened(0.2), 0.65 + 0.35 * sin(clock * 3.5)))
