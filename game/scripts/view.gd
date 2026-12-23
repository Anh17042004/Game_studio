class_name View
extends Node2D
## Vẽ thế giới từ trạng thái của World. Chỉ đọc, không đổi luật chơi.

var world: World
var focus: Fighter
var sfx: Sfx
var shake := 0.0
var font: Font = ThemeDB.fallback_font
var parts: Array[Dictionary] = []
var floats: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var bolts: Array[Dictionary] = []
var trails: Array[Dictionary] = []
var clock := 0.0
var walk := {}
var ground := Node2D.new()
var ground_mat := ShaderMaterial.new()


func _ready() -> void:
	ground_mat.shader = load("res://scripts/ground.gdshader")
	var fn := FastNoiseLite.new()
	fn.frequency = 0.045
	fn.fractal_octaves = 2
	ground_mat.set_shader_parameter("noise_tex", ImageTexture.create_from_image(fn.get_seamless_image(256, 256)))
	ground.material = ground_mat
	ground.show_behind_parent = true
	ground.draw.connect(func() -> void: ground.draw_rect(Rect2(-900, -900, World.SIZE + 1800, World.SIZE + 1800), Color.WHITE))
	add_child(ground)


func reset(w: World, f: Fighter) -> void:
	world = w
	focus = f
	parts.clear()
	floats.clear()
	rings.clear()
	bolts.clear()
	trails.clear()
	walk.clear()


func burst(p: Vector2, n: int, color: Color, speed: float, life := 0.45, size := 5.0) -> void:
	if parts.size() > 500:
		return
	for i in n:
		var v := Vector2.RIGHT.rotated(randf() * TAU) * speed * randf_range(0.3, 1.0)
		parts.append({"p": p, "v": v, "t": 0.0, "life": life * randf_range(0.6, 1.2), "c": color, "s": size * randf_range(0.5, 1.2)})


func text(p: Vector2, s: String, color: Color, size := 20) -> void:
	floats.append({"p": p + Vector2(randf_range(-14, 14), -34), "s": s, "c": color, "t": 0.0, "z": size})


