class_name TieuGioi
extends Node3D
## Tiểu Thế Giới: giữa trận, ba hồi chuông vang lên rồi không gian nứt ra ở phía nam Tiên Sơn. Bước qua khe là tới Huyền Thiên Động Phủ.
## Tàn hồn vị Nguyên Anh tán tu ra một trong ba phép thử. Qua được thì nhận truyền thừa, rồi cả thế giới sụp, phải chạy kịp ra rèm thác bảy màu.
## Ở bãi tập thì khe nứt luôn mở cạnh quảng trường để thử.

const WHEN := 440.0                        # giây thứ mấy của trận thì khe mở
const LIFE := 90.0
const SPOTS := [Vector2(25, -126), Vector2(-25, -126)]
const TRY := Vector2(12, 40)               # khe ở bãi tập
const REACH := 2.6
const PATIENCE := 110.0                    # ở trong lâu quá thì thế giới cũng tự sụp
const PACE := 6.2                          # tường hư không đuổi nhanh chừng này mét mỗi giây
const TINT := Color(1.0, 0.72, 0.84)
const TRIALS := [["Đấu Tâm", "Ba thân ảnh, một chân thân. Chân thân quay mặt theo ngươi, bước tới chỗ nó"], ["Phá Trận", "Giẫm trận nhãn theo tương sinh: Mộc, Hỏa, Thổ, Kim, Thủy"], ["Đấu Pháp", "Đánh bại bóng của chính mình, tàn hồn không lấy mạng ngươi"]]
const HE := [["Mộc", Color(0.42, 0.95, 0.50)], ["Hỏa", Color(1.0, 0.42, 0.24)], ["Thổ", Color(0.95, 0.74, 0.36)], ["Kim", Color(0.95, 0.95, 1.0)], ["Thủy", Color(0.36, 0.68, 1.0)]]
const ARTS := {&"kiem_kinh": ["Huyền Thiên Kiếm Kinh", "mọi đòn đánh mạnh hơn 15% tới hết trận"], &"truong_xuan": ["Trường Xuân Quyết", "luôn tự hồi máu, kể cả khi đang giao đấu"], &"bat_diet": ["Bất Diệt Thể", "chịu sát thương ít hơn 15%"], &"thai_hu": ["Thái Hư Bộ", "lướt hồi nhanh gần gấp đôi"],
	&"thuy_van": ["Thủy Vân Tâm Pháp", "mọi chiêu hồi nhanh hơn 15%"]}      # chỉ có ở Thủy Liêm Động

