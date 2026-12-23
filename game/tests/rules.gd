extends SceneTree
## Kiểm tra từng luật chơi: godot --headless --path game -s tests/rules.gd

var bad := 0

func check(ok: bool, what: String) -> void:
	print(("ĐẠT   " if ok else "HỎNG  ") + what)
	bad += 0 if ok else 1


func arena() -> World:
	var w := World.new()
	w.setup(7)
	w.rocks.clear()
	w.items.clear()
	for f in w.fighters:
		f.brain = null
		f.pos = Vector2(200 + f.id * 40, 200)
	w.fighters[0].pos = Vector2(1200, 1200)
	w.fighters[1].pos = Vector2(1320, 1200)
	return w


func run(w: World, seconds: float) -> void:
	for i in roundi(seconds * 60):
		w.step(1.0 / 60.0)


func _initialize() -> void:
	for t in GameData.TREASURES:
		for m in [""] + GameData.MANUALS.keys():
			var w := arena()
			w.fighters[0].treasure = t
			w.fighters[0].manual = m
			w.fighters[0].in_skill = true
			run(w, 2.0)
			var lost := 150.0 - w.fighters[1].hp
			var key := GameData.skill_key(t, m)
			check(lost > 5.0 and w.fighters[0].hp == 150.0, "%s gây %d sát thương" % [GameData.SKILLS[key][0], lost])

	var w := arena()
	w.fighters[1].pos = Vector2(1500, 1200)
	w.fighters[0].in_attack = true
	run(w, 1.0)
	check(w.fighters[1].hp < 150.0, "Chưởng tự ngắm và trúng địch")

	w = arena()
	var f := w.fighters[0]
	f.stones = 7
	f.in_break = true
	run(w, 2.7)
	check(f.realm == 1 and f.stones == 1 and f.max_hp() == 190.0, "Đột phá thành công lên Trúc Cơ, trừ 6 linh thạch")

	w = arena()
	f = w.fighters[0]
	f.stones = 6
	f.in_break = true
	run(w, 1.0)
	w.damage(f, 10.0, w.fighters[1], "palm")
	run(w, 2.0)
	check(f.realm == 0 and f.stones == 6 and is_equal_approx(f.hp, 135.0), "Bị đánh thì đột phá thất bại, không mất linh thạch, chịu 1,5 lần sát thương")

	w = arena()
	f = w.fighters[0]
	f.stones = 5
	f.in_break = true
	run(w, 3.0)
	check(f.realm == 0, "Thiếu linh thạch thì không đột phá được")

	w = arena()
	f = w.fighters[0]
	w.add_item("treasure", "kiem", f.pos)
	w.add_item("manual", "hoa", f.pos)
	run(w, 0.1)
	check(f.skill() == "kiem+hoa" and w.items.is_empty(), "Nhặt kiếm + hỏa quyết ghép thành Hỏa Kiếm Trận")
	w.add_item("treasure", "holo", f.pos)
	run(w, 0.1)
	check(f.treasure == "kiem", "Ô đã đầy thì không tự đổi")
	f.in_swap = true
	run(w, 0.1)
	check(f.treasure == "holo" and w.items.size() == 1 and w.items[0]["id"] == "kiem", "Bấm Đổi: lấy đồ mới, thả đồ cũ")

	w = arena()
	w.zone_r = 100.0
	w.from_r = 100.0
	w.fighters[0].pos = Vector2(2000, 1200)
	run(w, 1.0)
	check(w.fighters[0].hp < 147.0, "Đứng ngoài kết giới thì mất máu")

	w = arena()
	for i in range(1, 6):
		w.damage(w.fighters[i], 999.0, w.fighters[0], "palm")
	check(w.over and w.winner == w.fighters[0] and w.fighters[0].kills == 5 and w.fighters[5].place == 2, "Người cuối cùng thắng, xếp hạng đúng")
	print("KẾT QUẢ: %s" % ("tất cả đều đạt" if bad == 0 else "%d mục hỏng" % bad))
	quit(1 if bad > 0 else 0)
