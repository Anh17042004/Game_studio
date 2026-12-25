class_name DauChieu
extends RefCounted
## Đấu chiêu: hai người tung chiêu lớn vào nhau gần như cùng lúc thì hai chiêu ghì nhau giữa trời.
## Ai dồn linh lực (bấm đánh) nhanh hơn thì chiêu thắng, phần sức dư lao thẳng tới người thua; ngang nhau thì cả hai nổ tung.
## Chơi qua mạng thì chủ phòng phân xử, hai máy diễn cùng một kịch bản, mỗi máy tự quay phim theo phía người chơi của mình.

## Tuyệt kỹ và hợp kỹ nào cũng đấu được với nhau; hình và hệ của từng chiêu xem HinhDau.

const WINDOW := 1.8                # chiêu sau phải ra trong chừng này giây
# kịch bản
const FACE := 0.9                  # hết cảnh khởi thế, sang cảnh đối mặt
const RUSH := 1.7                  # hai chiêu lao vào nhau
const HIT := 2.3                   # chạm nhau, đứng hình
const PUSH := 2.6                  # giằng co
const CUT_IN := 3.45
const CUT_OUT := 4.2
const CRUSH := 5.1                 # thôi dồn sức, mọi thứ chậm lại, không khí bị nén
const BREAK := 5.6                 # vỡ
const LAND := 6.35                 # chiêu thắng tới người thua
const DONE := 8.5
const HALF := 30.0                 # mỗi người đứng cách tâm bao xa
const FLOAT := 9.0
const HIGH := 25.0
const R := 12.0
const FAST := 9.0                  # mỗi giây chỉ tính tối đa ngần này lần bấm
const EVEN := 0.16                 # chênh ít hơn mức này là hòa
const SWAY := 14.0                 # hơn ngần này lần bấm là áp đảo hoàn toàn

var s: Spells
var a: Dao
var th: ThanThong
var arena: Arena
var on := false
var t := 0.0
var tempo := 1.0                   # các hiệu ứng khác chạy nhanh hay chậm theo cảnh phim
var film := 0                      # 0 quay đủ cảnh, 1 chỉ quay ngang, 2 không quay
var times := 0                     # trận này đã đấu mấy lần
var who: Array[Player] = []
var ids: Array[StringName] = []
var taps: Array[float] = [0.0, 0.0]
var bal := 0.0                     # cán cân đang thấy, 1 là người thứ nhất ép hẳn
var verdict: Variant = null        # 1 người thứ nhất thắng, 0 hòa, -1 người thứ hai thắng
var margin := 0.0
var _seen := {}                    # người -> chiêu lớn vừa tung
var _reply: Array = []             # bot sắp đáp chiêu: [bot, chờ, ai]
var _long := true
var _from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _to: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _c := Vector3.ZERO             # tâm, trên mặt đất
var _ax := Vector3.RIGHT           # từ người thứ nhất tới người thứ hai
var _mid := Vector3.ZERO           # chỗ hai chiêu gặp nhau
var _me := 0
var _n := {}                       # các hình đang dùng
var _orb: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _big: Array[float] = [1.0, 1.0]
var _shown: Array[bool] = [false, false]
var _pulse: Array[float] = [0.0, 0.0]
var _q := {}                       # việc nào đã làm rồi
var _out := 0.0
var _next := 0.0
var _bolt := 0.0
var _jolt := 0.0
var _side := 0.0                   # bot bấm dở
var _cam_at := Vector3.ZERO
var _cam_to := Vector3.ZERO
var _shot := -1
var white := 0.0                   # màn hình lóe trắng
var had: Array[float] = [0.0, 0.0]     # máu lúc vừa trúng đòn kết, để hiện mất bao nhiêu
var ghost: Array[float] = [0.0, 0.0]   # phần máu vừa mất, tụt chậm theo sau
var _told := []                    # kết quả chủ phòng gửi tới trước khi phim máy này chạy kịp


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	th = sp.than
	arena = sp.arena


# ---------- khi nào thì đấu ----------

## Vừa có người tung chiêu. Đủ một cặp nhắm vào nhau thì bắt đầu; chơi qua mạng thì chỉ chủ phòng quyết.
func saw(id: StringName, by: Player, to: Node3D, act: int) -> void:
	if on or not arena.live or not HinhDau.has(id):
		return
	_seen[by.get_instance_id()] = {"id": id, "by": by, "to": to, "t": s._now, "act": act}
	if to is Bot and by == arena.me:
		_ask(to as Bot, by)
	if arena.wire != null and not arena.wire.host:
		return
	var foe := _rival(by, to)
	if foe == null:
		return
	var x: Player = by if by == arena.me else foe
	var y: Player = foe if by == arena.me else by
	var at := _place(x.global_position, y.global_position, x)
	var long := times == 0
	if arena.wire != null:
		arena.wire.tell("dau", [_seen[x.get_instance_id()]["id"], _seen[y.get_instance_id()]["id"], at[0], at[1], long])
	begin(x, y, _seen[x.get_instance_id()]["id"], _seen[y.get_instance_id()]["id"], at[0], at[1], long)


## Người vừa tung chiêu lớn vào mình (hoặc mình vừa nhắm vào họ) mà chiêu còn kịp chặn.
func _rival(by: Player, to: Node3D) -> Player:
	for k: int in _seen:
		var x: Dictionary = _seen[k]
		if k == by.get_instance_id() or s._now - x["t"] > WINDOW or not is_instance_valid(x["by"]):
			continue
		var p: Player = x["by"]
		if by != arena.me and p != arena.me:
			continue                       # bot với bot thì không dựng phim
		if (to == p or (is_instance_valid(x["to"]) and x["to"] == by)) and _fit(p) and _fit(by):
			return p
	return null


func _fit(p: Player) -> bool:
	var giant: bool = _seen.has(p.get_instance_id()) and _seen[p.get_instance_id()]["id"] == &"phap_thien"      # vừa hóa thân cũng là đang tung chiêu
	return p.alive() and p.kiep.is_empty() and not p.locked(&"skill3") and (p.titan_t <= 0.0 or giant) and p.lag_t <= 0.0 and (p.hero.visible or p._dash_t > 0.0) and not p.beast()      # đang lướt hóa khói thì vẫn đấu được


## Bot bị nhắm mà cầm chiêu lớn thì đáp trả.
func _ask(b: Bot, by: Player) -> void:
	if HinhDau.has(b.slots.get(&"skill3", &"")) and b.cd[&"skill3"] < 10.0 and _fit(b) and randf() < 0.85:
		_reply = [b, randf_range(0.35, 1.0), by]


## Địch vừa tung chiêu lớn vào mình và mình đang có chiêu để đấu: còn bao nhiêu phần thời gian.
func chance() -> float:
	var me := arena.me
	if on or not arena.live or not HinhDau.has(me.slots[&"skill3"]) or me.cd[&"skill3"] > 0.0 or not _fit(me):
		return 0.0
	for k: int in _seen:
		var x: Dictionary = _seen[k]
		if is_instance_valid(x["by"]) and x["by"] != me and is_instance_valid(x["to"]) and x["to"] == me:
			var left: float = 1.0 - (s._now - x["t"]) / WINDOW
			if left > 0.0:
				return left
	return 0.0


