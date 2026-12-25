extends Node3D
## Ghép bãi tập, nhân vật, camera, nút bấm. Phím và chuột dùng khi chơi trên máy tính.

var arena := Arena.new()
var player := Player.new()
var rig := CameraRig.new()
var hud := Hud.new()
var duel := Match.new()
var map := BanDo.new()
var panel := BangChieu.new()
var net := Mang.new()
var room := BangPhong.new()
var cave := BangDongPhu.new()
var lands := DaiLuc.new()
var guide := CamNang.new()
var meter := DoMay.new()
var home := DongPhu.new()
var music := Nhac.new()
var cinema := CanhPhim.new()
var sounds := TiengVung.new()
const SAVE := "user://cai_dat.cfg"
const KEYS := {KEY_SPACE: &"jump", KEY_SHIFT: &"dash", KEY_Q: &"skill1", KEY_E: &"skill2", KEY_R: &"skill3", KEY_X: &"swap", KEY_F: &"thien", KEY_G: &"long", KEY_V: &"form", KEY_C: &"scan"}


func _ready() -> void:
	arena.rig = rig
	add_child(arena)
	player.arena = arena
	arena.me = player
	player.rig = rig
	player.position = Vector3(0, 0.1, 5)
	player.face = PI
	add_child(player)
	rig.target = player
	add_child(rig)
	rig.snap()
	duel.arena = arena
	duel.player = player
	duel.net = net
	net.duel = duel
	net.player = player
	add_child(duel)
	add_child(net)
	hud.duel = duel
	hud.player = player
	hud.rig = rig
	hud.quality_changed.connect(arena.quality)
	arena.hint.connect(func(t: String) -> void: hud.note(t, 4.0))
	var layer := CanvasLayer.new()
	layer.add_child(hud)
	map.player = player
	map.duel = duel
	hud.map = map
	layer.add_child(map)
	panel.player = player
	panel.hud = hud
	hud.panel = panel
	layer.add_child(panel)
	room.net = net
	room.hud = hud
	room.player = player
	hud.room = room
	hud.net = net
	layer.add_child(room)
	home.fetch()
	arena.home = home
	duel.home = home
	cave.home = home
	cave.hud = hud
	cave.player = player
	hud.cave = cave
	lands.hud = hud
	hud.lands = lands
	guide.hud = hud
	guide.player = player
	hud.guide = guide
	layer.add_child(cave)
	layer.add_child(lands)
	layer.add_child(guide)
	meter.hud = hud
	meter.player = player
	meter.map = map
	hud.meter = meter
	layer.add_child(meter)
	player.robe = DongPhu.ROBES[home.robe][2]
	player.hero.dye(player.robe)
	add_child(layer)
	if OS.has_feature("mobile"):
		hud.quality = 0
	var saved := ConfigFile.new()          # nhớ mức đồ họa lần trước
	if saved.load(SAVE) == OK:
		hud.quality = clampi(saved.get_value("hinh", "do_hoa", hud.quality), 0, 2)
	hud.quality_changed.connect(func(q: int) -> void:
		saved.set_value("hinh", "do_hoa", q)
		saved.save(SAVE))
	music.player = player
	music.duel = duel
	music.on = saved.get_value("am", "nhac", true)
	add_child(music)
	hud.music = music
	hud.music_changed.connect(func(on: bool) -> void:
		saved.set_value("am", "nhac", on)
		saved.save(SAVE))
	cinema.arena = arena
	cinema.player = player
	cinema.duel = duel
	cinema.rig = rig
	add_child(cinema)
	hud.cinema = cinema
	arena.bt.stage(true, false)
	sounds.player = player
	add_child(sounds)
	arena.quality(hud.quality)
	arena.spells.clash.film = clampi(saved.get_value("hinh", "dau_chieu", 0), 0, 2)
	hud.film_changed.connect(func(k: int) -> void:
		saved.set_value("hinh", "dau_chieu", k)
		saved.save(SAVE))
	if DisplayServer.get_name() != "headless" and not OS.has_environment("NO_DAWN"):      # chạy thử không màn hình thì đứng ở sân tập
		var first := MoCanh.new()
		first.player = player
		first.hud = hud
		if not hud.touch_mode and not OS.has_feature("mobile"):
			first.tip = "Sân tập ở sau lưng, đi theo đường đá.   H: cẩm nang   Tab: chiêu   B: vào trận   N: đại lục"
		else:
			first.tip = "Sân tập ở sau lưng, đi theo đường đá"
		layer.add_child(first)
		first.place()
	elif not hud.touch_mode:
		hud.note("H: cẩm nang   Tab: chiêu   B: đấu bot   P: đấu bạn   O: Động Phủ   F: độ kiếp   G: hóa hình   M: bản đồ", 5.0)


