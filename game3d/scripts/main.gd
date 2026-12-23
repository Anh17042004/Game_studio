extends Node3D
## Ghép bãi tập, nhân vật, camera, nút bấm. Phím và chuột dùng khi chơi trên máy tính.

var arena := Arena.new()
var player := Player.new()
var rig := CameraRig.new()
var hud := Hud.new()
var duel := Match.new()
var panel := BangChieu.new()
const KEYS := {KEY_SPACE: &"jump", KEY_SHIFT: &"dash", KEY_Q: &"skill1", KEY_E: &"skill2", KEY_R: &"skill3"}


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
	add_child(duel)
	hud.duel = duel
	hud.player = player
	hud.rig = rig
	hud.quality_changed.connect(arena.quality)
	var layer := CanvasLayer.new()
	layer.add_child(hud)
	panel.player = player
	panel.hud = hud
	hud.panel = panel
	layer.add_child(panel)
	add_child(layer)
	if OS.has_feature("mobile"):
		hud.quality = 1
	arena.quality(hud.quality)
	if not hud.touch_mode:
		hud.note("Bấm Tab để mở bảng chọn chiêu, bấm B để đấu với 5 tu sĩ", 5.0)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and not e.echo:
		if not e.pressed and e.keycode == KEY_SPACE:
			player.release_jump()
		if not e.pressed and KEYS.has(e.keycode):
			player.release(KEYS[e.keycode])
		if e.pressed and e.keycode == KEY_TAB:
			panel.toggle()
		elif panel.visible:
			if e.pressed and e.keycode == KEY_ESCAPE:
				panel.toggle()
			elif e.pressed and panel.over != &"" and KEYS.has(e.keycode):
				panel.put(panel.over, KEYS[e.keycode])
		elif e.pressed and KEYS.has(e.keycode):
			hud.fire(KEYS[e.keycode])
		elif e.pressed and e.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			player.hold_attack = false
		elif e.pressed and e.keycode == KEY_B:
			hud.toggle_match()
		elif e.pressed and e.keycode == KEY_F1:
			hud.next_quality()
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
	arena.grass_mat.set_shader_parameter("pusher", player.global_position)
