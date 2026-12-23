class_name World
extends RefCounted
## Toàn bộ luật chơi. Không vẽ gì ở đây: phần hình đọc `events` và trạng thái để hiển thị.

const SIZE := 3200.0
const BODY := 20.0
const AIM_RANGE := 460.0

var rng := RandomNumberGenerator.new()
var fighters: Array[Fighter] = []
var rocks: Array[Dictionary] = []
var items: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var areas: Array[Dictionary] = []
var events: Array[Dictionary] = []
var time := 0.0
var bot_count := GameData.BOT_COUNT
var over := false
var winner: Fighter = null
var stats := {"casts": {}, "breaks": 0, "interrupts": 0, "zone_deaths": 0}

var stage := 0
var stage_t := 0.0
var shrinking := false
var zone_c := Vector2(SIZE, SIZE) / 2.0
var zone_r := 2300.0
var from_c := zone_c
var from_r := zone_r
var next_c := zone_c
var next_r := 0.0


func setup(seed_value: int, player_is_bot := false) -> void:
	rng.seed = seed_value
	var mid := Vector2(SIZE, SIZE) / 2.0
	var count := bot_count + 1
	var spin := rng.randf() * TAU
	var names := GameData.BOT_NAMES.duplicate()
	for i in range(names.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: String = names[i]
		names[i] = names[j]
		names[j] = tmp
	for i in count:
		var f := Fighter.new()
		f.id = i
		f.is_player = i == 0
		f.name = "Bạn" if i == 0 else names[(i - 1) % names.size()]
		f.color = Color("f4f1e6") if i == 0 else Color.from_hsv(fmod(0.02 + i * 0.17, 1.0), 0.5, 0.72)
		f.pos = mid + Vector2.RIGHT.rotated(spin + TAU * i / count) * 1350.0
		f.facing = (mid - f.pos).normalized()
		if i > 0 or player_is_bot:
			f.brain = Bot.new()
		fighters.append(f)

	for i in 60:
		for attempt in 20:
			var p := Vector2(rng.randf_range(90, SIZE - 90), rng.randf_range(90, SIZE - 90))
			var r := rng.randf_range(28, 62)
			var ok := true
			for f in fighters:
				ok = ok and p.distance_to(f.pos) > r + 110.0
			for o in rocks:
				ok = ok and p.distance_to(o["p"]) > r + o["r"] + 60.0
			if ok:
				rocks.append({"p": p, "r": r})
				break

	var t_ids := GameData.TREASURES.keys()
	var m_ids := GameData.MANUALS.keys()
	# Ai cũng có một pháp bảo và một bí kíp gần chỗ xuất phát, để trận nào cũng công bằng.
	for f in fighters:
		add_item("treasure", t_ids[rng.randi() % t_ids.size()], free_spot(f.pos, 170, 330))
		add_item("manual", m_ids[rng.randi() % 3], free_spot(f.pos, 200, 380))
		for k in 3:
			add_item("stone", "", free_spot(f.pos, 80, 400))
	for i in 12:
		add_item("treasure", t_ids[i % t_ids.size()], free_spot(mid, 0, 1350))
	for i in 9:
		add_item("manual", m_ids[i % 3], free_spot(mid, 0, 1350))
	for i in 60:
		add_item("stone", "", free_spot(mid, 0, 1500))
	for i in 18:
		add_item("pill", "", free_spot(mid, 0, 1450))
	_plan_zone()


func add_item(kind: String, id: String, p: Vector2) -> void:
	items.append({"kind": kind, "id": id, "p": p, "born": time})


func free_spot(c: Vector2, rmin: float, rmax: float) -> Vector2:
	var p := c
	for attempt in 30:
		p = clamp_map(c + Vector2.RIGHT.rotated(rng.randf() * TAU) * sqrt(rng.randf_range(rmin * rmin, rmax * rmax)))
		var ok := true
		for r in rocks:
			ok = ok and p.distance_to(r["p"]) > r["r"] + 26.0
		if ok:
			break
	return p


func clamp_map(p: Vector2) -> Vector2:
	return p.clamp(Vector2(30, 30), Vector2(SIZE - 30, SIZE - 30))


func alive_count() -> int:
	var n := 0
	for f in fighters:
		n += 1 if f.alive else 0
	return n


func nearest_enemy(f: Fighter, reach: float) -> Fighter:
	var best: Fighter = null
	var d := reach
	for o in fighters:
		if o != f and o.alive and f.pos.distance_to(o.pos) < d:
			d = f.pos.distance_to(o.pos)
			best = o
	return best


## Món đồ đang đứng cạnh mà ô chứa đã có món khác (cần bấm nút Đổi).
func swap_candidate(f: Fighter) -> Dictionary:
	for it in items:
		if f.pos.distance_to(it["p"]) < 48.0:
			if it["kind"] == "treasure" and f.treasure != "" and f.treasure != it["id"]:
				return it
			if it["kind"] == "manual" and f.manual != "" and f.manual != it["id"]:
				return it
	return {}


func step(dt: float) -> void:
	if over:
		return
	time += dt
	_step_zone(dt)
	for f in fighters:
		if f.alive and not over:
			if f.brain != null:
				f.brain.think(self, f, dt)
			_step_fighter(f, dt)
			f.in_skill = false
			f.in_dash = false
			f.in_break = false
			f.in_swap = false
	_collide()
	_step_shots(dt)
	_step_areas(dt)


# ---------- Kết giới ----------

func _plan_zone() -> void:
	from_c = zone_c
	from_r = zone_r
	if stage < GameData.ZONES.size():
		next_r = GameData.ZONES[stage]["r"]
		var room := minf(maxf(from_r - next_r, 0.0), 420.0) * 0.6
		next_c = from_c + Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf() * room


func zone_left() -> float:
	if stage >= GameData.ZONES.size():
		return 0.0
	var z: Dictionary = GameData.ZONES[stage]
	return (z["shrink"] if shrinking else z["wait"]) - stage_t


func zone_dps() -> float:
	return GameData.ZONES[mini(stage, GameData.ZONES.size() - 1)]["dps"]


func _step_zone(dt: float) -> void:
	if stage >= GameData.ZONES.size():
		return
	stage_t += dt
	if shrinking:
		var k := clampf(stage_t / GameData.ZONES[stage]["shrink"], 0.0, 1.0)
		zone_c = from_c.lerp(next_c, k)
		zone_r = lerpf(from_r, next_r, k)
	if zone_left() <= 0.0:
		stage_t = 0.0
		if shrinking:
			stage += 1
			_plan_zone()
		else:
			events.append({"e": "zone"})
		shrinking = not shrinking


# ---------- Tu sĩ ----------

func _step_fighter(f: Fighter, dt: float) -> void:
	f.cd_palm = maxf(f.cd_palm - dt, 0.0)
	f.cd_skill = maxf(f.cd_skill - dt, 0.0)
	f.cd_dash = maxf(f.cd_dash - dt, 0.0)
	f.dash_t = maxf(f.dash_t - dt, 0.0)
	f.slow_t = maxf(f.slow_t - dt, 0.0)
	f.stun_t = maxf(f.stun_t - dt, 0.0)
	f.haste_t = maxf(f.haste_t - dt, 0.0)
	f.shield_t = maxf(f.shield_t - dt, 0.0)
	f.flash = maxf(f.flash - dt, 0.0)
	f.since_hit += dt
	if f.shield_t <= 0.0:
		f.shield = 0.0
	if f.burn_t > 0.0:
		f.burn_t -= dt
		damage(f, 5.0 * dt, f.burn_src, "dot")
	if f.alive and f.pos.distance_to(zone_c) > zone_r:
		damage(f, zone_dps() * dt, null, "zone")
	if not f.alive or over:
		return
	if f.since_hit > 5.0:
		f.hp = minf(f.hp + f.max_hp() * 0.025 * dt, f.max_hp())

	f.vel = Vector2.ZERO
	if f.stun_t <= 0.0:
		if f.channel >= 0.0:
			_step_channel(f, dt)
		else:
			_step_actions(f)
	f.pos += (f.vel + f.knock) * dt
	f.knock *= exp(-7.0 * dt)
	_pickup(f)


func _step_channel(f: Fighter, dt: float) -> void:
	f.channel += dt
	# 0,35 giây đầu bỏ qua di chuyển, để người chơi kịp thả cần điều khiển.
	if f.channel > 0.35 and (f.in_move.length() > 0.3 or f.in_dash):
		f.channel = -1.0
		events.append({"e": "break_fail", "f": f, "why": "Đã hủy đột phá"})
	elif f.channel >= GameData.BREAK_TIME:
		f.channel = -1.0
		f.stones -= f.break_cost()
		f.realm += 1
		f.hp = minf(f.hp + f.max_hp() * 0.45, f.max_hp())
		stats["breaks"] += 1
		events.append({"e": "break_ok", "f": f, "p": f.pos})


func _step_actions(f: Fighter) -> void:
	var move := f.in_move.limit_length(1.0)
	if f.in_break and f.can_break():
		f.channel = 0.0
		events.append({"e": "break_start", "f": f, "p": f.pos})
		return
	if f.in_dash and f.cd_dash <= 0.0:
		f.cd_dash = GameData.DASH_COOLDOWN
		f.dash_t = 0.18
		f.dash_dir = move.normalized() if move.length() > 0.2 else f.facing
		events.append({"e": "dash", "f": f, "p": f.pos})
	if f.dash_t > 0.0:
		f.vel = f.dash_dir * 850.0
	else:
		var speed := GameData.PLAYER_SPEED if f.is_player else GameData.BOT_SPEED
		speed *= 0.5 if f.slow_t > 0.0 else 1.0
		speed *= 1.4 if f.haste_t > 0.0 else 1.0
		f.vel = move * speed
	if move.length() > 0.2 and f.cd_palm <= 0.15:
		f.facing = move.normalized()
	if f.in_swap:
		_swap(f)
	if f.in_skill and f.treasure != "" and f.cd_skill <= 0.0:
		_cast(f)
	elif f.in_attack and f.cd_palm <= 0.0:
		_palm(f)


func _aim(f: Fighter, speed: float) -> Vector2:
	var t := nearest_enemy(f, AIM_RANGE)
	var dir := f.facing
	if t != null:
		var lead := t.vel * (f.pos.distance_to(t.pos) / speed) * 0.7
		if t.dash_t > 0.0:
			lead = Vector2.ZERO
		dir = (t.pos + lead - f.pos).normalized()
		if f.brain != null:
			dir = dir.rotated(rng.randfn(0.0, f.brain.error))
	f.facing = dir
	return dir


func _palm(f: Fighter) -> void:
	f.cd_palm = GameData.PALM_COOLDOWN * (0.8 if f.manual == "loi" else 1.0)
	var dir := _aim(f, 640.0)
	_shoot(f, dir, 640.0, {"kind": "palm", "dmg": GameData.PALM_DAMAGE, "r": 13.0, "life": 0.62})
	events.append({"e": "palm", "f": f, "p": f.pos})


func _shoot(f: Fighter, dir: Vector2, speed: float, extra: Dictionary) -> void:
	var s := {
		"kind": "palm", "p": f.pos + dir * 26.0, "v": dir * speed, "r": 12.0, "dmg": 10.0, "life": 0.7,
		"owner": f, "elem": f.manual, "pierce": false, "homing": false, "boom": 0.0, "hits": [],
	}
	s.merge(extra, true)
	s["dmg"] *= f.power()
	shots.append(s)


func _cast(f: Fighter) -> void:
	var key := f.skill()
	f.cd_skill = GameData.SKILL_COOLDOWN[f.treasure]
	f.cd_palm = maxf(f.cd_palm, 0.25)
	stats["casts"][key] = stats["casts"].get(key, 0) + 1
	events.append({"e": "cast", "f": f, "p": f.pos, "key": key})
	match f.treasure:
		"kiem":
			var dir := _aim(f, 700.0)
			var n: int = {"": 5, "hoa": 5, "bang": 7, "loi": 6}[f.manual]
			for i in n:
				var a := (i - (n - 1) / 2.0) * (0.3 if f.manual == "loi" else 0.15)
				_shoot(f, dir.rotated(a), 520.0 if f.manual == "loi" else 700.0, {
					"kind": "sword", "dmg": 6.5 if f.manual == "loi" else 11.0, "r": 11.0,
					"life": 1.3 if f.manual == "loi" else 0.75, "pierce": f.manual == "bang",
					"homing": f.manual == "loi", "boom": 75.0 if f.manual == "hoa" else 0.0,
				})
		"holo":
			var t := nearest_enemy(f, AIM_RANGE)
			var at := f.pos + f.facing * 300.0
			if t != null:
				at = t.pos + t.vel * 0.3
				if f.brain != null:
					at += Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf() * 50.0
				f.facing = (at - f.pos).normalized()
			at = clamp_map(f.pos + (at - f.pos).limit_length(420.0))
			var r: float = {"": 130.0, "hoa": 135.0, "bang": 145.0, "loi": 155.0}[f.manual]
			var life: float = {"": 0.6, "hoa": 4.0, "bang": 3.5, "loi": 3.0}[f.manual]
			areas.append({"p": at, "from": f.pos, "r": r, "t": -0.45, "life": life, "owner": f,
				"elem": f.manual, "tick": 0.0, "power": f.power()})
		"chuong":
			_bell(f)
		"an":
			var fast := f.manual == "loi"
			var v := 860.0 if fast else 560.0
			_shoot(f, _aim(f, v), v, {
				"kind": "seal", "dmg": 26.0 if f.manual == "hoa" else 30.0, "r": 40.0, "life": 0.55 if fast else 0.8,
				"pierce": f.manual != "hoa", "boom": 130.0 if f.manual == "hoa" else 0.0,
			})


func _bell(f: Fighter) -> void:
	var r: float = {"": 150.0, "hoa": 225.0, "bang": 200.0, "loi": 200.0}[f.manual]
	var dmg: float = {"": 18.0, "hoa": 34.0, "bang": 24.0, "loi": 28.0}[f.manual]
	events.append({"e": "ring", "p": f.pos, "r": r, "elem": f.manual})
	if f.manual == "" or f.manual == "bang":
		f.shield = 35.0 * f.power()
		f.shield_t = 4.0
	if f.manual == "loi":
		f.haste_t = 3.0
	for o in fighters:
		if o != f and o.alive and o.pos.distance_to(f.pos) < r + BODY:
			var dir := (o.pos - f.pos).normalized()
			damage(o, dmg * f.power(), f, "skill")
			match f.manual:
				"":
					o.knock = dir * 700.0
				"hoa":
					_ignite(o, f, 3.0)
				"bang":
					o.stun_t = maxf(o.stun_t, 1.1)
				"loi":
					o.stun_t = maxf(o.stun_t, 0.5)
					o.knock = dir * 420.0


func _ignite(o: Fighter, src: Fighter, seconds: float) -> void:
	o.burn_t = maxf(o.burn_t, seconds)
	o.burn_src = src


func damage(f: Fighter, amount: float, src: Fighter, kind: String) -> void:
	if not f.alive or over:
		return
	var direct := kind != "dot" and kind != "zone"
	if direct and f.channel >= 0.0:
		amount *= 1.5
		f.channel = -1.0
		stats["interrupts"] += 1
		events.append({"e": "break_fail", "f": f, "why": "Bị đánh gián đoạn!"})
	if kind != "zone" and f.shield > 0.0:
		var absorbed := minf(f.shield, amount)
		f.shield -= absorbed
		amount -= absorbed
	f.hp -= amount
	f.since_hit = 0.0
	if direct:
		f.flash = 0.12
		events.append({"e": "hit", "f": f, "src": src, "p": f.pos, "n": amount})
	else:
		f.dot_acc += amount
		if f.dot_acc >= 5.0:
			events.append({"e": "dot", "f": f, "src": src, "p": f.pos, "n": f.dot_acc, "zone": kind == "zone"})
			f.dot_acc = 0.0
	if f.hp <= 0.0:
		_die(f, src, kind)


func _die(f: Fighter, src: Fighter, kind: String) -> void:
	f.hp = 0.0
	f.place = alive_count()
	f.alive = false
	f.channel = -1.0
	if kind == "zone":
		stats["zone_deaths"] += 1
	if src != null and src != f:
		src.kills += 1
		if src.alive:
			src.hp = minf(src.hp + src.max_hp() * 0.2, src.max_hp())
	events.append({"e": "death", "f": f, "src": src, "p": f.pos, "zone": kind == "zone"})
	for i in mini(f.stones + 3, 10):
		add_item("stone", "", free_spot(f.pos, 10, 90))
	add_item("pill", "", free_spot(f.pos, 10, 60))
	if f.treasure != "":
		add_item("treasure", f.treasure, free_spot(f.pos, 30, 80))
	if f.manual != "":
		add_item("manual", f.manual, free_spot(f.pos, 30, 80))
	if alive_count() <= 1:
		over = true
		for o in fighters:
			if o.alive:
				winner = o
				o.place = 1
		events.append({"e": "over"})


# ---------- Nhặt đồ ----------

func _pickup(f: Fighter) -> void:
	for i in range(items.size() - 1, -1, -1):
		var it := items[i]
		var d := f.pos.distance_to(it["p"])
		if d > 60.0:
			continue
		var took := false
		match it["kind"]:
			"stone":
				if d < 60.0:
					f.stones += 1
					took = true
			"pill":
				if d < 42.0 and f.hp < f.max_hp() - 1.0:
					f.hp = minf(f.hp + f.max_hp() * 0.35, f.max_hp())
					took = true
			"treasure":
				if d < 42.0 and f.treasure == "":
					f.treasure = it["id"]
					took = true
			"manual":
				if d < 42.0 and f.manual == "":
					f.manual = it["id"]
					took = true
		if took:
			items.remove_at(i)
			events.append({"e": "pickup", "f": f, "p": it["p"], "kind": it["kind"], "id": it["id"]})


func _swap(f: Fighter) -> void:
	var it := swap_candidate(f)
	if it.is_empty():
		return
	var old := f.treasure if it["kind"] == "treasure" else f.manual
	if it["kind"] == "treasure":
		f.treasure = it["id"]
	else:
		f.manual = it["id"]
	items.erase(it)
	add_item(it["kind"], old, it["p"])
	events.append({"e": "pickup", "f": f, "p": it["p"], "kind": it["kind"], "id": it["id"]})


# ---------- Va chạm, đạn, vùng chiêu ----------

func _collide() -> void:
	for f in fighters:
		if not f.alive:
			continue
		for o in fighters:
			if o.id > f.id and o.alive:
				var d := o.pos - f.pos
				if d.length() < BODY * 2.0 and d.length() > 0.01:
					var push := d.normalized() * (BODY * 2.0 - d.length()) * 0.5
					f.pos -= push
					o.pos += push
		for r in rocks:
			var away: Vector2 = f.pos - r["p"]
			var need: float = r["r"] + BODY
			if away.length() < need:
				f.pos = r["p"] + (away.normalized() if away.length() > 0.01 else Vector2.UP) * need
		f.pos = clamp_map(f.pos)


func _step_shots(dt: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var s := shots[i]
		s["life"] -= dt
		if s["homing"]:
			var t := _shot_target(s)
			if t != null:
				var v: Vector2 = s["v"]
				var want := v.angle_to(t.pos - s["p"])
				s["v"] = v.rotated(clampf(want, -4.5 * dt, 4.5 * dt))
		s["p"] += s["v"] * dt
		var dead: bool = s["life"] <= 0.0
		for r in rocks:
			if (s["p"] as Vector2).distance_to(r["p"]) < r["r"]:
				dead = true
		if not dead:
			for f in fighters:
				if f.alive and f != s["owner"] and not s["hits"].has(f.id) and f.pos.distance_to(s["p"]) < BODY + s["r"]:
					s["hits"].append(f.id)
					damage(f, s["dmg"] * (1.15 if s["elem"] == "loi" else 1.0), s["owner"], s["kind"])
					if s["elem"] == "hoa":
						_ignite(f, s["owner"], 1.5)
					elif s["elem"] == "bang":
						f.slow_t = maxf(f.slow_t, 1.6 if s["kind"] == "sword" else 0.6)
					if s["kind"] == "seal":
						f.knock = (s["v"] as Vector2).normalized() * 560.0
						if s["elem"] == "bang":
							f.stun_t = maxf(f.stun_t, 0.8)
						elif s["elem"] == "loi":
							f.stun_t = maxf(f.stun_t, 0.5)
					if not s["pierce"]:
						dead = true
						break
		if dead:
			if s["boom"] > 0.0:
				_boom(s)
			else:
				events.append({"e": "fizzle", "p": s["p"], "elem": s["elem"]})
			shots.remove_at(i)


func _shot_target(s: Dictionary) -> Fighter:
	var best: Fighter = null
	var d := 380.0
	for f in fighters:
		if f.alive and f != s["owner"] and f.pos.distance_to(s["p"]) < d:
			d = f.pos.distance_to(s["p"])
			best = f
	return best


func _boom(s: Dictionary) -> void:
	events.append({"e": "boom", "p": s["p"], "r": s["boom"], "elem": s["elem"]})
	for f in fighters:
		if f.alive and f != s["owner"] and not s["hits"].has(f.id) and f.pos.distance_to(s["p"]) < s["boom"] + BODY:
			damage(f, s["dmg"] * 0.5, s["owner"], "skill")
			_ignite(f, s["owner"], 1.5)


func _step_areas(dt: float) -> void:
	for i in range(areas.size() - 1, -1, -1):
		var a := areas[i]
		var before: float = a["t"]
		a["t"] += dt
		if a["t"] < 0.0:
			continue
		if before < 0.0:
			events.append({"e": "land", "p": a["p"], "r": a["r"], "elem": a["elem"]})
		if a["t"] >= a["life"]:
			areas.remove_at(i)
			continue
		a["tick"] -= dt
		var tick: bool = a["tick"] <= 0.0
		var own: Fighter = a["owner"]
		var inside: Array[Fighter] = []
		for f in fighters:
			if f.alive and f != own and f.pos.distance_to(a["p"]) < a["r"] + BODY * 0.5:
				inside.append(f)
		match a["elem"]:
			"":
				if tick:
					a["tick"] = 99.0
					for f in inside:
						damage(f, 22.0 * a["power"], own, "skill")
						f.stun_t = maxf(f.stun_t, 0.35)
				for f in inside:
					f.pos = f.pos.move_toward(a["p"], 320.0 * dt)
			"hoa":
				for f in inside:
					damage(f, 15.0 * a["power"] * dt, own, "dot")
					_ignite(f, own, 0.8)
			"bang":
				for f in inside:
					f.slow_t = maxf(f.slow_t, 0.4)
				if tick:
					a["tick"] = 0.7
					for f in inside:
						damage(f, 8.0 * a["power"], own, "skill")
			"loi":
				if tick:
					a["tick"] = 0.33
					var at: Vector2 = a["p"] + Vector2.RIGHT.rotated(rng.randf() * TAU) * sqrt(rng.randf()) * a["r"]
					if not inside.is_empty() and rng.randf() < 0.65:
						at = inside[rng.randi() % inside.size()].pos + Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, 30))
					events.append({"e": "strike", "p": at})
					for f in fighters:
						if f.alive and f != own and f.pos.distance_to(at) < 48.0 + BODY:
							damage(f, 9.0 * a["power"], own, "skill")
