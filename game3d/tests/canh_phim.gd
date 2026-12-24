extends SceneTree
## Đoạn mở màn, bỏ qua, cảnh kết và bảng kết quả. Chạy: tests/canh_phim.sh
var bad := 0

func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	bad += int(not c)

func fr(n: int) -> void:
	for i in n: await physics_frame

func _initialize() -> void: _go.call_deferred()

func _go() -> void:
	var m: Node3D = load("res://main.tscn").instantiate()
	root.add_child(m)
	await fr(10)
	var c: CanhPhim = m.cinema
	m.duel.start()
	c.open(true)
	var seen := {}
	var blind := false
	for i in 60 * 11:
		await physics_frame
		if not c.title().is_empty(): seen[c.title()[0]] = true
		if m.arena.live and c.on: blind = true
		if m.arena.live: break
	ok(seen.size() == 4, "chiếu đủ bốn vùng: " + ", ".join(seen.keys()))
	ok(not blind and not c.on and m.rig.film_k == 0.0, "trận chỉ bắt đầu khi máy đã về sau lưng người chơi")
	ok(m.arena._valley < 0.05 and m.arena._blood < 0.05 and m.arena._bloom < 0.05, "màu trời trở lại như thường")
	m.duel.stop()
	m.duel.start()
	c.open(true)
	await fr(40)
	m.hud._down(0, Vector2(500, 300))
	ok(c.title().is_empty() and m.duel.wait < 5.0, "chạm thì bỏ qua, còn chờ %.1f giây" % m.duel.wait)
	m.duel.stop()
	await fr(3)
	ok(not c.on and m.rig.film_k == 0.0, "thoát trận giữa chừng thì máy quay trở lại")
	m.duel.start()
	await fr(200)
	for b: Bot in m.duel.bots.duplicate():
		b.elixir = false
		b.shield = 0.0
		b.hurt(9999.0, Vector3.FORWARD, m.player)
	await fr(200)
	ok(m.duel.result != "" and m.duel.won() and m.rig.film_k >= 1.0, "thắng thì máy quay chậm quanh người")
	m.hud._down(0, m.hud._match_rect().get_center())
	await fr(3)
	ok(not m.duel.running and m.rig.film_k == 0.0, "chạm Về bãi tập thì về")
	m.duel.start()
	await fr(200)
	m.player.elixir = false
	m.player.shield = 0.0
	m.player.hurt(9999.0, Vector3.FORWARD, null)
	await fr(60)
	ok(m.duel.result != "" and m.rig.film_k == 0.0, "thua thì không có cảnh kết")
	m.hud._down(0, m.hud._again_rect().get_center())
	await fr(5)
	ok(m.duel.running and m.duel.result == "" and not m.player.dead, "chạm Đấu lại thì vào trận mới")
	print("KẾT QUẢ cảnh phim: ", "tất cả đạt" if bad == 0 else "%d HỎNG" % bad)
	quit(bad)