var arena: Arena
var s: Spells
var on := false                            # đang trong trận có Tiểu Thế Giới
var at := Vector3.INF                      # khe nứt ở đâu
var life := 0.0
var guest: Player                          # ai đang ở trong
var mate: Bot                              # tu sĩ khác tới trước, đang ở trong; khe khép lại, không ai vào thêm
var _stay := 0.0
var kind := -1
var step := 0                              # 0 vừa vào, 1 đang thử, 2 đã xong, 3 đang sụp
var stage := 0                             # vòng, trận nhãn hay hiệp thứ mấy
var t := 0.0
var wall := 0.0                            # tường hư không tới đâu, tính theo trục bắc nam của động phủ
var force := -1                            # bài kiểm tra chọn sẵn phép thử
var _done := false
var _bell := 0
var _wait := 0.0
var _khe: MeshInstance3D
var _km: ShaderMaterial
var _void: MeshInstance3D
var _soul: Hero
var _shades: Array[Hero] = []
var _true := 0
var _off: Array[float] = []
var _pick := 0.0
var _pads: Array[MeshInstance3D] = []
var _order: Array[int] = []                # vị trí thứ i trên vòng là hệ nào
var _on_pad := -1
var _twin: Bot
var _lone := false
var _white: ColorRect
var _fade := 0.0
var _was := []
var _then := Callable()
var _rng := RandomNumberGenerator.new()


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	_rng.randomize()
	_km = sp.than._mat("khe_gioi", {"open": 0.0})
	var q := QuadMesh.new()
	q.size = Vector2(2, 1)
	q.center_offset = Vector3(0, 0.5, 0)
	_khe = _node(q, _km)
	_khe.scale = Vector3(3.4, 6.4, 3.4)
	_khe.extra_cull_margin = 6.0
	var w := QuadMesh.new()
	w.size = Vector2(130, 70)
	_void = _node(w, sp.than._mat("hu_khong", {}))
	_soul = _ghost(sp.quyet.m["sau"], 1.25)
	for i in 3:
		_shades.append(_ghost(sp.quyet.m["sau"], 1.0))
		_off.append(0.0)
	for i in 5:                            # mỗi vị trí một đĩa và một cột sáng, màu đổi theo hệ khi xáo
		var c_: Color = HE[i][1]
		var p := _node(_disc(1.45), sp.than._mat("tran_nhan", {"tint": c_}))
		_pads.append(p)
		var b := _node(sp.dao.g["cot"], sp.than._mat("cot", {"tint": c_, "speed": -0.5, "low": 0.35}))
		b.reparent(p, false)
		b.visible = true
		b.scale = Vector3(1.1, 5.0, 1.1)
		b.set_instance_shader_parameter("fade", 0.30)
	var c := CanvasLayer.new()
	c.layer = 6
	add_child(c)
	_white = ColorRect.new()
	_white.color = Color(1.0, 0.96, 0.95, 0.0)
	_white.set_anchors_preset(Control.PRESET_FULL_RECT)
	_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_white.visible = false
	c.add_child(_white)
	close()


func _node(m: Mesh, mat: Material) -> MeshInstance3D:
	var x := MeshInstance3D.new()
	x.mesh = m
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	x.visible = false
	add_child(x)
	return x


func _disc(r: float) -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	k.quad(Vector3(-r, 0, r), Vector3(-r, 0, -r), Vector3(r, 0, -r), Vector3(r, 0, r), Vector3.UP, Color.WHITE, 1.0, 1.0)
	return k.mesh()


func _ghost(mat: Material, size: float) -> Hero:
	var h := s.quyet._ghost(mat, size)
	var o := Node3D.new()                  # thân người tự nhấp nhô theo nhịp thở nên phải đặt lên một cái giá
	o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	o.visible = false
	add_child(o)
	h.reparent(o, false)
	return h


func _stand(h: Hero) -> Node3D:
	return h.get_parent() as Node3D


## Bắt đầu trận.
func open() -> void:
	close()
	on = true


## Bày khe nứt, tường hư không, thân ảnh và trận nhãn ra trước máy quay để máy dịch sẵn (xem HamNong).
func warm(p: Vector3) -> void:
	_was = []
	var i := 0
	for n: Node3D in [_khe, _void, _stand(_shades[0]), _pads[0]]:
		_was.append([n, n.global_transform, n.visible])
		n.global_position = p + Vector3(i * 2.5, 0, 0)
		n.visible = true
		i += 1
	_was.append([_shades[0], _shades[0].global_transform, _shades[0].visible])
	_shades[0].visible = true
	_km.set_shader_parameter("open", 1.0)


func unwarm() -> void:
	_was.reverse()
	for w: Array in _was:
		(w[0] as Node3D).global_transform = w[1]
		(w[0] as Node3D).visible = w[2]
	_was = []
	_km.set_shader_parameter("open", 0.0)


func close() -> void:
	if guest != null:
		_leave(false)
	if mate != null and is_instance_valid(mate):
		mate.set_physics_process(true)
		mate.visible = true
	mate = null
	on = false
	_done = false
	_bell = 0
	at = Vector3.INF
	life = 0.0
	_khe.visible = false
	_fade = 0.0
	_then = Callable()
	_white.visible = false
	if arena.me != null:
		_forget(arena.me)


