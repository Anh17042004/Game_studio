extends SceneTree
## xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --audio-driver Dummy -s tests/chup.gd -- ra=docs/anh luc=0,30,120
## Chụp đủ: màn chờ, trong trận, thắng, thua. Tự mở ảnh ra xem.

func _initialize() -> void:
	_chay()


func _chay() -> void:
	var ra := "docs/anh"
	var luc: PackedStringArray = ["0", "30"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("ra="):
			ra = a.substr(3)
		if a.begins_with("luc="):
			luc = a.substr(4).split(",")
	DirAccess.make_dir_recursive_absolute(ra)
	var tran: Node = load("res://tran.tscn").instantiate()
	root.add_child(tran)
	await process_frame
	for moc in luc:
		var toi := float(moc)
		if toi > 0.0 and not tran.dang_choi and tran.ket_qua == "":
			tran.bat_dau()
		RenderingServer.render_loop_enabled = false
		while tran.dang_choi and tran.gio < toi:
			await physics_frame
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var ten := "%s/%03d.png" % [ra, int(toi)]
		root.get_texture().get_image().save_png(ten)
		print("ẢNH | %s | lệnh vẽ %d | tam giác %d" % [ten, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	quit()
