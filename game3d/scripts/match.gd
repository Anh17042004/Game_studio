class_name Match
extends Node
## Trận nhỏ: người chơi và năm tu sĩ, ai còn đứng cuối cùng thì thắng.

signal changed

const NAMES := ["Vân Hạc", "Mặc Trần", "Lục Viễn", "Thạch Sinh", "Tô Khải"]
const ROBES := [Color(0.95, 0.42, 0.38), Color(0.45, 0.80, 0.62), Color(0.62, 0.52, 0.92), Color(0.95, 0.74, 0.38), Color(0.42, 0.62, 0.95)]
const RING := 58.0                 # khoảng cách xuất phát tới tâm
const SKILLS := [0.25, 0.4, 0.5, 0.65, 0.85]

## Mỗi người một cặp chiêu, để trận nào cũng gặp đủ năm hệ.
const SETS := [[&"hoa", &"kim"], [&"thuy", &"moc"], [&"kim", &"tho"], [&"tho", &"hoa"], [&"moc", &"thuy"]]

var arena: Arena
var player: Player
var bots: Array[Bot] = []
var feed: Array = []               # [dòng chữ, thời gian còn lại]
var running := false
var wait := 0.0
var result := ""
var kills := 0
var time := 0.0
var home: DongPhu                  # linh thạch để dành
var escaped := false               # đã rời bí cảnh qua Cổng Truyền Tống
var brought := 0                   # linh thạch mang về được sau trận này
var path := true                   # trận có cảnh giới và độ kiếp
var solo := false                  # đấu tay đôi với người thật ở máy khác
var rival: Khach
var net: Mang
var outcome := 0                   # đấu tay đôi: 1 thắng, 0 hòa, -1 thua
var _down := [false, false]        # mình gục, đối thủ gục
var _judge := -1.0


func start() -> void:
	stop()
	running = true
	wait = 3.0
	kills = 0
	time = 0.0
	escaped = false
	brought = 0
	arena.training(false)
	player.revive(Vector3(0, arena.height(0, RING) + 0.1, RING), PI)
	player.rig.yaw = 0.0
	player.rig.snap()
	arena.targets.append(player)
	player.cd[&"skill3"] = 12.0         # tuyệt kỹ phải tụ khí đầu trận
	for i in NAMES.size():
		var b := Bot.new()
		b.arena = arena
		b.title = NAMES[i]
		b.robe = ROBES[i]
		b.skill = SKILLS[i]
		b.near = [0.1, 0.8, 0.35, 0.0, 0.6][i]
		b.power = 0.6
		b.slots = {&"skill1": SETS[i][0], &"skill2": SETS[i][1]}
		if randf() < 0.6:                  # chiêu thứ hai đổi mỗi trận cho đỡ nhàm
			b.slots[&"skill2"] = _any(false, SETS[i][0])
		if SKILLS[i] > 0.6:                # chỉ hai cao thủ có tuyệt kỹ
			b.slots[&"skill3"] = _any(true, &"")
			if randf() < 0.5:                  # có lúc mang đúng chiêu khắc với người chơi để đấu chiêu cho đẹp
				b.slots[&"skill3"] = HinhDau.foil(player.slots[&"skill3"])
			b.cd[&"skill3"] = randf_range(16.0, 24.0)
		var a := PI + (i + 1) * TAU / 6.0
		var p := Vector3(-sin(a), 0, -cos(a)) * RING
		b.position = Vector3(p.x, arena.height(p.x, p.z) + 0.1, p.z)
		b.face = atan2(-p.x, -p.z)
		b.rig.yaw = b.face + PI
		b.fallen.connect(_fallen)
		b._calm = 99.0                     # chưa bị ai đánh, vào trận là đi khám phá ngay
		arena.add_child(b)
		arena.targets.append(b)
		bots.append(b)
	if path:
		arena.tu.open(arena.targets)
		arena.su.open()
		arena.lt.open(arena.targets)
		arena.ld.open(arena.targets)
		arena.bt.stage(true, true)
		arena.bay.open()
		arena.ky.open()
		arena.tg.open()
		arena.dong.open()
		_equip()
		var keen: Array = bots.duplicate()
		keen.shuffle()
		keen[1 % keen.size()].thirst = true      # và một kẻ khác sang Huyết Trì tìm huyết châu
		keen[3 % keen.size()].hunter = true      # kẻ thứ tư lên Tiên Sơn săn Hắc Diệm Hổ
		keen[2 % keen.size()].alchemy = true    # kẻ thứ ba sang Cổ Dược Viên luyện đan
		keen[4 % keen.size()].delver = true      # kẻ thứ năm thuộc đường ngầm: Thủy Liêm Động, rồi Tiểu Thế Giới
		keen[0].quest = true               # mỗi trận có một tu sĩ rủ nhau sang Kiếm Trủng tìm Phi Kiếm
		# ai có ý đi đâu thì xuất phát gần phía đó, đầu trận mỗi người một phương
		for e: Array in [[keen[0], Vector2(-1, 0.25)], [keen[1 % keen.size()], Vector2(1, 0.25)], [keen[2 % keen.size()], Vector2(-0.75, 1)], [keen[3 % keen.size()], Vector2(0.3, -1)], [keen[4 % keen.size()], Vector2(-0.8, -0.9)]]:
			var q: Vector2 = (e[1] as Vector2).normalized() * RING
			(e[0] as Bot).position = Vector3(q.x, arena.height(q.x, q.y) + 0.1, q.y)
	changed.emit()