## Truyền thừa chỉ theo người trong một trận.
func _forget(p: Player) -> void:
	if p.arts.has(&"kiem_kinh"):
		p.power -= 0.15
	p.arts.clear()


func inside(p: Node3D) -> bool:
	return (guest != null and p == guest) or (mate != null and p == mate)


# ---------- tu sĩ khác tranh khe nứt ----------

const LATE := 34.0                         # khe mở chừng này giây rồi kẻ khác mới dám bước vào

func lure(b: Bot, far: float) -> Vector3:
	if not on or at == Vector3.INF or mate != null or b.den or b.realm < 1 or far < 12.0 or life < 4.0 or b.hp < b.top * 0.5:
		return Vector3.INF
	return at if b.delver or b.global_position.distance_to(at) < 45.0 else Vector3.INF


func _share(dt: float) -> void:
	if mate != null:
		if not is_instance_valid(mate):
			mate = null
			return
		_stay -= dt * BiCanh.rush
		if _stay <= 0.0:
			_back()
		return
	if at == Vector3.INF or guest != null or _fade > 0.0 or life > LIFE - LATE:
		return
	for b: Node3D in arena.targets:
		if b is Bot and _fit(b) and Vector2(b.global_position.x - at.x, b.global_position.z - at.z).length() < REACH and absf(b.global_position.y - at.y) < 3.0:
			_admit(b)
			return


## Bên trong chỉ chứa một người: kẻ ấy khuất hẳn khỏi bí cảnh một lúc, thử luyện được hay không tùy tay nghề.
func _admit(b: Bot) -> void:
	mate = b
	_stay = randf_range(38.0, 60.0)
	at = Vector3.INF
	_khe.visible = false
	b.settle()
	arena.sound("rut_kiem", _khe.position, 0.5)
	arena._ring(_khe.position + Vector3(0, 1.5, 0), Vector3.UP, 6.0, 0.6, true)
	arena.hint.emit("%s đã bước vào Tiểu Thế Giới, khe nứt khép lại" % b.title)
	b.global_position = arena.thien.at(HuyenThien.IN, 0.15)
	b.velocity = Vector3.ZERO
	b.visible = false
	b.set_physics_process(false)
	b.reset_physics_interpolation()
	for o in arena.targets:
		if o is Bot and (o as Bot).foe == b:
			(o as Bot).foe = null


func _back() -> void:
	var b := mate
	mate = null
	var out := _khe.position + Vector3(0, 0.2, 3.4)
	if arena.su.outside(out):
		out = arena.su.safe()
	b.global_position = s.ground(out) + Vector3(0, 0.15, 0)
	b.velocity = Vector3.ZERO
	b.visible = true
	b.set_physics_process(true)
	b.foe = null
	b._want = Vector3.INF
	b._free_at = Vector3.INF
	b.reset_physics_interpolation()
	arena.sound("giang", b.aim(), 1.2)
	if randf() < 0.35 + 0.5 * b.skill:
		var id := _gift(b)
		if id != &"":
			arena.shout = {"by": b, "text": ARTS[id][0], "tint": Color(1.0, 0.86, 0.52), "t": 0.0}
			arena.hint.emit("%s trở ra, đã được truyền thừa %s" % [b.title, ARTS[id][0]])
	else:
		b.hp = minf(b.hp, b.top * 0.45)
		arena.hint.emit("%s bị hư không hất văng ra, thương tích đầy mình" % b.title)


# ---------- khe nứt ----------

func _tear(p: Vector2) -> void:
	at = s.ground(Vector3(p.x, 0, p.y))
	_khe.position = at
	_khe.visible = true
	_km.set_shader_parameter("open", 0.0)