func handle(ev: Dictionary) -> void:
	var p: Vector2 = ev.get("p", focus.pos)
	var d := p.distance_to(focus.pos)
	var mine: bool = ev.get("f") == focus
	match ev["e"]:
		"palm":
			sfx.play("palm", d, -8.0 if mine else -14.0)
		"cast":
			var f: Fighter = ev["f"]
			var c: Color = GameData.ELEMENT_COLOR[f.manual]
			sfx.play({"kiem": "sword", "holo": "gourd", "chuong": "bell", "an": "boom"}[f.treasure], d, -3.0)
			text(p + Vector2(0, -34), GameData.SKILLS[ev["key"]][0], c.lightened(0.3), 22)
			burst(p, 14, c, 220.0)
		"ring":
			rings.append({"p": p, "r": ev["r"], "c": GameData.ELEMENT_COLOR[ev["elem"]], "t": 0.0, "life": 0.4, "w": 16.0})
			burst(p, 26, GameData.ELEMENT_COLOR[ev["elem"]], 480.0, 0.45, 6.0)
			_shake(d, 7.0)
		"hit":
			var by_me: bool = ev["src"] == focus
			burst(p, 7, Color("fff1d0"), 260.0, 0.3, 4.0)
			if by_me or mine:
				text(p, str(maxi(1, roundi(ev["n"]))), Color("ff6b5e") if mine else Color("ffe27a"), 24)
				_shake(0.0, 5.0 if mine else 2.0)
			sfx.play("hit", d, -3.0 if by_me or mine else -10.0)
		"dot":
			if mine or ev["src"] == focus:
				text(p, str(roundi(ev["n"])), Color("e18cff") if ev["zone"] else Color("ff9a52"), 17)
		"boom":
			rings.append({"p": p, "r": ev["r"], "c": Color("ffb057"), "t": 0.0, "life": 0.28, "w": 22.0})
			burst(p, 16, Color("ff7a3d"), 330.0, 0.4, 7.0)
			sfx.play("boom", d, -9.0)
			_shake(d, 4.0)
		"land":
			var c2: Color = GameData.ELEMENT_COLOR[ev["elem"]]
			rings.append({"p": p, "r": ev["r"], "c": c2, "t": 0.0, "life": 0.35, "w": 14.0})
			burst(p, 24, c2, 380.0, 0.5, 6.0)
			sfx.play("boom", d, -6.0)
			_shake(d, 5.0)
		"strike":
			var pts := PackedVector2Array()
			for i in 9:
				pts.append(p + Vector2(randf_range(-22, 22) * (1.0 - i / 8.0), -420.0 * (1.0 - i / 8.0)))
			bolts.append({"pts": pts, "t": 0.0, "p": p})
			burst(p, 8, Color("d9b8ff"), 260.0, 0.3, 4.0)
			sfx.play("strike", d, -8.0)
		"fizzle":
			burst(p, 4, GameData.ELEMENT_COLOR[ev["elem"]], 120.0, 0.25, 4.0)
		"dash":
			burst(p, 10, Color("dfeee6"), 160.0, 0.4, 5.0)
			sfx.play("dash", d, -8.0)
		"pickup":
			if mine:
				var gem: bool = ev["kind"] == "stone"
				sfx.play("pickup" if gem else "item", 0.0, -9.0 if gem else -5.0)
				if ev["kind"] == "pill":
					text(p, "Hồi máu", Color("8ff0a4"), 20)
				elif not gem:
					text(p, GameData.item_name(ev["kind"], ev["id"]), Color("fff1c2"), 22)
			burst(p, 5, Color("bff5e6"), 120.0, 0.3, 4.0)
		"break_start":
			if mine:
				sfx.channel_on(true)
		"break_fail":
			if mine:
				sfx.channel_on(false)
				sfx.play("fail", 0.0, -4.0)
				text(p, ev["why"], Color("ff8a7a"), 24)
		"break_ok":
			var f2: Fighter = ev["f"]
			var c3: Color = GameData.REALMS[f2.realm]["color"]
			if mine:
				sfx.channel_on(false)
				_shake(0.0, 9.0)
			sfx.play("break", d, -2.0)
			text(p + Vector2(0, -30), "ĐỘT PHÁ: %s" % GameData.REALMS[f2.realm]["name"], c3.lightened(0.3), 28)
			for i in 3:
				rings.append({"p": p, "r": 120.0 + i * 70.0, "c": c3, "t": -i * 0.1, "life": 0.5, "w": 12.0})
			burst(p, 40, c3, 420.0, 0.8, 7.0)
		"death":
			burst(p, 34, (ev["f"] as Fighter).color, 340.0, 0.8, 8.0)
			rings.append({"p": p, "r": 110.0, "c": Color.WHITE, "t": 0.0, "life": 0.4, "w": 10.0})
			sfx.play("death", d, -2.0)
			_shake(d, 9.0)
			if mine:
				sfx.channel_on(false)
		"zone":
			sfx.play("zone", 0.0, -5.0)


func _shake(d: float, amount: float) -> void:
	if d < 700.0:
		shake = maxf(shake, amount * (1.0 - d / 800.0))


func _process(dt: float) -> void:
	if world == null:
		return
	clock += dt
	shake = maxf(shake - 28.0 * dt, 0.0)
	for q: Dictionary in parts:
		q["t"] += dt
		q["p"] += q["v"] * dt
		q["v"] *= exp(-4.0 * dt)
	parts = parts.filter(func(q: Dictionary) -> bool: return q["t"] < q["life"])
	for list: Array in [floats, rings, bolts, trails]:
		for q: Dictionary in list:
			q["t"] += dt
	floats = floats.filter(func(q: Dictionary) -> bool: return q["t"] < 0.95)
	rings = rings.filter(func(q: Dictionary) -> bool: return q["t"] < q["life"])
	bolts = bolts.filter(func(q: Dictionary) -> bool: return q["t"] < 0.18)
	trails = trails.filter(func(q: Dictionary) -> bool: return q["t"] < 0.22)
	for f in world.fighters:
		walk[f.id] = walk.get(f.id, 0.0) + f.vel.length() * dt * 0.05
		if f.alive and f.dash_t > 0.0:
			trails.append({"p": f.pos, "t": 0.0, "c": f.color})
	ground_mat.set_shader_parameter("zone_c", world.zone_c)
	ground_mat.set_shader_parameter("zone_r", world.zone_r)
	ground_mat.set_shader_parameter("map_size", World.SIZE)
	queue_redraw()


