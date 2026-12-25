extends SceneTree
## Bí Tàng và Hắc Diệm Hổ. -- luật | -- đòn | -- trận <hạt giống>
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
var y: YeuThu
var bt: BiTang

func _initialize() -> void: _go.call_deferred()

func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	bad += int(not c)

func fr(n: int) -> void:
	for i in n: await physics_frame

func put(q: Player, at: Vector3) -> void:
	q.global_position = Vector3(at.x, ar.height(at.x, at.z) + 0.1, at.z)
	q.velocity = Vector3.ZERO
	q.reset_physics_interpolation()
	await fr(3)

func _go() -> void:
	var a := OS.get_cmdline_user_args()
	seed(int(a[1]) if a.size() > 1 else 1)
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await fr(10)
	p = m.player
	ar = m.arena
	bt = ar.bt
	y = bt.beast
	match a[0]:
		"luật": await rules()
		"đòn": await blows()
		"săn": await hunt()
		_: await run()
	print("KẾT QUẢ bí tàng %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d HỎNG" % bad])
	quit(bad)

## Trận không có bot, chỉ mình với hổ.
func alone() -> void:
	m.duel.start()
	await fr(200)
	for b: Bot in m.duel.bots:
		b.set_physics_process(false)
		await put(b, Vector3(0, 0, 40))
	ar.live = true

func rules() -> void:
	ok(bt.here and not bt.on and y.alive() and not y.awake(), "bãi tập: hổ nằm phục trên Tiên Sơn")
	await alone()
	ok(bt.on and ar.targets.has(y), "vào trận thì đánh được hổ")
	ok(ar.su.marks().any(func(k: Array) -> bool: return k[1] == "Bí Tàng"), "có dấu chỉ Bí Tàng")
	await put(p, bt.spot + Vector3(0, 0, 1.8))
	await fr(200)
	ok(not bt.opened, "hổ còn sống thì không mở được rương")
	var w0 := y.global_position
	await put(p, y.home + Vector3(0, 0, 10))
	await fr(40)
	ok(y.awake() and y.foe == p, "bước vào sân thì hổ thức dậy")
	p.hp = p.top
	for i in 60 * 5:
		await physics_frame
		p.hp = maxf(p.hp, 60.0)
	ok(y.global_position.distance_to(w0) > 2.0 and y.global_position.distance_to(y.home) < YeuThu.YARD + 0.1, "hổ đuổi theo nhưng không ra khỏi sân")
	await put(p, Vector3(0, 0, 30))
	p.hp = p.top
	y.hp = 200.0
	await fr(60 * 9)
	ok(not y.awake() and y.hp > 200.0, "bỏ chạy thì hổ về nằm và hồi máu, còn %d" % y.hp)
	p.global_position = Vector3(0, 21, -70)
	y.hurt(40.0, Vector3.FORWARD, p)
	ok(YeuThu.HP - y.hp < 50.0, "đứng thật xa bắn thì gần như không xước")
	await put(p, y.home + Vector3(2.5, 0, 4))
	y.hurt(999.0, Vector3.FORWARD, p)
	await fr(90)
	ok(not y.alive() and bt._free >= 1.0 and not bt._dome.visible, "hổ gục thì kết giới tan")
	await put(p, bt.spot + Vector3(0, 0, 1.8))
	await fr(60)
	ok(not bt.opened, "phải đứng đủ 2 giây")
	await fr(90)
	ok(bt.opened and p.fierce and p.stones >= 25, "mở rương: Hổ Phách Lệnh và %d linh thạch" % p.stones)
	var b: Bot = m.duel.bots[0]
	b.hp = b.top
	b.shield = 0.0
	ar._hit(b, {"by": p, "kind": &"seal", "dir": Vector3.FORWARD, "dmg": 20.0, "tint": Color.WHITE, "heavy": false, "quiet": true})
	ok(absf(b.top - b.hp - 20.0 * p.rank * BiTang.MIGHT * p.power) < 0.6, "đòn mạnh thêm 18%%: %.1f" % (b.top - b.hp))
	m.duel.stop()
	await fr(5)
	ok(not p.fierce and y.alive() and not bt.opened, "hết trận thì mọi thứ trở lại như cũ")
	y.hurt(999.0, Vector3.FORWARD, p)
	await fr(60 * 3)
	await put(p, bt.spot + Vector3(0, 0, 1.8))
	await fr(60 * 3)
	ok(bt.opened and not p.fierce, "bãi tập: mở được để xem, không phát thưởng")
	await fr(60 * 13)
	ok(y.alive() and not bt.opened, "bãi tập: lát sau hổ sống lại")