func _physics_process(dt: float) -> void:
	if arena.wire != null or arena.me == null:
		return
	var p := arena.me
	if _fade > 0.0:                        # trắng xóa rồi hiện ra ở bên kia
		var was := _fade
		_fade = maxf(_fade - dt, 0.0)
		if was > 0.55 and _fade <= 0.55 and _then.is_valid():
			_then.call()
			_then = Callable()
		_white.visible = _fade > 0.0
		_white.color.a = smoothstep(1.0, 0.62, _fade) * smoothstep(0.0, 0.48, _fade)
	if on:
		_share(dt)
	if guest != null:
		_inner(dt)
		return
	if not on:                             # bãi tập
		if arena.live or not arena.su.on:
			if at == Vector3.INF:
				_tear(TRY)
			life = 1.0
	elif not _done:
		_herald()
	if at == Vector3.INF:
		return
	if on:
		life -= dt * BiCanh.rush
		if life <= 0.0 or arena.su.outside(at):
			at = Vector3.INF
			_khe.visible = false
			arena.hint.emit("Khe nứt không gian đã khép lại")
			return
	var open_: float = _km.get_shader_parameter("open")
	_km.set_shader_parameter("open", move_toward(open_, minf(1.0, life / 6.0) if on else 1.0, dt * 0.6))
	if randf() < dt * 6.0 and p.global_position.distance_to(at) < 60.0:
		var a := randf() * TAU
		s.bit(4, at + Vector3(sin(a) * 1.6, randf_range(0.5, 4.5), cos(a) * 1.6), Vector3(sin(a), 1.0, cos(a)) * 0.8, 1.6, 0.20, 0.03, Color(TINT, 1.0), 0.0)
	if _fade <= 0.0 and _fit(p) and Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length() < REACH and absf(p.global_position.y - at.y) < 3.0:
		_enter(p)


func _fit(p: Player) -> bool:
	return p.alive() and not p.flying and not p.clash and not p.beast() and p.titan_t <= 0.0 and p.kiep.is_empty()


## Ba hồi chuông trời báo trước, rồi khe mở.
func _herald() -> void:
	var left := WHEN - arena.su.t
	if _bell < 3 and left < 9.0 - _bell * 3.0:
		_bell += 1
		arena.sound("chuong", arena.me.aim(), 0.55)
		if _bell == 1:
			arena.hint.emit("Tiếng chuông cổ vọng xuống từ chín tầng mây")
	if left <= 0.0:
		_done = true
		# Kiếp Khí đã nuốt Tiên Sơn thì khe mở ở chỗ còn an toàn, không thì cả trận chẳng ai thấy
		var pick := _rng.randi() % 2
		var where: Vector2 = SPOTS[pick]
		if arena.su.room(Vector3(where.x, 0, where.y)) < 12.0:
			where = SPOTS[1 - pick]
		var north := arena.su.room(Vector3(where.x, 0, where.y)) >= 12.0
		if not north:
			var free := arena.su.clear_spot(9.0)
			if free == Vector3.INF:
				free = arena.su.safe()
			where = Vector2(free.x, free.z)
		_tear(where)
		life = LIFE
		if arena.su.outside(at):
			at = Vector3.INF
			_khe.visible = false
			return
		arena.shout = {"by": arena.me, "text": "Tiểu Thế Giới", "tint": TINT, "t": 0.0}
		arena.hint.emit(("Không gian nứt ra ở phía nam Tiên Sơn, chỉ mở %d giây" if north else "Không gian nứt ra trong vòng an toàn, chỉ mở %d giây") % int(LIFE))
		arena.sound("giang", at)


# ---------- vào, ra ----------

