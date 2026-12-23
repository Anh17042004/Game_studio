extends SceneTree
## Xem nhân vật ở nhiều động tác: -- tên ảnh.png
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	var a := OS.get_cmdline_user_args()
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; root.add_child(we)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.40, 0.44, 0.47); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.92, 0.95, 1.0); e.ambient_light_energy = 0.62
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.7, 0.6, 0); sun.light_energy = 0.9; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 15; root.add_child(sun)
	var L := [["Idle", 0.5, 0.0], ["Idle", 0.5, PI], ["Walk", 0.3, 0.6], ["Jog_Fwd", 0.15, 0.5], ["Sprint", 0.15, PI * 0.8], ["Sprint", 0.3, PI * 0.5],
		["Jump", 0.2, 0.5], ["Spell_Simple_Shoot", 0.2, 0.4], ["Spell_Simple_Shoot", 0.2, PI * 0.9], ["Sword_Regular_A", 0.35, 0.3], ["Roll", 0.4, PI * 0.5], ["Hit_Chest", 0.15, 0.2]]
	for i in L.size():
		var h: Node3D = load("res://assets/hero/%s.scn" % a[0]).instantiate(); root.add_child(h)
		h.position = Vector3((i % 6 - 2.5) * 1.45, 0 if i >= 6 else 2.15, 0); h.rotation.y = L[i][2]
		var p: AnimationPlayer = h.get_node("Anim"); p.play(L[i][0]); p.seek(L[i][1], true); p.pause()
	var c := Camera3D.new(); root.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 4.5; c.position = Vector3(0, 2.02, 6)
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[1]); quit()