## Cửa sổ thường và toàn màn hình. Chạy lồng trong Godot thì cửa sổ thuộc về Godot, không tự phóng được.
func _full_screen() -> void:
	if Engine.is_embedded_in_editor():
		hud.note("Đang chạy trong Godot: chọn Stretch to Fit ở thanh trên khung game", 4.0)
		return
	var w := get_window()
	w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN


## Nút quay lại của điện thoại: đóng bảng chiêu, không thoát game giữa trận.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if map.big:
			map.toggle()
		elif panel.visible:
			panel.toggle()
		elif room.visible:
			room.toggle()
		elif cave.visible:
			cave.toggle()
		elif lands.visible:
			lands.toggle()
		elif guide.visible:
			guide.toggle()
		elif meter.visible:
			meter.toggle()


func _unhandled_input(e: InputEvent) -> void:
	if cinema.on and e.is_pressed() and (e is InputEventKey or e is InputEventMouseButton):
		cinema.skip()
	if e is InputEventKey and not e.echo:
		if not e.pressed and e.keycode == KEY_SPACE:
			player.release_jump()
		if not e.pressed and KEYS.has(e.keycode):
			player.release(KEYS[e.keycode])
		if meter.visible:
			if e.pressed and (e.keycode == KEY_ESCAPE or e.keycode == KEY_F4):
				meter.toggle()
		elif e.pressed and e.keycode == KEY_F4 and not duel.solo:
			meter.toggle()
		elif guide.visible:
			if e.pressed and (e.keycode == KEY_ESCAPE or e.keycode == KEY_H):
				guide.toggle()
			elif e.pressed and (e.keycode == KEY_LEFT or e.keycode == KEY_RIGHT):
				guide.turn(guide.page + (1 if e.keycode == KEY_RIGHT else -1))
		elif room.visible:
			if e.pressed:
				room.key(e)
		elif cave.visible:
			if e.pressed and (e.keycode == KEY_ESCAPE or e.keycode == KEY_O):
				cave.toggle()
		elif lands.visible:
			if e.pressed and (e.keycode == KEY_ESCAPE or e.keycode == KEY_N):
				lands.toggle()
		elif e.pressed and e.keycode == KEY_N and not duel.running and not panel.visible:
			lands.toggle()
		elif e.pressed and e.keycode == KEY_H and not duel.running and not panel.visible:
			guide.toggle()
		elif e.pressed and e.keycode == KEY_O and not duel.running:
			cave.toggle()
		elif e.pressed and (e.keycode == KEY_M or (map.big and e.keycode == KEY_ESCAPE)) and not player.clash:
			map.toggle()
		elif e.pressed and e.keycode == KEY_TAB:
			panel.toggle()
		elif panel.visible:
			if e.pressed and e.keycode == KEY_ESCAPE:
				panel.toggle()
			elif e.pressed and e.keycode == KEY_X:
				hud.fire(&"swap")
			elif e.pressed and panel.over != &"" and KEYS.has(e.keycode):
				panel.put(panel.over, KEYS[e.keycode])
		elif e.pressed and KEYS.has(e.keycode):
			hud.fire(KEYS[e.keycode])
		elif e.pressed and e.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			player.hold_attack = false
		elif e.pressed and e.keycode == KEY_B:
			hud.toggle_match()
		elif e.pressed and e.keycode == KEY_P and not duel.running:
			room.toggle()
		elif e.pressed and (e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER) and duel.result != "":
			hud.again()
		elif e.pressed and e.keycode == KEY_F1:
			hud.next_quality()
		elif e.pressed and e.keycode == KEY_F2:
			hud.next_film()
		elif e.pressed and e.keycode == KEY_F3:
			hud.next_music()
		elif e.pressed and e.keycode == KEY_F11:
			_full_screen()
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rig.look(e.relative * 0.0026)
	elif e is InputEventMouseButton:
		if e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and e.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif e.button_index == MOUSE_BUTTON_LEFT:
			player.hold_attack = e.pressed
			if e.pressed:
				hud.fire(&"attack")
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			rig.add_zoom(-0.4)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			rig.add_zoom(0.4)


func _process(dt: float) -> void:
	arena.steady(dt)
	var k := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if hud.stick != Vector2.ZERO:
		player.wish = hud.stick.limit_length(1.0)
		player.sprint = hud.stick.length() > 0.95
	else:
		player.wish = k.limit_length(1.0)
		player.sprint = k != Vector2.ZERO
	rig.update(Vector2(player.velocity.x, player.velocity.z).length(), dt)
	arena.part(rig.cam.global_position, player.aim(), smoothstep(0.0, 0.5, rig._gaze) if rig.film_k <= 0.0 else 0.0)
	arena.grass_mat.set_shader_parameter("pusher", player.global_position)
