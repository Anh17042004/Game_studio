class_name HopGoc
extends RefCounted
## Phần chung của các hợp kỹ: dựng sân khấu, bầu trời, mưa hạt và cú kết liễu.

const T := Spells.DOWN_T
var s: Spells
var a: Dao
var u: Ults
var th: ThanThong
var arena: Arena
var ball := SphereMesh.new()
var tile := QuadMesh.new()
var flares := {}
var _mats := {}


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	u = sp.ults
	th = sp.than
	arena = sp.arena
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 48
	ball.rings = 24
	tile.size = Vector2.ONE * 2.0


## Vật liệu dùng chung, dựng một lần.
func mat(key: String, shader: String, set_up := {}) -> ShaderMaterial:
	if not _mats.has(key):
		_mats[key] = th._mat(shader, set_up)
	return _mats[key]


## Dựng sân khấu. o: far tầm đặt, r vòng báo, life, back/tilt máy quay, deep/mist/shine màu trời, cast màu phủ cảnh, cloud vật liệu mây.
## Trả về at tâm đòn, f hướng về phía người xem, side, k sức hợp kỹ, nodes, scr, sky.
func stage(by: Player, dir: Vector3, t: Node3D, o: Dictionary) -> Dictionary:
	var at := s._spot(by, dir, t, o.get("far", 22.0))
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	var life: float = o["life"]
	s._omen(by, at, 0.0, life - T - 0.5, o.get("cloud", a.m["may_gio"]), o.get("lift", 34.0))
	if by == arena.me:
		by.rig.gaze(life - 1.0, o.get("back", 2.2), o.get("tilt", 0.17), 0.0, o.get("wide", 0.0))
	var f := -flat if by == arena.me else flat
	var c := {"by": by, "t": t, "at": at, "flat": flat, "f": f, "side": f.cross(Vector3.UP).normalized(), "k": s.hop.force, "life": life, "nodes": []}
	var sky := s.nhat._sky(at, f, c["nodes"], o.get("deep", Vector3(0.012, 0.014, 0.030)), o.get("mist", Vector3(0.10, 0.12, 0.20)), o.get("shine", Vector3(0.45, 0.52, 0.80)))
	c["scr"] = sky[0]
	if o.has("clear"):              # trời quang: không cần tấm mây nền
		c["nodes"][-1].visible = false
	c["sky"] = sky[1]
	c["scr"].set_shader_parameter("cast", o.get("cast", Vector3(0.50, 0.52, 0.62)))
	return c


## Màn trời tối dần rồi sáng lại; gọi mỗi khung. Trả về độ hiện 0..1.
func dusk(c: Dictionary, now: float, deep := 0.92) -> float:
	var k := smoothstep(0.0, 0.45, now) * (1.0 - smoothstep(c["life"] - 0.8, c["life"] - 0.05, now))
	c["scr"].set_shader_parameter("storm", deep * k)
	c["sky"].set_shader_parameter("fade", k)
	return k


## Ánh sáng tỏa ra từ một chỗ trong cảnh.
func glow(c: Dictionary, at: Vector3, r: float, k: float, color: Color) -> void:
	c["scr"].set_shader_parameter("fire", Vector4(at.x, at.y, at.z, r))
	c["scr"].set_shader_parameter("fire_c", Vector3(color.r, color.g, color.b))
	c["scr"].set_shader_parameter("fire_k", k)


func flash(c: Dictionary, k: float, color := Color(1, 1, 1)) -> void:
	c["scr"].set_shader_parameter("flash", k)
	c["scr"].set_shader_parameter("flash_tint", Vector3(color.r, color.g, color.b))


## Quầng nổ sáng luôn quay mặt về người xem; tấm phải dựng đúng cỡ vì shader bỏ qua độ phóng.
func flare(key: String, size: float, at: Vector3, tint: Vector3, heart: Vector3, ring := 1.0) -> MeshInstance3D:
	if not flares.has(key):
		var q := QuadMesh.new()
		q.size = Vector2.ONE * size
		flares[key] = q
	var n := s._node(flares[key], mat(key, "loe_sang", {"tint": tint, "heart": heart, "ring": ring}), at)
	n.extra_cull_margin = size
	return n


## Chạy một việc đúng một lần khi tới giờ.
func once(e: Dictionary, key: String, when: float, f: Callable) -> void:
	key = "luc_" + key              # tránh trùng các khóa riêng của Spells (hit, end...)
	if e["t"] >= when and not e.has(key):
		e[key] = true
		f.call()


## Cú kết liễu: nổ, nứt đất, sát thương tâm, dư chấn, vùng còn đau.
func finish(c: Dictionary, id: StringName, at: Vector3, r: float, dmg: float, wave: float, wave_dmg: float, tint: Color, crack: Material, burn := 2.0) -> void:
	var by: Player = c["by"]
	arena.sound("no", at, 0.5)
	arena.sound("giang", at, 0.7)
	arena._ring(at + Vector3(0, 0.5, 0), Vector3.UP, wave * 2.1, 0.95, tint.b > tint.r)
	arena._ring(at + Vector3(0, 1.4, 0), Vector3.UP, wave * 1.2, 0.55, tint.b > tint.r)
	if crack != null:
		s._patch(at, r * 1.35, crack, 5.0)
	a._slam(by, id, at, r, dmg * c["k"], 3.0, tint)
	s._wave(by, id, at, wave, wave_dmg * c["k"])
	pillar(at, r * 0.42, 26.0, 0.9, tint)
	if burn > 0.0:
		s._linger(by, id, at, r * 0.8, burn, 5.0)
	for i in 30:
		s.bit(4, at + s._ball(1.5) + Vector3(0, 0.8, 0), s._ball(1.0) * 11.0 + Vector3(0, randf_range(8.0, 22.0), 0), 1.1, 0.5, 0.03, tint.lightened(0.2), 1.0, 9.0)


## Cột sáng phụt lên rồi tắt.
func pillar(at: Vector3, r: float, high: float, life: float, tint: Color) -> void:
	var key := "cot_%s" % tint.to_html()
	var out := s._node(a.g["cot"], mat(key, "cot", {"tint": tint}), at)
	var core := s._node(a.g["cot"], a.m["cot_trang"], at)
	s._add(null, [out, core], life, func(x: Dictionary, _d: float) -> void:
		var z := clampf(x["t"] / life, 0.0, 1.0)
		var up := high * smoothstep(0.0, 0.18, z) + 0.1
		var w := r * (1.0 - z * z * 0.8)
		out.scale = Vector3(w, up, w)
		core.scale = Vector3(w * 0.45, up * 1.05, w * 0.45)
		out.set_instance_shader_parameter("fade", 1.5 * (1.0 - z))
		core.set_instance_shader_parameter("fade", 0.9 * (1.0 - z)))


## Điểm ngẫu nhiên trên mặt đất quanh at.
func floor_at(at: Vector3, r0: float, r1: float) -> Vector3:
	var x := randf() * TAU
	return s.ground(at + Vector3(sin(x), 0, cos(x)) * sqrt(randf_range(r0 * r0, r1 * r1)))
