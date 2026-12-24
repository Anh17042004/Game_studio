extends SceneTree
## Nướng mẫu đá quét thật (Poly Haven, CC0) thành khối nhẹ và ảnh có nét cọ, lưu vào assets/env/da/.
## Chạy cần màn hình: godot --path game3d -s tools/nuong_da.gd -- <thư mục chứa các mẫu gltf 1k>
const LIST := [
	["namaqualand_cliff_01", "vach_khoi", {"": 800}],
	["mountainside", "vach_lop", {"": 1500}],
	["rock_moss_set_01", "tang", {"rock01": 520, "rock02": 480, "rock04": 480, "rock05": 520, "rock06": 460}]]
const OUT := "res://assets/env/da/"
## Lọc Kuwahara: mỗi điểm lấy màu trung bình của góc phần tư phẳng nhất, nên mảng màu gọn lại mà cạnh vẫn sắc.
const BRUSH := "shader_type canvas_item;
uniform sampler2D ao;
uniform float R = 5.0;
void fragment() {
	vec3 best = vec3(0.0); float low = 9.0;
	for (int q = 0; q < 4; q++) {
		vec2 s = vec2(q % 2 == 0 ? 1.0 : -1.0, q < 2 ? 1.0 : -1.0); vec3 m = vec3(0.0), m2 = vec3(0.0);
		for (float i = 0.0; i <= R; i += 1.0) for (float j = 0.0; j <= R; j += 1.0) { vec3 c = textureLod(TEXTURE, UV + s * vec2(i, j) * TEXTURE_PIXEL_SIZE, 0.0).rgb; m += c; m2 += c * c; }
		float n = (R + 1.0) * (R + 1.0); m /= n; vec3 v = abs(m2 / n - m * m); float e = v.r + v.g + v.b;
		if (e < low) { low = e; best = m; }
	}
	COLOR = vec4(best * mix(0.45, 1.0, smoothstep(0.15, 0.85, textureLod(ao, UV, 0.0).r)), 1.0);
}"


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	for e: Array in LIST:
		var dir := "%s/%s/" % [from, e[0]]
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		doc.append_from_file(dir + e[0] + ".gltf", st)
		var g: Node = doc.generate_scene(st)
		for m: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
			for k: String in e[2]:
				if k == "" or String(m.name).ends_with(k):
					_bake(m.mesh, e[1] + ("_" + k.trim_prefix("rock0") if k != "" else ""), e[2][k])
		g.free()
		await _paint(dir + "textures/" + e[0], e[1])
	quit()


## Rút mặt còn khoảng want, bỏ đỉnh thừa, dời tâm về giữa khối rồi thêm các bậc nhẹ hơn cho lúc ở xa.
func _bake(src: Mesh, n: String, want: int) -> void:
	var a := src.surface_get_arrays(0)
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, 25.0, [])
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for l in im.get_surface_lod_count(0):
		var q := im.get_surface_lod_indices(0, l)
		if absf(q.size() / 3.0 - want) < absf(ix.size() / 3.0 - want):
			ix = q
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var mid := src.get_aabb().get_center()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in ix:
		tool.set_normal(N[i])
		tool.set_uv(U[i])
		tool.add_vertex(V[i] - mid)
	tool.index()
	tool.generate_tangents()
	var out := ImporterMesh.new()
	out.add_surface(Mesh.PRIMITIVE_TRIANGLES, tool.commit_to_arrays())
	out.generate_lods(60.0, 25.0, [])
	var mesh := out.get_mesh()
	ResourceSaver.save(mesh, OUT + n + ".res", ResourceSaver.FLAG_COMPRESS)
	print("ĐO %s: %d mặt, %d bậc xa, cỡ %s" % [n, ix.size() / 3, out.get_surface_lod_count(0), mesh.get_aabb().size.snappedf(0.1)])


func _paint(p: String, n: String) -> void:
	var img := Image.load_from_file(p + "_diff_1k.jpg")
	var shade := p + "_arm_1k.jpg"
	var ao := Image.load_from_file(shade) if FileAccess.file_exists(shade) else null
	if ao == null:
		ao = Image.create(4, 4, false, Image.FORMAT_RGB8)
		ao.fill(Color.WHITE)
	var vp := SubViewport.new()
	vp.size = img.get_size()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var r := TextureRect.new()
	r.texture = ImageTexture.create_from_image(img)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = BRUSH
	m.set_shader_parameter("ao", ImageTexture.create_from_image(ao))
	r.material = m
	vp.add_child(r)
	root.add_child(vp)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var o := vp.get_texture().get_image()
	o.convert(Image.FORMAT_RGB8)
	o.save_jpg(OUT + n + "_mau.jpg", 0.9)
	var nor := Image.load_from_file(p + "_nor_gl_1k.jpg")
	nor.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	nor.save_jpg(OUT + n + "_noi.jpg", 0.92)
	vp.queue_free()
