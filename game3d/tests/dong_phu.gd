extends SceneTree
## Linh thạch, Cổng Truyền Tống, Động Phủ. -- kho | -- cổng | -- trận <hạt giống>
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
const F := "user://thu_dong_phu.cfg"
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func put(q: Player, x: float, z: float) -> void:
	q.global_position = Vector3(x, ar.height(x, z) + 0.1, z); q.velocity = Vector3.ZERO; q.reset_physics_interpolation(); await fr(4)
func _go() -> void:
	var a := OS.get_cmdline_user_args(); seed(int(a[1]) if a.size() > 1 else 1)
	m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10)
	p = m.player; ar = m.arena; m.home.path = F + a[0]; m.home.stones = 0; m.home.pack = {}; m.home.owned = {}; m.home.robe = &"bach"; m.home.games = 0; m.home.wins = 0; m.home.exits = 0; m.home.total = 0
	if a[0] == "kho": store()
	elif a[0] == "cổng": await gate()
	else: await run()
	print("KẾT QUẢ động phủ %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d lỗi" % bad])
	if FileAccess.file_exists(F + a[0]): DirAccess.remove_absolute(ProjectSettings.globalize_path(F + a[0]))
	quit(bad)

func store() -> void:
	var h: DongPhu = m.home
	ok(h.buy(&"ho_than").begins_with("Còn thiếu"), "không đủ linh thạch thì không đổi được")
	ok(h.bank(20, 0) == 6 and h.stones == 6, "gục: giữ 30%"); ok(h.bank(20, 2) == 20, "thoát cổng: giữ đủ"); ok(h.bank(20, 1) == 45, "thắng: đủ và thưởng 25")
	h.stones = 500; h.buy(&"tui"); ok(h.stones == 350 and h.bank(20, 0) == 12, "có Túi Càn Khôn thì giữ 60%")
	h.buy(&"ho_than"); h.buy(&"ho_than"); ok(h.stones == 337, "đan phù chỉ mua được một, còn %d" % h.stones)
	h.buy(&"tu"); ok(h.robe == &"tu" and h.stones == 257, "đổi y phục thì mặc luôn"); h.buy(&"bach"); ok(h.robe == &"bach" and h.stones == 257, "mặc lại áo cũ không mất gì")
	var k := DongPhu.new(); k.path = h.path; k.fetch(); ok(k.stones == 257 and k.owned.has(&"tui") and k.pack.has(&"ho_than") and k.games == h.games and k.wins == 1 and k.exits == 1, "tắt mở lại vẫn còn nguyên")
	var f := FileAccess.open(h.path, FileAccess.WRITE); f.store_string("[kho]\nlinh_thach=-5\nao=\"xyz\"\nhỏng"); f.close(); k = DongPhu.new(); k.path = h.path; k.fetch(); ok(k.stones == 0 and k.robe == &"bach", "tệp hỏng thì không sập")
	m.cave.toggle(); m.cave._layout(); var all: Array = m.cave._spots.values(); var lap := 0
	for i in all.size():
		for j in i: lap += int((all[i] as Rect2).intersects(all[j]))
	ok(lap == 0 and all.size() == 12, "bảng có %d ô, không ô nào đè nhau" % all.size()); h.stones = 90; m.cave.push("thanh"); ok(h.robe == &"thanh" and p.robe != Color.WHITE, "bấm ô y phục thì đổi áo"); m.cave.push("dong"); ok(not m.cave.visible, "đóng bảng")