## Đan phù mang theo từ Động Phủ có tác dụng ngay khi vào trận.
func _equip() -> void:
	player.pill = false
	if home == null:
		return
	var had := home.unpack()
	player.pill = had.has(&"hoi_xuan")
	if had.has(&"ho_than"):
		player.shield = 90.0
		player.shield_t = 63.0
	if had.has(&"tu_khi"):
		player.tu = TuLuyen.NEED[0] * 0.55
	if had.has(&"than_hanh"):
		player.swift_t = 48.0


## Tính linh thạch mang về khi trận của người chơi kết thúc.
func _harvest(how: int) -> String:
	if home == null or not path:
		return ""
	brought = home.bank(player.stones, how)
	return "\nMang về Động Phủ %d linh thạch" % brought + (" trong %d nhặt được" % player.stones if how == 0 and player.stones > 0 else " (thưởng 25)" if how == 1 else "")


## Có người đi qua Cổng Truyền Tống.
func _gone(p: Player) -> void:
	if not running or solo or result != "":
		return
	feed.append(["%s đã rời bí cảnh qua cổng" % p.title, 5.0])
	if p == player:
		escaped = true
		result = "An toàn rời bí cảnh  ·  hạ %d người" % kills + _harvest(2)
		arena.live = false
	else:
		p.dead = true
		p._calm_down()
		p.collision_layer = 0
		p.hero.visible = false
		_last()
	changed.emit()


func _last() -> void:
	if left() == 1 and not player.dead:
		result = "Đệ nhất bí cảnh  ·  hạ %d người" % kills + _harvest(1)
		arena.live = false


## Vào trận tay đôi. Hai máy cùng gọi, chủ phòng đứng phía nam, khách đứng phía bắc.
func start_solo() -> void:
	stop()
	running = true
	solo = true
	wait = 3.0
	kills = 0
	time = 0.0
	outcome = 0
	_down = [false, false]
	_judge = -1.0
	arena.training(false)
	var side := 1.0 if net.host else -1.0
	player.revive(Vector3(0, arena.height(0, RING * side) + 0.1, RING * side), PI if net.host else 0.0)
	player.rig.yaw = 0.0 if net.host else PI
	player.rig.snap()
	player.cd[&"skill3"] = 12.0
	rival = Khach.new()
	rival.arena = arena
	rival.robe = ROBES[0]
	rival.face = 0.0 if net.host else PI
	rival.position = Vector3(0, arena.height(0, -RING * side) + 0.1, -RING * side)
	rival.fallen.connect(_fallen)
	arena.add_child(rival)
	arena.targets.append(player)
	arena.targets.append(rival)
	arena.wire = net
	player.hero.cue.connect(_cue)
	changed.emit()


func _cue(kind: StringName, args: Array) -> void:
	net.tell("dong_tac", [kind, args])


## Tin trong trận từ máy đối thủ.
func hear(kind: String, a: Array) -> void:
	if not solo or rival == null:
		return
	match kind:
		"chet":
			if not rival.dead:
				rival.hp = 0.0
				rival._die(player)
		"xong":
			if not net.host and Mang.fit(a, "i"):
				_finish(-clampi(a[0], -1, 1))
		"bo": _finish(1, "Đối thủ đã bỏ cuộc")
		"dau", "day", "ra": arena.spells.clash.hear(kind, a)
		_: rival.hear(kind, a)


