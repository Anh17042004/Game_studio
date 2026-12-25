class_name DoMay
extends Control
## Đo máy: tắt thử từng nhóm hình trong chốc lát rồi so tốc độ, để biết trên chính máy này thứ gì làm game chậm. Chạm vào số hình/giây ở góc trái trên để mở.

const FONT := Hud.FONT
const GOLD := Hud.GOLD
const SETTLE := 0.45               # chờ máy ổn định rồi mới tính
const LONG := 1.5

var player: Player
var hud: Hud
var map: Control
var running := false
var out: Array[Array] = []         # [tên phép thử, mili giây mỗi khung, mili giây máy tính lo phần vẽ]
var _head: PackedStringArray = []
var _now := ""
var _skip := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func toggle() -> void:
	if running:
		_skip = true
		return
	if not visible and hud.cinema != null and hud.cinema.on:
		hud.note("Hết đoạn phim mở màn rồi hẵng đo")
		return
	visible = not visible
	if visible:
		player.hold_attack = false
		run()


func _gui_input(e: InputEvent) -> void:
	accept_event()
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		toggle()


## Trung bình một khung hình mất bao lâu khi đang ở trạng thái hiện tại.
func _time(label: String) -> void:
	_now = label
	queue_redraw()
	var tree := get_tree()
	var vp := get_viewport().get_viewport_rid()
	var t := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t < SETTLE * 1e6:
		await tree.process_frame
	t = Time.get_ticks_usec()
	var n := 0
	var cpu := 0.0
	while Time.get_ticks_usec() - t < LONG * 1e6 or n < 4:
		await tree.process_frame
		n += 1
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	out.append([label, (Time.get_ticks_usec() - t) / 1000.0 / n, cpu / n])


func _without(label: String, list: Array) -> void:
	if _skip:
		return
	var was := []
	for n: Node in list:
		if is_instance_valid(n) and n.get("visible") == true:
			was.append(n)
			n.set("visible", false)
	await _time(label)
	for n in was:
		if is_instance_valid(n):
			n.set("visible", true)


func run() -> void:
	running = true
	_skip = false
	out.clear()
	var ar := player.arena
	var vp := get_viewport()
	var most := Engine.max_fps
	Engine.max_fps = 0
	ar.fixed = true
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	var full := Vector2(vp.get_visible_rect().size) if vp.size == Vector2i.ZERO else Vector2(vp.size)
	var sharp := vp.scaling_3d_scale
	await _time("Như đang chơi")
	_head = [
		"%s  ·  %s" % [OS.get_model_name(), RenderingServer.get_video_adapter_name()],
		"Màn hình %d x %d, cảnh 3D vẽ ở %d x %d (%d%%), đồ họa %s, %s" % [full.x, full.y, full.x * sharp, full.y * sharp, roundi(sharp * 100), Hud.QUALITY[ar.fine], "trong trận" if hud.duel.running else "bãi tập"],
		"%d lệnh vẽ, %d nghìn tam giác, tính toán %.1f ms, mỗi nhịp vật lý %.1f ms, bộ nhớ hình %d MB" % [
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0]]
	get_tree().paused = true           # đứng hình rồi mới so, không thì trận đấu trôi đi làm lệch số
	await _time("Dừng mọi tính toán")
	if not _skip:
		vp.scaling_3d_scale = 0.25
		await _time("Cảnh 3D mờ đi còn 25%")
		vp.scaling_3d_scale = sharp
	if not _skip:
		var bg := ar.env.background_mode
		var amb := ar.env.ambient_light_source
		ar.env.background_mode = Environment.BG_COLOR
		ar.env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		await _time("Bỏ nền trời")
		ar.env.background_mode = bg
		ar.env.ambient_light_source = amb
	var green: Array = ar.grass.duplicate()
	green.append_array(ar.duoc.herbs)
	for b: Array in ar.leafy:
		green.append(b[0])
	await _without("Bỏ cỏ và lá cây", green)
	await _without("Bỏ mây, sương, nước, ánh sáng mờ", _see_through(ar))
	var folk := []
	for t: Player in [player] + hud.duel.bots:
		if is_instance_valid(t):
			folk.append(t.hero)
	await _without("Bỏ nhân vật", folk)
	await _without("Bỏ núi, đá, nhà cửa", [ar.tien, ar.trung, ar.chi, ar.duoc])
	await _without("Bỏ chữ và nút bấm", [hud, map])
	await _without("Bỏ cả cảnh, chỉ còn nút bấm", [ar])
	get_tree().paused = false
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), false)
	Engine.max_fps = most
	ar.fixed = false
	running = false
	if _skip:
		visible = false
	queue_redraw()


