class_name Sword
## Thanh kiếm: lưỡi thép, chắn tay và núm đồng, tua ngọc. Chuôi ở gốc tọa độ, mũi hướng +Y.

static var _mesh: ArrayMesh

const LEN := 0.92


static func mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steel := Color(0.80, 0.86, 0.92)
	var gold := Color(0.78, 0.60, 0.28)
	var wrap := Color(0.13, 0.15, 0.24)
	var jade := Color(0.36, 0.66, 0.52)
	# lưỡi: tiết diện hình thoi, thon dần tới mũi
	_loft(st, [[0.105, 0.021, 0.0055], [0.70, 0.017, 0.0045], [0.86, 0.013, 0.0035], [LEN, 0.001, 0.0008]], 4, steel)
	# chắn tay cánh én, chuôi quấn vải, núm
	_loft(st, [[0.070, 0.020, 0.012], [0.080, 0.044, 0.014], [0.096, 0.052, 0.012], [0.110, 0.024, 0.011]], 8, gold)
	_loft(st, [[-0.105, 0.0135, 0.0115], [-0.02, 0.0155, 0.013], [0.072, 0.0135, 0.0115]], 8, wrap)
	_loft(st, [[-0.150, 0.004, 0.004], [-0.138, 0.021, 0.015], [-0.118, 0.022, 0.016], [-0.104, 0.013, 0.011]], 8, gold)
	_loft(st, [[-0.205, 0.004, 0.004], [-0.190, 0.010, 0.010], [-0.172, 0.010, 0.010], [-0.150, 0.002, 0.002]], 6, jade)
	st.generate_normals()
	st.generate_tangents()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.metallic = 0.35
	m.roughness = 0.28
	m.metallic_specular = 0.8
	m.emission_enabled = true
	m.emission = Color(0.35, 0.50, 0.70)
	m.emission_energy_multiplier = 0.12
	_mesh = st.commit()
	_mesh.surface_set_material(0, m)
	return _mesh


static var _board: ArrayMesh

## Phi kiếm cỡ lớn để đứng lên: dài 2,3 m, mũi hướng -Z, mặt trên ở y = 0, tâm dưới bàn chân.
static func board() -> ArrayMesh:
	if _board != null:
		return _board
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steel := Color(0.72, 0.84, 0.96)
	var gold := Color(0.80, 0.62, 0.30)
	_loft(st, [[-0.72, 0.150, 0.022], [0.75, 0.135, 0.020], [1.10, 0.095, 0.015], [1.34, 0.002, 0.002]], 4, steel)
	_loft(st, [[-0.70, 0.030, 0.026], [0.95, 0.018, 0.022]], 4, Color(0.95, 0.98, 1.0))
	_loft(st, [[-0.84, 0.05, 0.03], [-0.79, 0.21, 0.040], [-0.73, 0.235, 0.036], [-0.68, 0.150, 0.026]], 8, gold)
	_loft(st, [[-1.12, 0.032, 0.026], [-0.82, 0.036, 0.030]], 8, Color(0.13, 0.15, 0.24))
	_loft(st, [[-1.20, 0.012, 0.012], [-1.17, 0.052, 0.036], [-1.12, 0.050, 0.034], [-1.10, 0.030, 0.026]], 8, gold)
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.25
	m.metallic = 0.3
	m.emission_enabled = true
	m.emission = Color(0.30, 0.55, 0.95)
	m.emission_energy_multiplier = 0.45
	_board = st.commit()
	_board.surface_set_material(0, m)
	return _board


## Nối các vành [cao, nửa rộng, nửa dày] thành khối.
static func _loft(st: SurfaceTool, rows: Array, n: int, c: Color) -> void:
	st.set_color(c)
	st.set_smooth_group(-1)
	for r in rows.size() - 1:
		for i in n:
			var q: Array[Vector3] = []
			for k: Array in [[r, i], [r, i + 1], [r + 1, i + 1], [r + 1, i]]:
				var a: float = TAU * k[1] / n
				var v: Array = rows[k[0]]
				q.append(Vector3(cos(a) * v[1], v[0], sin(a) * v[2]))
			for j: int in [0, 1, 2, 0, 2, 3]:
				st.set_uv(Vector2(0, q[j].y))
				st.add_vertex(q[j])