func rival_left() -> void:
	if solo:
		_finish(1, "Đối thủ mất kết nối")
		arena.wire = null


func _finish(o: int, why := "") -> void:
	if not running or result != "":
		return
	if why != "":
		arena.spells.clash.stop()      # đối thủ bỏ đi giữa lúc đấu chiêu
	outcome = o
	result = why if why != "" else ["Đối thủ còn trụ lại", "Cả hai cùng gục", "Đã hạ đối thủ sau %d giây" % roundi(time)][o + 1]
	arena.live = false
	if o < 0:
		arena.sound("fail", player.global_position)
	changed.emit()


func won() -> bool:
	return outcome > 0 if solo else not player.dead


## Những người đang đấu với mình.
func foes() -> Array:
	return ([rival] if rival != null else []) if solo else bots


func _any(ult: bool, but: StringName) -> StringName:
	var all := Spells.ORDER.filter(func(id: StringName) -> bool: return Spells.LIST[id].has("ult") == ult and id != but)
	return all.pick_random()


## Dọn trận, trả bãi tập về như cũ.
func stop() -> void:
	if solo:
		if running and result == "":
			net.tell("bo", [])
		arena.wire = null
		player.hero.cue.disconnect(_cue)
		rival.queue_free()
		rival = null
		solo = false
	arena.live = false
	arena.spells.clash.fresh()
	running = false
	result = ""
	feed.clear()
	arena.clear_shots()
	arena.tu.close()
	arena.su.close()
	arena.lt.close()
	arena.ld.close()
	arena.bay.close()
	arena.ky.close()
	arena.tg.close()
	arena.dong.close()
	player.pill = false
	for b in bots:
		b.queue_free()
	bots.clear()
	arena.training(true)
	arena.bt.stage(true, false)
	if player.dead or player.hp < player.top:
		player.revive(player.global_position, player.face)
	changed.emit()


func left() -> int:
	var n := 0 if player.dead else 1
	for b: Player in foes():
		n += int(b.alive())
	return n


func _ready() -> void:
	player.fallen.connect(_fallen)
	arena.lt.left_.connect(_gone)
	var tell := func(p: Player, t: String) -> void:
		if running:
			feed.append([t % p.title, 5.0])
	arena.tu.omen.connect(func(p: Player, g: int) -> void: tell.call(p, "%s đang độ kiếp lên " + TuLuyen.NAMES[g]))
	arena.tu.rose.connect(func(p: Player, g: int) -> void: tell.call(p, "%s đã lên " + TuLuyen.NAMES[g]))
	arena.tu.broke.connect(func(p: Player, _g: int) -> void: tell.call(p, "%s độ kiếp thất bại"))


func _process(dt: float) -> void:
	for f: Array in feed.duplicate():
		f[1] -= dt
		if f[1] <= 0.0:
			feed.erase(f)
	if not running:
		return
	if wait > 0.0:
		wait -= dt
		if wait <= 0.0:
			arena.live = true
			arena.sound("boom", player.global_position, 1.6)
	else:
		time += dt
	if _judge >= 0.0:                   # chủ phòng chờ một chút xem hai người có gục cùng lúc không rồi mới phân xử
		_judge -= dt
		if _judge < 0.0 and result == "":
			var o := 0 if _down[0] and _down[1] else (-1 if _down[0] else 1)
			net.tell("xong", [o])
			_finish(o)


func _fallen(who: Player, by: Node3D) -> void:
	var killer: String = (by as Player).title if by is Player else (by as YeuThu).title if by is YeuThu else "Bí cảnh"
	feed.append(["%s hạ %s" % [killer, who.title], 5.0])
	if by == player:
		kills += 1
	arena.tu.slain(who, by)
	arena.lt.spill(who)
	if solo:
		if running and result == "":
			if who == player:
				net.tell("chet", [])
			_down[0 if who == player else 1] = true
			if net.host and _judge < 0.0:
				_judge = 0.4
		changed.emit()
		return
	if not running or result != "":
		return
	if who == player:
		result = "Hạng %d  ·  hạ %d người" % [left() + 1, kills] + _harvest(0)
		arena.sound("fail", player.global_position)
	else:
		_last()
	changed.emit()