func _enter(p: Player) -> void:
	_fade = 1.0
	_white.visible = true
	arena.sound("rut_kiem", p.aim(), 0.5)
	_then = func() -> void:
		if not _fit(p):
			return
		guest = p
		p.settle()
		arena.clear_shots()
		arena.thien.visible = true
		arena.spring(1.0)
		_place(p, HuyenThien.IN, PI)
		for b in arena.targets:            # kẻ đang đuổi mất dấu
			if b is Bot and (b as Bot).foe == p:
				(b as Bot).foe = null
		step = 0
		stage = 0
		t = 0.0
		wall = -34.0
		_void.visible = false
		kind = force if force >= 0 else _rng.randi() % TRIALS.size()
		_stand(_soul).visible = true
		_stand(_soul).position = arena.thien.at(HuyenThien.YARD + Vector2(0, -6.4), 0.35)
		_stand(_soul).rotation.y = 0.0
		_soul.full("Thien", 0.4)
		_fade_of(_soul, 1.0)
		arena.shout = {"by": p, "text": "Huyền Thiên Động Phủ", "tint": TINT, "t": 0.0}
		arena.hint.emit("Men theo lối đá giữa hồ sen lên sân, tàn hồn tiền bối đang đợi")


func _place(p: Player, q: Vector2, yaw: float) -> void:
	p.global_position = arena.thien.at(q, 0.15)
	p.velocity = Vector3.ZERO
	p.face = yaw
	p.reset_physics_interpolation()
	p.rig.yaw = yaw + PI
	p.rig.snap()


func _fade_of(h: Hero, k: float) -> void:
	for c in h.cloth:
		c.set_instance_shader_parameter("fade", k)
	h.sword.set_instance_shader_parameter("fade", k)


## Trở lại bí cảnh. calm: ra đàng hoàng, không thì vừa bị hư không hất văng.
func _leave(calm := true) -> void:
	var p := guest
	guest = null
	_clear()
	_stand(_soul).visible = false
	_void.visible = false
	arena.thien.visible = false
	arena.spring(0.0)
	if p == null or not is_instance_valid(p):
		return
	p.trial = false
	var back := _khe.position + Vector3(0, 0.2, 3.4)
	if on and arena.su.outside(back):
		back = arena.su.safe()
	p.global_position = s.ground(back) + Vector3(0, 0.15, 0)
	p.velocity = Vector3.ZERO
	p.reset_physics_interpolation()
	p.rig.snap()
	if on:
		at = Vector3.INF
		_khe.visible = false
	if calm:
		arena.hint.emit("Đã kịp rời Tiểu Thế Giới")
	arena.sound("giang", p.aim(), 1.2)


# ---------- bên trong ----------

func _yard(a: float, r: float, up := 0.05) -> Vector3:
	return arena.thien.at(HuyenThien.YARD + Vector2(sin(a), cos(a)) * r, up)


func _inner(dt: float) -> void:
	var p := guest
	if p.dead or not p.alive():
		_leave(false)
		return
	t += dt
	var q := Vector2(p.global_position.x, p.global_position.z) - HuyenThien.C
	match step:
		0:
			if q.distance_to(HuyenThien.YARD) < HuyenThien.WIDE - 1.5:
				step = 1
				_begin()
		1:
			match kind:
				0: _mind(dt, q)
				1: _array(q)
				2: _duel()
		2:
			_wait -= dt
			if _wait <= 0.0:
				_collapse()
		3: _chase(dt, q)
	if step < 2 and t > PATIENCE:
		_clear()
		arena.hint.emit("Linh khí nơi này đã cạn")
		_collapse()


func _begin() -> void:
	var d: Array = TRIALS[kind]
	arena.shout = {"by": guest, "text": d[0], "tint": TINT, "t": 0.0}
	arena.hint.emit(d[1])
	arena.sound("chuong", guest.aim(), 0.8)
	stage = 0
	match kind:
		0: _shuffle()
		1: _lay()
		2: _call_twin()


func _clear() -> void:
	for h in _shades:
		_stand(h).visible = false
	for m in _pads:
		m.visible = false
	if _twin != null and is_instance_valid(_twin):
		arena.targets.erase(_twin)
		_twin.queue_free()
	_twin = null
	if guest != null:
		guest.trial = false
		if _lone:
			arena.targets.erase(guest)
	_lone = false