## Hai chỗ đứng: đối nhau qua gần tâm sân, phía dưới trống để lúc rơi xuống không kẹt vào đá.
func _place(p: Vector3, q: Vector3, first: Player) -> Array:
	var ax := Vector3(q.x - p.x, 0, q.z - p.z)
	ax = ax.normalized() if ax.length() > 0.5 else Vector3(sin(first.face), 0, cos(first.face))
	var c := Vector3((p.x + q.x) * 0.5, 0, (p.z + q.z) * 0.5).limit_length(8.0)
	return [_clear(c - ax * HALF), _clear(c + ax * HALF)]


func _clear(p: Vector3) -> Vector3:
	var space := arena.get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	ball.radius = 0.7
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = ball
	q.collision_mask = 1
	for i in 28:
		var o := Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * sqrt(i) * 1.3
		var g := s.ground(p + o)
		q.transform.origin = g + Vector3(0, 1.4, 0)
		if space.intersect_shape(q, 1).is_empty():
			return g
	return s.ground(p)


# ---------- diễn ----------

func begin(x: Player, y: Player, idx: StringName, idy: StringName, px: Vector3, py: Vector3, long: bool) -> void:
	stop()
	for p: Player in [x, y]:
		var k := p.get_instance_id()
		if _seen.has(k):
			s.dissolve(_seen[k]["act"])
		s.hop.last.erase(k)
	_seen.clear()
	_reply.clear()
	arena.shout = {}
	s.lock = {}
	on = true
	times += 1
	_long = long
	t = 0.0 if long else FACE
	who = [x, y]
	ids = [idx, idy]
	_me = 0 if x == arena.me else 1
	taps = [0.0, 0.0]
	bal = 0.0
	verdict = null
	margin = 0.0
	_q = {}
	_pulse = [0.0, 0.0]
	_out = 0.0
	_next = 0.0
	_bolt = 0.0
	_jolt = 0.0
	_side = 0.0
	_shot = -1
	white = 0.0
	_told = []
	for i in 2:
		had[i] = who[i].hp
		ghost[i] = who[i].hp
	_ax = Vector3(py.x - px.x, 0, py.z - px.z).normalized()
	_c = s.ground((px + py) * 0.5)
	var top := maxf(maxf(px.y, py.y), _c.y)
	_to = [Vector3(px.x, top + FLOAT, px.z), Vector3(py.x, top + FLOAT, py.z)]
	_mid = Vector3(_c.x, top + HIGH, _c.z)
	for i in 2:
		var p := who[i]
		_from[i] = p.global_position
		p.titan_t = 0.0
		p.big = 1.0
		p.hero.scale = Vector3.ONE
		p.rig.tall = 0.0
		p.enter_clash()
		p.hero.bare = true
		p.hero.play("full", ["Trieu_Tinh", 1.7])
		_orb[i] = _home(i) + Vector3(0, -16, 0)
	_build()
	arena.me.hold_attack = false
	arena.me.rig._gaze_t = 0.0
	if film == 2:
		arena.me.rig.gaze(DONE - t, 3.0, 0.16, 0.0, 10.0)
	_say("sam", 0.7)
	_say("chuong", 0.55)


func _away(i: int) -> Vector3:
	return -_ax if i == 0 else _ax


func _home(i: int) -> Vector3:
	return _to[i] + _away(i) * 5.0 + Vector3(0, 19.0, 0)


func _tint(i: int) -> Color:
	return HinhDau.hue(ids[i])


