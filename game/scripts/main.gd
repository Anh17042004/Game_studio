extends Node2D
## Nối các phần lại: luật chơi (World) -> hình (View) + giao diện (Hud) + âm thanh (Sfx).

var world: World
var me: Fighter
var view := View.new()
var hud := Hud.new()
var sfx := Sfx.new()
var cam := Camera2D.new()


func _ready() -> void:
	add_child(sfx)
	view.sfx = sfx
	add_child(view)
	add_child(cam)
	cam.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.start_pressed.connect(func() -> void: new_match(false))
	new_match(true)


## demo = true: máy tự đấu làm nền cho màn hình bắt đầu.
func new_match(demo: bool, seed_value := -1) -> void:
	world = World.new()
	world.setup(seed_value if seed_value >= 0 else randi() % 1000000, demo)
	me = world.fighters[0]
	hud.screen = "menu" if demo else "play"
	hud.paused = false
	sfx.muted = demo
	sfx.channel_on(false)
	view.reset(world, me)
	hud.reset(world, me)
	cam.position = me.pos


func _physics_process(dt: float) -> void:
	if hud.paused:
		return
	if me.brain == null and me.alive:
		hud.feed_input()
	world.step(dt)
	for ev in world.events:
		view.handle(ev)
		hud.handle(ev)
	world.events.clear()
	if hud.screen == "play" and (not me.alive or world.over):
		hud.screen = "over"
		sfx.play("win" if me.place == 1 else "lose", 0.0, -2.0)
	if hud.screen == "menu" and world.over:
		new_match(true)


func _process(dt: float) -> void:
	var target := me.pos
	if not me.alive:
		# Hết mạng thì theo dõi người còn sống gần nhất.
		var best := INF
		for f in world.fighters:
			if f.alive and f.pos.distance_to(cam.position) < best:
				best = f.pos.distance_to(cam.position)
				target = f.pos
	cam.position = cam.position.lerp(target, 1.0 - exp(-7.0 * dt))
	cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * view.shake


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and hud.screen == "play" and me != null and me.alive:
		hud.paused = true