func _draw() -> void:
	if world == null:
		return
	var inv := get_canvas_transform().affine_inverse()
	var seen := (inv * get_viewport_rect()).grow(170.0)
	if world.next_r > 5.0:
		draw_arc(world.next_c, world.next_r, 0, TAU, 96, Color(1, 1, 1, 0.35), 3.0)

	for a: Dictionary in world.areas:
		_draw_area(a)
	for it: Dictionary in world.items:
		if seen.has_point(it["p"]):
			_draw_item(it)
	for r: Dictionary in world.rocks:
		if seen.has_point(r["p"]):
			_draw_rock(r["p"], r["r"])
	for q: Dictionary in trails:
		draw_circle(q["p"], 18.0, Color(q["c"], 0.35 * (1.0 - q["t"] / 0.22)))
	var order: Array[Fighter] = []
	for f in world.fighters:
		if f.alive and seen.has_point(f.pos):
			order.append(f)
	order.sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.pos.y < b.pos.y)
	for f in order:
		_draw_fighter(f)
	for s: Dictionary in world.shots:
		if seen.has_point(s["p"]):
			_draw_shot(s)
	for q: Dictionary in rings:
		if q["t"] >= 0.0:
			var k: float = q["t"] / q["life"]
			draw_arc(q["p"], q["r"] * (1.0 - pow(1.0 - k, 3.0)) + 1.0, 0, TAU, 56, Color(q["c"], 1.0 - k), q["w"] * (1.0 - k) + 1.0)
	for q: Dictionary in bolts:
		var k2: float = 1.0 - q["t"] / 0.18
		draw_polyline(q["pts"], Color("a970ff", k2 * 0.6), 12.0)
		draw_polyline(q["pts"], Color(1, 1, 1, k2), 4.0)
		draw_circle(q["p"], 48.0, Color("c79bff", k2 * 0.3))
	for q: Dictionary in parts:
		var k3: float = 1.0 - q["t"] / q["life"]
		draw_circle(q["p"], q["s"] * k3 + 0.5, Color(q["c"], k3))
	for q: Dictionary in floats:
		var k4: float = q["t"] / 0.95
		var size: int = q["z"]
		_label(q["p"] + Vector2(0, -52.0 * (1.0 - pow(1.0 - k4, 2.0))), q["s"], size, Color(q["c"], minf(1.0, (1.0 - k4) * 2.5)))


func _label(p: Vector2, s: String, size: int, color: Color) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at := p - Vector2(w / 2.0, 0)
	draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0.04, 0.07, 0.07, color.a * 0.85))
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_rock(p: Vector2, r: float) -> void:
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for i in 9:
		var ang := TAU * i / 9.0
		var k := r * (0.92 + 0.14 * sin(p.x * 0.7 + i * 2.4))
		a.append(p + Vector2.RIGHT.rotated(ang) * k)
		b.append(p + Vector2(-r * 0.1, -r * 0.2) + Vector2.RIGHT.rotated(ang) * k * 0.72)
	draw_circle(p + Vector2(6, 10), r * 1.02, Color(0, 0, 0, 0.28))
	draw_colored_polygon(a, Color("4a5452"))
	draw_colored_polygon(b, Color("6d7a74"))


func _draw_area(a: Dictionary) -> void:
	var c: Color = GameData.ELEMENT_COLOR[a["elem"]]
	var p: Vector2 = a["p"]
	var r: float = a["r"]
	var hostile: bool = a["owner"] != focus
	var edge := Color("ff5a4d") if hostile else Color("fff3c9")
	if a["t"] < 0.0:
		var k: float = 1.0 + a["t"] / 0.45
		draw_circle(p, r, Color(edge, 0.13))
		draw_arc(p, r, 0, TAU, 56, Color(edge, 0.8), 3.0)
		var at: Vector2 = (a["from"] as Vector2).lerp(p, k) + Vector2(0, -sin(k * PI) * 110.0)
		_icon("holo", at, 1.2, c)
		return
	var left: float = clampf((a["life"] - a["t"]) * 2.5, 0.0, 1.0)
	draw_circle(p, r, Color(c, 0.24 * left))
	for i in 26:
		var ang := i * 2.399 + (clock * 0.5 if a["elem"] != "bang" else 0.0)
		var q := p + Vector2.RIGHT.rotated(ang) * r * sqrt((i + 0.5) / 26.0)
		var pulse := 0.5 + 0.5 * sin(clock * 7.0 + i * 1.7)
		match a["elem"]:
			"hoa":
				draw_colored_polygon(PackedVector2Array([q + Vector2(-9, 5), q + Vector2(9, 5), q + Vector2(sin(clock * 9.0 + i) * 4.0, -16 - 14 * pulse)]), Color(Color("ffb347").lerp(Color("ff5426"), pulse), 0.8 * left))
			"bang":
				draw_colored_polygon(PackedVector2Array([q + Vector2(0, -13), q + Vector2(6, 0), q + Vector2(0, 13), q + Vector2(-6, 0)]), Color("d6f4ff", (0.35 + 0.4 * pulse) * left))
			_:
				draw_circle(q, 3.0 + 3.0 * pulse, Color(c, 0.6 * left))
	draw_arc(p, r, 0, TAU, 56, Color(edge, 0.75 * left), 3.0)


