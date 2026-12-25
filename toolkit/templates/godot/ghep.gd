extends SceneTree
## Ghép ảnh cạnh nhau: ghep.gd -- ra.png so_cot rong a.png b.png ...
func _initialize() -> void:
	var t := OS.get_cmdline_user_args()
	var cot := int(t[1])
	var rong := int(t[2])
	var ds: Array[Image] = []
	for f in t.slice(3):
		var a := Image.load_from_file(f)
		a.convert(Image.FORMAT_RGB8)
		a.resize(rong, roundi(float(a.get_height()) * rong / a.get_width()), Image.INTERPOLATE_LANCZOS)
		ds.append(a)
	var cao := ds[0].get_height()
	var hang := ceili(float(ds.size()) / cot)
	var ra := Image.create(cot * (rong + 6) - 6, hang * (cao + 6) - 6, false, Image.FORMAT_RGB8)
	for i in ds.size():
		ra.blit_rect(ds[i], Rect2i(0, 0, rong, cao), Vector2i((i % cot) * (rong + 6), (i / cot) * (cao + 6)))
	ra.save_png(t[0])
	quit()