func blows() -> void:
	await alone()
	var got := {}
	for k: Array in [[YeuThu.CLAW, "cào", Vector3(0, 0, 3.6)], [YeuThu.POUND, "vồ", Vector3(0, 0, 3.6)], [YeuThu.HOWL, "gầm", Vector3(0, 0, 11.0)]]:
		for dodge: bool in [false, true]:
			y.sleep()
			await put(p, y.home + k[2])
			p.hp = p.top
			p.shield = 0.0
			y.foe = p
			y._to(k[0])
			await fr(12)
			if dodge: await put(p, y.home + Vector3(0, 0, -9.0))
			for i in 110:
				await physics_frame
				if y.state != k[0]: break
			got[[k[1], dodge]] = p.top - p.hp
			y._to(YeuThu.REST)
		ok(got[[k[1], false]] > 8.0 and got[[k[1], true]] <= 0.0, "%s: đứng yên mất %d, né ra sau lưng mất %d" % [k[1], got[[k[1], false]], got[[k[1], true]]])
	# ngưng đọng thời gian giữ được hổ
	y.sleep()
	await put(p, y.home + Vector3(0, 0, 9))
	await fr(90)
	y.freeze(1.5)
	var at := y.global_position
	await fr(80)
	ok(y.global_position == at, "ngưng đọng thời gian thì hổ đứng im")
	# mọi tuyệt kỹ đều đánh được hổ
	var none: Array[String] = []
	for id: StringName in Spells.LIST:
		if not Spells.LIST[id].has("ult") or Spells.LIST[id].has("mix"): continue
		y.sleep()
		ar.clear_shots()
		await put(p, y.home + Vector3(0, 0, 9))
		p.hp = p.top
		p.slots[&"skill3"] = id
		p.cd[&"skill3"] = 0.0
		p.realm = 3
		m.rig.yaw = 0.0
		p.press(&"skill3")
		for i in 60 * 9:
			await physics_frame
			p.hp = p.top
			if y.hp < YeuThu.HP - 5.0: break
		if y.hp >= YeuThu.HP - 5.0: none.append(Spells.LIST[id]["name"])
	ok(none.size() <= 3, "tuyệt kỹ không trúng hổ: %s" % ", ".join(none))

## Một bot có ý săn hổ: tự bay lên, hạ hổ, mở rương rồi về lại bí cảnh.
func hunt() -> void:
	await alone()
	p.set_physics_process(false)
	ar.targets.erase(p)
	p.global_position = Vector3(0, 60, 40)
	var h: Bot = null
	for b: Bot in m.duel.bots:
		if b.hunter: h = b
		else: await put(b, Vector3(60 if b.global_position.x > 0 else 40, 0, 20))
	h.set_physics_process(true)
	h.realm = 2
	var up := -1
	var dead := -1
	var got := -1
	var back := -1
	h.solo_ = true
	ar.su.set_physics_process(false)           # khoan khép vòng
	for t in 60 * 100:
		await physics_frame
		h.hp = maxf(h.hp, h.top * 0.6)
		if up < 0 and h.global_position.z < -100.0 and h.is_on_floor(): up = t / 60
		if dead < 0 and not y.alive(): dead = t / 60
		if got < 0 and bt.opened: got = t / 60; h.realm = 3      # khỏi ở lại ngồi thiền trên đảo
		if got >= 0 and back < 0 and h.global_position.z > -76.0 and h.is_on_floor(): back = t / 60
		if back >= 0: break
	ok(up >= 0 and up < 30, "lên tới Tiên Sơn sau %d giây" % up)
	ok(dead >= 0, "hạ được hổ sau %d giây" % dead)
	ok(got >= 0 and h.fierce, "mở rương sau %d giây" % got)
	ok(back >= 0, "về lại bí cảnh sau %d giây" % back)

func run() -> void:
	BiCanh.rush = 5.0
	m.duel.start()
	var foes := {}
	var lead := 0
	var t := 0
	p.set_physics_process(false)
	ar.targets.erase(p)
	var log := []
	var was := [true, false]
	while t < 60 * 330 and m.duel.running and m.duel.result == "":
		t += 1
		await physics_frame
		p.hp = p.top
		p.global_position = Vector3(0, 60, 0)
		if y.awake() and y.foe != null and is_instance_valid(y.foe): foes[y.foe.title] = true
		if was != [y.alive(), bt.opened]:
			was = [y.alive(), bt.opened]
			log.append("%d giây: hổ %s, rương %s, vòng cách rương %d m, có %s" % [t / 60, "sống" if was[0] else "gục", "mở" if was[1] else "đóng", ar.su.room(bt.spot), ", ".join(m.duel.bots.filter(func(b: Bot) -> bool: return b.alive() and b.global_position.z < -85.0).map(func(b: Bot) -> String: return "%s %d máu cách rương %d" % [b.title, b.hp, b.global_position.distance_to(bt.spot)]))])
		if m.duel.left() <= 1: break
	var win := ""
	for b: Player in m.duel.bots:
		if b.fierce: win = b.title
	print("ĐO trận dài %d giây, hổ đánh với %s, hổ %s, rương %s %s" % [t / 60, ", ".join(foes.keys()), "còn %d máu" % y.hp if y.alive() else "đã gục", "đã mở bởi" if bt.opened else "chưa mở", win])
	for l: String in log: print("ĐO   ", l)
	ok(m.duel.left() <= 2, "trận vẫn kết thúc, còn %d người" % m.duel.left())