## Đấu Tâm: ba thân ảnh quanh sân, chỉ chân thân xoay mặt theo người chơi.
func _shuffle() -> void:
	_true = _rng.randi() % 3
	_pick = 0.0
	var spin := _rng.randf() * TAU
	for i in 3:
		var h := _shades[i]
		_stand(h).visible = true
		_stand(h).position = _yard(spin + TAU * i / 3.0, 5.6)
		_off[i] = 0.0 if i == _true else [PI * 0.62, -PI * 0.62, PI][(_rng.randi() + i) % 3]
		_fade_of(h, 1.0)
		for j in 10:
			s.bit(4, _stand(h).position + Vector3(0, 0.3 + j * 0.16, 0), s._ball(1.4), 0.7, 0.26, 0.03, Color(0.70, 0.88, 1.0, 1.0), 0.5)
	arena.sound("ngoc", guest.aim(), 0.8 + 0.15 * stage)


func _mind(dt: float, _q: Vector2) -> void:
	var near := -1
	for i in 3:
		var h := _shades[i]
		h.drive(Vector3.ZERO, true, dt)
		var to: float = guest.face + _off[i] if i != _true else guest.face
		_stand(h).rotation.y = lerp_angle(_stand(h).rotation.y, to, 1.0 - exp(-dt * 9.0))
		if _stand(h).position.distance_to(guest.global_position) < 1.7:
			near = i
	if near < 0:
		_pick = 0.0
		return
	_pick += dt
	if _pick < 0.45:
		return
	if near == _true:
		stage += 1
		_bloom(_stand(_shades[near]).position)
		if stage >= 3:
			_win()
			return
		arena.hint.emit("Đúng là chân thân  %d/3" % stage)
	else:
		guest.hurt(maxf(guest.top * 0.07, 6.0) if guest.hp > guest.top * 0.25 else 0.0, guest.global_position - _stand(_shades[near]).position, null)
		arena.hint.emit("Hư ảnh! Xem kẻ nào quay mặt cùng ngươi")
	_shuffle()


## Phá Trận: năm trận nhãn xáo chỗ, giẫm đúng thứ tự tương sinh.
func _lay() -> void:
	_order = [0, 1, 2, 3, 4]
	for i in range(4, 0, -1):              # xáo bằng bộ ngẫu nhiên riêng
		var j := _rng.randi() % (i + 1)
		var x := _order[i]
		_order[i] = _order[j]
		_order[j] = x
	_on_pad = -1
	for i in 5:
		_pads[i].visible = true
		_pads[i].position = _yard(TAU * i / 5.0 + 0.3, 6.2, 0.10)
		_tint(i, 0.0)


func _tint(i: int, k: float) -> void:
	(_pads[i].material_override as ShaderMaterial).set_shader_parameter("tint", HE[_order[i]][1])
	(_pads[i].material_override as ShaderMaterial).set_shader_parameter("lit", k)
	var beam := _pads[i].get_child(0) as MeshInstance3D
	(beam.material_override as ShaderMaterial).set_shader_parameter("tint", HE[_order[i]][1])
	beam.set_instance_shader_parameter("fade", 0.30 + 0.45 * k)


func _array(q: Vector2) -> void:
	var here := -1
	for i in 5:
		var m := _pads[i].position
		if Vector2(m.x, m.z).distance_to(q + HuyenThien.C) < 1.25 and guest.grounded():
			here = i
	if here == _on_pad:
		return
	_on_pad = here
	if here < 0:
		return
	var he := _order[here]
	if he < stage:
		return
	var c: Color = HE[he][1]
	if he == stage:
		stage += 1
		_tint(here, 1.0)
		arena.sound("ngoc", guest.aim(), 0.7 + 0.12 * stage)
		arena._ring(_pads[here].position + Vector3(0, 0.3, 0), Vector3.UP, 5.0, 0.5, true)
		for j in 18:
			var a := randf() * TAU
			s.bit(4, _pads[here].position + Vector3(sin(a), 0.1, cos(a)), Vector3(0, randf_range(2, 6), 0), 1.0, 0.30, 0.03, Color(c, 1.0), 0.6)
		if stage >= 5:
			_win()
		else:
			arena.hint.emit("%s sinh %s  %d/5" % [HE[he][0], HE[he + 1][0], stage])
	else:
		stage = 0
		for i in 5:
			_tint(i, 0.0)
		guest.hurt(maxf(guest.top * 0.05, 6.0) if guest.hp > guest.top * 0.25 else 0.0, -Vector3(sin(guest.face), 0, cos(guest.face)), null)
		arena.hint.emit("Trận loạn, bắt đầu lại từ Mộc")
		arena.sound("fail", guest.aim(), 1.3)


