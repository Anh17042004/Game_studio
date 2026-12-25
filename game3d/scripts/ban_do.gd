class_name BanDo
extends Control
## Bản đồ bí cảnh: hình tròn nhỏ ở góc trái trên, chạm vào hoặc bấm M thì mở bản đồ lớn. Bắc luôn ở trên.

const HALF := 205.0                        # ảnh bản đồ vẽ từ -HALF tới HALF mét
const PIC: Texture2D = preload("res://ui/ban_do.png")
const FONT := preload("res://fonts/BeVietnamPro-SemiBold.ttf")
const BRUSH := preload("res://fonts/Charm-Bold.ttf")
const GOLD := Color(0.86, 0.72, 0.45)
const SMALL := 74.0                        # bán kính bản đồ nhỏ trên màn hình
const REACH := 78.0                        # bản đồ nhỏ thấy xa bấy nhiêu mét
const NAMES := [[Vector2(-141, 0), "Kiếm Trủng", Color(0.80, 0.90, 1.0)], [Vector2(141, 0), "Huyết Trì", Color(1.0, 0.62, 0.55)], [Vector2(0, 141), "Cổ Dược Viên", Color(0.66, 1.0, 0.76)],
	[Vector2(0, -150), "Tiên Sơn Phù Đảo", Color(1.0, 0.92, 0.70)], [Vector2(0, 0), "Bí Cảnh", Color(1.0, 0.95, 0.82)]]

var player: Player
var duel: Match
var big := false
var _t := 0.0
var _open := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func center() -> Vector2:
	return Vector2(22 + SMALL, 52 + SMALL)


func hit(p: Vector2) -> bool:
	return big or p.distance_to(center()) < SMALL + 6.0


func toggle() -> void:
	big = not big
	queue_redraw()


func _process(dt: float) -> void:
	visible = not player.clash and duel.result == "" and not player.arena.rig.film_k > 0.5
	if player.clash:
		big = false
	_open = move_toward(_open, 1.0 if big else 0.0, dt * 6.0)
	_t -= dt
	if _t <= 0.0 or _open > 0.0:               # bản đồ nhỏ vẽ lại mỗi giây 20 lần là đủ
		_t = 0.05
		queue_redraw()


func _say(p: Vector2, t: String, s: int, c: Color, font: Font = FONT) -> void:
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	draw_string_outline(font, p - Vector2(w / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 5, Color(0, 0, 0, 0.65))
	draw_string(font, p - Vector2(w / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)


func _draw() -> void:
	if _open < 1.0:
		_round()
	if _open > 0.0:
		_sheet(smoothstep(0.0, 1.0, _open))


func _me() -> Vector2:
	if player.arena.tg.guest == player:    # ở tiểu thế giới: bản đồ đứng yên tại khe nứt
		return Vector2(player.arena.tg._khe.position.x, player.arena.tg._khe.position.z)
	if player.arena.dong.guest == player:
		return ThuyLiem.POOL
	return Vector2(player.global_position.x, player.global_position.z)


## Bản đồ nhỏ: hình tròn quanh người chơi.
func _round() -> void:
	var o := center()
	var me := _me()
	var k := SMALL / REACH
	var P := PackedVector2Array()
	var U := PackedVector2Array()
	for i in 40:
		var d := Vector2(sin(TAU * i / 40.0), -cos(TAU * i / 40.0))
		P.append(o + d * SMALL)
		U.append((me + d * REACH + Vector2.ONE * HALF) / (2.0 * HALF))
	draw_circle(o, SMALL + 3.0, Color(0.03, 0.04, 0.05, 0.75), true, -1.0, true)
	draw_colored_polygon(P, Color(1, 1, 1, 0.92), U, PIC)
	var put := func(w: Vector2) -> Vector2: return o + (w - me) * k
	var su := player.arena.su
	if su.on:
		_ring(put.call(su.c), su.r * k, Color(0.80, 0.56, 1.0, 0.95), 2.5, o, SMALL)
		if su.phase + 1 < BiCanh.PHASE.size() and not su.closing:
			_ring(put.call(su._path[su.phase + 2]), float(BiCanh.PHASE[su.phase + 1][2]) * k, Color(1, 1, 1, 0.55), 1.5, o, SMALL)
	for e: Array in _things():
		var p: Vector2 = put.call(e[0])
		var far := p.distance_to(o)
		if far > SMALL - 7.0:                  # ngoài tầm: ghim vào mép để biết hướng
			if not e[2]:
				continue
			p = o + (p - o) / far * (SMALL - 7.0)
		_gem(p, 5.0 if far <= SMALL - 7.0 else 3.8, e[1])
	for q: Vector2 in _foes():
		var p: Vector2 = put.call(q)
		if p.distance_to(o) < SMALL - 5.0:
			draw_circle(p, 4.2, Color(0, 0, 0, 0.6), true, -1.0, true)
			draw_circle(p, 3.2, Color(1.0, 0.32, 0.26), true, -1.0, true)
	_arrow(o, 8.0)
	draw_arc(o, SMALL + 1.0, 0, TAU, 56, Color(GOLD, 0.9), 2.5, true)
	_say(o + Vector2(0, -SMALL + 14), "B", 13, Color(1.0, 0.92, 0.72))


## Bản đồ lớn: cả bí cảnh, tên từng vùng, vòng Kiếp Khí hiện tại và vòng kế tiếp.
func _sheet(a: float) -> void:
	var w := minf(size.y - 60.0, size.x - 40.0) * lerpf(0.92, 1.0, a)
	var r := Rect2(size / 2 - Vector2.ONE * w / 2, Vector2.ONE * w)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45 * a))
	draw_rect(r.grow(7), Color(0.05, 0.06, 0.07, 0.95 * a))
	draw_texture_rect(PIC, r, false, Color(1, 1, 1, a))
	draw_rect(r.grow(3), Color(GOLD, 0.9 * a), false, 2.0)
	draw_rect(r.grow(7), Color(GOLD, 0.4 * a), false, 1.0)
	if a < 0.95:
		return
	var k := w / (2.0 * HALF)
	var put := func(q: Vector2) -> Vector2: return r.position + (q + Vector2.ONE * HALF) * k
	var su := player.arena.su
	if su.on:
		_ring(put.call(su.c), su.r * k, Color(0.84, 0.60, 1.0, 0.95), 3.0, r.get_center(), 0.0, r)
		if su.phase + 1 < BiCanh.PHASE.size() and not su.closing:
			_ring(put.call(su._path[su.phase + 2]), float(BiCanh.PHASE[su.phase + 1][2]) * k, Color(1, 1, 1, 0.75), 2.0, r.get_center(), 0.0, r)
	for e: Array in NAMES:
		_say(put.call(e[0]) + Vector2(0, -22.0 if e[0] != Vector2.ZERO else 46.0), e[1], 26, e[2], BRUSH)
	for e: Array in _things():
		_gem(put.call(e[0]), 7.0, e[1])
		if e[3] != "":
			_say(put.call(e[0]) + Vector2(0, 23), e[3], 13, e[1].lerp(Color.WHITE, 0.3))
	for q: Vector2 in _foes():
		draw_circle(put.call(q), 5.0, Color(1.0, 0.32, 0.26), true, -1.0, true)
	_arrow(put.call(_me()), 11.0)
	var line := su.word() if su.on else "Cầu đá và bậc đá nổi nối các vùng với nhau"
	_say(Vector2(size.x / 2, r.end.y - 14), line + "   ·   chạm" + ("" if DisplayServer.is_touchscreen_available() else " hoặc bấm M") + " để đóng", 15, Color(1, 1, 1, 0.9))