static func _v(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


func _build() -> void:
	var nodes: Array = []
	var scr := a._screen(nodes)
	scr.set_shader_parameter("cast", Vector3(0.21, 0.17, 0.22))
	scr.set_shader_parameter("far_tint", Vector3(0.016, 0.009, 0.016))
	var ball: SphereMesh = s.nhat.ball
	var sky := th._mat("troi_dau")
	sky.set_shader_parameter("axis", _ax)
	sky.set_shader_parameter("heart", _c)
	sky.set_shader_parameter("one", _v(_tint(0)))
	sky.set_shader_parameter("two", _v(_tint(1)))
	sky.set_shader_parameter("deep_one", _v(HinhDau.sky(ids[0])))
	sky.set_shader_parameter("deep_two", _v(HinhDau.sky(ids[1])))
	var vault := s._node(ball, sky, _c)
	vault.sorting_offset = -900.0
	vault.extra_cull_margin = 2000.0
	nodes.append(vault)
	_n = {"scr": scr, "sky": sky, "vault": vault, "form": [], "ray": [], "ray2": [], "glow": []}
	for i in 2:
		var form: Array[HinhDau] = []
		var both := HinhDau.parts(ids[i])
		for j in both.size():
			form.append(HinhDau.new(s, both[j], 0.0 if both.size() == 1 else (1.0 if j == 0 else -1.0)))
			nodes.append_array(form[j].nodes)
		_n["form"].append(form)
		var ray := s._node(_cone(), th._mat("cot", {"tint": _tint(i).lerp(Color.WHITE, 0.12), "speed": -1.6}), _orb[i])
		var ray2 := s._node(_cone(), th._mat("cot", {"tint": _tint(i).lerp(Color.WHITE, 0.65), "speed": -2.6}), _orb[i])
		var glow := s._node(a.g["tam"], th._mat("thien_the", {"kind": 2.0, "tint": _tint(i)}), _to[i])
		glow.sorting_offset = 30.0
		nodes.append_array([ray, ray2, glow])
		for k: Array in [["glow", glow], ["ray", ray], ["ray2", ray2]]:
			_n[k[0]].append(k[1])
	var hub := th._mat("giao_phong", {"one": _v(_tint(0)), "two": _v(_tint(1))})
	var flare := s._node(a.g["tam"], hub, _mid)
	flare.sorting_offset = 60.0
	flare.extra_cull_margin = 200.0
	var flat := th._mat("mat_ep", {"tint": _v(_tint(0).lerp(_tint(1), 0.5))})
	var disc := s._node(a.g["tam"], flat, _mid)
	disc.sorting_offset = 5.0
	_n["hub"] = hub
	var leafy := QuadMesh.new()
	leafy.size = Vector2(2, 2)
	_n["leafy"] = leafy
	_n["fire"] = th._mat("cau_no", {"one": _v(_tint(0)), "two": _v(_tint(1)), "axis": _ax})
	_n["flare"] = flare
	_n["flat"] = flat
	_n["disc"] = disc
	var domes: Array = []
	for i in 2:
		var d := s._node(ball, th._mat("vom_song", {"tint": _tint(i).lerp(Color(1, 0.9, 0.8), 0.25)}), _mid)
		d.extra_cull_margin = 200.0
		d.visible = false
		domes.append(d)
	_n["dome"] = domes
	var rocks := s._many(s._meshes["da"], s._stone, _c, 64, 90.0)
	rocks.custom_aabb = AABB(Vector3(-70, -10, -70), Vector3(140, 90, 140))
	var seed_: Array = []
	for i in 64:
		seed_.append([randf() * TAU, sqrt(randf()) * 26.0 + 2.0, randf_range(3.0, 20.0), randf(), Basis.from_euler(s._ball(PI)).scaled(Vector3.ONE * (0.25 + 1.5 * pow(randf(), 3.0))), s._ball(1.0).normalized()])
	_n["rocks"] = rocks
	_n["seed"] = seed_
	nodes.append_array([flare, disc, rocks])
	nodes.append_array(domes)
	_n["all"] = nodes


var _horn: ArrayMesh

## Dòng linh lực: nhỏ ở bàn tay, nở dần tới chiêu.
func _cone() -> ArrayMesh:
	if _horn == null:
		_horn = s._lathe([[0.06, 0.0], [0.16, 0.12], [0.34, 0.35], [0.62, 0.70], [1.0, 1.0]], 24)
	return _horn


## Bấm dồn sức. Trả về true nếu lần bấm được tính.
func tap(p: Player) -> bool:
	var i := who.find(p)
	if not on or i < 0 or t < PUSH or t > CRUSH or taps[i] + 1.0 > 1.0 + FAST * (t - PUSH):
		return false
	taps[i] += 1.0
	_pulse[i] = 1.0
	if p == arena.me and arena.wire != null:
		arena.wire.tell("day", [int(taps[i])])
	return true


func pushing() -> bool:
	return on and t >= PUSH and t < CRUSH


func lean() -> float:
	var k: float = (taps[0] - taps[1]) / SWAY
	k += HinhDau.edge(ids[0], ids[1]) - HinhDau.edge(ids[1], ids[0])
	if who[0].realm >= 0 and who[1].realm >= 0:
		k += 0.06 * (who[0].realm - who[1].realm)      # cảnh giới cao thì nội lực dày hơn
	return clampf(k, -1.0, 1.0)


func _judge(x: float) -> void:
	verdict = 0 if absf(x) < EVEN else int(signf(x))
	margin = clampf((absf(x) - EVEN) / (1.0 - EVEN), 0.0, 1.0)


## Tin của máy kia: bắt đầu đấu, số lần bấm, kết quả.
func hear(kind: String, x: Array) -> void:
	match kind:
		"dau":
			if Mang.fit(x, "ssvvb") and HinhDau.has(StringName(x[0])) and HinhDau.has(StringName(x[1])) and arena.wire != null and not arena.wire.host \
				and arena.wire.duel.rival != null and arena.me.alive() and (x[2] as Vector3).distance_to(x[3]) > 10.0:
				begin(arena.wire.duel.rival, arena.me, StringName(x[0]), StringName(x[1]), x[2], x[3], x[4])
		"day":
			if on and Mang.fit(x, "i"):
				var i := 1 - _me
				var most := maxf(1.0 + FAST * (t - PUSH) + 3.0, 0.0)
				var now := clampf(x[0], taps[i], maxf(most, taps[i]))
				if now > taps[i]:
					taps[i] = now
					_pulse[i] = 1.0
		"ra":
			if on and Mang.fit(x, "if") and not arena.wire.host and is_finite(x[1]):
				_told = [clampi(x[0], -1, 1), clampf(x[1], 0.0, 1.0)]


func update(dt: float) -> void:
	if not _reply.is_empty():
		_reply[1] -= dt
		if not is_instance_valid(_reply[0]) or on:
			_reply.clear()
		elif _reply[1] <= 0.0:
			_answer(_reply[0], _reply[2])
			_reply.clear()
	white = maxf(white - dt * 2.4, 0.0)
	if not on:
		tempo = 1.0
		return
	for p in who:
		if not is_instance_valid(p) or not p.is_inside_tree():
			stop()
			return
	var was := t
	t += dt
	if t >= CRUSH and verdict == null and (arena.wire == null or arena.wire.host):
		_judge(lean())
		if arena.wire != null:
			arena.wire.tell("ra", [verdict, margin])
	if t >= CRUSH and verdict == null and not _told.is_empty():
		verdict = _told[0]
		margin = _told[1]
	if t >= BREAK and verdict == null:
		_q["late"] = _q.get("late", 0.0) + dt
		if _q["late"] > 2.5:
			_judge(lean())                 # chờ mãi không thấy chủ phòng phân xử
		else:
			t = BREAK - 0.001
	tempo = 0.04 if t > HIT and t < PUSH else (0.28 if t > CRUSH and t < BREAK else 1.0)
	_push(dt)
	_people(dt)
	_orbs(dt)
	_world(dt)
	_moments(was)
	_fling(dt)
	_film(dt)
	if t >= DONE:
		_end()


func _answer(b: Bot, by: Player) -> void:
	if not is_instance_valid(by) or not _fit(b):
		return
	var to := by.aim() - b.aim()
	b.foe = by
	b.rig.yaw = atan2(-to.x, -to.z)
	b.cd[&"skill3"] = 0.0
	b._dash_t = 0.0
	b.press(&"skill3")


func _push(dt: float) -> void:
	for i in 2:
		_pulse[i] = maxf(_pulse[i] - dt * 4.5, 0.0)
	if pushing():
		for i in 2:
			if who[i] is Bot:
				_side += dt * lerpf(4.2, 7.4, (who[i] as Bot).skill) * randf_range(0.5, 1.5)
				while _side > 1.0:
					_side -= 1.0
					tap(who[i])
	var goal := lean() if t >= PUSH else 0.0
	if verdict != null and t > CRUSH:
		goal = float(verdict) * (EVEN + margin * (1.0 - EVEN)) if verdict != 0 else 0.0
	bal = lerpf(bal, goal, 1.0 - exp(-4.0 * dt))


func _people(_dt: float) -> void:
	var k := 1.0 - pow(1.0 - clampf((t - (0.0 if _long else FACE)) / 0.8, 0.0, 1.0), 3.0)
	for i in 2:
		var p := who[i]
		if not p.clash:
			continue
		var at := _from[i].lerp(_to[i], k) + Vector3(0, 0.16 * sin(t * 2.6 + i * 2.0) * k, 0)
		if t > LAND:
			var g := s.ground(_to[i])
			at = at.lerp(g, smoothstep(LAND + 0.25, DONE - 0.25, t))
		p.global_position = at
		p.velocity = Vector3.ZERO
		p.face = atan2(-_away(i).x, -_away(i).z)
		p.hero.rotation.y = p.face
		# áo tóc bay ngược ra sau, càng giằng co càng dữ
		var wind := (5.0 + 4.0 * smoothstep(HIT, PUSH, t)) * (1.0 - smoothstep(BREAK + 0.6, LAND + 0.5, t))
		p.hero.sway = Vector3(1.2 * sin(t * 7.0 + i), 1.4 + sin(t * 9.0 + i), -wind + 1.6 * sin(t * 13.0 + i))


## Hai chiêu: dâng lên sau lưng, lao vào nhau, ghì, rồi một bên vỡ hoặc cả hai nổ.
func _orbs(dt: float) -> void:
	var up := smoothstep(0.0, FACE + 0.35, t if _long else t - FACE * 0.55)
	var go := pow(clampf((t - RUSH) / (HIT - RUSH), 0.0, 1.0), 2.2)
	var squeeze := smoothstep(HIT, PUSH + 0.3, t)
	var tense := smoothstep(CRUSH, BREAK, t)
	var after := t - BREAK
	var meet := _mid + _ax * (bal * 15.0 + 0.5 * sin(t * 31.0) * squeeze * (0.4 + tense)) - Vector3(0, 0.0, 0)
	var win := -1 if verdict == null or verdict == 0 else (0 if verdict == 1 else 1)
	for i in 2:
		var mine := bal if i == 0 else -bal
		var size := R * lerpf(0.55, 1.0, up) * (1.0 + 0.26 * mine + 0.05 * _pulse[i] + 0.10 * tense * sin(t * 40.0) * 0.4)
		var full := size
		var gap := size * lerpf(1.0, 0.74, squeeze)
		var at := (_home(i) + Vector3(0, -15.0 * (1.0 - up), 0)).lerp(meet + _away(i) * gap, go)
		var fade := smoothstep(0.0, 0.10, up)
		var burn := 0.0
		if after > 0.0:
			if win == i:
				var k := pow(clampf(after / (LAND - BREAK), 0.0, 1.0), 1.8)
				at = at.lerp(_to[1 - i] + Vector3(0, 1.0, 0), k)
				size *= lerpf(1.0, 0.42, smoothstep(0.35, 1.0, k))      # càng gần càng cô đặc, dồn hết vào một người
				burn = smoothstep(LAND - BREAK - 0.02, LAND - BREAK + 0.30, after)
			else:
				size *= 1.0 + 0.5 * smoothstep(0.0, 0.28, after)
				burn = smoothstep(-0.06, 0.20, after)
		_orb[i] = at
		_big[i] = size
		_shown[i] = fade > 0.002 and burn < 1.0
		for x: HinhDau in _n["form"][i]:
			x.pose({"tip": at - _away(i) * gap * size / maxf(full, 0.001), "f": -_away(i), "size": size, "gap": gap / maxf(full, 0.001), "fade": fade, "burn": burn, "pulse": _pulse[i], "tense": tense,
				"go": go, "hit": t > HIT and after < 0.0, "after": smoothstep(0.0, 0.2, after), "up": up, "cam": 1.0 if i == _me else -1.0, "dt": dt * tempo})
		# dòng linh lực từ bàn tay truyền lên chiêu
		var flow := smoothstep(PUSH - 0.25, PUSH + 0.15, t) * (1.0 - smoothstep(BREAK - 0.05, BREAK + 0.1, t))
		var hand: Vector3 = who[i].hero.hand() if who[i].hero.is_inside_tree() else who[i].aim()
		for k: Array in [["ray", 2.6, 1.3], ["ray2", 1.0, 1.7]]:
			var beam: MeshInstance3D = _n[k[0]][i]
			beam.visible = flow > 0.0
			if beam.visible:
				var end := at - (at - hand).normalized() * size * 0.92
				s.nhat._beam(beam, end, hand, k[1] * (0.8 + 0.5 * _pulse[i] + 0.12 * sin(t * 27.0 + i)))
				beam.set_instance_shader_parameter("fade", flow * k[2] * (0.75 + 0.7 * _pulse[i]))
		# linh quang quanh người, để nhìn từ rất xa vẫn thấy ai đang đẩy
		var glow: MeshInstance3D = _n["glow"][i]
		var body := who[i].global_position + Vector3(0, 1.1, 0)
		var seen := (a._eye_at() - body).length()
		glow.visible = who[i].clash
		glow.transform = Transform3D(a._to_eye(body).scaled(Vector3.ONE * (3.4 + 1.2 * _pulse[i])), body + (body - a._eye_at()).normalized() * 1.2)
		glow.set_instance_shader_parameter("fade", smoothstep(12.0, 34.0, seen) * up * (0.8 + 0.5 * _pulse[i]) * (1.0 - smoothstep(BREAK, LAND, t)))
	_n["meet"] = meet
	# mặt tiếp xúc và lưỡi sáng
	var hold := smoothstep(HIT - 0.02, HIT + 0.04, t) * (1.0 - smoothstep(BREAK, BREAK + 0.18, t))
	var flare: MeshInstance3D = _n["flare"]
	var disc: MeshInstance3D = _n["disc"]
	flare.visible = hold > 0.0
	disc.visible = t > HIT and after < 0.0
	if flare.visible:
		var z := (a._eye_at() - meet).normalized()
		var x := (_ax - z * _ax.dot(z)).normalized()
		var wide := 40.0 * (1.0 + 0.10 * sin(t * 23.0) + 0.5 * tense)
		flare.transform = Transform3D(Basis(x, z.cross(x), z).scaled(Vector3.ONE * wide), meet + z * 2.0)
		var hub: ShaderMaterial = _n["hub"]
		hub.set_shader_parameter("fade", hold)
		hub.set_shader_parameter("power", 0.35 + 0.35 * maxf(_pulse[0], _pulse[1]) + 0.9 * tense + 0.9 * exp(-maxf(t - PUSH, 0.0) * 5.0) * float(t > HIT))
		hub.set_shader_parameter("disc", maxf(_big[0], _big[1]) * 0.67 / wide)
	if disc.visible:
		var rim := maxf(_big[0], _big[1]) * 0.672
		disc.transform = Transform3D(s._face(_ax).scaled(Vector3.ONE * rim), meet)
		(_n["flat"] as ShaderMaterial).set_shader_parameter("power", 0.6 * tense + 0.4 * maxf(_pulse[0], _pulse[1]))


## Trời đất: nền trời, ánh sáng, cây rạp, đá bay, bụi, sét.
func _world(dt: float) -> void:
	var show := smoothstep(0.0, 0.35, t if _long else t - FACE)
	var gone := smoothstep(DONE - 0.75, DONE - 0.05, t)
	var k := show * (1.0 - gone)
	var tense := smoothstep(CRUSH, BREAK, t)
	var push := smoothstep(HIT, PUSH, t) * (1.0 - smoothstep(BREAK + 0.3, LAND + 0.5, t))
	var after := t - BREAK
	var eye := a._eye_at()
	var vault: MeshInstance3D = _n["vault"]
	vault.transform = Transform3D(Basis.from_scale(Vector3.ONE * 520.0), eye)
	var sky: ShaderMaterial = _n["sky"]
	var tilt := bal
	if verdict != null and after > 0.0:
		tilt = lerpf(bal, float(verdict) * 2.2, smoothstep(0.0, 0.6, after))
	sky.set_shader_parameter("fade", k)
	sky.set_shader_parameter("bal", tilt)
	sky.set_shader_parameter("seam", smoothstep(FACE, HIT, t) * (0.45 + 0.55 * push + 0.8 * tense) * (1.0 - smoothstep(0.1, 0.8, after)))
	sky.set_shader_parameter("power", 0.35 * push + 0.8 * tense + _jolt * 0.5 + 1.2 * exp(-maxf(after, 0.0) * 3.0) * float(after > 0.0))
	_jolt = maxf(_jolt - dt * 4.0, 0.0)
	var scr: ShaderMaterial = _n["scr"]
	scr.set_shader_parameter("storm", 0.86 * k)
	scr.set_shader_parameter("cast", Vector3(0.62, 0.69, 0.86))
	scr.set_shader_parameter("far_tint", Vector3(0.105, 0.135, 0.20))
	scr.set_shader_parameter("flash", _jolt * 0.8)
	scr.set_shader_parameter("flash_tint", Vector3(0.62, 0.40, 0.46))
	for i in 2:
		var g := _orb[i]
		var lit := float(_shown[i]) * k * (0.85 + 0.5 * _pulse[i] + 0.7 * tense)
		var n := "fire" if i == 0 else "fire2"
		if after > 0.0:                    # sau khi nổ, ánh lửa ở lại chỗ nổ
			g = _mid if verdict == 0 else _to[1 if verdict == 1 else 0]
		scr.set_shader_parameter(n, Vector4(g.x, minf(g.y, _c.y + 14.0), g.z, 26.0))
		scr.set_shader_parameter(n + "_c", _v(_tint(i)))
		scr.set_shader_parameter(n + "_k", lit * (1.0 - 0.45 * float(after > 0.0)) + 1.15 * exp(-maxf(after if verdict == 0 else t - LAND, 0.0) * 1.5) * float(after > 0.0))
	# một nguồn sáng hắt từ chiêu của người chơi, lúc giằng co thì từ chỗ hai chiêu ghì nhau
	var from := _orb[_me].lerp(_n["meet"], smoothstep(RUSH, HIT, t))
	arena.dawn((from - who[_me].global_position).normalized(), k * (1.1 + 0.9 * tense + 0.6 * _jolt), _tint(_me).lerp(Color(1.0, 0.86, 0.74), 0.45 + 0.35 * push))
	arena.gloom(0.6 if t < DONE - 0.8 else 0.0)
	arena.blast(_c, (0.12 * show + 0.75 * push + 0.8 * tense + 1.6 * exp(-maxf(after, 0.0) * 3.0) * float(after > 0.0)) * (1.0 - gone), t)
	# đá rời mặt đất, xoay quanh trục va chạm; lúc nổ thì văng hết ra ngoài
	var rocks: MultiMeshInstance3D = _n["rocks"]
	var rise := smoothstep(PUSH - 0.2, CRUSH, t)
	rocks.visible = t > PUSH - 0.2
	if rocks.visible:
		for i in 64:
			var e: Array = _n["seed"][i]
			var lift := smoothstep(e[3] * 0.55, e[3] * 0.55 + 0.45, rise)
			var ang: float = e[0] + t * (0.25 + 0.5 * e[3]) * lift
			var far: float = e[1] * (1.0 - 0.18 * tense) + maxf(after, 0.0) * (22.0 + 26.0 * e[3])
			var o := Vector3(sin(ang) * far, 0, cos(ang) * far)
			o.y = arena.height(_c.x + o.x, _c.z + o.z) - _c.y - 1.2 + (e[2] + 1.6) * lift + 0.4 * sin(t * 2.0 + e[0]) * lift
			if after > 0.0:
				o.y = maxf(o.y + after * 9.0 - 11.0 * after * after, arena.height(_c.x + o.x, _c.z + o.z) - _c.y - 1.5 * smoothstep(1.0, 2.0, after))
			rocks.multimesh.set_instance_transform(i, Transform3D(Basis(e[5], t * 2.0 * lift) * e[4], o))
	# tàn lửa cuốn vào chỗ va chạm, bụi quét ra ngoài
	var few := 1.0 if s.cap > 200 else 0.45
	_out += dt * tempo * few * (30.0 * show * (1.0 - gone) + 130.0 * push + 140.0 * tense)
	var meet: Vector3 = _n["meet"]
	while _out > 1.0:
		_out -= 1.0
		var x := randf() * TAU
		var d := Vector3(sin(x), 0, cos(x))
		var i := randi() % 2
		match randi() % 5:
			0, 1:
				if t < HIT:
					var h := _home(i) if t < RUSH else _orb[i]
					s.bit(4, h + s._ball(1.0).normalized() * _big[i] * 1.05, s._ball(3.0) + _away(i) * 7.0 * float(t > RUSH), 0.9, 0.7, 0.1, Color(_tint(i).lerp(Color.WHITE, 0.3), 1.0), 0.6)
				else:
					var v := (Vector3.UP * cos(x) + _ax.cross(Vector3.UP) * sin(x)) * randf_range(16.0, 40.0) + _away(i) * randf_range(0.0, 9.0)
					s.bit(4, meet + v * 0.18, v, randf_range(0.5, 1.0), 0.9, 0.08, Color(_tint(i).lerp(Color.WHITE, 0.45), 1.0), 1.4, 5.0)
			2:
				var g := s.ground(_c + d * randf_range(3.0, 30.0))
				s.bit(4, g, Vector3(0, randf_range(5.0, 14.0), 0) + d * 2.0, 1.6, 0.34, 0.04, Color(_tint(0 if (g - _c).dot(_ax) < 0.0 else 1).lerp(Color.WHITE, 0.2), 1.0), 0.5)
			_:
				if push > 0.2:
					var g := s.ground(_c + d * randf_range(4.0, 14.0)) + Vector3(0, 0.6, 0)
					s.bit(1, g, d * randf_range(14.0, 30.0) + Vector3(0, 1.5, 0), randf_range(1.0, 1.9), 2.0, randf_range(5.0, 9.0), Color(0.23, 0.18, 0.19, 0.62), 1.3)
	# sét chạy từ chỗ va chạm ra trời và xuống đất
	_bolt -= dt * tempo * few
	if push > 0.5 and after < 0.0 and _bolt <= 0.0:
		_bolt = randf_range(0.10, 0.26) * (1.0 - 0.6 * tense)
		var x := randf() * TAU
		var o := meet + (Vector3.UP * cos(x) + _ax.cross(Vector3.UP) * sin(x)) * maxf(_big[0], _big[1]) * 0.7
		var end := s.ground(_c + Vector3(sin(x * 3.0), 0, cos(x * 3.0)) * randf_range(8.0, 30.0)) if randf() < 0.45 else o + (o - meet).normalized() * randf_range(14.0, 26.0) + s._ball(8.0)
		a.bolt(o, end, 0.22, a.m["loi_vang" if randf() < 0.5 else "to_mau"], 0.24, 3)
		_jolt = maxf(_jolt, 0.55)
		if randf() < 0.35:
			_say("loi", randf_range(0.8, 1.2))
	# từng đợt sóng xung kích
	_next -= dt * tempo
	if push > 0.5 and after < 0.0 and _next <= 0.0:
		_next = 0.52
		_ring(meet, _ax, 46.0, 0.55)
		_sweep(_c, 37.0, 0.8)
		arena.me.rig.shake(0.30 + 0.30 * tense)
	# vòm nổ
	for i in 2:
		var dome: MeshInstance3D = _n["dome"][i]
		var x := after - 0.10 * i if verdict == 0 else t - LAND - 0.10 * i
		dome.visible = x > 0.0 and x < 1.1 and verdict != null
		if dome.visible:
			var at := _mid.lerp(_c, 0.35) if verdict == 0 else _to[1 if verdict == 1 else 0]
			var size := (70.0 if verdict == 0 else 34.0) * (1.0 - pow(1.0 - x / 1.1, 3.0)) * (1.0 - 0.22 * i)
			dome.transform = Transform3D(Basis.from_scale(Vector3.ONE * maxf(size, 0.1)), at)
			dome.set_instance_shader_parameter("fade", 1.0 * pow(1.0 - x / 1.1, 2.4))


func _ring(at: Vector3, way: Vector3, size: float, life: float) -> void:
	arena._ring(at, way, size, life, _tint(_me).b > 0.6)


## Vòng sóng khí chạy trên mặt đất, uốn theo gò đồi.
func _sweep(at: Vector3, r: float, life: float) -> void:
	s._patch(s.ground(at), r, arena._ring_mat, life, 0.9)


## Cụm khói lửa tròn lớn r mét, sống life giây, dày bao nhiêu phần so với ngang, trôi lên bao nhiêu mét.
func _burst(at: Vector3, r: float, life: float, tall := 1.0, rise := 0.0, late := 0.0) -> void:
	var n := int(clampf(r * 0.9, 7.0, 20.0) * (1.0 if s.cap > 200 else 0.6))
	var all := []                          # mỗi cuộn: chỗ, cỡ, trễ, vành cuộn, số vòng cuộn
	for i in n:
		var y := 1.0 - 2.0 * (i + 0.5) / n
		var d := Vector3(cos(i * 2.4) * sqrt(1.0 - y * y), y, sin(i * 2.4) * sqrt(1.0 - y * y))
		all.append([(d * randf_range(0.40, 0.74) + s._ball(0.12)) * r * Vector3(1, tall, 1), r * randf_range(0.36, 0.66), randf() * 0.08, r * 0.35, randf_range(0.10, 0.20)])
	all.append([Vector3.ZERO, r * 0.72, 0.0, 0.0, 0.0])
	_puffs(at, all, life, rise, late)


## Đám mây nấm: chân loe trên mặt đất, thân cột khói, mũ là vành khói cuộn từ trong ra ngoài. at là mặt đất, tall là độ cao mũ.
func _mushroom(at: Vector3, tall: float, r: float, life: float) -> void:
	var few := 1.0 if s.cap > 200 else 0.6
	var cap := []
	var n := int(30 * few)
	for i in n:                            # vành ngoài
		var x := i * 2.4
		var m := randf() * TAU
		cap.append([Vector3(sin(x) * (r * 0.50 + cos(m) * r * 0.20), sin(m) * r * 0.20, cos(x) * (r * 0.50 + cos(m) * r * 0.20)), r * randf_range(0.34, 0.50), randf() * 0.04, r * 0.50, randf_range(0.42, 0.62)])
	for i in int(9 * few):                 # chỏm giữa
		var x := i * 2.4
		cap.append([Vector3(sin(x) * r * 0.34, r * randf_range(0.16, 0.42), cos(x) * r * 0.34), r * randf_range(0.36, 0.50), randf() * 0.05, r * 0.5, 0.16])
	var stem := []
	for i in int(15 * few):
		var u := (i + 0.5) / int(15 * few)
		var x := i * 2.4
		var w := r * lerpf(0.36, 0.22, sin(u * PI))
		stem.append([Vector3(sin(x) * w * 0.6, tall * (u * 0.92 - 0.5), cos(x) * w * 0.6), w * randf_range(0.95, 1.35), 0.02 + randf() * 0.06, 0.0, 0.0])
	var foot := []
	for i in int(18 * few):
		var x := i * 2.4
		var w := r * randf_range(0.30, 0.74)
		foot.append([Vector3(sin(x) * w, randf_range(0.5, 2.5), cos(x) * w), r * randf_range(0.22, 0.34), randf() * 0.06, 0.0, 0.0])
	_puffs(at + Vector3(0, 1.0, 0), foot, life * 0.8, 1.0, 0.0)
	_puffs(at + Vector3(0, tall * 0.5, 0), stem, life, 3.0, 0.0)
	_puffs(at + Vector3(0, tall, 0), cap, life, tall * 0.32, 0.0)


func _puffs(at: Vector3, all: Array, life: float, rise: float, late: float) -> void:
	var eye := (a._eye_at() - at).normalized()
	all.sort_custom(func(p: Array, q: Array) -> bool: return (p[0] as Vector3).dot(eye) < (q[0] as Vector3).dot(eye))      # cuộn xa vẽ trước
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = _n["leafy"]
	mm.instance_count = all.size()
	for i in all.size():
		var e: Array = all[i]
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * e[1]), e[0]))
		mm.set_instance_custom_data(i, Color(randf(), e[2], randf_range(-1.0, 1.0), randf() * TAU))
		mm.set_instance_color(i, Color(e[3] / 64.0, e[4], randf_range(0.20, 0.45)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = _n["fire"]
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 60.0
	node.visible = false
	s.add_child(node)
	node.global_position = at
	node.set_instance_shader_parameter("floor_y", s.ground(at).y - 0.5)
	node.reset_physics_interpolation()
	s._add(null, [node], life + late, func(e: Dictionary, _dt: float) -> void:
		var k: float = clampf((e["t"] - late) / life, 0.0, 1.0)
		node.visible = e["t"] > late
		node.global_position = at + Vector3(0, rise * (1.0 - pow(1.0 - k, 2.0)), 0)
		node.set_instance_shader_parameter("age", k))


## Tường bụi chạy ra bốn phía sau vụ nổ.
func _wall_of_dust(at: Vector3, speed: float, n: int) -> void:
	for i in n:
		var x := TAU * i / n + randf() * 0.15
		var d := Vector3(sin(x), 0, cos(x))
		s.bit(1, s.ground(at + d * 7.0) + Vector3(0, 1.8, 0), d * speed * randf_range(0.8, 1.15) + Vector3(0, randf_range(1.0, 3.5), 0), randf_range(1.5, 2.4), 4.0, randf_range(10.0, 16.0), Color(0.30, 0.21, 0.18, 0.75), 1.1)


## Tiếng của cả trận nghe gần tai, vì máy quay đang ở rất xa.
func _say(n: String, pitch := 1.0) -> void:
	var cam := arena.rig.cam
	arena.sound(n, cam.global_position - cam.global_basis.z * 7.0 if cam.is_inside_tree() else _c, pitch)


func _once(k: String, at: float, was: float) -> bool:
	if t < at or _q.has(k) or was > at + 0.5:
		return false
	_q[k] = true
	return true


func _moments(was: float) -> void:
	if _once("goi", 0.35 if _long else FACE + 0.1, was):
		_say("gam", 0.5)
		_say("lua", 0.45)
		_say("ma", 0.8)
		for i in 2:
			_ring(who[i].global_position + Vector3(0, 0.3, 0), Vector3.UP, 26.0, 0.7)
	if _once("lao", RUSH, was):
		_say("gio", 0.45)
		for x in ids:
			_say(HinhDau.voice(x), 0.6)
		for p in who:
			p.hero.play("stop_full", [])
			p.hero.play("full", ["Spell_Simple_Idle", 0.42])
	if _once("cham", HIT, was):
		for v in arena._voices:            # lặng hẳn một nhịp rồi mới nổ
			v.stop()
		white = 0.9
		_ring((_n["meet"] as Vector3), _ax, 90.0, 0.5)
	if _once("no", PUSH, was):
		_say("giang", 0.5)
		_say("no", 0.45)
		_say("sam", 0.6)
		arena.me.rig.shake(1.5)
		_jolt = 1.0
		_ring((_n["meet"] as Vector3), _ax, 130.0, 0.9)
		_sweep(_c, 60.0, 1.2)
		s._patch(_c, 17.0, th.m["nut_vang"], BREAK - PUSH + 1.6, 0.08)
		s._dust(_c, 9.0, 26)
		s._debris(_c, 8.0, 18)
	for i in 5:
		if _once("ghi%d" % i, PUSH + 0.45 * (i + 1), was):
			_say(["gio", "gam", "giang", "gio", "gam"][i], [0.4, 0.42, 0.7, 0.5, 0.36][i])
	if _once("nen", CRUSH, was):
		_say("hop_xuong", 0.6)
	if t >= BREAK and not _q.has("vo"):
		_q["vo"] = true
		_shatter()
	if t >= (LAND if verdict != 0 else BREAK + 0.38) and verdict != null and not _q.has("trung"):
		_q["trung"] = true
		_blow()


func _shatter() -> void:
	for v in arena._voices:
		v.stop()
	_say("no", 0.4)
	_say("giang", 0.42)
	_jolt = 1.0
	var meet: Vector3 = _n["meet"]
	if verdict == 0:
		white = 1.0
		arena.me.rig.shake(2.6)
		_sweep(_c, 72.0, 1.5)
		s._debris(_c, 10.0, 34)
		_wall_of_dust(_c, 46.0, 64 if s.cap > 200 else 30)
		_mushroom(_c, 23.0, 25.0, 3.4)
		var hole := th._mat("ho_sau", {"one": _v(_tint(0)), "two": _v(_tint(1)), "axis": Vector2(_ax.x, _ax.z)})
		s._patch(_c, 21.0, hole, 16.0, 0.10)
		var up := s._node(a.g["cot"], a.m["cot_trang"], _c)
		s._add(null, [up], 0.7, func(e: Dictionary, _dt: float) -> void:
			var k: float = e["t"] / 0.7
			s.nhat._beam(up, _c + Vector3(0, 120, 0), _c, 13.0 * (0.4 + k))
			up.set_instance_shader_parameter("fade", 2.2 * pow(1.0 - k, 1.6)))
	else:
		white = 0.45
		arena.me.rig.shake(1.6)
		var lost := 1 if verdict == 1 else 0
		_burst(_orb[lost] + _away(lost) * 2.0, _big[lost] * 1.05, 1.5, 1.0, 3.0)
		_ring(meet, _ax, 110.0, 0.8)
	# mảnh của chiêu vỡ bắn tung
	for i in 2:
		if verdict == 0 or i != (0 if verdict == 1 else 1):
			for j in int(70 if s.cap > 200 else 26):
				var d := s._ball(1.0).normalized()
				s.bit(4 if j % 3 else 0, _orb[i] + d * _big[i] * randf_range(0.4, 1.0), d * randf_range(10.0, 44.0), randf_range(0.7, 1.5), randf_range(0.35, 1.0), 0.05, Color(_tint(i).lerp(Color.WHITE, 0.35), 1.0), 1.2, 6.0)


## Đòn kết: chiêu thắng giáng vào người thua bằng đúng phần sức dư, hoặc cả hai cùng bị hất.
func _blow() -> void:
	for i in 2:
		had[i] = who[i].hp
		ghost[i] = who[i].hp
	for i in 2:
		if verdict != 0 and i == (0 if verdict == 1 else 1):
			continue
		var p := who[i]
		var foe := who[1 - i]
		var id := ids[1 - i]
		var dmg := 60.0 if verdict == 0 else lerpf(80.0, 150.0, margin)
		p.leave_clash()
		p.ward = 0
		p._dash_t = 0.0
		s._strike(p, foe, id, dmg / Spells.TUNE.get(id, 1.0), (_away(i) + Vector3(0, 0.2, 0)).normalized(), true)
		if p.alive():
			p._firm = 0.0
			p.toss(DONE - t + 0.15)
			p.velocity = _away(i) * (10.0 if verdict == 0 else 17.0) + Vector3(0, 4.0 if verdict == 0 else 6.0, 0)
		if verdict != 0:
			white = maxf(white, 0.55 if p == arena.me else 0.25)
			arena.me.rig.shake(2.4)
			_say("no", 0.45)
			_say("boom", 0.6)
			var g := s.ground(_to[i])
			for o: Vector3 in [Vector3.ZERO, Vector3(4, 2, 1.5), Vector3(-3, 1, 3)]:
				s._boom(_to[i] + o, foe, Vector3.UP, 0.0)
			_sweep(g, 40.0, 1.1)
			_mushroom(g, 11.0, 12.5, 2.6)
			_burst(_to[i] - Vector3(0, 1, 0), 8.0, 1.4, 0.95, 3.0)
			_wall_of_dust(g, 26.0, 36 if s.cap > 200 else 18)
			s._patch(g, 9.0, s._mats["nut"], 6.0)
			s._patch(g, 9.0, s._mats["sem"], 7.0, 0.07)
			s._dust(g, 7.0, 26)
			s._debris(g, 6.0, 20)


## Máu một bên đã mất vì đòn kết, chưa trúng thì 0. Đấu qua mạng thì chờ máy kia báo máu về.
func lost(i: int) -> float:
	return maxf(had[i] - who[i].hp, 0.0) if _q.has("trung") and is_instance_valid(who[i]) else 0.0


## Người vừa trúng đòn bay ra khỏi quầng lửa, kéo theo khói và tàn lửa, chạm đất thì tung bụi.
func _fling(dt: float) -> void:
	if not _q.has("trung"):
		return
	for i in 2:
		ghost[i] = move_toward(ghost[i], who[i].hp, dt * 110.0 * float(t > LAND + 0.45))
		if verdict != 0 and i == (0 if verdict == 1 else 1):
			continue
		var p := who[i]
		var low := p.global_position.y - s.ground(p.global_position).y
		if low > 0.6:
			for j in 2:
				s.bit(1, p.aim() + s._ball(0.5), _away(i) * -3.0 + s._ball(0.8) + Vector3(0, 0.8, 0), randf_range(0.7, 1.1), 0.5, 2.6, Color(0.13, 0.10, 0.10, 0.55), 1.0)
				s.bit(4, p.aim() + s._ball(0.6), s._ball(3.0), randf_range(0.4, 0.9), randf_range(0.2, 0.7), 0.05, Color(1.0, 0.58, 0.20), 1.0, 3.0)
		elif not _q.has("rơi%d" % i):
			_q["rơi%d" % i] = true
			s._dust(p.global_position - _away(i) * 1.6, 2.2, 6)
			s._debris(p.global_position, 2.0, 8)
			arena.me.rig.shake(0.7)
			_say("boom", 0.9)


# ---------- máy quay ----------

## Mỗi cảnh một góc: [chỗ đặt máy, nhìn vào đâu, góc rộng]. Người chơi máy này luôn ở bên trái khung hình.
func _film(dt: float) -> void:
	var rig := arena.me.rig
	if film == 2:
		return
	var f := -_away(_me)                   # từ mình sang địch
	var n := f.cross(Vector3.UP)
	var up := Vector3.UP
	var me := who[_me]
	var foe := who[1 - _me]
	var flat := Vector3(_c.x, _mid.y, _c.z)
	var shot := 0
	var at := Vector3.ZERO
	var to := Vector3.ZERO
	var fov := 55.0
	var soft := 0.0                        # 0 là cắt cảnh, lớn hơn là lướt sang
	var only := film == 1
	if t < FACE and not only:
		var u := t / FACE
		var h := me.global_position
		at = h + f * (7.5 + 2.5 * u) + n * 3.6 + up * (0.6 + 0.4 * u)
		to = h + up * (4.6 + 2.4 * u) - f * 2.0
		fov = 72.0
	elif t < RUSH and not only:
		shot = 1
		var u := (t - FACE) / (RUSH - FACE)
		at = flat + n * (84.0 - 6.0 * u) - up * (9.0 - 1.5 * u)
		to = flat - up * 1.5
		fov = 53.0
	elif t < HIT and not only:
		shot = 2
		var u := (t - RUSH) / (HIT - RUSH)
		at = _orb[_me] - f * lerpf(34.0, 28.0, u) + up * 13.0 + n * lerpf(40.0, 46.0, u)
		to = _orb[_me].lerp(_orb[1 - _me], lerpf(0.42, 0.5, u))
		fov = lerpf(58.0, 70.0, u)
	elif t > CUT_IN and t < CUT_OUT and not only:
		# chen một cảnh sau lưng mình: người nhỏ, hai thiên thể ép xuống đầu
		shot = 7
		var u := (t - CUT_IN) / (CUT_OUT - CUT_IN)
		var h := me.global_position
		at = h - f * (13.0 - 1.5 * u) + n * 5.5 + up * 0.6
		to = h + up * (6.5 + 0.5 * u) + f * 9.0
		fov = 74.0
	elif t < BREAK or only or verdict == null:
		shot = 3 if not only else 6
		var u := clampf((t - HIT) / (CRUSH - HIT), 0.0, 1.0)
		var tense := smoothstep(CRUSH, BREAK, t)
		var ang := deg_to_rad(lerpf(2.0, 24.0, smoothstep(0.0, 1.0, u)))
		var far := lerpf(63.0, 70.0, u) if not only else 74.0
		far = lerpf(far, far * 0.80, tense)
		at = flat + (n * cos(ang) - f * sin(ang)) * far - up * lerpf(9.0, 5.0, u)
		to = flat - up * (5.5 - 2.5 * tense)
		fov = lerpf(56.0, 68.0, tense)
		if t > BREAK and verdict != null:  # bản ngắn: vẫn một máy quay, chỉ lướt theo chỗ nổ
			var w := smoothstep(BREAK, LAND + 0.2, t)
			var spot: Vector3 = _c + up * 17.0 if verdict == 0 else _to[1 if verdict == 1 else 0] + up * 4.0
			to = to.lerp(spot, w)
			fov = lerpf(68.0, 60.0, w)
	elif verdict == 0:
		shot = 4
		# đứng xa thấy trọn đám nấm, rồi bốc dần lên cao nhìn sóng nổ quét khắp sân
		var u := smoothstep(BREAK + 0.3, DONE - 0.3, t)
		at = flat + n * lerpf(80.0, 92.0, u) - up * lerpf(8.0, -14.0, u) - f * 6.0
		to = _c + up * lerpf(19.0, 17.0, u)
		fov = 66.0
		soft = 9.0
	elif (verdict == 1) == (_me == 0):
		shot = 5
		var spot := _to[1 - _me]
		if t < LAND:
			# đứng chếch bên hông: thấy trọn thân chiêu lao đi, không bị bờm hay cánh che mất địch
			at = _orb[_me].lerp(_mid, 0.35) - f * 18.0 + up * 14.0 + n * 50.0
			to = _orb[_me].lerp(spot, 0.42)
		else:
			# cắt sang nhìn ngang: địch văng ra khỏi quầng lửa về bên phải, máy quay đuổi theo tới lúc chạm đất
			shot = 8
			var u := smoothstep(LAND + 0.10, LAND + 0.85, t)
			var h := foe.global_position + up
			at = spot.lerp(h, u) + n * lerpf(42.0, 9.0, u) + f * lerpf(-6.0, 3.0, u) + up * lerpf(1.0, 1.4, u)
			to = spot.lerp(h, lerpf(0.55, 1.0, u)) - f * 0.8 * u
			soft = 0.0 if _shot != 8 else 14.0
		fov = 66.0
	else:
		shot = 5
		var h := _to[_me]
		var u := smoothstep(LAND - 0.1, LAND + 0.7, t)
		at = h - f * lerpf(16.0, 17.0, u) + up * lerpf(1.0, 3.5, u) + n * lerpf(14.0, 19.0, u)
		to = (h + up * 1.5).lerp(_orb[1 - _me], 0.40 * (1.0 - smoothstep(BREAK + 0.35, LAND, t))) if t < LAND else (h + up).lerp(me.global_position + up, minf((t - LAND) * 2.0, 1.0))
		fov = 70.0
		soft = 7.0
		if t > LAND:                       # đuổi theo mình tới chỗ rơi
			at = at.lerp(me.global_position - f * 7.0 + n * 8.0 + up * 2.6, smoothstep(LAND + 0.55, LAND + 1.2, t))
	at.y = maxf(at.y, arena.height(at.x, at.z) + 2.0)
	if shot != _shot and (soft <= 0.0 or _shot < 0):
		_cam_at = at
		_cam_to = to
		rig.film_fov = fov
	elif soft > 0.0:
		var k := 1.0 - exp(-soft * dt)
		_cam_at = _cam_at.lerp(at, k)
		_cam_to = _cam_to.lerp(to, k)
		rig.film_fov = lerpf(rig.film_fov, fov, k)
	else:
		_cam_at = at
		_cam_to = to
		rig.film_fov = fov
	_shot = shot
	rig.film = Transform3D(Basis.looking_at(_cam_to - _cam_at), _cam_at)
	rig.film_k = 1.0 if not only else move_toward(rig.film_k, 1.0, dt * 2.5)
	if t > DONE - 0.45:                    # lướt về sau lưng, hướng sẵn về phía đối thủ
		var d := foe.global_position - me.global_position
		rig.yaw = atan2(-d.x, -d.z)
		rig.pitch = -0.12
		rig.film_k = 1.0 - smoothstep(DONE - 0.45, DONE, t)


func _end() -> void:
	var both := who.duplicate()
	stop()
	for p: Player in both:
		p._firm = 0.6
		if p != arena.me:
			p.seen_t = maxf(p.seen_t, 5.0)     # hiện tên và máu đối thủ dù đứng xa


## Dọn sạch, trả người và trời đất về như cũ. Gọi lúc nào cũng được.
func stop() -> void:
	tempo = 1.0
	if not on:
		return
	on = false
	for p in who:
		if is_instance_valid(p):
			p.leave_clash()
			p.hero.bare = false
			p.hero.play("stop_full", [])
	for n: Variant in _n.get("all", []):
		if is_instance_valid(n):
			n.queue_free()
	_n = {}
	who = []
	ids = []
	white = minf(white, 0.4)
	arena.dawn(Vector3.UP, 0.0)
	arena.blast(Vector3.ZERO, 0.0, 0.0)
	if arena.rig != null:
		arena.rig.film_k = 0.0


## Trận mới: lần đấu đầu tiên lại được quay đủ cảnh.
func fresh() -> void:
	stop()
	times = 0
	_seen.clear()
	_reply.clear()
