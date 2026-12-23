extends SceneTree
## Chụp nhân vật nhiều góc và động tác: -s tools/turntable.gd -- ảnh.png
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	var w := Node3D.new(); root.add_child(w)
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; w.add_child(we)
	var sky := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = load("res://assets/env/sky/kloofendal_misty_morning_puresky.hdr"); sky.sky_material = pm; e.sky = sky
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.30, 0.33, 0.35); e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_sky_contribution = 1.0; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ambient_light_energy = 0.55; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 0.62
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.7, 0.7, 0); sun.light_color = Color(1, 0.95, 0.88); sun.light_energy = 1.1; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 12; w.add_child(sun)
	var F := ["bach_y", "thanh_y", "hac_y"]
	var poses := [["Idle", 0.5, 0.25], ["Idle", 0.5, 0.0], ["Idle", 0.5, -0.25], ["Jog_Fwd", 0.2, PI * 0.72], ["Sprint", 0.15, PI * 0.8], ["Spell_Simple_Shoot", 0.15, PI * 0.9]]
	for i in poses.size():
		var h: Node3D = load("res://assets/hero/%s.scn" % F[i % 3]).instantiate(); w.add_child(h)
		h.position.x = (i - 2.5) * 1.15; h.scale = Vector3(0.93, 1.04, 0.93); h.rotation.y = poses[i][2]
		var ap: AnimationPlayer = h.get_node("Anim"); ap.play(poses[i][0]); ap.seek(poses[i][1], true); ap.pause()
		if i in [3, 4]:
			for m in h.find_children("*", "MeshInstance3D"): m.set_instance_shader_parameter("sway", Vector3(0, 0, -5))
	var c := Camera3D.new(); w.add_child(c); c.position = Vector3(0, 1.15, 5.4); c.fov = 40
	c.look_at(Vector3(0, 0.95, 0))
	await create_timer(0.5).timeout; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	for k in 3: w.get_child(2 + k).position.x = -2.3 + k * 0.55
	c.position = Vector3(-1.75, 1.72, 1.55); c.look_at(Vector3(-1.75, 1.62, 0)); c.fov = 38
	await create_timer(0.3).timeout; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].replace(".png", "_gan.png")); quit()