func _draw_shot(s: Dictionary) -> void:
	var c: Color = GameData.ELEMENT_COLOR[s["elem"]]
	var p: Vector2 = s["p"]
	var dir: Vector2 = (s["v"] as Vector2).normalized()
	if s["kind"] == "sword":
		var n := dir.orthogonal()
		draw_line(p - dir * 48.0, p, Color(c, 0.35), 10.0)
		draw_colored_polygon(PackedVector2Array([p + dir * 24.0, p + n * 6.0, p - dir * 18.0, p - n * 6.0]), c.lightened(0.45))
		draw_line(p - dir * 14.0 + n * 9.0, p - dir * 14.0 - n * 9.0, c, 4.0)
	elif s["kind"] == "seal":
		draw_line(p - dir * 95.0, p, Color(c, 0.22), 62.0)
		draw_hand(self, p, dir, 66.0 + sin(clock * 20.0) * 3.0, Color(c, 0.4))
		draw_hand(self, p, dir, 54.0, c.lightened(0.25))
		draw_arc(p - dir * 16.0, 13.0, 0, TAU, 20, Color(1, 1, 1, 0.8), 3.0)
	else:
		draw_line(p - dir * 32.0, p, Color(c, 0.3), 14.0)
		draw_hand(self, p, dir, 21.0, c.lightened(0.35))
	if s["owner"] != focus:
		draw_arc(p, s["r"] + 12.0, 0, TAU, 28, Color("ff5a4d", 0.7), 2.0)


func _icon(id: String, p: Vector2, k: float, c: Color) -> void:
	draw_icon(self, id, p, k, c)


static var hand_mesh: ArrayMesh


## Bàn tay hướng ngón về phía `dir`, bán kính `r`.
static func draw_hand(on: CanvasItem, p: Vector2, dir: Vector2, r: float, c: Color) -> void:
	if hand_mesh == null:
		hand_mesh = _build_hand()
	on.draw_mesh(hand_mesh, null, Transform2D(dir.angle(), Vector2(r, r), 0.0, p), c)


static func _build_hand() -> ArrayMesh:
	var v := PackedVector2Array()
	_capsule(v, Vector2(-0.38, -0.14), Vector2(-0.38, 0.14), 0.40)
	_capsule(v, Vector2(-0.1, -0.41), Vector2(0.52, -0.50), 0.115)
	_capsule(v, Vector2(-0.1, -0.14), Vector2(0.80, -0.17), 0.125)
	_capsule(v, Vector2(-0.1, 0.14), Vector2(0.76, 0.17), 0.125)
	_capsule(v, Vector2(-0.1, 0.40), Vector2(0.58, 0.48), 0.115)
	_capsule(v, Vector2(-0.50, 0.40), Vector2(-0.02, 0.86), 0.13)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


static func _capsule(v: PackedVector2Array, a: Vector2, b: Vector2, r: float) -> void:
	var ring := PackedVector2Array()
	var base := (b - a).angle()
	for i in 9:
		ring.append(b + Vector2.RIGHT.rotated(base - PI / 2 + PI * i / 8.0) * r)
	for i in 9:
		ring.append(a + Vector2.RIGHT.rotated(base + PI / 2 + PI * i / 8.0) * r)
	for i in range(1, ring.size() - 1):
		v.append_array(PackedVector2Array([ring[0], ring[i], ring[i + 1]]))


