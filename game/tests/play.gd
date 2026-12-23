extends SceneTree
## Chạy game thật, giả lập chạm màn hình và chụp ảnh: -s tests/play.gd -- <thư mục ảnh>

var bad := 0
var dir := ""
var main: Node


func check(ok: bool, what: String) -> void:
	print(("ĐẠT   " if ok else "HỎNG  ") + what)
	bad += 0 if ok else 1


func wait(s: float) -> void:
	await create_timer(s).timeout


func touch(i: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = root.get_final_transform() * p
	e.pressed = down
	Input.parse_input_event(e)


func drag(i: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = root.get_final_transform() * p
	Input.parse_input_event(e)


func key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)


func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir + "/" + n + ".png")


func _initialize() -> void:
	dir = OS.get_cmdline_user_args()[0]
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_go.call_deferred()


func _go() -> void:
	var f0 := ThemeDB.fallback_font
	var missing := ""
	for ch in "ĂÂĐÊÔƠƯăâđêôơưẤấỆệỒồỬửỹỵ·":
		if not f0.has_char(ch.unicode_at(0)):
			missing += ch
	check(missing == "", "Phông chữ đủ dấu tiếng Việt" + missing)
	await wait(1.5)
	await shot("1_menu")
	touch(0, Vector2(640, 600), true)
	await wait(0.1)
	touch(0, Vector2(640, 600), false)
	check(main.hud.screen == "play", "Chạm để vào trận")
	var b0: Dictionary = main.hud.buttons()
	check(main.hud.size.x >= 1280 and b0["attack"]["p"].x > 1000 and b0["attack"]["p"].y > 500, "Nút bấm nằm góc phải dưới, giao diện phủ kín màn hình")
	main.new_match(false, 42)
	for f: Fighter in main.world.fighters:
		if f != main.me:
			f.brain = null
	var me: Fighter = main.me
	var x0 := me.pos.x
	touch(0, Vector2(200, 500), true)
	drag(0, Vector2(290, 500))
	await wait(0.5)
	check(me.pos.x > x0 + 50.0, "Cần ảo di chuyển nhân vật (đi %d)" % (me.pos.x - x0))
	var foe: Fighter = main.world.fighters[1]
	foe.pos = me.pos + Vector2(280, 0)
	var b: Dictionary = main.hud.buttons()
	touch(1, b["attack"]["p"], true)
	await wait(0.15)
	await shot("1b_chuong")
	await wait(0.85)
	check(foe.hp < foe.max_hp(), "Vừa chạy vừa giữ nút Chưởng bằng ngón thứ hai")
	touch(1, Vector2.ZERO, false)
	touch(0, Vector2.ZERO, false)
	await wait(0.1)
	check(me.in_move == Vector2.ZERO and not me.in_attack, "Nhả tay thì dừng")
	x0 = me.pos.x
	key(KEY_A, true)
	await wait(0.4)
	key(KEY_A, false)
	check(me.pos.x < x0 - 30.0, "Phím A đi sang trái")
	var n := 2
	for combo: Array in [["kiem", "hoa"], ["holo", "loi"], ["chuong", "bang"], ["an", "hoa"], ["an", "bang"]]:
		me.treasure = combo[0]
		me.manual = combo[1]
		me.cd_skill = 0.0
		foe.hp = foe.max_hp()
		foe.pos = me.pos + Vector2(150, -30)
		touch(2, main.hud.buttons()["skill"]["p"], true)
		await wait({"kiem": 0.16, "holo": 1.1, "chuong": 0.2, "an": 0.12}[combo[0]])
		await shot("%d_%s_%s" % [n, combo[0], combo[1]])
		touch(2, Vector2.ZERO, false)
		await wait(0.7)
		check(foe.hp < foe.max_hp(), "Nút chiêu: " + GameData.SKILLS[combo[0] + "+" + combo[1]][0])
		n += 1
	main.world.areas.clear()
	foe.pos = me.pos + Vector2(900, 0)
	me.stones = 30
	main.world.add_item("treasure", "holo", me.pos + Vector2(20, 0))
	await wait(0.2)
	await shot("5_doi_do")
	touch(3, main.hud.buttons()["swap"]["p"], true)
	await wait(0.1)
	touch(3, Vector2.ZERO, false)
	check(me.treasure == "holo", "Nút Đổi")
	touch(3, main.hud.buttons()["break"]["p"], true)
	await wait(1.5)
	touch(3, Vector2.ZERO, false)
	await shot("6_dot_pha")
	await wait(1.4)
	check(me.realm == 1, "Nút Đột phá")
	key(KEY_ESCAPE, true)
	await wait(0.1)
	var t: float = main.world.time
	await wait(0.2)
	check(main.hud.paused and main.world.time == t, "Esc tạm dừng")
	key(KEY_ESCAPE, false)
	main.hud.paused = false
	main.world.damage(me, 9999.0, foe, "palm")
	await wait(1.6)
	await shot("7_thua")
	key(KEY_SPACE, true)
	await wait(0.2)
	key(KEY_SPACE, false)
	check(main.hud.screen == "play" and main.me.alive, "Chơi lại sau khi thua")
	main.new_match(false, 5)
	main.me.brain = Bot.new()
	await wait(9.0)
	await shot("8_tran_that")
	print("KẾT QUẢ: %s" % ("tất cả đều đạt" if bad == 0 else "%d mục hỏng" % bad))
	quit(1 if bad > 0 else 0)
