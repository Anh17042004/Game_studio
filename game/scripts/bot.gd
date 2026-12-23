class_name Bot
extends RefCounted
## Trí tuệ của bot: quyết định vài lần mỗi giây, giống phản xạ của người.

const SIGHT := 480.0

var error := GameData.BOT_AIM_ERROR
var react := 0.0
var mode := "wander"
var foe: Fighter = null
var goal := Vector2.ZERO
var strafe := 1.0
var attacking := false
var want_dash := false
var want_skill := false


func think(w: World, f: Fighter, dt: float) -> void:
	f.clear_input()
	react -= dt
	if react <= 0.0:
		react = w.rng.randf_range(0.15, 0.35)
		_decide(w, f)
	if foe != null and not foe.alive:
		foe = null

	match mode:
		"escape", "zone", "loot", "wander":
			if f.pos.distance_to(goal) > 12.0:
				f.in_move = _steer(w, f, (goal - f.pos).normalized())
		"flee":
			f.in_move = _steer(w, f, (goal - f.pos).normalized())
		"break":
			f.in_break = f.channel < 0.0
		"fight":
			if foe != null:
				var to := foe.pos - f.pos
				var want := 250.0
				if f.treasure == "chuong" and f.cd_skill <= 0.5:
					want = 110.0
				var radial := clampf((to.length() - want) / 80.0, -1.0, 1.0)
				var dir := to.normalized() * radial + to.normalized().orthogonal() * strafe * 0.8
				f.in_move = _steer(w, f, dir.limit_length(1.0))
	if foe != null and mode != "break":
		f.in_attack = attacking
		f.in_skill = want_skill
	if want_dash:
		f.in_dash = true
		want_dash = false


func _decide(w: World, f: Fighter) -> void:
	if f.channel >= 0.0:
		mode = "break"
		return
	foe = w.nearest_enemy(f, SIGHT if w.stage > 0 or w.shrinking else 360.0)
	var dist := INF if foe == null else f.pos.distance_to(foe.pos)
	if w.rng.randf() < 0.18:
		strafe = -strafe
	attacking = foe != null and dist < 370.0 and w.rng.randf() < 0.75
	var reach: float = {"kiem": 380.0, "holo": 380.0, "chuong": 185.0, "an": 360.0}.get(f.treasure, 0.0)
	want_skill = foe != null and dist < reach and w.rng.randf() < 0.55
	want_dash = _shot_incoming(w, f) and w.rng.randf() < 0.3

	# 1. Tránh vùng chiêu của địch
	for a: Dictionary in w.areas:
		if a["owner"] != f and f.pos.distance_to(a["p"]) < a["r"] + 15.0:
			mode = "escape"
			var away: Vector2 = f.pos - a["p"]
			if away.length() < 1.0:
				away = Vector2.RIGHT.rotated(w.rng.randf() * TAU)
			goal = w.clamp_map(a["p"] + away.normalized() * (a["r"] + 60.0))
			return
	# 2. Chạy vào kết giới
	var out_now := f.pos.distance_to(w.zone_c) > w.zone_r - 40.0
	var soon := w.shrinking or w.zone_left() < 7.0
	if w.zone_r > 60.0 and (out_now or (soon and f.pos.distance_to(w.next_c) > maxf(w.next_r - 30.0, 60.0))):
		mode = "zone"
		goal = w.next_c
		return
	# 3. Máu thấp thì chạy, tìm đan dược
	if foe != null and f.hp < f.max_hp() * 0.28 and foe.hp > f.hp and w.zone_r > 260.0:
		mode = "flee"
		var pill := _best_item(w, f, 500.0, true)
		goal = pill if pill != Vector2.INF else w.clamp_map(f.pos + (f.pos - foe.pos).normalized() * 300.0)
		return
	# 4. Đột phá khi không có ai gần
	if f.can_break() and dist > 420.0:
		mode = "break"
		return
	# 5. Đánh, nếu đã có đồ hoặc địch ở sát
	var ready := f.treasure != "" and f.manual != "" and (f.realm > 0 or w.stage > 0)
	if foe != null and (ready or dist < 240.0):
		mode = "fight"
		return
	# 6. Nhặt đồ
	var item := _best_item(w, f, 900.0, false)
	if item != Vector2.INF:
		mode = "loot"
		goal = item
		return
	if mode != "wander" or f.pos.distance_to(goal) < 60.0:
		mode = "wander"
		var turn := Vector2.RIGHT.rotated(w.rng.randf() * TAU)
		if w.stage == 0 and not w.shrinking:
			goal = w.clamp_map(f.pos + turn * w.rng.randf_range(200.0, 450.0))
		else:
			goal = w.clamp_map(w.next_c + turn * w.rng.randf() * w.next_r * 0.8)


func _best_item(w: World, f: Fighter, reach: float, only_pill: bool) -> Vector2:
	var best := Vector2.INF
	var score := reach
	for it: Dictionary in w.items:
		var bonus := 1.0
		match it["kind"]:
			"pill":
				if f.hp > f.max_hp() * 0.75:
					continue
			"treasure":
				if f.treasure != "" or only_pill:
					continue
				bonus = 0.4
			"manual":
				if f.manual != "" or only_pill:
					continue
				bonus = 0.5
			"stone":
				if only_pill:
					continue
		var p: Vector2 = it["p"]
		if p.distance_to(w.next_c) > maxf(w.next_r, 150.0) and w.stage > 0:
			continue
		var d := f.pos.distance_to(p) * bonus
		if d < score:
			score = d
			best = p
	return best


func _shot_incoming(w: World, f: Fighter) -> bool:
	for s: Dictionary in w.shots:
		if s["owner"] == f:
			continue
		var to: Vector2 = f.pos - s["p"]
		if to.length() < 150.0 and to.normalized().dot((s["v"] as Vector2).normalized()) > 0.9:
			return true
	return false


## Lách qua đá: nếu có đá chắn trước mặt thì rẽ theo cạnh đá.
func _steer(w: World, f: Fighter, dir: Vector2) -> Vector2:
	for r: Dictionary in w.rocks:
		var to: Vector2 = r["p"] - f.pos
		var gap: float = to.length() - r["r"] - World.BODY
		if gap < 45.0 and to.normalized().dot(dir) > 0.55:
			var side := to.normalized().orthogonal()
			if side.dot(dir) < 0.0 or (absf(side.dot(dir)) < 0.05 and strafe < 0.0):
				side = -side
			return (side + dir * 0.25).normalized() * dir.length()
	return dir