## Biểu tượng dùng chung cho cả bản đồ và nút bấm.
static func draw_icon(on: CanvasItem, id: String, p: Vector2, k: float, c: Color) -> void:
	match id:
		"kiem":
			var d := Vector2(0.6, -0.8)
			var n := d.orthogonal()
			on.draw_colored_polygon(PackedVector2Array([p + d * 18 * k, p + (d * 10 + n * 4) * k, p + (-d * 8 + n * 4) * k, p + (-d * 8 - n * 4) * k, p + (d * 10 - n * 4) * k]), c.lightened(0.35))
			on.draw_line(p + (-d * 8 + n * 9) * k, p + (-d * 8 - n * 9) * k, c, 4 * k)
			on.draw_line(p - d * 8 * k, p - d * 17 * k, c.darkened(0.3), 4 * k)
		"an":
			draw_hand(on, p + Vector2(0, 3) * k, Vector2.UP, 19.0 * k, c)
		"holo":
			on.draw_circle(p + Vector2(0, 6) * k, 11 * k, c)
			on.draw_circle(p + Vector2(0, -8) * k, 7 * k, c.lightened(0.15))
			on.draw_line(p + Vector2(0, -14) * k, p + Vector2(3, -20) * k, c.darkened(0.4), 4 * k)
			on.draw_line(p + Vector2(-7, -1) * k, p + Vector2(7, -1) * k, c.darkened(0.4), 3 * k)
		"chuong":
			on.draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -13) * k, p + Vector2(6, -13) * k, p + Vector2(10, 5) * k, p + Vector2(14, 11) * k, p + Vector2(-14, 11) * k, p + Vector2(-10, 5) * k]), c)
			on.draw_circle(p + Vector2(0, 14) * k, 4 * k, c.darkened(0.3))
			on.draw_line(p + Vector2(-9, 3) * k, p + Vector2(9, 3) * k, c.darkened(0.35), 3 * k)
		"hoa":
			on.draw_colored_polygon(PackedVector2Array([p + Vector2(1, -17) * k, p + Vector2(11, 2) * k, p + Vector2(7, 13) * k, p + Vector2(-7, 13) * k, p + Vector2(-11, 3) * k, p + Vector2(-4, -4) * k]), c)
			on.draw_circle(p + Vector2(0, 7) * k, 5 * k, Color("ffe08a"))
		"bang":
			for i in 3:
				var v := Vector2.UP.rotated(i * PI / 3.0) * 15 * k
				on.draw_line(p - v, p + v, c, 4 * k)
			on.draw_circle(p, 5 * k, Color.WHITE)
		"loi":
			on.draw_colored_polygon(PackedVector2Array([p + Vector2(4, -17) * k, p + Vector2(-9, 3) * k, p + Vector2(-1, 3) * k]), c)
			on.draw_colored_polygon(PackedVector2Array([p + Vector2(1, -3) * k, p + Vector2(9, -3) * k, p + Vector2(-4, 17) * k]), c)
		"stone":
			on.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -10) * k, p + Vector2(7, 0) * k, p + Vector2(0, 10) * k, p + Vector2(-7, 0) * k]), c)
			on.draw_line(p + Vector2(-2, -4) * k, p + Vector2(-3, 1) * k, Color.WHITE, 2 * k)


func _draw_item(it: Dictionary) -> void:
	var p: Vector2 = it["p"] + Vector2(0, sin(clock * 3.0 + it["p"].x) * 3.0)
	draw_circle(it["p"] + Vector2(0, 14), 9.0, Color(0, 0, 0, 0.22))
	match it["kind"]:
		"stone":
			_icon("stone", p, 1.0, Color("6fe3cf"))
		"pill":
			draw_circle(p, 10.0, Color("e2574c"))
			draw_line(p + Vector2(-5, 0), p + Vector2(5, 0), Color.WHITE, 3.0)
			draw_line(p + Vector2(0, -5), p + Vector2(0, 5), Color.WHITE, 3.0)
		"treasure":
			draw_circle(p, 25.0, Color("f2c14e", 0.16 + 0.06 * sin(clock * 4.0)))
			draw_arc(p, 25.0, 0, TAU, 32, Color("f2c14e"), 2.5)
			_icon(it["id"], p, 1.0, Color("f0cf7a"))
			_label(p + Vector2(0, 43), GameData.TREASURES[it["id"]], 14, Color("ffe7ae"))
		"manual":
			var c: Color = GameData.ELEMENT_COLOR[it["id"]]
			draw_rect(Rect2(p - Vector2(19, 23), Vector2(38, 46)), Color("23211d"))
			draw_rect(Rect2(p - Vector2(19, 23), Vector2(38, 46)), c, false, 2.5)
			_icon(it["id"], p, 0.95, c)
			_label(p + Vector2(0, 41), GameData.MANUALS[it["id"]], 14, c.lightened(0.4))


