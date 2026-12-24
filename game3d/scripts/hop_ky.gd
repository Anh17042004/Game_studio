class_name HopKy
extends RefCounted
## Hợp kỹ: tung tuyệt kỹ thứ hai ngay sau tuyệt kỹ thứ nhất, nếu là một cặp hợp nhau thì hai chiêu hòa làm một.
## Tung trước khi chiêu đầu kịp giáng thì hợp kỹ mạnh trọn vẹn; chiêu đầu đã trúng rồi mới hợp thì chỉ còn bảy phần.

const WINDOW := 6.0                # tung chiêu đầu xong còn chừng này giây để hợp
const LATE := 0.7
const PAIRS := {
	&"long_phung": [&"thanh_long", &"phuong_hoang"],
	&"loi_bao": [&"ho_phong", &"loi_kiep"],
	&"nhat_thuc": [&"dai_nhat", &"huyet_nguyet"],
	&"cu_than": [&"phap_thien", &"thien_kiem"],
	&"quy_khu": [&"van_kiem", &"cuu_u"],
	&"van_co": [&"quang_am", &"tam_the"],
	&"quy_trieu": [&"van_quy", &"vinh_da"],
	&"hop_chuong": [&"cu_chuong", &"tam_ton"],
	&"pha_mon": [&"kiem_loi", &"khai_thien"],
	&"do_hai": [&"con_bang", &"tinh_ha"],
	&"ho_huyen": [&"bach_ho", &"huyen_vu"],
	&"son_an": [&"son_ha", &"phien_thien"],
	&"dinh_lien": [&"lo_dinh", &"hoa_lien"],
	&"luc_hoang": [&"hoang_tuyen", &"luan_hoi"],
	&"nhan_nguc": [&"bao_thap", &"thien_nhan"],
	&"toa_lien": [&"kim_than", &"lien_dai"],
	&"tay_sao": [&"tu_ly", &"van_tinh"],
}

var s: Spells
var u: Ults
var a: Dao
var th: ThanThong
var arena: Arena
var m := {}
var force := 1.0                   # sức của hợp kỹ sắp tung
var last := {}                     # người -> tuyệt kỹ vừa tung


func setup(sp: Spells) -> void:
	s = sp
	u = sp.ults
	a = sp.dao
	th = sp.than
	arena = sp.arena
	var x := ShaderMaterial.new()
	x.shader = load("res://shaders/thai_cuc.gdshader")
	x.set_shader_parameter("noise", s._noise)
	m["thai"] = x
	for k: Array in [["loc", 0.0], ["loc_ngoai", 1.0]]:
		m[k[0]] = th._mat("voi_rong", {"layer": k[1], "tint": Vector3(0.62, 0.50, 0.92), "glow": Vector3(0.40, 0.20, 0.95)})
	var c: ShaderMaterial = s._mats["may"].duplicate()
	c.set_shader_parameter("tint", Color(0.50, 0.32, 1.0))
	m["may"] = c


## Chiêu này hợp với chiêu nào: [chiêu kia, hợp kỹ], không có thì rỗng.
static func partner(id: StringName) -> Array:
	for k: StringName in PAIRS:
		var i: int = PAIRS[k].find(id)
		if i >= 0:
			return [PAIRS[k][1 - i], k]
	return []


