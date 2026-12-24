extends CanvasLayer
## Màn hình tải: nạp tài nguyên, dựng bí cảnh, hâm nóng mọi hiệu ứng rồi mới cho vào chơi.

const GAME := "res://main.tscn"
const TIPS := ["Bấm X hoặc nút Đổi bộ để thay cả ba chiêu ngay giữa trận", "Lướt đúng lúc dư chấn lan tới thì không mất máu", "Tuyệt kỹ của địch hiện vòng đỏ trên đất trước khi giáng", "Hóa thân khổng lồ: đánh là nện, lướt là húc, nhảy là giậm trời", "Chỗ đất còn cháy vẫn gây sát thương, đừng đứng lại"]
var _bar := ColorRect.new()
var _back := ColorRect.new()
var _say := Label.new()
var _tip := Label.new()
var _cover := Control.new()
var _k := 0.0
var _goal := 0.0


func _ready() -> void:
	layer = 100
	add_child(_cover)
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := TextureRect.new()
	bg.texture = load("res://ui/nen_tai.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.add_child(bg)
	var dim := TextureRect.new()              # tối dần xuống đáy cho chữ dễ đọc
	var gr := GradientTexture2D.new()
	gr.gradient = Gradient.new()
	gr.gradient.colors = PackedColorArray([Color(0.02, 0.01, 0.02, 0.0), Color(0.02, 0.01, 0.02, 0.94)])
	gr.fill_from = Vector2(0, 0.45)
	gr.fill_to = Vector2(0, 0.95)
	dim.texture = gr
	dim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.add_child(dim)
	var title := _label("Bí Cảnh Tranh Phong", 74, preload("res://fonts/Charm-Bold.ttf"), Color(1.0, 0.86, 0.55), -218)
	title.add_theme_constant_override("outline_size", 14)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.01, 0.8))
	for r: Array in [[_back, Color(1, 1, 1, 0.16)], [_bar, Color(1.0, 0.80, 0.42)]]:
		r[0].color = r[1]
		r[0].anchor_left = 0.5
		r[0].anchor_right = 0.5
		r[0].anchor_top = 1.0
		r[0].anchor_bottom = 1.0
		r[0].offset_left = -260
		r[0].offset_right = 260
		r[0].offset_top = -92
		r[0].offset_bottom = -86
		_cover.add_child(r[0])
	_say = _label("Đang mở bí cảnh", 20, preload("res://fonts/BeVietnamPro-SemiBold.ttf"), Color(1, 1, 1, 0.92), -78)
	_tip = _label(TIPS.pick_random(), 17, preload("res://fonts/BeVietnamPro-SemiBold.ttf"), Color(1, 1, 1, 0.6), -46)
	_show(0.0)
	_go.call_deferred()


func _label(t: String, size: int, font: Font, c: Color, y: float) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	l.offset_top = y
	l.offset_bottom = y + size * 1.5
	_cover.add_child(l)
	return l


func _show(k: float) -> void:
	_goal = maxf(_goal, k)
	_k = _goal
	_bar.offset_right = -260.0 + 520.0 * _k


func _go() -> void:
	var tree := get_tree()
	await tree.process_frame
	await tree.process_frame
	ResourceLoader.load_threaded_request(GAME, "", true)
	var at := []
	while ResourceLoader.load_threaded_get_status(GAME, at) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_show(0.15 * at[0])
		await tree.process_frame
	var game: Node3D = (ResourceLoader.load_threaded_get(GAME) as PackedScene).instantiate()
	_say.text = "Đang dựng núi non"
	_show(0.18)
	await tree.process_frame
	await tree.process_frame
	tree.root.add_child(game)
	_say.text = "Đang luyện chiêu thức"
	_show(0.35)
	await tree.process_frame
	if DisplayServer.get_name() != "headless":
		await HamNong.new().run(game, func(k: float) -> void: _show(0.35 + 0.65 * k))
	tree.current_scene = game
	var fade := create_tween()
	fade.tween_property(_cover, "modulate:a", 0.0, 0.35)
	await fade.finished
	queue_free()
