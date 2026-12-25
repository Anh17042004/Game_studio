class_name MoCanh
extends Control
## Lúc vừa mở game: màn đen tan dần, Bạch y đứng chắp tay trên mỏm đá nhìn sang Tiên Sơn, tên vùng đất hiện như đề chữ trên tranh.
## Người chơi động vào là chơi được ngay, chữ tự tan.

const AT := Vector2(-1.0, -73.0)
var player: Player
var hud: Hud
var tip := ""
var t := 0.0
var _go := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Đưa người chơi lên mỏm đá, quay mặt về Tiên Sơn.
func place() -> void:
	player.global_position = Vector3(AT.x, player.arena.height(AT.x, AT.y) + 0.05, AT.y)
	player.reset_physics_interpolation()
	player.face = PI
	player.rig.yaw = 0.0
	player.rig.pitch = -0.02
	player.rig.snap()
	player.dawn = 2.5
	player.still = Player.GAZE + 1.0
	player.hero.view = 1.0
	player.hero._view = 1.0
	player.rig._view = 1.0


func _process(dt: float) -> void:
	if get_tree().root.has_node("MoDau") and get_tree().current_scene != player.get_parent():
		place()                           # còn đang nạp chiêu thức sau màn chờ
		return
	t += minf(dt, 0.05)                 # khung đầu nạp chậm thì chữ không nhảy cóc
	if t > 0.8 and (player.hero.view == 0.0 or player.arena.live):
		_go += dt
	if _go > 0.7 or t > 9.0:
		if tip != "":
			hud.note(tip, 5.0)
		queue_free()
	queue_redraw()


func _draw() -> void:
	var dark := 1.0 - smoothstep(0.25, 1.9, t)
	if dark > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.025, 0.03, dark))
	var a := smoothstep(1.3, 2.6, t) * (1.0 - smoothstep(6.6, 8.6, t)) * (1.0 - smoothstep(0.0, 0.7, _go))
	if a <= 0.0:
		return
	var o := Vector2(size.x * 0.60, size.y * 0.80)
	for e: Array in [["Đông Thổ", 74, 0.0], ["Thanh Vân Tiên Cảnh", 38, 50.0]]:
		var p := o + Vector2(8.0 * (1.0 - smoothstep(1.3, 3.4, t)), e[2])
		draw_string_outline(Hud.BRUSH, p, e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, e[1], 12, Color(0.05, 0.04, 0.03, 0.55 * a))
		draw_string(Hud.BRUSH, p, e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, e[1], Color(1.0, 0.95, 0.82, a))