func gate() -> void:
	var h: DongPhu = m.home; var lt := ar.lt
	ok(not lt.on, "bãi tập không có linh thạch"); h.stones = 200; h.buy(&"hoi_xuan"); h.buy(&"ho_than"); h.buy(&"tu_khi"); h.buy(&"than_hanh")
	m.duel.start(); await fr(5); ok(lt.rocks.size() > 26, "mọc %d chùm linh thạch" % lt.rocks.size()); ok(p.shield == 90.0 and p.pill and p.tu > 20.0 and p.swift_t > 40.0 and h.pack.is_empty(), "đan phù có tác dụng và đã tiêu")
	for b: Bot in m.duel.bots: b.set_physics_process(false)
	await fr(190); var o: Dictionary = lt.rocks[0]; var at: Vector3 = o["at"]; var had: int = p.stones; await put(p, at.x + 1.2, at.z); await fr(30); ok(not o["live"] and p.stones >= had + int(o["worth"]), "lại gần thì nhặt được, %d thành %d" % [had, p.stones])
	p.shield = 0.0; p.hp = 100.0; p.hurt(40.0, Vector3.FORWARD, m.duel.bots[0]); ok(p.hp > 130.0 and not p.pill, "Hồi Xuân Đan tự hồi, còn %d" % p.hp)
	var b: Bot = m.duel.bots[0]; b.stones = 14; await put(b, 0, -40); b.hurt(9999.0, Vector3.FORWARD, p); await fr(90); var near := lt.rocks.filter(func(r: Dictionary) -> bool: return (r["at"] as Vector3).distance_to(b.global_position) < 7.0); var sum := 0
	for r: Dictionary in near: sum += r["worth"]
	ok(sum >= 14 and near.all(func(r: Dictionary) -> bool: return absf((r["at"] as Vector3).y - ar.height(r["at"].x, r["at"].z)) < 0.3), "địch gục rơi ra %d linh thạch, nằm trên đất" % sum)
	lt.t = LinhThach.OPEN[0][0] - LinhThach.HERALD + 0.2; await fr(5); ok(lt.gate != Vector3.INF and lt.warn > 0.0, "chân trận hiện ra trước"); ok(ar.su.marks().any(func(k: Array) -> bool: return (k[1] as String).begins_with("Cổng")), "có dấu chỉ đường tới cổng")
	lt.warn = 0.1; await fr(80); ok(lt._ring.visible and lt._rise > 0.9, "cổng trồi lên")
	await put(p, lt.gate.x, lt.gate.z); p._calm = 9.0; await fr(200); ok(lt.going.get(p, 0.0) > 3.0, "đang mở lối %.1f giây" % lt.going.get(p, 0.0))
	p.hurt(3.0, Vector3.FORWARD, m.duel.bots[1]); await fr(10); ok(lt.going.get(p, 9.0) < 0.2, "bị đánh thì đếm lại từ đầu")
	# bot thương nặng cũng ra cổng
	var c: Bot = m.duel.bots[1]; await put(c, lt.gate.x + 1.0, lt.gate.z); c._calm = 9.0; lt.going[c] = 5.9; var n: int = m.duel.left(); await fr(20); ok(not c.alive() and m.duel.left() == n - 1 and m.duel.result == "", "bot đi qua cổng thì rời trận")
	h.stones = 0; await fr(400); ok(m.duel.escaped and m.duel.result.begins_with("An toàn") and h.stones == p.stones and m.duel.won(), "đủ 6 giây thì rời bí cảnh, mang về %d" % h.stones)
	m.duel.stop(); await fr(5); ok(not lt.on and lt.gate == Vector3.INF and not lt._ring.visible, "hết trận thì dọn sạch")

func run() -> void:
	BiCanh.rush = 5.0; m.duel.start(); p.set_physics_process(false); p.global_position = Vector3(0, 300, 0); ar.targets.erase(p); p.collision_layer = 0
	var n := 0; var log := []; var top := 0
	ar.lt.left_.connect(func(q: Player) -> void: log.append("%s thoát lúc %d mang %d" % [q.title, ar.lt.t, q.stones]))
	while n < 60 * 330:
		n += 1; await physics_frame
		for b: Bot in m.duel.bots: top = maxi(top, b.stones)
		if m.duel.bots.filter(func(b: Bot) -> bool: return b.alive()).size() <= 1: break
	print("ĐO trận %d giây, bot giàu nhất %d linh thạch, %s" % [ar.lt.t, top, "; ".join(log)])
	ok(m.duel.bots.filter(func(b: Bot) -> bool: return b.alive()).size() <= 1, "trận kết thúc được")
