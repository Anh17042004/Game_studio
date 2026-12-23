extends SceneTree
## Máy tự đấu 80 trận trên 4 luồng: godot --headless --path game -s tests/sim.gd
const TASKS := 4
const PER_TASK := 20

var results: Array[Dictionary] = []
var lock := Mutex.new()


func _initialize() -> void:
	var id := WorkerThreadPool.add_group_task(_run, TASKS, TASKS)
	WorkerThreadPool.wait_for_group_task_completion(id)
	var fail := 0
	var player_wins := 0
	var lengths: Array[int] = []
	var first: Array[int] = []
	var realms := [0, 0, 0, 0]
	var casts := {}
	var win_skill := {}
	for r in results:
		fail += r["fail"]
		if not r.has("len"):
			continue
		player_wins += 1 if r["player"] else 0
		lengths.append(r["len"])
		first.append(r["first"])
		realms[r["realm"]] += 1
		win_skill[r["skill"]] = win_skill.get(r["skill"], 0) + 1
		for c: String in r["casts"]:
			casts[c] = casts.get(c, 0) + r["casts"][c]
	lengths.sort()
	first.sort()
	print("trận=%d lỗi=%d | dài %d/%d/%ds (ngắn/giữa/dài nhất) | chết đầu tiên %d/%ds (sớm nhất/giữa)" % [results.size(), fail, lengths[0], lengths[lengths.size() / 2], lengths[-1], first[0], first[first.size() / 2]])
	print("vị trí người chơi thắng %d | cảnh giới người thắng %s" % [player_wins, realms])
	print("số lần dùng ", casts)
	print("chiêu của người thắng ", win_skill)
	quit(1 if fail > 0 or results.size() != TASKS * PER_TASK else 0)


func _run(task: int) -> void:
	for k in PER_TASK:
		var r := _match(task * PER_TASK + k + 1)
		lock.lock()
		results.append(r)
		lock.unlock()


func _match(seed_value: int) -> Dictionary:
	var w := World.new()
	w.setup(seed_value, true)
	var fail := 0
	var fd := 0.0
	while not w.over and w.time < 400.0:
		w.step(1.0 / 60.0)
		if fd == 0.0 and w.alive_count() < w.fighters.size():
			fd = w.time
		for f in w.fighters:
			if not (is_finite(f.pos.x) and is_finite(f.hp)) or f.stones < 0:
				fail += 1
		w.events.clear()
	if not w.over or w.winner == null:
		return {"fail": fail + 1}
	var places := {}
	for f in w.fighters:
		places[f.place] = true
	if places.size() != w.fighters.size():
		fail += 1
	return {"fail": fail, "len": roundi(w.time), "first": roundi(fd), "player": w.winner.is_player,
		"realm": w.winner.realm, "skill": w.winner.skill(), "casts": w.stats["casts"]}