func _arrow(p: Vector2, s: float) -> void:
	var f := Vector2(-sin(player.rig.yaw), -cos(player.rig.yaw))      # hướng đang nhìn
	var side := Vector2(-f.y, f.x)
	var q := PackedVector2Array([p + f * s * 1.25, p - f * s * 0.8 + side * s * 0.85, p - f * s * 0.35, p - f * s * 0.8 - side * s * 0.85])
	draw_colored_polygon(q, Color(1.0, 0.96, 0.80))
	q.append(q[0])
	draw_polyline(q, Color(0.10, 0.07, 0.03, 0.9), 1.5, true)


func _gem(p: Vector2, s: float, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s - 1.5), p + Vector2(s + 1.5, 0), p + Vector2(0, s + 1.5), p + Vector2(-s - 1.5, 0)]), Color(0, 0, 0, 0.65))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s), p + Vector2(s, 0), p + Vector2(0, s), p + Vector2(-s, 0)]), c)


## Vòng tròn chỉ vẽ phần nằm trong khung.
func _ring(c: Vector2, r: float, tint: Color, wide: float, o: Vector2, inside: float, box := Rect2()) -> void:
	var last := Vector2.INF
	for i in 97:
		var p := c + Vector2(sin(TAU * i / 96.0), cos(TAU * i / 96.0)) * r
		var show_ := p.distance_to(o) < inside if inside > 0.0 else box.has_point(p)
		if show_ and last != Vector2.INF:
			draw_line(last, p, tint, wide, true)
		last = p if show_ else Vector2.INF


## Thứ đáng tới: [vị trí, màu, có ghim vào mép khi ở xa không, tên].
func _things() -> Array:
	var ar := player.arena
	var o := []
	if ar.su.on:
		for m: Array in ar.su.marks():
			o.append([Vector2(m[0].x, m[0].z), m[2], true, m[1]])
	elif not duel.running:
		o.append([Vector2(KiemTrung.C.x, KiemTrung.C.y), Color(0.66, 0.88, 1.0), false, ""])
	for e: Array in ar.ky.dots():
		o.append(e)
	for q: Vector3 in ar.tu.wells:
		o.append([Vector2(q.x, q.z), Color(0.45, 0.95, 0.85, 0.9), false, ""])
	if ar.wire == null:
		for h in ar.ld.herbs:
			if h["live"]:
				o.append([Vector2(h["at"].x, h["at"].z), LinhDuoc.TINT[h["kind"]], false, ""])
	return o


## Địch chỉ lộ trên bản đồ khi vừa ra đòn hoặc ở rất gần.
func _foes() -> Array:
	var o := []
	if not duel.running:
		return o
	for b: Player in duel.foes():
		if b.alive() and b.hero.visible and not b.clash:
			var far := b.global_position.distance_to(player.global_position)
			if far < 16.0 or (far < 70.0 and b.cd.get(&"attack", 0.0) > 0.0):
				o.append(Vector2(b.global_position.x, b.global_position.z))
	return o
