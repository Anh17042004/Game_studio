extends SceneTree
## Gộp mọi hình trong art_src/ thành một tấm art/atlas.png và ghi vị trí vào scripts/atlas.gd.
## Sửa hình xong thì chạy: godot --headless --path game -s tests/build_atlas.gd rồi --import
## File bắt đầu bằng "_" là ảnh lớn, xuất riêng.
const WIDTH := 2048
const PAD := 4


func _initialize() -> void:
	var list: Array[Dictionary] = []
	for file in DirAccess.get_files_at("res://art_src"):
		if not file.ends_with(".svg"):
			continue
		var img := Image.new()
		if img.load_svg_from_string(FileAccess.get_file_as_string("res://art_src/" + file)) != OK or img.is_empty():
			push_error("Hỏng hình: " + file)
			quit(1)
			return
		img.convert(Image.FORMAT_RGBA8)
		var id := file.get_basename()
		if id.begins_with("_"):
			img.save_png("res://art/%s.png" % id.substr(1))
		else:
			img.fix_alpha_edges()
			list.append({"id": id, "img": img})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["img"].get_height() > b["img"].get_height())
	var x := PAD
	var y := PAD
	var row := 0
	for s in list:
		var w: int = s["img"].get_width()
		if x + w + PAD > WIDTH:
			x = PAD
			y += row + PAD * 2
			row = 0
		s["at"] = Vector2i(x, y)
		x += w + PAD * 2
		row = maxi(row, s["img"].get_height())
	var height := nearest_po2(y + row + PAD)
	var atlas := Image.create_empty(WIDTH, height, false, Image.FORMAT_RGBA8)
	var code := "class_name Atlas\n## File tự sinh bởi tests/build_atlas.gd, đừng sửa tay.\n\nconst R := {\n"
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["id"] < b["id"])
	for s in list:
		var img: Image = s["img"]
		atlas.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), s["at"])
		code += "\t\"%s\": Rect2(%d, %d, %d, %d),\n" % [s["id"], s["at"].x, s["at"].y, img.get_width(), img.get_height()]
	atlas.save_png("res://art/atlas.png")
	var f := FileAccess.open("res://scripts/atlas.gd", FileAccess.WRITE)
	f.store_string(code + "}\n")
	f.close()
	print("ATLAS %d hình, %dx%d" % [list.size(), WIDTH, height])
	quit()