func _draw_fighter(f: Fighter) -> void:
	var p := f.pos
	var realm: Dictionary = GameData.REALMS[f.realm]
	var rc: Color = realm["color"]
	draw_circle(p + Vector2(0, 14), 19.0, Color(0, 0, 0, 0.3))
	if f.realm > 0:
		for i in f.realm:
			var a := clock * (1.2 + i * 0.4) + i * 2.0
			draw_arc(p, 29.0 + i * 6.0, a, a + 4.2, 28, Color(rc, 0.75), 3.0)
	if f == focus:
		draw_arc(p + Vector2(0, 12), 25.0, 0, TAU, 32, Color("8ff0a4", 0.9), 2.5)

	var body := f.color
	if f.flash > 0.0:
		body = Color.WHITE
	elif f.stun_t > 0.0:
		body = body.lerp(Color("7fd8ff"), 0.5)
	var bob := sin(walk.get(f.id, 0.0)) * 2.0
	var side := f.facing.orthogonal()
	# áo choàng bay ngược hướng chạy, thân, đầu, búi tóc
	var tail := p - f.facing * 25.0 + side * bob * 1.8
	draw_colored_polygon(PackedVector2Array([p + side * 15.0, tail + side * 9.0, tail - side * 9.0, p - side * 15.0]), body.darkened(0.35))
	draw_circle(p, 18.0, body.darkened(0.12))
	draw_circle(p + f.facing * 15.0 + side * 11.0, 5.5, Color("f1d3b3"))
	draw_circle(p + f.facing * 15.0 - side * 11.0, 5.5, Color("f1d3b3"))
	var head := p + Vector2(0, -8 + bob * 0.4)
	draw_circle(head, 12.0, Color("f1d3b3") if f.flash <= 0.0 else Color.WHITE)
	draw_circle(head - f.facing * 4.0, 11.0, Color("1f1d22"))
	draw_circle(head - f.facing * 6.0 + Vector2(0, -8), 5.0, Color("1f1d22"))
	if f.treasure != "":
		var c: Color = GameData.ELEMENT_COLOR[f.manual] if f.manual != "" else Color("f0cf7a")
		var orbit := p + Vector2(cos(clock * 2.0 + f.id), sin(clock * 2.0 + f.id) * 0.5) * 36.0 + Vector2(0, -8)
		_icon(f.treasure, orbit, 0.65, c)

	if f.shield > 0.0:
		draw_circle(p, 34.0, Color("bfe9ff", 0.16))
		draw_arc(p, 34.0, 0, TAU, 40, Color("dff5ff", 0.9), 3.0)
	if f.burn_t > 0.0:
		for i in 3:
			var q := p + Vector2(-12 + i * 12, -14 + sin(clock * 11.0 + i * 2.0) * 4.0)
			draw_colored_polygon(PackedVector2Array([q + Vector2(-5, 6), q + Vector2(5, 6), q + Vector2(0, -12)]), Color("ff8a3d", 0.85))
	if f.stun_t > 0.0 or f.slow_t > 0.0:
		draw_arc(p, 23.0, 0, TAU, 6, Color("9fe4ff", 0.95 if f.stun_t > 0.0 else 0.5), 4.0)
	if f.channel >= 0.0:
		var k := f.channel / GameData.BREAK_TIME
		var next: Color = GameData.REALMS[mini(f.realm + 1, 3)]["color"]
		draw_arc(p, 44.0, -PI / 2, -PI / 2 + TAU * k, 48, next, 6.0)
		for i in 8:
			var ang := TAU * i / 8.0 - clock * 3.0
			var far := 70.0 * (1.0 - fmod(clock * 1.4 + i * 0.125, 1.0)) + 14.0
			draw_circle(p + Vector2.RIGHT.rotated(ang) * far, 4.0, Color(next, 0.8))

	var hp := clampf(f.hp / f.max_hp(), 0.0, 1.0)
	var top := p + Vector2(-27, -46)
	draw_rect(Rect2(top - Vector2(2, 2), Vector2(58, 10)), Color(0.05, 0.07, 0.07, 0.85))
	draw_rect(Rect2(top, Vector2(54 * hp, 6)), Color("6fe08a") if f == focus else Color("ef6a5b"))
	_label(p + Vector2(0, -54), "%s · %s" % [f.name, realm["name"]], 14, rc.lightened(0.35))