## Mọi lớp trong suốt của phong cảnh.
func _see_through(ar: Arena) -> Array:
	var o := []
	for home: Node in [ar.tien, ar.trung, ar.chi, ar.duoc]:
		for g: GeometryInstance3D in home.find_children("*", "GeometryInstance3D", true, false):
			var m := g.material_override
			if m == null and g is MeshInstance3D and g.mesh and g.mesh.get_surface_count() > 0:
				m = g.mesh.surface_get_material(0)
			if m is ShaderMaterial and m.shader and m.shader.resource_path.get_file().get_basename() in ["suong", "may_troi", "may_cum", "bien_may", "thac", "nuoc", "tia_nang", "dom_dom", "ho_mau"]:
				o.append(g)
	return o


func _line(p: Vector2, t: String, s: int, c: Color, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	draw_string(FONT, p, t, align, w, s, c)


func _draw() -> void:
	if running:                        # lúc đang đo chỉ vẽ một dòng nhỏ để không làm lệch số
		draw_rect(Rect2(size.x / 2 - 250, 16, 500, 40), Color(0.03, 0.04, 0.06, 0.8))
		_line(Vector2(size.x / 2 - 250, 43), "Đang đo %d/10: %s. Đứng yên nhé" % [out.size() + 1, _now], 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 500)
		return
	if out.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.06, 0.93))
	var x := size.x / 2 - 520
	_line(Vector2(x, 52), "Đo máy", 30, GOLD)
	for i in _head.size():
		_line(Vector2(x, 86 + i * 25), _head[i], 17, Color(1, 1, 1, 0.85))
	var y := 190.0
	_line(Vector2(x + 560, y - 14), "hình/giây", 15, Color(1, 1, 1, 0.55))
	_line(Vector2(x + 690, y - 14), "mỗi hình", 15, Color(1, 1, 1, 0.55))
	_line(Vector2(x + 820, y - 14), "nhẹ đi", 15, Color(1, 1, 1, 0.55))
	_line(Vector2(x + 940, y - 14), "lo việc vẽ", 15, Color(1, 1, 1, 0.55))
	for i in out.size():
		var r: Array = out[i]
		var base: float = out[mini(i, 2) / 2][1]      # dòng 2 so với lúc đang chơi, các dòng sau so với lúc đứng hình
		var save: float = base - r[1]
		var hot: bool = i > 0 and i < out.size() - 1 and save > base * 0.15
		var c := Color(1.0, 0.72, 0.35) if hot else Color(1, 1, 1, 0.92)
		_line(Vector2(x, y + 14 + i * 38), r[0], 20, c)
		_line(Vector2(x + 560, y + 14 + i * 38), "%.0f" % (1000.0 / r[1]), 20, c)
		_line(Vector2(x + 690, y + 14 + i * 38), "%.1f ms" % r[1], 20, c)
		if i > 0:
			_line(Vector2(x + 820, y + 14 + i * 38), "%.1f ms" % save, 20, c)
		_line(Vector2(x + 940, y + 14 + i * 38), "%.1f ms" % r[2], 20, c)
	_line(Vector2(x, size.y - 46), "Chụp màn hình này gửi lại để biết nên làm nhẹ chỗ nào. Dòng màu cam là chỗ tốn nhất. Chạm để đóng.", 17, GOLD)