## Người chơi tung chiêu đi qua đây: đúng cặp, đúng lúc thì đổi thành hợp kỹ.
func play(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	var fuse := waiting(by, id)
	var much := 1.0
	if fuse:
		much = 1.0 if early(by, last[by.get_instance_id()]) else LATE
		id = partner(id)[1]
	var luck := randi_range(1, 0x7ffffff) if arena.wire != null and by == arena.me else 0
	arena.tell(by, "chieu", [id, fuse, much, luck, by.global_position, dir, by.face, by.rig.yaw, by.rig.pitch, arena.whom(t)])
	perform(id, by, dir, t, fuse, much, luck)


## Tung thật. luck khác 0 thì hai máy gieo cùng một hạt, để sao rơi, sét đánh cùng chỗ.
func perform(id: StringName, by: Player, dir: Vector3, t: Node3D, fuse := false, much := 1.0, luck := 0) -> void:
	var key := by.get_instance_id()
	if fuse:
		if last.has(key):
			s.dissolve(last[key]["act"])
		last.erase(key)
	if luck != 0:
		seed(luck)
	force = much
	s.cast(id, by, dir, t)
	force = 1.0
	if luck != 0:
		randomize()
	if fuse:
		s.clash.saw(id, by, t, s.act)
	elif Spells.LIST[id].has("ult"):
		last[key] = {"id": id, "t": s._now, "act": s.act}
		s.clash.saw(id, by, t, s.act)


## Chiêu đầu chưa trúng ai thì hợp kỹ còn trọn sức.
func early(by: Player, was: Dictionary) -> bool:
	return s.landed.get([by.get_instance_id(), was["id"]], -9.0) < was["t"]


## Người này vừa tung chiêu hợp được với id không.
func waiting(by: Player, id: StringName) -> bool:
	var was: Dictionary = last.get(by.get_instance_id(), {})
	var kin := partner(id)
	return not was.is_empty() and not kin.is_empty() and was["id"] == kin[0] and s._now - was["t"] < WINDOW


## Gợi ý trên màn hình: phải bấm nút nào để hợp, còn bao lâu.
func hint(by: Player) -> Dictionary:
	var was: Dictionary = last.get(by.get_instance_id(), {})
	if was.is_empty():
		return {}
	var left: float = WINDOW - (s._now - was["t"])
	var kin := partner(was["id"])
	if left <= 0.0 or kin.is_empty():
		return {}
	var o := {"left": left / WINDOW, "id": kin[1], "with": kin[0], "early": early(by, was)}
	if by.slots[&"skill3"] == kin[0] and by.cd[&"skill3"] < left:
		o["at"] = &"skill3"
	elif by.spare[&"skill3"] == kin[0] and by.rest.get(kin[0], 0.0) < left:
		o["at"] = &"swap"
	else:
		return {}
	return o


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	match id:
		&"long_phung": _twins(by, dir, t)
		&"loi_bao": _tempest(by, dir, t)


# ---------- Long Phượng Trình Tường ----------

const CRY := 1.45
const LOCK := 2.05
const DIVE := 2.70
const HIT := 3.20
const RISE := 3.45
const DONE := 6.2

## Đường rồng: từ mây sà xuống, cuộn quanh cột lửa, quấn quanh đường lao của phượng, rồi cuộn vút lên trời.
## Trả về [các điểm, thứ tự chỗ dừng, thứ tự chỗ húc].
func _coil(c0: Vector3, top: Vector3, at: Vector3, f: Vector3, side: Vector3) -> Array:
	var p: Array[Vector3] = []
	for v: Array in [[60, 62, -40], [48, 46, -38], [34, 28, -34], [20, 13, -24]]:
		p.append(c0 + side * v[0] + Vector3(0, v[1], 0) + f * v[2])
	const N := 15
	const TURN := TAU * 1.55
	for i in N:
		var k := i / float(N - 1)
		var x := -1.22 - TURN * (1.0 - k)
		var r := lerpf(14.0, 14.5, k)
		p.append(c0 + (side * sin(x) + f * cos(x)) * r + Vector3(0, lerpf(3.0, 9.5, pow(k, 1.15)), 0))
	var stop := p.size() - 1
	var way := (at - top).normalized()
	var x2 := side
	var y2 := way.cross(side).normalized()
	for i in range(1, 6):
		var k := i / 6.0
		var x := PI + TAU * 1.15 * k
		var r := lerpf(9.0, 3.0, k)
		p.append(top.lerp(at + Vector3(0, 2, 0), 0.12 + 0.88 * k) + (x2 * cos(x) + y2 * sin(x)) * r)
	p.append(at + Vector3(0, 2.0, 0))
	var hit := p.size() - 1
	for i in range(1, 13):
		var k := i / 12.0
		var x := -PI * 0.5 + TAU * 1.5 * k
		p.append(at - f * 9.0 * minf(k * 2.0, 1.0) + (side * cos(x) + f * sin(x)) * lerpf(4.0, 12.5, minf(k * 1.6, 1.0)) + Vector3(0, 2.0 + 34.0 * pow(k, 1.15), 0))
	p.append(p[-1] + Vector3(0, 40, 0) - f * 10.0)
	p.append(p[-1] + Vector3(0, 60, 0))
	return [p, stop, hit]


func _twins(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 8.0
	const BIG := 3.7
	var k0 := force
	var at := s._spot(by, dir, t, 22.0)
	var flat := u._flat(dir)
	if t != null:
		flat = u._flat(t.global_position - by.global_position)
	s._omen(by, at, 0.0, 4.6, u._m["may_do"], 32.0)
	if by == arena.me:
		by.rig.gaze(DONE - 1.2, 2.35, 0.19)
	var f := -flat if by == arena.me else flat
	var side := f.cross(Vector3.UP).normalized()
	var c0 := s.ground(at - f * 15.0)
	var top := c0 + Vector3(0, 21.0, 0) + f * 2.0
	var rong := ThanhLong.new(s._noise)
	var chim := PhuongHoang.new(s._noise)
	s.add_child(rong)
	s.add_child(chim)
	rong.fade(0.0, 0.0)
	chim.fade(0.0)
	rong.moon(Vector3(0, 0.62, 0) - f * 0.78)
	chim.moon(Vector3(0, 0.55, 0) - f * 0.80)
	var nodes: Array = [rong, chim]
	var scr: ShaderMaterial = a._screen(nodes)
	scr.set_shader_parameter("far_tint", Vector3(0.078, 0.062, 0.078))
	scr.set_shader_parameter("cast", Vector3(0.54, 0.50, 0.56))
	var sky := u._moon(at, f, nodes)
	(nodes[-1] as Node3D).scale = Vector3(1.75, 1.45, 1.0)          # máy lùi xa hơn nên nền trời phải rộng hơn
	(nodes[-1] as Node3D).position.y += 14.0
	sky.set_shader_parameter("deep", Vector3(0.022, 0.024, 0.034))
	sky.set_shader_parameter("mist", Vector3(0.150, 0.105, 0.105))
	sky.set_shader_parameter("shine", Vector3(0.66, 0.44, 0.24))
	var veil := u._veil(at, f, side, nodes)
	veil.set_shader_parameter("low", Vector3(0.060, 0.056, 0.066))
	veil.set_shader_parameter("high", Vector3(0.32, 0.25, 0.23))
	veil.set_shader_parameter("shine", Vector3(0.90, 0.60, 0.32))
	var fire := ShaderMaterial.new()
	fire.shader = load("res://shaders/cot_lua.gdshader")
	fire.set_shader_parameter("noise", s._noise)
	var cols: Array[MeshInstance3D] = []
	for i in 3:
		cols.append(s._node(a.g["gio_xoay"], fire, c0))
		cols[i].extra_cull_margin = 30.0
		cols[i].set_instance_shader_parameter("turn", i * 0.37)
		nodes.append(cols[i])
	arena.sound("rong", c0 + Vector3(0, 14, 0), 0.8)
	arena.sound("lua", c0, 0.7)
	var line := _coil(c0, top, at, f, side)
	var curve := u._curve(line[0])
	var q := {"at": at, "c": curve, "stop": curve.get_closest_offset(line[0][line[1]]), "hit": curve.get_closest_offset(line[0][line[2]]), "flash": 1.0, "ph": 0.0, "from": top, "prev": top, "new": true, "out": 0.0, "born": false, "down": false, "locked": false, "bolt": 0}
	s._add(by, nodes, DONE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var done := smoothstep(DONE - 1.1, DONE - 0.1, now)
		var spot: Vector3 = q["at"]
		q["flash"] = maxf(q["flash"] - dt * 3.0, 0.0)
		scr.set_shader_parameter("storm", 0.92 * smoothstep(0.0, 0.45, now) * (1.0 - done))
		scr.set_shader_parameter("flash", q["flash"])
		sky.set_shader_parameter("fade", smoothstep(0.0, 0.6, now) * (1.0 - done))
		veil.set_shader_parameter("fade", 0.75 * smoothstep(0.2, 1.1, now) * (1.0 - done))
		for x: ShaderMaterial in [sky, veil]:
			x.set_shader_parameter("flash", 0.6 * q["flash"])
		if q["bolt"] < 4 and now > [0.35, 0.95, CRY, HIT][q["bolt"]]:
			var x: float = [-1.0, 1.0, -0.8, 0.9][q["bolt"]]
			q["bolt"] += 1
			q["flash"] = 1.0
			var far := s.ground(spot - f * 30.0 + side * x * randf_range(20.0, 30.0))
			a.bolt(far + Vector3(randf_range(-6, 6), 38, 0), far, 0.42, a.m["sao"], 0.40, 5)
			arena.sound("loi", far, 0.8)
		# ---- cột lửa gọi phượng ----
		var c1 := smoothstep(0.05, 0.5, now) * (1.0 - smoothstep(CRY - 0.15, CRY + 0.45, now))
		var c2 := smoothstep(HIT, HIT + 0.2, now) * (1.0 - smoothstep(RISE + 0.6, RISE + 1.6, now))
		fire.set_shader_parameter("fade", maxf(c1, c2))
		for i in 3:
			var wide: float = [2.4, 3.6, 5.0][i] * (0.55 + 0.45 * maxf(c1, c2)) * (1.0 + 0.5 * smoothstep(CRY - 0.2, CRY + 0.3, now) * float(now < HIT))
			var tall: float = [24.0, 18.0, 10.0][i] * (smoothstep(0.0, 0.6, now) if now < HIT else smoothstep(HIT - 0.05, HIT + 0.3, now))
			cols[i].transform = Transform3D(Basis(Vector3.UP, now * [2.6, -1.9, 3.4][i]).scaled(Vector3(wide, maxf(tall, 0.1), wide)), c0 if now < HIT - 0.1 else spot)
		# ---- chốt chỗ lao ----
		if now >= LOCK and not q["locked"]:
			q["locked"] = true
			if is_instance_valid(t) and t.alive() and (t.global_position - by.global_position).length() < 30.0:
				q["at"] = s.ground(t.global_position)
				spot = q["at"]
			var l := _coil(c0, top, spot, f, side)
			q["c"] = u._curve(l[0])
			q["hit"] = (q["c"] as Curve3D).get_closest_offset(l[0][l[2]])
			a.warn(by, spot, R, HIT - now)
			arena.sound("gio", top, 0.7)
		if q["locked"] and not q["down"]:
			s._danger(e, spot, Vector3.UP, 0.0, R)
		# ---- rồng ----
		var stop: float = q["stop"]
		var calm := smoothstep(CRY - 0.5, CRY + 0.1, now) * (1.0 - smoothstep(DIVE - 0.05, DIVE + 0.12, now))
		var h := 0.0
		if now < CRY:
			h = lerpf(stop - 125.0, stop, 1.0 - pow(1.0 - now / CRY, 1.8))
		elif now < DIVE:
			h = stop - 3.0 * smoothstep(LOCK + 0.1, DIVE, now)
		elif now < HIT:
			h = lerpf(stop - 3.0, q["hit"], pow((now - DIVE) / (HIT - DIVE), 1.8))
		else:
			h = q["hit"] + (now - HIT) * 52.0
		for i in ThanhLong.N:
			var w := h - i * ThanhLong.LONG / (ThanhLong.N - 1)
			var o := (side * sin(i * 0.62 - now * 3.4) * 0.8 + Vector3(0, cos(i * 0.50 - now * 2.7) * 0.7, 0)) * calm * smoothstep(0.0, 6.0, i)
			rong.pts[i] = (q["c"] as Curve3D).sample_baked(maxf(w, 0.0), true) + Vector3(0, -minf(w, 0.0), 0) + o
		var run := (rong.pts[0] - rong.pts[1]).normalized()
		var stare := (f + Vector3(0, -0.34, 0) + side * 0.18 * sin(now * 2.3)).normalized()
		var look := run.slerp(stare, 0.85 * calm).normalized() if run.dot(stare) > -0.95 else run
		var open := 0.18 + 0.82 * smoothstep(CRY - 0.05, CRY + 0.1, now) * (1.0 - smoothstep(CRY + 0.5, LOCK + 0.1, now))
		open = maxf(open, 0.95 * smoothstep(DIVE - 0.2, DIVE + 0.1, now) * (1.0 - smoothstep(HIT, HIT + 0.1, now)))
		rong.fade(smoothstep(0.05, 0.6, now) * (1.0 - done), 0.35 + 0.7 * smoothstep(LOCK, DIVE, now) * (1.0 - smoothstep(HIT + 0.4, HIT + 1.6, now)) + 0.5 * q["flash"])
		rong.lay(side, look, open, now)
		# ---- phượng ----
		var pos: Vector3
		var face: Vector3 = f
		var tilt := 0.0
		var show := 1.0
		var heat := 0.2
		var rate := 5.0
		var pose := {}
		if now < DIVE:
			var up := smoothstep(0.45, CRY + 0.3, now)
			var burst := smoothstep(CRY - 0.12, CRY + 0.22, now)
			var draw := smoothstep(LOCK + 0.1, DIVE, now)
			pos = c0.lerp(top, up) + Vector3(0, 0.5 * sin(now * 2.4) + 1.2 * draw, 0) - f * 1.6 * draw
			tilt = lerpf(1.25, 0.95, burst) - 0.10 * draw
			show = smoothstep(0.45, 0.95, now)
			var cry := smoothstep(CRY - 0.05, CRY + 0.12, now) * (1.0 - smoothstep(CRY + 0.55, LOCK, now))
			heat = 0.18 + 0.7 * exp(-absf(now - CRY - 0.15) * 2.6) + 0.55 * draw
			pose = {"lift": lerpf(1.05, 0.42, burst) + 0.42 * draw, "fold": 1.0 - burst, "beat": 0.6 * burst * (1.0 - 0.7 * draw), "bend": lerpf(0.55, 0.70, burst) + 0.35 * draw, "nod": -0.20 * cry - 0.22 + 0.30 * draw, "turn": 0.45 * sin(now * 1.5 + 0.6) * (1.0 - draw), "open": maxf(cry, 0.75 * draw), "tuck": 0.4, "sway": 0.7 * sin(now * 1.1 + 0.4)}
			q["from"] = pos
			q["prev"] = pos
		elif now < HIT:
			var k := (now - DIVE) / (HIT - DIVE)
			var from: Vector3 = q["from"]
			pos = from.lerp(spot + Vector3(0, 1.2, 0), k * k * (1.6 - 0.6 * k))
			var way := (spot - from).normalized()
			face = f.slerp(way, smoothstep(0.0, 0.30, k)).normalized()
			tilt = 0.95 * (1.0 - smoothstep(0.0, 0.30, k))
			heat = 1.1
			rate = 2.0
			pose = {"lift": lerpf(0.75, 0.30, k), "fold": 0.62 * smoothstep(0.0, 0.35, k), "beat": 0.1, "reach": smoothstep(0.0, 0.35, k), "bend": 0.9 * (1.0 - smoothstep(0.0, 0.3, k)), "open": 0.9, "tuck": smoothstep(0.0, 0.4, k)}
		else:
			var k := smoothstep(RISE, RISE + 2.0, now)
			var wide := smoothstep(RISE + 0.2, RISE + 0.7, now)
			pos = spot + Vector3(0, 1.0 + 21.0 * k, 0) - f * 8.0 * k
			tilt = lerpf(1.35, 1.0, wide)
			show = smoothstep(RISE, RISE + 0.35, now) * (1.0 - done)
			heat = 0.5 + 0.5 * exp(-absf(now - RISE - 0.6) * 2.5)
			pose = {"lift": lerpf(1.10, 0.45, wide), "fold": 1.0 - wide, "beat": 0.7 * wide, "bend": 0.35, "nod": -0.25, "open": 0.5 * wide, "tuck": 0.5, "sway": -0.5}
		q["ph"] += dt * rate
		pose["ph"] = q["ph"]
		chim.visible = now < HIT or now > RISE
		chim.fade(show, heat)
		chim.pose(pose)
		var fresh: bool = q["new"] or (now >= RISE and not q["born"])
		q["new"] = false
		chim.transform = Transform3D((s._face(face) * Basis(Vector3.RIGHT, tilt)).scaled(Vector3.ONE * BIG), pos)
		chim.drag(minf(dt, 0.05), side * sin(now * 1.7) * 2.4 - f * 1.4, fresh, smoothstep(CRY - 0.25, CRY + 0.6, now) if now < DIVE else (0.0 if now < HIT else -0.8), spot.y + 0.6)
		# ---- hai luồng linh khí ngọc và lửa quấn quanh đôi thần thú ----
		q["out"] += dt * (110.0 if now < DIVE else 170.0)
		while q["out"] > 1.0 and done < 0.4:
			q["out"] -= 1.0
			if randf() < 0.45:
				var j := randi() % 28
				s.bit(4, rong.pts[j] + s._ball(2.4), s._ball(1.8), 0.8, 0.42, 0.05, Color(0.42, 1.0, 0.86, 0.9), 0.5)
			elif chim.visible and show > 0.3:
				var tip: Vector3 = chim.transform * (chim.hands[randi() % 2] as Vector3)
				var g := pos.lerp(tip, randf_range(0.2, 1.0)) + s._ball(1.2)
				if randf() < 0.3:
					s.bit(0, g, Vector3(0, 0.8, 0) + s._ball(0.8), randf_range(0.35, 0.7), 0.9, 0.25, Color(1, 1, 1, 0.55), 0.5)
				else:
					s.bit(4, g, s._ball(1.6) + Vector3(0, -0.6, 0), randf_range(0.8, 1.6), 0.24, 0.03, Color(1.0, 0.58, 0.18, 1.0), 0.8, 1.2)
		if now > LOCK and now < DIVE + 0.35:
			for i in 2:
				for k in 2:
					var x := now * 9.0 + PI * k + i * 0.35
					var c: Vector3 = chim.global_position
					s.bit(4, c + (side * cos(x) + Vector3.UP * sin(x)) * lerpf(11.0, 3.5, smoothstep(LOCK, DIVE + 0.3, now)) + f * 2.5, s._ball(0.6), 0.5, 1.0, 0.1, Color(0.35, 1.0, 0.85, 1.0) if k == 0 else Color(1.0, 0.55, 0.16, 1.0), 0.2)
		# ---- cùng cất tiếng ----
		if now > CRY and not e.has("cry"):
			e["cry"] = true
			q["flash"] = 1.0
			arena.sound("rong", rong.maw, 0.62)
			arena.sound("phuong", pos, 0.80)
			arena.sound("gam", rong.maw, 0.6)
			arena._quake(at, 2.2)
			s._lamp(pos, Color(1.0, 0.56, 0.22), 6.0, 1.2, chim)
			s._lamp(rong.maw, Color(0.35, 0.95, 0.85), 5.0, 1.0)
			for i in 40:
				var x := TAU * i / 40.0
				var o := side * sin(x) + Vector3.UP * cos(x)
				s.bit(0 if i % 2 == 0 else 4, pos + o * 3.0, o * randf_range(13.0, 22.0) + f * 3.0, randf_range(0.5, 0.9), 2.2 if i % 2 == 0 else 0.7, 0.4, Color(1, 1, 1, 0.8) if i % 2 == 0 else Color(0.4, 1.0, 0.85, 1.0), 1.6)
			for d in a.inside(by, at, 15.0, 20.0):
				if d is Player:
					(d as Player).slow(0.7)
		if now > CRY and now < CRY + 0.45 and now > e.get("wave", 0.0):
			e["wave"] = now + 0.13
			arena._ring(chim.transform * chim.maw - f * 9.0, f, 30.0, 0.8)
		# ---- giáng ----
		if now >= HIT and not q["down"]:
			q["down"] = true
			q["flash"] = 1.0
			e.erase("danger")
			for o: Vector3 in [Vector3.ZERO, side * 3.0, -side * 3.0]:
				s._boom(spot + Vector3(0, 2.8, 0) + o, by, Vector3.UP, 0.0)
			arena.sound("giang", spot)
			arena.sound("loi", spot, 0.9)
			arena._quake(spot, 3.0)
			arena._ring(spot + Vector3(0, 0.35, 0), Vector3.UP, R * 3.6, 0.8)
			arena._ring(spot + Vector3(0, 1.4, 0), Vector3.UP, R * 2.4, 0.6, true)
			s._patch(spot, R, s._mats["nut"], 5.0)
			s._patch(spot, R * 1.1, m["thai"], 4.2, 0.10)
			s._dust(spot, 8.0, 26)
			s._debris(spot, 5.0, 26)
			for i in 6:
				var x := TAU * i / 6.0 + 0.4
				a.bolt(spot + Vector3(0, 1.0, 0), s.ground(spot + Vector3(sin(x), 0, cos(x)) * randf_range(6.0, 11.0)), 0.12, a.m["sao"], 0.30, 2)
			for i in 36:
				var x := TAU * i / 36.0
				var o := Vector3(sin(x), 0.25, cos(x))
				if i % 2 == 0:
					s.bit(0, spot + o * 1.5, o * randf_range(10.0, 16.0), randf_range(0.5, 0.9), 2.4, 0.8, Color(1, 1, 1, 0.9), 1.8)
				else:
					s.bit(4, spot + o * 1.5, o * randf_range(12.0, 20.0), 0.8, 0.8, 0.06, Color(0.4, 1.0, 0.85, 1.0), 1.4)
			s._crush(by, &"long_phung", spot, R, 128.0 * k0)
			s._wave(by, &"long_phung", spot, 20.0, 50.0 * k0)
			s._linger(by, &"long_phung", spot, R, 2.2, 5.0)
			for d in s._others(by):
				if (d.global_position - spot).length() < R:
					e["hit"].append(d)
					s.ignite(d, by)
		if now >= RISE and not q["born"]:
			q["born"] = true
			arena.sound("phuong", spot, 1.0)
			arena.sound("rong", spot, 0.9)
			by.hp = minf(by.hp + 45.0, by.top)
			by.guard(60.0, 5.0)
			for i in 20:
				var from := spot + s._ball(3.0) + Vector3(0, 1.5, 0)
				s.bit(4, from, (by.aim() - from) / 0.9, 0.9, 0.34, 0.08, Color(1.0, 0.72, 0.28, 1.0) if i % 2 else Color(0.4, 1.0, 0.85, 1.0), 0.0)
		if now > DIVE and now < HIT + 1.6:
			for d in s._others(by):
				if not e["hit"].has(d) and u._brush(rong.pts, d.aim()):
					e["hit"].append(d)
					if s._strike(d, by, &"long_phung", 50.0 * k0, run, true) and d is Player:
						(d as Player).toss(0.6))


# ---------- Lôi Phong Diệt Thế ----------

const ROAM := 4.4                  # lốc sét đuổi theo địch chừng này giây
const LAST := 0.95                 # báo trước cú kết

## Ba vòi rồng và chín tia sét nhập thành một cơn lốc sét cao chọc mây, vừa đi vừa hút, cuối cùng sét chín phía cùng giáng.
func _tempest(by: Player, dir: Vector3, t: Node3D) -> void:
	const T := Spells.DOWN_T
	const END := T + ROAM + LAST
	const LIFE := END + 1.7
	const R := 4.0
	const BLAST := 9.0
	var k0 := force
	var at := s._spot(by, dir, t, 22.0)
	s._omen(by, at, 0.0, LIFE - T - 0.2, m["may"], 14.0)
	a.warn(by, at, R * 1.4, T)
	arena.soak(LIFE)
	if by == arena.me:
		by.rig.gaze(LIFE - 1.0, 2.25, 0.17)
	var nodes: Array = []
	var scr := th._dusk(nodes, LIFE, 0.95)
	scr.set_shader_parameter("flash_tint", Vector3(0.26, 0.20, 0.52))
	scr.set_shader_parameter("far_tint", Vector3(0.058, 0.046, 0.098))
	var rain := MultiMeshInstance3D.new()
	rain.multimesh = th.g["mua"]
	rain.material_override = th.m["mua"]
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	s.add_child(rain)
	nodes.append(rain)
	# lốc nhiều lớp lồng nhau, xoay ngược chiều
	var tube: Array[MeshInstance3D] = []
	for i in 4:
		var n := s._node(th.g["voi"], m["loc"] if i < 2 else m["loc_ngoai"], at)
		n.set_instance_shader_parameter("seed", i * 0.29)
		n.set_instance_shader_parameter("turn", [1.5, -0.9, 1.9, 1.2][i])
		n.set_instance_shader_parameter("bend", [0.7, 0.7, 0.8, 0.9][i])
		n.set_instance_shader_parameter("strands", [3.0, 4.0, 2.0, 3.0][i])
		n.extra_cull_margin = 40.0
		tube.append(n)
	nodes.append_array(tube)
	var rocks := s._many(s._meshes["da"], s._stone, at, 34, 22.0)
	rocks.custom_aabb = AABB(Vector3(-25, -5, -25), Vector3(50, 60, 50))
	nodes.append(rocks)
	var bits: Array = []
	for i in 34:
		bits.append([randf() * TAU, randf(), randf_range(3.5, 9.0), randf_range(1.8, 3.6), Basis.from_euler(s._ball(PI)).scaled(Vector3.ONE * randf_range(0.25, 1.15))])
	var q := {"p": at, "tick": 0.0, "bolt": T + 0.15, "arc": 0.4, "beat": 0.0, "n": 0, "down": false, "warned": false, "out": 0.0, "near": false}
	arena.sound("gio", at, 0.5)
	s._add(by, nodes, LIFE, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		var born := smoothstep(0.35, T + 0.25, now)
		var gone := smoothstep(END + 0.05, END + 1.1, now)
		var tight := smoothstep(END - LAST, END - 0.05, now) * float(now < END)       # thắt lại trước cú kết
		var on := smoothstep(0.1, 0.8, now) * (1.0 - smoothstep(LIFE - 0.8, LIFE, now))
		q["beat"] = maxf(q["beat"] - dt, 0.0)
		var b: float = q["beat"]
		var fl := 1.0 if b > 0.24 else (0.25 if b > 0.17 else (0.65 if b > 0.11 else b * 3.0))
		scr.set_shader_parameter("flash", fl * 0.8)
		(m["may"] as ShaderMaterial).set_shader_parameter("flash", fl)
		(th.m["mua"] as ShaderMaterial).set_shader_parameter("fade", on)
		(th.m["mua"] as ShaderMaterial).set_shader_parameter("flash", fl)
		arena.shine(fl)
		# ---- lốc đuổi theo địch, chậm hơn người chạy ----
		if now > T and now < END - LAST and is_instance_valid(t) and t.alive():
			var to: Vector3 = t.global_position - q["p"]
			to.y = 0.0
			if to.length() < 34.0:
				q["p"] = s.ground(q["p"] + to.limit_length(3.7 * dt))
		var p: Vector3 = q["p"]
		for i in 4:
			var fat: float = [2.0, 2.7, 3.3, 4.3][i] * lerpf(0.15, 1.0, born) * (1.0 - 0.55 * tight) * (1.0 + 2.2 * gone)
			tube[i].transform = Transform3D(Basis.from_scale(Vector3(fat, 1.75, fat)), p + Vector3(0, (1.0 - born) * 24.0, 0))
			tube[i].set_instance_shader_parameter("fade", born * (1.0 - gone) * [1.0, 0.75, 0.6, 0.42][i])
			tube[i].set_instance_shader_parameter("flash", maxf(fl * 0.8, 0.12 + 0.5 * tight))
		arena.mirror(PackedVector4Array([Vector4(p.x, p.z, 4.5, born * (1.0 - gone) * (0.35 + 1.4 * fl)), Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]))
		rocks.position = p
		for i in bits.size():
			var x: Array = bits[i]
			var y: float = fposmod(x[1] + now * 0.16, 1.0)
			var w: float = x[0] + now * x[3]
			var r: float = x[2] * lerpf(0.75, 1.7, y) * (1.0 - 0.5 * tight) * (1.0 + 3.5 * gone)
			var size := born * smoothstep(0.0, 0.10, y) * smoothstep(1.0, 0.85, y) * (1.0 - gone)
			rocks.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3(0.4, 1, 0.2).normalized(), w * 1.7) * (x[4] as Basis) * Basis.from_scale(Vector3.ONE * maxf(size, 0.001)), Vector3(sin(w) * r, 0.6 + y * 26.0, cos(w) * r)))
		# ---- sét quấn quanh thân lốc ----
		if now > 0.5 and now < END and now > q["arc"]:
			q["arc"] = now + lerpf(randf_range(0.05, 0.10), 0.04, tight)
			var x := randf() * TAU
			var y := randf_range(3.0, 24.0)
			var r := lerpf(3.4, 6.5, y / 24.0) * lerpf(0.4, 1.0, born) * (1.0 - 0.5 * tight)
			var w := x + randf_range(1.2, 2.4)
			a.bolt(p + Vector3(sin(x) * r, y, cos(x) * r), p + Vector3(sin(w) * r, y + randf_range(-9.0, 7.0), cos(w) * r), randf_range(0.12, 0.26), a.m["set"], 0.22, 3)
		if born > 0.7 and now < END:
			q["out"] += dt * 60.0
			while q["out"] > 1.0:
				q["out"] -= 1.0
				var y := randf() * TAU
				var o := Vector3(sin(y), 0, cos(y))
				var r := randf_range(3.0, 11.0)
				s.bit(1 if randf() < 0.55 else 2, p + o * r + Vector3(0, 0.4, 0), Vector3(cos(y), 0, -sin(y)) * 9.0 - o * 4.0 + Vector3(0, randf_range(1.0, 5.0), 0), 0.9, 1.0, 3.2, Color(0.46, 0.44, 0.60, 0.55), 1.0)
		if now >= T and not e.has("go"):
			e["go"] = true
			arena.sound("nuoc_vo", p, 0.6)
			arena.sound("gam", p, 0.7)
			arena._quake(p, 1.6)
		# ---- hút và nghiền ----
		if now > T and now < END:
			for d in a.inside(by, p, 13.0, 18.0):
				if d is Player:
					var to: Vector3 = p - d.global_position
					(d as Player).drag(Vector3(to.x, 0, to.z).normalized() * lerpf(3.0, 4.2, tight))
			if now > q["tick"]:
				q["tick"] = now + 0.5
				for d in a.inside(by, p, R, 18.0):
					if s._strike(d, by, &"loi_bao", 6.0 * k0, (d.global_position - p + Vector3(0, 0.8, 0)).normalized()) and d is Player:
						(d as Player).slow(0.6)
			s._danger(e, p, Vector3.UP, 0.0, R * 1.3 if now < END - LAST else BLAST)
		# ---- thiên lôi giáng dọc đường đi ----
		if now > q["bolt"] and now < END - LAST - 0.1:
			q["bolt"] = now + 0.52
			q["near"] = not q["near"]
			var x := randf() * TAU
			var g := s.ground(p + Vector3(sin(x), 0, cos(x)) * randf_range(5.0, 12.0))
			if q["near"] and is_instance_valid(t) and t.alive():
				g = s.ground(t.global_position)
			_smite(by, g, 2.6, 13.0 * k0, 0.42, q)
		# ---- cú kết: chín tia dồn từ chín phía ----
		if now > END - LAST:
			if not q["warned"]:
				q["warned"] = true
				a.warn(by, p, BLAST, LAST)
				arena.sound("sam", p, 0.7)
			var n: int = q["n"]
			if n < 9 and now > END - LAST + 0.09 * n:
				q["n"] = n + 1
				var x := TAU * n / 9.0
				var g := s.ground(p + Vector3(sin(x), 0, cos(x)) * BLAST * 0.92)
				q["beat"] = 0.3
				a.bolt(g + Vector3(randf_range(-5, 5), 32, randf_range(-5, 5)), g, 0.20, a.m["set"], 0.40, 3)
				arena.sound("loi", g, 1.4 - 0.05 * n)
				s._patch(g, 1.6, s._mats["sem"], 3.0)
		if now >= END and not q["down"]:
			q["down"] = true
			q["beat"] = 0.5
			e.erase("danger")
			for i in 4:
				th._sky_bolt(p + Vector3(randf_range(-9, 9), 34.0, randf_range(-9, 9)), p + s._ball(1.6) * Vector3(1, 0, 1))
			for i in 9:
				var x := TAU * i / 9.0
				a.bolt(p + Vector3(0, 1.5, 0), s.ground(p + Vector3(sin(x), 0, cos(x)) * BLAST), 0.13, a.m["set"], 0.36, 2)
			arena.sound("loi", p, 0.7)
			arena.sound("no", p, 0.7)
			a._slam(by, &"loi_bao", p, BLAST, 80.0 * k0, 3.0, Color(0.72, 0.56, 1.0))
			s._wave(by, &"loi_bao", p, 22.0, 46.0 * k0)
			s._linger(by, &"loi_bao", p, BLAST * 0.8, 1.6, 4.0)
			for d in a.inside(by, p, BLAST, 18.0):
				if d is Player:
					(d as Player).toss(0.7), func() -> void:
		(m["may"] as ShaderMaterial).set_shader_parameter("flash", 0.0)
		(th.m["mua"] as ShaderMaterial).set_shader_parameter("flash", 0.0)
		arena.shine(0.0)
		arena.mirror(PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])))


## Một tia thiên lôi có báo trước.
func _smite(by: Player, g: Vector3, r: float, dmg: float, wait: float, q: Dictionary) -> void:
	a.warn(by, g, r, wait)
	s._add(by, [], wait + 0.1, func(e: Dictionary, _dt: float) -> void:
		if e["t"] < wait or e.has("go"):
			return
		e["go"] = true
		q["beat"] = 0.36
		th._sky_bolt(g + Vector3(randf_range(-5, 5), 28.0, randf_range(-5, 5)), g)
		arena.sound("loi", g, 1.1)
		arena._quake(g, 0.7)
		s._lamp(g + Vector3(0, 1.5, 0), Color(0.70, 0.56, 1.0), 11.0, 0.34)
		s._patch(g, r * 0.85, s._mats["sem"], 4.0)
		for d in a.inside(by, g, r, 14.0):
			s._strike(d, by, &"loi_bao", dmg, Vector3.DOWN, true))
