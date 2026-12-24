extends Node3D
## Ghép bãi tập, nhân vật, camera, nút bấm. Phím và chuột dùng khi chơi trên máy tính.

var arena := Arena.new()
var player := Player.new()
var rig := CameraRig.new()
var hud := Hud.new()
var duel := Match.new()
var panel := BangChieu.new()
var net := Mang.new()
var room := BangPhong.new()
var music := Nhac.new()
const SAVE := "user://cai_dat.cfg"
const KEYS := {KEY_SPACE: &"jump", KEY_SHIFT: &"dash", KEY_Q: &"skill1", KEY_E: &"skill2", KEY_R: &"skill3", KEY_X: &"swap", KEY_F: &"thien"}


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
	arena.quality(hud.quality)
	arena.spells.clash.film = clampi(saved.get_value("hinh", "dau_chieu", 0), 0, 2)
	hud.film_changed.connect(func(k: int) -> void:
		saved.set_value("hinh", "dau_chieu", k)
		saved.save(SAVE))
	if not hud.touch_mode:
		hud.note("Tab: chọn chiêu   B: đấu với 5 tu sĩ   P: đấu với bạn   F: xem độ kiếp", 5.0)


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
		if panel.visible:
			panel.toggle()
		elif room.visible:
			room.toggle()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and not e.echo:
		if not e.pressed and e.keycode == KEY_SPACE:
			player.release_jump()
		if not e.pressed and KEYS.has(e.keycode):
			player.release(KEYS[e.keycode])
		if room.visible:
			if e.pressed:
				room.key(e)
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