## Đấu Pháp: tàn hồn hóa thành bóng của người chơi, mang đúng bộ chiêu ấy.
func _call_twin() -> void:
	var b := Bot.new()
	b.arena = arena
	b.title = "Tâm Ma"
	b.robe = Color(0.42, 0.46, 0.72)
	b.skill = 0.55
	b.power = 0.45
	b.slots = {&"skill1": guest.slots[&"skill1"], &"skill2": guest.slots[&"skill2"]}
	b.position = _yard(PI, 5.0, 0.15)
	b.face = 0.0
	b.rig.yaw = PI
	arena.add_child(b)
	arena.targets.append(b)
	_lone = not arena.targets.has(guest)   # ở bãi tập người chơi vốn không nằm trong danh sách bị đánh
	if _lone:
		arena.targets.append(guest)
	b.top = maxf(guest.top * 0.75, 60.0)
	b.hp = b.top
	b.foe = guest
	b.twin = true
	_twin = b
	guest.trial = true


func _duel() -> void:
	if _twin == null or not is_instance_valid(_twin):
		return
	_twin.foe = guest
	_twin._refoe = 2.0
	var q := Vector2(_twin.global_position.x, _twin.global_position.z) - HuyenThien.C - HuyenThien.YARD
	if q.length() > HuyenThien.WIDE + 2.0:      # bóng không rời sân
		q = q.limit_length(HuyenThien.WIDE - 0.5)
		_twin.global_position = arena.thien.at(HuyenThien.YARD + q, 0.15)
		_twin.reset_physics_interpolation()
	if not _twin.alive():
		arena.targets.erase(_twin)
		_win()
	elif guest.hp <= guest.top * Player.FLOOR + 0.5:
		_clear()
		arena.hint.emit("Đạo tâm chưa vững. Tàn hồn thở dài, để ngươi rời đi")
		arena.sound("fail", guest.aim())
		step = 2
		_wait = 2.5


func _bloom(o: Vector3) -> void:
	arena.sound("ngoc", o, 1.3)
	arena._ring(o + Vector3(0, 0.3, 0), Vector3.UP, 6.0, 0.6, true)
	for j in 26:
		var a := TAU * j / 26.0
		s.bit(4, o + Vector3(sin(a) * 0.5, 0.2, cos(a) * 0.5), Vector3(sin(a) * 2.6, randf_range(1, 4), cos(a) * 2.6), 1.1, 0.34, 0.03, Color(1.0, 0.62, 0.80, 1.0), 0.8)


## Qua phép thử: truyền thừa, tu vi và linh thạch.
func _win() -> void:
	var p := guest
	if _twin != null:                      # để bóng tan dần, đừng biến mất đột ngột
		var b := _twin
		_twin = null
		get_tree().create_timer(1.6).timeout.connect(func() -> void:
			if is_instance_valid(b):
				b.queue_free())
	_clear()
	step = 2
	_wait = 3.4
	var id := _gift(p)
	if id != &"":
		arena.shout = {"by": p, "text": ARTS[id][0], "tint": Color(1.0, 0.86, 0.52), "t": 0.0}
		arena.hint.emit("Truyền thừa: %s" % ARTS[id][1])
	arena.sound("chuong", p.aim(), 1.2)
	_bloom(p.global_position)
	for i in 30:                           # tàn hồn hóa thành linh quang nhập vào người
		var from := _stand(_soul).position + Vector3(0, 1.0, 0) + s._ball(0.8)
		s.bit(4, from, (p.aim() - from) * randf_range(0.8, 1.2), 1.0, 0.32, 0.03, Color(1.0, 0.90, 0.66, 1.0), 0.0)


