extends SceneTree
## Tính sẵn khối va chạm của đá núi: tính lúc mở game mất hơn hai giây, trên điện thoại còn lâu hơn. Chạy lại khi đổi mẫu đá.
func _initialize() -> void:
	var src: Node = load(Arena.ENV + "rock_moss_set_01/rock_moss_set_01.gltf").instantiate()
	var kinds := src.find_children("*", "MeshInstance3D", true, false)
	for i in kinds.size():
		var c: ConvexPolygonShape3D = kinds[i].mesh.create_convex_shape(true, true)
		print("LƯU đá %d: %d điểm, lỗi %d" % [i, c.points.size(), ResourceSaver.save(c, "res://assets/env/rock_moss_set_01/va_cham_%d.res" % i)])
	src.free(); quit()