func _gift(p: Player) -> StringName:
	var pool := ARTS.keys().filter(func(k: StringName) -> bool: return k != &"thuy_van" and not p.arts.has(k))
	var id: StringName = pool[_rng.randi() % pool.size()] if not pool.is_empty() else &""
	if id != &"":
		p.arts.append(id)
		if id == &"kiem_kinh":
			p.power += 0.15
	if on:
		p.stones += 15
		if p.realm >= 0 and p.realm < 3:
			arena.tu.gain(p, TuLuyen.NEED[p.realm] * 0.5)
	p.hp = minf(p.hp + p.top * 0.35, p.top)
	return id


func _collapse() -> void:
	step = 3
	_wait = 0.0
	_stand(_soul).visible = false
	wall = -34.0
	_void.visible = true
	arena.shout = {"by": guest, "text": "Chạy!", "tint": Color(0.86, 0.66, 1.0), "t": 0.0}
	arena.hint.emit("Tiểu Thế Giới đang sụp, chạy về rèm thác bảy màu phía nam")
	arena.sound("boom", guest.aim(), 0.7)
	guest.rig.shake(0.8)


func _chase(dt: float, q: Vector2) -> void:
	wall += dt * PACE
	_void.position = Vector3(HuyenThien.C.x, 24.0, HuyenThien.C.y + wall)
	_wait -= dt
	if _wait <= 0.0:
		_wait = 1.1
		guest.rig.shake(clampf(0.7 - (q.y - wall) * 0.012, 0.12, 0.6))
		arena.sound("boom", guest.aim(), randf_range(0.5, 0.8))
		for i in 8:                        # đất đá bị hút ngược vào hư không
			var a := _rng.randf_range(-16.0, 16.0)
			var o := arena.thien.at(Vector2(a, minf(wall + 3.0, 34.0)), 0.3)
			s.bit(4, o, Vector3(0, randf_range(3, 8), -6.0), 1.2, 0.4, 0.05, Color(0.78, 0.60, 1.0, 1.0), 0.0)
	if q.y > HuyenThien.OUT.y - 2.2:
		_out(true)
	elif q.y < wall + 0.8:
		guest.hp = maxf(guest.hp - guest.top * 0.35, guest.top * 0.05)
		guest.hero.flash()
		arena.hint.emit("Bị hư không nuốt rồi hất văng ra ngoài")
		_out(false)


func _out(calm: bool) -> void:
	if _then.is_valid():
		return
	step = 4                               # chờ màn trắng phủ kín
	_fade = 1.0
	_white.visible = true
	_then = func() -> void:
		if guest != null:
			_leave(calm)


# ---------- dấu chỉ đường ----------

func marks() -> Array:
	if guest != null:
		match step:
			0: return [[arena.thien.at(HuyenThien.YARD, 3.2), "Tàn hồn tiền bối", TINT]]
			3: return [[arena.thien.at(HuyenThien.OUT, 3.0), "Lối ra", Color(0.62, 1.0, 0.86)]]
			1:
				if kind == 1:
					var o := []
					for i in 5:
						if _order[i] >= stage:
							o.append([_pads[i].position + Vector3(0, 1.3, 0), HE[_order[i]][0], HE[_order[i]][1], true])
					return o
		return []
	if at != Vector3.INF and arena.wire == null:
		return [[at + Vector3(0, 7.0, 0), "Tiểu Thế Giới  %d" % ceili(life) if on else "Tiểu Thế Giới", TINT]]
	return []


func names(p: Player) -> Array[String]:
	var o: Array[String] = []
	for k in p.arts:
		o.append(ARTS[k][0])
	return o
