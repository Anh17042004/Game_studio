class_name Arena
extends Node3D
## Bãi tập: địa hình, núi đá, thông, cỏ, cổng, hình nhân, cùng chiêu và hiệu ứng.

const ENV := "res://assets/env/"
const SIZE := 240.0
const CELL := 2.0
const LIMIT := 74.0
const NANG := 1.68                         # độ mạnh của nắng, của bóng râm và của sương xa
const SHADE := 0.72
const SKYLIGHT := Color(0.60, 0.68, 0.86)  # bóng đổ ngả xanh lạnh
const MIST := 1.15
const PLAZA := 21.0                      # bán kính quảng trường lát đá

signal hint(t: String)              # dòng nhắc giữa màn hình cho người chơi

var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var dummies: Array[Dummy] = []
var targets: Array[Node3D] = []        # ai có thể bị đánh: hình nhân hoặc tu sĩ
var me: Player                         # người chơi
var live := false                      # trận đang diễn ra, bot được ra tay
var sun := DirectionalLight3D.new()
var _dawn: DirectionalLight3D       # ánh sáng từ cổng trời, chỉ bật khi cần
var env := Environment.new()
var grass: Array[MultiMeshInstance3D] = []
var leafy := []                       # [cụm cây, khối đủ lá]: đồ họa thấp đổi sang bản ít lá
var grass_mat: ShaderMaterial
var rig: CameraRig
var spells := Spells.new()
var tu := TuLuyen.new()
var lt := LinhThach.new()              # linh thạch và Cổng Truyền Tống
var bay := BayThu.new()                # báo nhỏ rải rác và nội đan của chúng
var ky := KyNgo.new()                  # Thần Thức và những chỗ kỳ ngộ ẩn
var dong: ThuyLiem                         # hang sau thác, cạnh rừng trúc phía tây
var tg := TieuGioi.new()               # khe nứt không gian dẫn vào Huyền Thiên Động Phủ
var bt := BiTang.new()                 # Bí Tàng và Hắc Diệm Hổ ở Tiên Sơn
var ld := LinhDuoc.new()               # linh dược và đan lô ở Cổ Dược Viên
var home: DongPhu                      # của để dành, để biết có Linh Nhãn không
var su := BiCanh.new()                 # Kiếp Khí, Phi Kiếm, dị bảo
var jades: Array[Jade] = []
var _shots: Array[Dictionary] = []
var _fx: Array[Dictionary] = []
var _dots: MultiMesh
var _p: Array[Dictionary] = []          # hạt: p, v, t, life, size, c
var _sounds := {}
var fine := 2                       # mức đồ họa đang dùng
var _voices: Array[AudioStreamPlayer3D] = []
var _voice := 0
var _palm: Mesh = load("res://assets/hero/palm.res")
var _spirit: Array[ShaderMaterial] = []
var _ring_mat := ShaderMaterial.new()
var _ring_cool: ShaderMaterial
var tien: TienCanh
var veg: CayCo
var trung: KiemTrung
var chi: HuyetTri
var duoc: DuocVien
var thien: HuyenThien                      # tiểu thế giới, nằm tách hẳn ở xa


func _ready() -> void:
	rng.seed = 11
	noise.seed = 5
	noise.frequency = 0.018
	noise.fractal_octaves = 4
	tien = TienCanh.new(self)
	dong = ThuyLiem.new(self)
	dong.plan()
	trung = KiemTrung.new(self)
	trung.plan()
	chi = HuyetTri.new(self)
	chi.plan()
	duoc = DuocVien.new(self)
	duoc.plan()
	thien = HuyenThien.new(self)
	_light()
	_effects()
	spells.arena = self
	add_child(spells)
	add_child(tien)
	add_child(trung)
	add_child(chi)
	add_child(duoc)
	add_child(thien)
	add_child(dong)
	veg = CayCo.new(self)
	_terrain()
	_props()
	_rocks()
	_pines()
	_grass()
	(env.sky.sky_material as ShaderMaterial).set_shader_parameter("noise", spells._noise)
	(env.sky.sky_material as ShaderMaterial).set_shader_parameter("sun", sun.global_basis.z.normalized())
	tien.build()
	dong.build()
	_cells()
	spells.add_child(tu)
	tu.setup(spells)
	add_child(su)
	su.setup(spells)
	add_child(lt)
	lt.setup(spells)
	add_child(ld)
	ld.setup(spells)
	add_child(bt)
	bt.setup(spells)
	add_child(bay)
	bay.setup(spells)
	add_child(ky)
	add_child(tg)
	ky.setup(spells)
	thien.build()
	tg.setup(spells)
	dong.setup(spells)
	_jades()
	Nhe.weld(self, _loose)
	_loose.clear()
	var parts := []
	for l in _lamps:
		parts.append_array(l.find_children("*", "MeshInstance3D", true, false))
	_lamp_thin = Nhe.weld(self, parts, 700)


func _tex(n: String, k := "diffuse") -> Texture2D:
	return load(ENV + "tex/%s_%s.jpg" % [n, k])


func _pbr(n: String, tile: float, c := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(n)
	m.albedo_color = c
	m.normal_enabled = true
	m.normal_texture = _tex(n, "nor_gl")
	m.roughness = 0.9
	m.metallic_specular = 0.3
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * tile
	_bumpy.append(m)
	return m


func _light() -> void:
	var we := WorldEnvironment.new()
	var sky := Sky.new()
	var pm := ShaderMaterial.new()
	pm.shader = load("res://shaders/troi.gdshader")
	sky.sky_material = pm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = SKYLIGHT
	env.ambient_light_sky_contribution = 0.35
	env.ambient_light_energy = SHADE
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.04
	env.set("tonemap_agx_white", 5.0)                           # vùng sáng lên được trắng hẳn, không xỉn xám
	env.fog_enabled = true
	env.fog_light_color = Color(0.76, 0.82, 0.87)
	env.fog_light_energy = MIST
	env.fog_density = 0.0032
	env.fog_sky_affect = 0.35
	env.fog_sun_scatter = 0.45
	env.fog_height = -9.0
	env.fog_height_density = 0.02
	env.glow_enabled = true                                    # quầng sáng nhẹ, chỉ chỗ thật chói
	env.glow_intensity = 0.35
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.15
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.13
	we.environment = env
	add_child(we)
	sun.rotation = Vector3(-0.60, -1.30, 0)                     # nắng sớm chếch từ phía tây: mặt này ấm, mặt kia lạnh
	sun.light_color = Color(1.0, 0.87, 0.68)
	sun.light_energy = NANG
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 48.0
	sun.directional_shadow_split_1 = 0.22
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_fade_start = 0.70
	sun.shadow_bias = 0.12
	sun.shadow_normal_bias = 2.6          # thấp hơn thì bóng tự in thành sọc lên phiến đá nằm nghiêng
	add_child(sun)


func height(x: float, z: float) -> float:
	if z > 500.0:
		return thien.over(x, z) if z > 800.0 else dong.over(x, z)
	var r := Vector2(x, z).length()
	if z < -70.0 and r > 74.5:
		var o := tien.over(x, z)
		if o > -100.0:
			return o
	if x < KiemTrung.FROM:
		var w := trung.over(x, z)
		if w > -100.0:
			return w
	elif x > HuyetTri.FROM:
		var w := chi.over(x, z)
		if w > -100.0:
			return w
	if z > DuocVien.FROM:
		var w := duoc.over(x, z)
		if w > -100.0:
			return w
	return land(x, z)


## Mặt đất của riêng bí cảnh chính.
func land(x: float, z: float) -> float:
	return dong.dig(x, z, raw(x, z))


## Địa hình gốc, chưa san cho Thủy Liêm Động.
func raw(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var n := noise.get_noise_2d(x, z)
	var h := (n * 5.0 + 0.6) * smoothstep(PLAZA + 1.5, 44.0, r)
	h *= lerpf(0.12, 1.0, smoothstep(3.0, 11.0, minf(absf(x), absf(z))))      # bốn con đường lát đá thoai thoải
	if absf(z) < 3.6 and absf(x) > 76.05:      # chỗ đầu cầu gối lên: đất thụt xuống, khỏi đội lên mặt cầu
		h -= 0.9 * smoothstep(76.05, 76.6, absf(x))
	if absf(x) < 3.6 and z > 76.05:
		h -= 0.9 * smoothstep(76.05, 76.6, z)
	return h - smoothstep(73.0, 82.0, r) * 0.9 + TienCanh.crag(x, z)


## Đi bộ từ a tới b mà khác bờ thì trả về chỗ phải tới trước: ra khỏi vùng đang đứng đã, rồi mới vào vùng kia. INF: đi thẳng được.
func way(a: Vector3, b: Vector3) -> Vector3:
	if a.z > 500.0 or b.z > 500.0:
		return Vector3.INF
	var lands := [trung, chi, duoc]
	var here: Node3D = trung if a.x < KiemTrung.FROM + 1.0 else chi if a.x > HuyetTri.FROM - 1.0 else duoc if a.z > DuocVien.FROM - 1.0 else null
	if here != null:
		var o: Vector3 = here.via(a, b)
		if o != Vector3.INF:
			return o
	for l: Node3D in lands:
		if l != here:
			var o: Vector3 = l.via(a, b)
			if o != Vector3.INF:
				return o
	return Vector3.INF


## Dưới chân có đất đá, không phải vực mây.
func solid(p: Vector3) -> bool:
	return Vector2(p.x, p.z).length() < LIMIT + 1.0 or outer(p.x, p.z)


## Có đất của Tiên Sơn, Kiếm Trủng hay cầu ở đây không.
func outer(x: float, z: float) -> bool:
	if z > 500.0:
		return true
	return tien.over(x, z) > -100.0 or trung.over(x, z) > -100.0 or chi.over(x, z) > -100.0 or duoc.over(x, z) > -100.0 or (z > LIMIT - 6.0 and z < DuocVien.FROM + 1.0 and absf(x) < DuocVien.HALF) or (absf(x) > LIMIT - 6.0 and x > KiemTrung.FROM - 1.0 and x < HuyetTri.FROM + 1.0 and absf(z) < KiemTrung.HALF)


## Vào Kiếm Trủng thì nắng tắt bớt, sương lạnh dày lên. k: 0 ngoài trời quang, 1 giữa thung lũng.
func mood(k: float) -> void:
	_valley = k
	_tone()


## Đứng trong Kiếp Khí thì trời đất tối sầm, ngả tím.
func storm(k: float) -> void:
	_storm = k
	_tone()


var _valley := 0.0
var _blood := 0.0

## Vào Huyết Trì thì trời đỏ sẫm, trăng máu hiện lên phía đông.
func bleed(k: float) -> void:
	_blood = k
	tien.base = Vector4(0.44, 0.22, 0.29, 0.92 * k)
	_tone()

var _bloom := 0.0

## Vào Cổ Dược Viên thì nắng dịu lại, không khí xanh ngọc, bóng râm trong hơn.
func bloom(k: float) -> void:
	_bloom = k
	tien.base = Vector4(0.46, 0.66, 0.60, 0.45 * k)
	_tone()

var _spring := 0.0
var _cave := 0.0


## Trong hang thì không có nắng, chỉ còn ánh linh tuyền và giếng trời.
func cave(k: float) -> void:
	_cave = k
	sun.visible = k < 0.5
	_tone()



## Vào Huyền Thiên Động Phủ: trời hồng tím, nắng mật ong, sương sáng nhẹ.
func spring(k: float) -> void:
	_spring = k
	var m: ShaderMaterial = env.sky.sky_material
	m.set_shader_parameter("top", Color(0.27, 0.49, 0.68).lerp(Color(0.30, 0.42, 0.72), k))
	m.set_shader_parameter("mid", Color(0.52, 0.72, 0.83).lerp(Color(0.72, 0.60, 0.80), k))
	m.set_shader_parameter("haze", Color(0.85, 0.89, 0.91).lerp(Color(1.0, 0.84, 0.84), k))
	_tone()


var _storm := 0.0
func _tone() -> void:
	var k := _valley
	var d := _storm
	env.fog_density = lerpf(lerpf(0.0032, 0.0085, k), 0.017, d)
	env.fog_light_color = Color(0.76, 0.82, 0.87).lerp(Color(0.60, 0.66, 0.72), k).lerp(Color(0.24, 0.20, 0.36), d)
	env.fog_sky_affect = lerpf(lerpf(0.35, 0.62, k), 0.80, d)
	env.adjustment_saturation = lerpf(lerpf(1.13, 0.94, k), 0.72, d)
	env.ambient_light_energy = lerpf(SHADE, SHADE * 0.90, k) * lerpf(1.0, 0.72, d)
	sun.light_energy = lerpf(NANG, NANG * 0.66, k) * lerpf(1.0, 0.45, d)
	sun.light_color = Color(1.0, 0.87, 0.68).lerp(Color(0.93, 0.90, 0.84), k).lerp(Color(0.66, 0.60, 0.90), d)
	var b := _blood * (1.0 - 0.7 * d)
	env.fog_density = lerpf(env.fog_density, 0.0085, b)
	env.fog_light_color = env.fog_light_color.lerp(Color(0.215, 0.125, 0.175), b)
	env.fog_sky_affect = lerpf(env.fog_sky_affect, 0.25, b)
	env.adjustment_saturation = lerpf(env.adjustment_saturation, 0.86, b)
	env.ambient_light_color = SKYLIGHT.lerp(Color(0.52, 0.47, 0.72), b)
	env.ambient_light_energy = lerpf(env.ambient_light_energy, SHADE * 0.88, b)
	sun.light_energy = lerpf(sun.light_energy, NANG * 0.80, b)
	sun.light_color = sun.light_color.lerp(Color(1.0, 0.66, 0.52), b)
	var g := _bloom * (1.0 - 0.7 * d)
	env.fog_density = lerpf(env.fog_density, 0.0075, g)
	env.fog_light_color = env.fog_light_color.lerp(Color(0.50, 0.68, 0.62), g)
	env.fog_sky_affect = lerpf(env.fog_sky_affect, 0.55, g)
	env.adjustment_saturation = lerpf(env.adjustment_saturation, 1.12, g)
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.42, 0.66, 0.70), g)
	env.ambient_light_energy = lerpf(env.ambient_light_energy, SHADE * 1.05, g)
	sun.light_energy = lerpf(sun.light_energy, NANG * 0.78, g)
	sun.light_color = sun.light_color.lerp(Color(1.0, 0.88, 0.62), g)
	if _spring > 0.0:
		env.fog_density = 0.0038
		env.fog_light_color = Color(0.94, 0.78, 0.82)
		env.fog_sky_affect = 0.30
		env.adjustment_saturation = 1.06
		env.ambient_light_color = Color(0.74, 0.62, 0.86)
		env.ambient_light_energy = SHADE * 0.95
		sun.light_color = Color(1.0, 0.86, 0.68)
		sun.light_energy = NANG * 0.95
	if _cave > 0.0:
		env.fog_density = 0.011
		env.fog_light_color = Color(0.10, 0.26, 0.30)
		env.fog_sky_affect = 0.10
		env.adjustment_saturation = 1.10
		env.ambient_light_color = Color(0.34, 0.60, 0.70)
		env.ambient_light_energy = SHADE * 0.95
	(env.sky.sky_material as ShaderMaterial).set_shader_parameter("murk", maxf(maxf(k, d), 0.25 * g) * (1.0 - _spring))
	(env.sky.sky_material as ShaderMaterial).set_shader_parameter("blood", _blood * (1.0 - d))


## Trần ngự kiếm: cao dần về phía Tiên Sơn để bay lên đảo được.
func roof(x: float, z: float) -> float:
	return maxf(height(x, z) + Player.CEILING, 52.0 * smoothstep(-56.0, -84.0, z))


func _terrain() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/ground.gdshader")
	_ground_mat = mat
	mat.set_shader_parameter("grass", _tex("leafy_grass"))
	mat.set_shader_parameter("dirt", _tex("aerial_grass_rock"))
	mat.set_shader_parameter("slab", _tex("slab_tiles"))
	mat.set_shader_parameter("noise", spells._noise)
	mat.set_shader_parameter("cells", spells._cells)
	mat.set_shader_parameter("cols", PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]))
	var body := StaticBody3D.new()
	add_child(body)
	var n := int(SIZE / CELL)
	var parts := 4
	var m := n / parts
	for cx in parts:
		for cz in parts:
			var v := PackedVector3Array()
			var nr := PackedVector3Array()
			var idx := PackedInt32Array()
			var out: Array[bool] = []
			for j in m + 1:
				for i in m + 1:
					var x := (cx * m + i) * CELL - SIZE / 2
					var z := (cz * m + j) * CELL - SIZE / 2
					var ang := atan2(x, z)
					var edge := TienCanh.rim(ang, noise)
					out.append(Vector2(x, z).length() > edge)
					if out[-1]:                    # mép vực: kéo điểm ngoài về đúng mép
						x = sin(ang) * edge
						z = cos(ang) * edge
					v.append(Vector3(x, land(x, z), z))
					nr.append(Vector3(land(x - 0.8, z) - land(x + 0.8, z), 1.6, land(x, z - 0.8) - land(x, z + 0.8)).normalized())
			for j in m:
				for i in m:
					var a := j * (m + 1) + i
					if not (out[a] and out[a + 1] and out[a + m + 1]):
						idx.append_array([a, a + 1, a + m + 1])
					if not (out[a + 1] and out[a + m + 2] and out[a + m + 1]):
						idx.append_array([a + 1, a + m + 2, a + m + 1])
			if idx.is_empty():
				continue
			var mesh := _mesh(v, nr, idx, mat)
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			body.add_child(mi)
			var c := CollisionShape3D.new()
			c.shape = mesh.create_trimesh_shape()
			body.add_child(c)


func _mesh(v: PackedVector3Array, n: PackedVector3Array, idx: PackedInt32Array, mat: Material, uv := PackedVector2Array(), col := PackedColorArray()) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_INDEX] = idx
	if uv.size() > 0:
		a[Mesh.ARRAY_TEX_UV] = uv
	if col.size() > 0:
		a[Mesh.ARRAY_COLOR] = col
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.surface_set_material(0, mat)
	return m


## Đá tảng rải rác: khối đẽo mảng lớn, rêu phủ mặt trên.
func _rocks() -> void:
	var kinds := ["tang_1", "tang_2", "tang_4", "tang_5", "tang_6"].map(func(n: String) -> Mesh: return veg.stones[n][0])
	var hulls := kinds.map(func(m: ArrayMesh) -> Shape3D: return m.create_convex_shape())
	for i in 34:
		var a := rng.randf() * TAU
		var r := rng.randf_range(PLAZA + 6.0, 72.0)
		var s := rng.randf_range(0.6, 1.4) * (1.0 + smoothstep(35.0, 66.0, r) * 1.5)
		var x := sin(a) * r
		var z := cos(a) * r
		if minf(absf(x), absf(z)) < 6.5 or tien.lane(x, z) or trung.lane(x, z) or trung.grove(x, z) or chi.lane(x, z) or chi.grove(x, z) or dong.zone(x, z) or dong.lane(x, z):
			continue
		if duoc.lane(x, z) or duoc.grove(x, z):
			rng.randf()
			continue
		var b := StaticBody3D.new()
		b.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, height(x, z) - 0.25 * s, z))
		var mi := MeshInstance3D.new()
		mi.mesh = kinds[i % 5]
		mi.material_override = veg.stones["tang_1"][1]
		mi.visibility_range_end = 95.0
		_stones.append(mi)
		var c := CollisionShape3D.new()
		c.shape = hulls[i % 5]
		b.add_child(mi)
		b.add_child(c)
		add_child(b)


var _leaves: Array[ShaderMaterial] = []
var _barks: Array[ShaderMaterial] = []

## Gió từ chỗ hai chiêu va nhau quật cây cỏ rạp ra ngoài.
func blast(at: Vector3, k: float, now: float) -> void:
	for m in _leaves:
		m.set_shader_parameter("blast", Vector4(at.x, at.z, k, now))
	thin_barks(k > 0.0)                # thân cây sát ống kính cũng mờ đi


var _thin := false
func thin_barks(on: bool) -> void:
	if on == _thin:
		return
	_thin = on
	for b in _barks:
		var n := b.shader.resource_path.get_file().get_basename().trim_suffix("_an")
		b.shader = load("res://shaders/%s.gdshader" % (n + "_an" if on else n))


## Máy quay lùi xa ngắm chiêu thì vén những tán cây nằm giữa ống kính và nhân vật.
var _parted := false
func part(eye: Vector3, watch: Vector3, k: float) -> void:
	if k <= 0.0 and not _parted:
		return
	_parted = k > 0.0
	for m in _leaves:
		m.set_shader_parameter("eye", Vector4(eye.x, eye.y, eye.z, k))
		m.set_shader_parameter("watch", watch)
	thin_barks(k > 0.5)


func _pines() -> void:
	var spots := [[], [], [], [], [], [], [], []]
	var trunks := StaticBody3D.new()
	add_child(trunks)
	var tries := 0
	var count := 0
	while count < 78 and tries < 2000:
		tries += 1
		var a := rng.randf() * TAU
		var r := rng.randf_range(PLAZA + 5.0, 75.0)
		var x := sin(a) * r
		var z := cos(a) * r
		if noise.get_noise_2d(x * 1.6 + 300, z * 1.6) < -0.06 or minf(absf(x), absf(z)) < 6.0 or tien.lane(x, z):
			continue
		var y := height(x, z)
		if absf(height(x + 1, z) - y) + absf(height(x, z + 1) - y) > 1.5:
			continue
		var s := rng.randf_range(0.75, 1.25)
		if dong.zone(x, z) or dong.lane(x, z) or trung.grove(x, z) or trung.lane(x, z) or chi.grove(x, z) or chi.lane(x, z) or duoc.grove(x, z) or duoc.lane(x, z):      # chỗ của rừng trúc, rừng phong
			rng.randf()
			count += 1
			continue
		spots[[0, 1, 0, 2, 1, 0, 1, 3][count % 8] + (4 if r > 42.0 else 0)].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, y, z)))
		if r < LIMIT:
			var c := CollisionShape3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = (0.55 if count % 8 in [0, 2, 5, 3] else 0.32) * s      # thân tùng cổ to hơn
			cy.height = 5.0
			c.shape = cy
			c.position = Vector3(x, y + 2.3, z)
			trunks.add_child(c)
		count += 1
	var kinds := [veg.pine(21, 7.0), veg.tree(31, "la"), veg.pine(5, 6.4), veg.tree(33, "hoa")]
	for k in 8:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = kinds[k % 4]
		mm.instance_count = spots[k].size()
		for i in spots[k].size():
			mm.set_instance_transform(i, spots[k][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		if k >= 4:      # cây xa không đổ bóng cho nhẹ
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		leafy.append([mi, mm.mesh])


## Cỏ chia ô để ô ở xa hoặc sau lưng không phải vẽ.
func _grass() -> void:
	grass_mat = veg.grass_mat
	var mesh := veg.tuft()
	var tile := 16.0
	for gx in range(-5, 5):
		for gz in range(-5, 5):
			var list: Array[Transform3D] = []
			var o := Vector3((gx + 0.5) * tile, 0, (gz + 0.5) * tile)
			for i in 820:
				var x := o.x + rng.randf_range(-0.5, 0.5) * tile
				var z := o.z + rng.randf_range(-0.5, 0.5) * tile
				var r := Vector2(x, z).length()
				if r < PLAZA + 0.3 or r > 74.0 or minf(absf(x), absf(z)) < 3.5:
					continue
				if noise.get_noise_2d(x * 4.0, z * 4.0) < -0.46 or (x < -40.0 and z < -24.0 and dong.pond(x, z) < 1.04):
					continue
				var s := rng.randf_range(0.65, 1.35) * lerpf(0.42, 1.22, smoothstep(-0.28, 0.32, noise.get_noise_2d(x * 1.3 + 40.0, z * 1.3)))      # chỗ rậm chỗ thưa
				list.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.1, s, s * 1.1)), Vector3(x - o.x, height(x, z) - 0.04, z - o.z)))
			if list.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = list.size()
			for i in list.size():
				mm.set_instance_transform(i, list[i])
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.position = o
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 58.0
			mi.visibility_range_end_margin = 4.0
			add_child(mi)
			grass.append(mi)


## Cắt phong cảnh trải dài thành ô, rồi sửa lại danh sách cây có hai mức lá cho khớp.
func _cells() -> void:
	var made := Nhe.tile(tien)
	for i in range(leafy.size() - 1, -1, -1):
		if made.has(leafy[i][0]):
			var full: Mesh = leafy[i][1]
			for x: GeometryInstance3D in made[leafy[i][0]]:
				leafy.append([x, full])
			leafy.remove_at(i)


var _lamps: Array[Node3D] = []           # đèn lồng mẫu quét: đồ họa thấp vẽ bản gộp giản lược
var _lamp_thin: Array[Node3D] = []
var _loose: Array[MeshInstance3D] = []     # khối đứng yên quanh sân, dựng xong thì gộp lại vẽ một lần

func _block(parent: Node3D, size: Vector3, at: Vector3, mat: Material, solid := true, round_top := 0.0) -> void:
	var mi := MeshInstance3D.new()
	if round_top > 0.0:
		var c := CylinderMesh.new()
		c.top_radius = size.x * 0.5 * round_top
		c.bottom_radius = size.x * 0.5
		c.height = size.y
		c.radial_segments = 18
		c.rings = 1
		mi.mesh = c
	else:
		var b := BoxMesh.new()
		b.size = size
		mi.mesh = b
	mi.material_override = mat
	mi.position = at
	parent.add_child(mi)
	if parent == self:
		_loose.append(mi)
	if solid:
		var s := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		s.position = at
		s.add_child(cs)
		parent.add_child(s)


func _props() -> void:
	var stone := tien._mat("cung", {"stone": _tex("rock_face_03"), "wash": Vector3(0.60, 0.585, 0.56)})
	var lantern: Node3D = load(ENV + "wooden_lantern_01/wooden_lantern_01.gltf").instantiate()
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var p := Vector3(sin(a), 0, cos(a)) * (PLAZA - 1.0)
		var h: float = [2.6, 1.2, 2.6, 2.6, 0.8, 2.6, 1.7, 2.6][k]
		_block(self, Vector3(0.95, 0.34, 0.95), p + Vector3(0, 0.15, 0), stone)
		_block(self, Vector3(0.60, h, 0.60), p + Vector3(0, 0.3 + h / 2, 0), stone, true, 0.88)
		if h > 2.0:
			_block(self, Vector3(0.85, 0.16, 0.85), p + Vector3(0, 0.38 + h, 0), stone, false)
			var l: Node3D = lantern.duplicate()
			l.scale = Vector3.ONE * 1.5
			l.position = p + Vector3(0, 0.46 + h, 0)
			l.rotation.y = a
			add_child(l)
			_lamps.append(l)
	lantern.free()
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = _tex("oak_wood_planks")
	wood.albedo_color = Color(0.62, 0.48, 0.38)
	wood.uv1_scale = Vector3(1, 2, 1)
	var straw := StandardMaterial3D.new()
	straw.albedo_texture = _tex("rough_linen")
	straw.albedo_color = Color(0.66, 0.50, 0.30)
	straw.normal_enabled = true
	straw.normal_texture = _tex("rough_linen", "nor_gl")
	straw.uv1_scale = Vector3(3, 2, 1)
	_bumpy.append(straw)
	for p: Vector2 in [Vector2(0, -8), Vector2(-4.5, -9.5), Vector2(4.5, -9.5), Vector2(-10, 1), Vector2(10, 1), Vector2(9, 30)]:
		var d := Dummy.new()
		add_child(d)
		d.setup(wood, straw)
		d.position = Vector3(p.x, height(p.x, p.y), p.y)
		d.rotation.y = atan2(-p.x, -p.y)
		dummies.append(d)
		targets.append(d)


## Năm ngọc giản chiêu thức bên trái sân, các ngọc giản tuyệt kỹ bên phải.
func _jades() -> void:
	var stone := tien._mat("cung", {"stone": _tex("rock_face_03"), "wash": Vector3(0.60, 0.585, 0.56)})
	var at := [Vector2(-6.4, 3.4), Vector2(-7.4, 1.0), Vector2(-7.6, -1.6), Vector2(-7.0, -4.1), Vector2(-5.7, -6.3), Vector2(5.6, -6.6), Vector2(7.0, -4.5), Vector2(7.8, -2.1), Vector2(8.0, 0.5), Vector2(7.7, 3.1), Vector2(6.8, 5.5), Vector2(5.4, 7.6)]
	for i in at.size():
		var p := Vector3(at[i].x, 0, at[i].y)
		_block(self, Vector3(0.62, 0.16, 0.62), p + Vector3(0, 0.08, 0), stone, true, 0.92)
		_block(self, Vector3(0.40, 0.74, 0.40), p + Vector3(0, 0.50, 0), stone, true, 0.85)
		var j := Jade.new()
		j.id = Spells.JADES[i]
		j.position = p + Vector3(0, 1.32, 0)
		add_child(j)
		jades.append(j)


# ---------- chiêu và hiệu ứng ----------

func _effects() -> void:
	for k: Array in [[Color(1.0, 0.70, 0.28), 1.5], [Color(1.0, 0.62, 0.22), 1.9], [Color(0.55, 0.80, 1.0), 1.7]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/spirit.gdshader")
		m.set_shader_parameter("tint", k[0])
		m.set_shader_parameter("power", k[1])
		_spirit.append(m)
	_ring_mat.shader = load("res://shaders/ring.gdshader")
	var q := QuadMesh.new()
	var dm := ShaderMaterial.new()
	dm.shader = load("res://shaders/dot.gdshader")
	q.material = dm
	_dots = MultiMesh.new()
	_dots.transform_format = MultiMesh.TRANSFORM_3D
	_dots.use_colors = true
	_dots.mesh = q
	_dots.instance_count = 260
	_dots.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _dots
	mi.custom_aabb = AABB(Vector3(-120, -20, -120), Vector3(240, 80, 240))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	for i in 10:
		var a := AudioStreamPlayer3D.new()
		a.unit_size = 9.0
		add_child(a)
		_voices.append(a)


func sound(n: String, at: Vector3, pitch := 1.0) -> void:
	if not _sounds.has(n):
		_sounds[n] = load("res://sounds/%s.wav" % n)
	_voice = (_voice + 1) % _voices.size()
	var v := _voices[_voice]
	v.stream = _sounds[n]
	v.global_position = at
	v.pitch_scale = pitch * randf_range(0.95, 1.05)
	v.play()


func _dot(p: Vector3, v: Vector3, life: float, size: float, c: Color, drag := 2.0, grow := 0.0) -> void:
	if _p.size() < 260:
		_p.append({"p": p, "v": v, "t": 0.0, "life": life, "size": size, "c": c, "drag": drag, "grow": grow})


func puff(at: Vector3, n: int) -> void:
	for i in n:
		var a := randf() * TAU
		_dot(at + Vector3(0, 0.12, 0), Vector3(sin(a) * randf_range(0.8, 2.2), randf_range(0.2, 0.9), cos(a) * randf_range(0.8, 2.2)), randf_range(0.45, 0.8), 0.35, Color(0.62, 0.60, 0.54, 0.30), 3.0, 1.1)


## Mặt nước ở đây cao bao nhiêu, -INF là không có nước.
func water(x: float, z: float) -> float:
	if z > 500.0 or (x < -40.0 and x > -60.0 and z < -24.0 and z > -42.0):
		return dong.water(x, z)
	if x > HuyetTri.FROM and Vector2(x, z).distance_to(HuyetTri.C) < 32.0 and height(x, z) < HuyetTri.SURF - 0.12:
		return HuyetTri.SURF
	if z > DuocVien.FROM and Vector2(x, z).distance_to(DuocVien.POOL) < DuocVien.WIDE + 1.0 and height(x, z) < DuocVien.SURF - 0.05:
		return DuocVien.SURF
	return -INF


## Vệt khói trắng của người đang độn thuật.
func trail(at: Vector3) -> void:
	spells.bit(1, at + Vector3(randf_range(-0.2, 0.2), randf_range(0.5, 1.4), randf_range(-0.2, 0.2)), Vector3.ZERO, 0.5, 0.42, 0.95, Color(0.94, 0.97, 1.0, 0.36), 2.0)
	for i in 2:
		_dot(at + Vector3(randf_range(-0.35, 0.35), randf_range(0.2, 1.7), randf_range(-0.35, 0.35)), Vector3.ZERO, 0.38, 0.13, Color(0.78, 0.90, 1.0, 0.55), 0.0, -0.1)


func _sparks(at: Vector3, dir: Vector3, c: Color, n: int, force: float) -> void:
	for i in n:
		var v := (Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)).normalized() - dir * 0.3) * randf_range(0.4, 1.0) * force
		_dot(at, v, randf_range(0.22, 0.5), randf_range(0.05, 0.13), c, 3.5, -0.1)


var wire: Mang                     # đang đấu qua mạng thì có, để báo đòn của mình sang máy kia

func tell(by: Player, kind: String, args: Array) -> void:
	if wire != null and by == me:
		wire.tell(kind, args)


## Người thật điều khiển: mình, hoặc đối thủ ở máy bên kia.
func human(by: Node3D) -> bool:
	return by == me or by is Khach


## Mã mục tiêu gửi sang máy kia: 0 không có, 1 là đối thủ, 2 là khôi lỗi của họ.
func whom(t: Node3D) -> int:
	return 0 if t == null else (2 if t is Phap.Puppet else 1)


## Chính mình hoặc khôi lỗi của mình.
func mine(d: Node3D, by: Node3D) -> bool:
	return d == by or (d is Phap.Puppet and (d as Phap.Puppet).lord == by)


## Mục tiêu gần tâm màn hình nhất trong tầm, để chỉ cần bấm nhanh là trúng.
func pick_target(from: Vector3, look: Vector3, reach: float, by: Node3D, cone := 0.72) -> Node3D:
	var best: Node3D = null
	var score := cone
	var flat := Vector3(look.x, 0, look.z).normalized()
	if by is Player and (by as Player).blind_t > 0.0:
		reach = minf(reach, 6.0)
	for d in targets:
		if mine(d, by) or not d.alive():
			continue
		var to: Vector3 = d.aim() - from
		var l := to.length()
		if l > reach:
			continue
		var s := flat.dot(Vector3(to.x, 0, to.z).normalized()) + (1.0 - l / reach) * 0.12
		if s > score:
			score = s
			best = d
	return best


func shoot(by: Player, kind: StringName, from: Vector3, dir: Vector3, target: Node3D, roll := 0.0) -> void:
	var mi := MeshInstance3D.new()
	var s := {"kind": kind, "dir": dir, "t": 0.0, "node": mi, "target": target, "size": 0.30, "speed": 24.0, "life": 1.1, "dmg": 9.0, "hit": [by], "roll": roll, "by": by}
	match kind:
		&"palm":
			mi.mesh = _palm
			mi.material_override = _spirit[0]
			sound("palm", from)
		&"seal":
			mi.mesh = _palm
			mi.material_override = _spirit[1]
			s["size"] = 2.3
			s["speed"] = 13.0
			s["life"] = 1.5
			s["dmg"] = 42.0
			sound("boom", from, 1.3)
			_quake(from, 0.25)
		&"wave":
			mi.mesh = _crescent()
			mi.material_override = _slash_mat
			s["speed"] = 27.0
			s["life"] = 0.8
			s["dmg"] = 10.0
			s["size"] = 1.25 if absf(roll) < 1.0 else 1.8
		&"sword":
			mi.mesh = _blade()
			mi.material_override = _spirit[2]
			s["size"] = 1.0
			s["speed"] = 34.0
			s["dmg"] = 11.0
			sound("sword", from, 1.1)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	mi.global_position = from
	_shots.append(s)
	_place(s)


## Chém trúng mọi mục tiêu trong hình quạt trước mặt, trả về số mục tiêu.
func melee(from: Vector3, dir: Vector3, reach: float, dmg: float, step: int, by: Player) -> int:
	var n := 0
	for d in targets:
		if mine(d, by) or not d.alive():
			continue
		var to: Vector3 = d.aim() - from
		if absf(to.y) > 1.8:
			continue
		to.y = 0.0
		if to.length() < reach and (to.length() < 0.8 or to.normalized().dot(dir) > 0.25):
			var side: Vector3 = dir.cross(Vector3.UP) * [1.0, -1.0, 0.0][step]
			if _hit(d, {"by": by, "kind": &"slash", "dir": (dir + side * 0.8).normalized(), "dmg": dmg, "size": 1.0, "heavy": step == 2}):
				n += 1
	return n


var shout := {}                    # tuyệt kỹ vừa xuất ra, để hiện tên chiêu
var _dark := 0.0
var _dark_t := 0.0
var _wet := 0.0
var _wet_t := 0.0
var _ground_mat: ShaderMaterial

## Trời tối lại khi có tuyệt kỹ.
func soak(t: float) -> void:
	_wet_t = maxf(_wet_t, t)


## Chớp trời hắt lên mặt sân ướt.
func shine(k: float) -> void:
	_ground_mat.set_shader_parameter("flash", k)


## Bốn cột sáng (x, z, bề rộng, độ sáng) soi bóng xuống mặt sân ướt.
func mirror(cols: PackedVector4Array) -> void:
	_ground_mat.set_shader_parameter("cols", cols)


## Ánh sáng ấm rọi cả sân từ một hướng trên trời (way chỉ về phía nguồn sáng). k = 0 là tắt.
func dawn(way: Vector3, k: float, c := Color(1.0, 0.76, 0.44)) -> void:
	if _dawn == null:
		_dawn = DirectionalLight3D.new()
		_dawn.shadow_enabled = false
		_dawn.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		add_child(_dawn)
	_dawn.visible = k > 0.01
	if _dawn.visible:
		_dawn.basis = Basis.looking_at(-way, Vector3.UP)
		_dawn.light_color = c
		_dawn.light_energy = k


## Nguồn sáng lớn tỏa từ một chỗ trong cảnh (dấu ấn nung đỏ, lòng đất rực); k = 0 thì tắt.
var _ember: OmniLight3D
func ember(at: Vector3, k: float, r := 30.0, c := Color(1.0, 0.40, 0.13)) -> void:
	if _ember == null:
		_ember = OmniLight3D.new()
		_ember.shadow_enabled = false
		_ember.omni_attenuation = 1.1
		_ember.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_ember)
	_ember.visible = k > 0.01
	if _ember.visible:
		_ember.position = at
		_ember.light_color = c
		_ember.omni_range = r
		_ember.light_energy = k


func gloom(t: float) -> void:
	_dark_t = maxf(_dark_t, t)


func _physics_process(dt: float) -> void:
	_dark_t = maxf(_dark_t - dt, 0.0)
	_wet_t = maxf(_wet_t - dt, 0.0)
	var w := move_toward(_wet, 1.0 if _wet_t > 0.0 else 0.0, dt * (0.9 if _wet_t > 0.0 else 0.35))
	if w != _wet:
		_wet = w
		_ground_mat.set_shader_parameter("wet", w)
	var k := move_toward(_dark, 1.0 if _dark_t > 0.6 else 0.0, dt * 2.2)
	if k != _dark:
		_dark = k
		sun.light_energy = NANG * (1.0 - 0.55 * k)
		env.background_energy_multiplier = 1.0 - 0.45 * k
		env.ambient_light_energy = SHADE * (1.0 - 0.30 * k)
		env.fog_light_energy = MIST * (1.0 - 0.45 * k)
		tien.gloom(k)


## Rung máy yếu dần theo khoảng cách.
func _quake(at: Vector3, v: float) -> void:
	var d := at.distance_to(rig.cam.global_position)
	if d < 26.0:
		rig.shake(v * (1.0 - d / 26.0) * 1.2)


## Các đòn đang bay thẳng về phía một người, sắp tới nơi.
func threats(who: Player) -> Array:
	var o := spells.threats(who)
	for s in _shots:
		if s["by"] == who:
			continue
		var to: Vector3 = who.aim() - (s["node"] as Node3D).position
		var along := to.dot(s["dir"])
		if along > 0.0 and along < s["speed"] * 0.55 and (to - (s["dir"] as Vector3) * along).length() < 1.6:
			o.append((s["node"] as Node).get_instance_id())
	return o


func clear_shots() -> void:
	for s in _shots:
		(s["node"] as Node).queue_free()
	_shots.clear()
	spells.clear()


## Bật tắt hình nhân tập đánh.
func training(on: bool) -> void:
	targets.clear()
	for j in jades:
		j.visible = on
	for d in dummies:
		d.visible = on
		d.collision_layer = 4 if on else 0
		if on:
			targets.append(d)


## Người gục tan thành linh quang.
func dissolve(at: Vector3) -> void:
	for i in 26:
		_dot(at + Vector3(randf_range(-0.7, 0.7), randf_range(0.0, 0.5), randf_range(-0.7, 0.7)), Vector3(randf_range(-0.3, 0.3), randf_range(0.8, 2.4), randf_range(-0.3, 0.3)), randf_range(0.8, 1.5), 0.14, Color(0.70, 0.88, 1.0, 0.8), 0.6, -0.1)
	_ring(at + Vector3(0, 0.08, 0), Vector3.UP, 3.0, 0.7, true)


func ground_ring(at: Vector3, size: float) -> void:
	_ring(Vector3(at.x, at.y + 0.05, at.z), Vector3.UP, size, 0.5, true)
	puff(at, 10)


## Vệt gió lướt qua khi bay nhanh.
func streak(at: Vector3, vel: Vector3) -> void:
	if randf() < 0.5:
		_dot(at + Vector3(randf_range(-1.6, 1.6), randf_range(-0.6, 2.2), randf_range(-1.6, 1.6)) + vel * 0.12, -vel * 0.15, 0.4, 0.07, Color(0.85, 0.94, 1.0, 0.5), 0.0, -0.05)


var _wave_mesh: ArrayMesh
var _slash_mat := ShaderMaterial.new()

## Lưỡi kiếm khí hình trăng khuyết, bụng hướng -Z.
func _crescent() -> ArrayMesh:
	if _wave_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 25:
			var u := i / 24.0
			var a := lerpf(-1.25, 1.25, u)
			var w := 0.42 * pow(cos(a * 1.2), 0.8)
			for v: float in [0.0, 1.0]:
				var r := 1.0 - w * (1.0 - v)
				st.set_uv(Vector2(lerpf(0.10, 0.90, u), lerpf(0.45, 0.97, v)))
				st.add_vertex(Vector3(sin(a) * r, 0, 0.75 - cos(a) * r))
		_wave_mesh = st.commit()
		_slash_mat.shader = load("res://shaders/slash.gdshader")
		_slash_mat.set_shader_parameter("tail", 4.0)
		_slash_mat.set_shader_parameter("power", 1.9)
	return _wave_mesh


var _blade_mesh: ArrayMesh

func _blade() -> ArrayMesh:
	if _blade_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# mũi kiếm hướng -Z, thân dẹt hình thoi
		var ring := func(z: float, w: float, h: float) -> Array:
			return [Vector3(w, 0, z), Vector3(0, h, z), Vector3(-w, 0, z), Vector3(0, -h, z)]
		var rs := [ring.call(-0.75, 0.001, 0.001), ring.call(-0.55, 0.045, 0.012), ring.call(0.35, 0.05, 0.014), ring.call(0.36, 0.13, 0.03), ring.call(0.41, 0.13, 0.03), ring.call(0.42, 0.022, 0.022), ring.call(0.68, 0.022, 0.022)]
		for r in rs.size() - 1:
			for i in 4:
				var j := (i + 1) % 4
				for p: Vector3 in [rs[r][i], rs[r][j], rs[r + 1][i], rs[r][j], rs[r + 1][j], rs[r + 1][i]]:
					st.add_vertex(p)
		st.generate_normals()
		_blade_mesh = st.commit()
	return _blade_mesh


func _place(s: Dictionary) -> void:
	var n: MeshInstance3D = s["node"]
	var up := Vector3.UP if absf((s["dir"] as Vector3).y) < 0.95 else Vector3.RIGHT
	var k: float = s["size"] * (smoothstep(0.0, 0.16, s["t"]) * 0.7 + 0.3)
	n.basis = (Basis.looking_at(s["dir"], up) * Basis(Vector3.BACK, s["roll"])).scaled_local(Vector3.ONE * k)
	n.set_instance_shader_parameter("fade", 1.0 - smoothstep(s["life"] * 0.8, s["life"], s["t"]))


func _process(dt: float) -> void:
	dt *= spells.clash.tempo
	var space := get_world_3d().direct_space_state
	for s: Dictionary in _shots.duplicate():
		s["t"] += dt
		var n: MeshInstance3D = s["node"]
		if not is_instance_valid(s["by"]):
			n.queue_free()
			_shots.erase(s)
			continue
		var t: Node3D = s["target"] if is_instance_valid(s["target"]) else null
		if t != null and t.alive() and not s["hit"].has(t):
			var to: Vector3 = (t.aim() - n.position).normalized()
			if to.dot(s["dir"]) > 0.2:
				s["dir"] = (s["dir"] as Vector3).slerp(to, 1.0 - exp(-7.0 * dt)).normalized()
		var step: Vector3 = s["dir"] * s["speed"] * dt
		var done: bool = s["t"] > s["life"]
		var reach: float = {&"seal": 1.15, &"wave": 0.9}.get(s["kind"], 0.55)
		for d in targets.duplicate():
			if d.alive() and not s["hit"].has(d) and not mine(d, s["by"]) and Geometry3D.get_closest_point_to_segment(d.aim(), n.position, n.position + step).distance_to(d.aim()) < reach:
				s["hit"].append(d)
				if _hit(d, s):
					done = done or s["kind"] != &"seal"
		if not done:
			var q := PhysicsRayQueryParameters3D.create(n.position, n.position + step, 1)
			var h := space.intersect_ray(q)
			if h:
				done = true
				_burst(h["position"], s)
		n.position += step
		_place(s)
		if s["kind"] != &"sword" or randf() < 0.5:
			var c := Color(0.62, 0.84, 1.0, 0.6) if _cool(s) else Color(1.0, 0.76, 0.38, 0.55)
			var w: float = s["size"] * 0.35
			_dot(n.position + Vector3(randf_range(-w, w), randf_range(-w, w), randf_range(-w, w)), s["dir"] * -1.5, 0.35, 0.07 + s["size"] * 0.05, c, 1.0, -0.1)
		if done:
			n.queue_free()
			_shots.erase(s)
	for f: Dictionary in _fx.duplicate():
		f["t"] += dt / f["life"]
		var node: Node3D = f["node"]
		if f["t"] >= 1.0:
			node.queue_free()
			_fx.erase(f)
		elif f["kind"] == "ring":
			(node as MeshInstance3D).set_instance_shader_parameter("age", f["t"])
		else:
			node.position.y += dt * 1.3 * (1.0 - f["t"])
			(node as Label3D).modulate.a = 1.0 - smoothstep(0.6, 1.0, f["t"])
			(node as Label3D).outline_modulate.a = (node as Label3D).modulate.a
	var i := 0
	while i < _p.size():
		var p := _p[i]
		p["t"] += dt
		var a: float = p["t"] / p["life"]
		if a >= 1.0:
			_p[i] = _p[-1]
			_p.pop_back()
			continue
		p["v"] *= exp(-p["drag"] * dt)
		p["p"] += p["v"] * dt
		var z: float = maxf(p["size"] + p["grow"] * a, 0.01)
		_dots.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * z), p["p"]))
		var c: Color = p["c"]
		c.a *= 1.0 - a * a
		_dots.set_instance_color(i, c)
		i += 1
	_dots.visible_instance_count = _p.size()


func _hit(d: Node3D, s: Dictionary) -> bool:
	var dmg: float = s["dmg"] * (s["by"] as Player).power * (s["by"] as Player).rank * ((s["by"] as Player).might() if s["kind"] != &"phap_thien" else 1.0)
	if (s["by"] as Player).blade and s["kind"] in [&"slash", &"wave", &"attack", &"palm"]:
		dmg *= 1.35                        # có Bổn Mệnh Phi Kiếm trợ lực
	if s["by"] is Bot and d is Bot and su.on and su.phase < 3 and not (s["by"] as Bot).solo_:
		dmg *= 0.4                         # bot với bot thì thăm dò là chính, để dành đòn quyết định cho lúc cuối
	if (s["by"] as Player).fury_t > 0.0:
		dmg *= 1.25
	if (s["by"] as Player).fierce:
		dmg *= BiTang.MIGHT
	if not d.hurt(dmg, s["dir"], s["by"], s.get("pierce", 0.0)):
		return false
	if d is Player:
		tu.gain(s["by"], dmg * 0.35)
		if (s["by"] as Player).leech and (s["by"] as Player).alive():
			su.drink(s["by"], d, dmg)
	var at: Vector3 = d.aim() - (s["dir"] as Vector3) * 0.3
	if not s.has("tint"):
		_burst(at, s)
	elif not s["quiet"]:
		sound("strike" if s["heavy"] else "hit", at)
		_quake(at, 0.4 if s["heavy"] else 0.12)
	if d is Khach or (s["by"] != me and d != me):
		return true                         # đòn của người khác thì không hiện số; đối thủ qua mạng thì chờ máy họ báo
	var tint: Color = s["tint"] if s.has("tint") else Color(1.0, 0.82, 0.45) if not _cool(s) else Color(0.75, 0.90, 1.0)
	if s["by"] is Khach:
		tell(me, "trung", [dmg, tint, bool(s.get("heavy", false)), bool(s.get("quiet", false))])
	number(d, dmg, Color(1.0, 0.36, 0.30) if d == me else tint, s.get("heavy", false), s.get("quiet", false))
	return true


## Con số sát thương bay lên từ người trúng đòn.
func number(d: Node3D, dmg: float, tint: Color, heavy: bool, quiet: bool) -> void:
	var l := Label3D.new()
	l.text = str(roundi(dmg))
	l.font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
	l.font_size = 78 if heavy else (42 if quiet else 54)
	l.pixel_size = 0.005
	l.outline_size = 14
	l.modulate = tint
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(l)
	l.global_position = d.aim() + Vector3(randf_range(-0.35, 0.35), 0.75, 0)
	_fx.append({"kind": "text", "node": l, "t": 0.0, "life": 0.85})


func _burst(at: Vector3, s: Dictionary) -> void:
	var big: bool = s["kind"] == &"seal"
	var c := Color(0.62, 0.84, 1.0, 0.9) if _cool(s) else Color(1.0, 0.78, 0.40, 0.9)
	var cut: bool = s["kind"] == &"slash"
	_sparks(at, s["dir"], c, 26 if big else (16 if cut else 9), 9.0 if big or cut else 5.0)
	_ring(at, s["dir"], 4.6 if big else 1.3, 0.45 if big else 0.28, _cool(s))
	if big:
		var g := Vector3(at.x, height(at.x, at.z) + 0.08, at.z)
		if Vector2(at.x, at.z).length() < LIMIT and at.y - g.y < 3.0:
			_ring(g, Vector3.UP, 7.0, 0.6)
			puff(g, 14)
	sound("strike" if big or s.get("heavy", false) else "hit", at)
	_quake(at, 0.55 if big else (0.34 if s.get("heavy", false) else (0.18 if cut else 0.10)))


func _cool(s: Dictionary) -> bool:
	return s["kind"] in [&"sword", &"wave", &"slash"]


func _ring(at: Vector3, normal: Vector3, size: float, life: float, cool := false) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	m.mesh = q
	if cool and _ring_cool == null:
		_ring_cool = _ring_mat.duplicate()
		_ring_cool.set_shader_parameter("tint", Color(0.45, 0.72, 1.0))
	m.material_override = _ring_cool if cool else _ring_mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(m)
	m.global_transform = Transform3D(Basis.looking_at(normal, Vector3.UP if absf(normal.y) < 0.95 else Vector3.RIGHT), at)
	_fx.append({"kind": "ring", "node": m, "t": 0.0, "life": life})


func keep_inside(b: CharacterBody3D) -> void:
	var p := Vector2(b.position.x, b.position.z)
	var q := TienCanh.clamp_in(p)
	var r := q.length()
	if r <= LIMIT or outer(q.x, q.y):
		if b.is_on_floor():
			b.foot = b.position
	elif b.position.y > -4.0 and (b is Bot or r < LIMIT + 1.5) and not b.flying and not _on_path(b, q):
		if b is Bot and maxf(absf(b.foot.x), b.foot.z) > LIMIT:      # đang ở cầu hay Kiếm Trủng: đứng lại chỗ vừa rồi, đừng bị kéo về bí cảnh chính
			q = Vector2(b.foot.x, b.foot.z)
		else:
			q = q.limit_length(LIMIT)      # đi bộ thì không trượt chân khỏi mép
	if q != p:
		b.position.x = q.x
		b.position.z = q.y
	if b.position.z > 500.0:
		return
	if b.position.y < TienCanh.FALL:
		_fished(b)


## Lối ra bậc đá nổi ở mép đông bắc: chỗ duy nhất người đi bộ bước khỏi bí cảnh được.
func _on_path(b: CharacterBody3D, q: Vector2) -> bool:
	return not b is Bot and (not b.is_on_floor() or q.distance_to(Vector2(tien.steps[0].x, tien.steps[0].z)) < 9.0) and absf(q.angle_to(Vector2(tien.steps[0].x, tien.steps[0].z))) < 0.13


## Rơi xuống biển mây: mây nâng trở lại mép bí cảnh, mất một phần máu nhưng không chết.
func _fished(b: CharacterBody3D) -> void:
	var q := Vector2(b.position.x, b.position.z).limit_length(LIMIT - 4.0)
	if b.foot.x < KiemTrung.FROM:          # rơi từ Kiếm Trủng thì về lại Kiếm Trủng
		q = KiemTrung.C + (Vector2(b.foot.x, b.foot.z) - KiemTrung.C).limit_length(KiemTrung.R * 0.62)
		if b.foot.x > trung.to:
			q = Vector2(trung.to - 3.0, 0.0)
	elif b.foot.x > HuyetTri.FROM:
		q = HuyetTri.C + (Vector2(b.foot.x, b.foot.z) - HuyetTri.C).limit_length(HuyetTri.R * 0.62)
		if b.foot.x < chi.to:
			q = Vector2(chi.to + 3.0, 0.0)
	elif b.foot.z > DuocVien.FROM:
		q = DuocVien.C + (Vector2(b.foot.x, b.foot.z) - DuocVien.C).limit_length(DuocVien.R * 0.62)
		if b.foot.z < duoc.to:
			q = Vector2(0.0, duoc.to + 3.0)
	puff(b.position, 10)
	b.position = Vector3(q.x, height(q.x, q.y) + 0.3, q.y)
	b.velocity = Vector3.ZERO
	b.reset_physics_interpolation()
	if b is Player and b.alive():
		b.hp = maxf(b.hp - b.top * 0.12, minf(b.hp, 1.0))
	puff(b.position, 10)
	sound("gio", b.position, 0.8)


const SHARP := [0.8, 0.9, 1.0]    # độ nét cảnh 3D của ba mức
const LONG := [1360, 1600, 1920]   # cạnh dài tối đa của cảnh 3D trên điện thoại
const BLUR := 0.6                  # mờ nhất được phép hạ xuống: thấp hơn nữa thì hình vỡ thành ô vuông
const THIN := 1040.0               # trên điện thoại cạnh dài không bao giờ dưới chừng này điểm ảnh
var _bumpy: Array[StandardMaterial3D] = []
var _stones: Array[GeometryInstance3D] = []
var _beat := 1.0 / 60.0            # nhịp khung hình trung bình
var _since := 0.0
var _cap := 1.0                   # nét hơn mức này thì vừa mới bị giật
var _cap_t := 0.0
var _try := []                    # [nhịp trước khi hạ, độ nét trước khi hạ]: hạ rồi mà không mượt hơn thì trả lại
var _calm_t := 0.0                # đã biết lỗi chậm không nằm ở độ nét: thôi không hạ nữa một lúc


var fixed := false                 # đang đo máy: giữ nguyên độ nét

## Độ nét lúc bắt đầu. Trên điện thoại cạnh dài của cảnh 3D không vượt quá LONG điểm ảnh, như các game lớn vẫn làm.
func sharp() -> float:
	if not OS.has_feature("mobile"):
		return SHARP[fine]
	var s := get_window().size
	return clampf(float(LONG[fine]) / maxf(s.x, s.y), least(), 1.0)


func least() -> float:
	if not OS.has_feature("mobile"):
		return BLUR
	var s := get_window().size
	return clampf(THIN / maxf(s.x, s.y), 0.4, 1.0)


## Tự giữ mượt: máy đuối thì hạ độ nét cảnh 3D từng nấc, khỏe lại thì nâng lên. Chữ và nút bấm luôn nét.
func steady(dt: float) -> void:
	if fine == 2 or fixed:
		return
	_beat = lerpf(_beat, minf(dt, 0.1), 0.06)
	_since += dt
	_cap_t -= dt
	_calm_t -= dt
	if _cap_t <= 0.0:
		_cap = 1.0
	if _since < 0.8:
		return
	var vp := get_viewport()
	var now := vp.scaling_3d_scale
	var to := now
	if not _try.is_empty():
		if _since < 1.8:
			return
		var was: float = _try[0]
		var back: float = _try[1]
		_try = []
		if _beat > was * 0.95:             # mờ đi mà không nhanh hơn: máy nghẽn ở chỗ khác, giữ hình nét
			vp.scaling_3d_scale = back
			_calm_t = 45.0
			_since = 0.0
			return
	if _calm_t > 0.0:
		return
	if _beat > 1.0 / 30.0:
		to = now - 0.12
	elif _beat > 1.0 / 46.0:
		to = now - 0.06
	elif _beat < 1.0 / 56.0 and _since > 3.0:
		to = minf(now + 0.05, _cap - 0.04)
	to = clampf(to, least(), sharp())
	if absf(to - now) < 0.01:
		return
	if to < now:
		_try = [_beat, now]
		_cap = now
		_cap_t = 20.0
	vp.scaling_3d_scale = to
	_since = 0.0


## 0 thấp, 1 vừa, 2 cao.
## Tắt quầng sáng thì khung hình không còn giữ được vùng sáng quá 1, thang AgX kéo trắng thành xám: mức thấp phải dùng thang khác.
func _film(q: int) -> void:
	env.tonemap_mode = Environment.TONE_MAPPER_AGX if q > 0 else Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.04 if q > 0 else 0.90
	env.tonemap_white = 1.0


func quality(q: int) -> void:
	fine = q
	sun.shadow_enabled = q > 0
	env.glow_enabled = q > 0
	_film(q)
	sun.directional_shadow_max_distance = 48.0 if q == 2 else 26.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q == 2 else DirectionalLight3D.SHADOW_ORTHOGONAL
	var vp := get_viewport()
	vp.scaling_3d_scale = sharp()
	vp.mesh_lod_threshold = [5.0, 2.0, 1.0][q]
	_ground_mat.set_shader_parameter("nhe", q == 0)
	(env.sky.sky_material as ShaderMaterial).shader = load("res://shaders/troi_tinh.gdshader" if q == 0 else "res://shaders/troi.gdshader")
	tien.quality(q)
	for b: Array in leafy:                 # đồ họa thấp dùng cây ít lá hơn
		b[0].multimesh.mesh = veg.light[b[1]] if q == 0 else b[1]
	for l in _lamps:
		l.visible = q > 0 or _lamp_thin.is_empty()
	for l in _lamp_thin:
		l.visible = q == 0
	for m in _bumpy:                   # độ lồi lõm của đá, gỗ, vỏ cây: nhìn ở màn nhỏ gần như không thấy
		m.normal_enabled = q > 0
	for r in _stones:
		r.visibility_range_end = [62.0, 80.0, 95.0][q]
	Engine.max_fps = 60 if OS.has_feature("mobile") else 0
	vp.msaa_3d = Viewport.MSAA_4X          # chip điện thoại khử răng cưa ngay trong bộ nhớ ô nên gần như không tốn thêm
	spells.cap = [150, 280, 420][q]
	for g in grass:
		g.multimesh.visible_instance_count = int(g.multimesh.instance_count * [0.27, 0.62, 1.0][q])
		g.visibility_range_end = [27.0, 42.0, 56.0][q]
	for g in duoc.herbs:                   # linh thảo là linh hồn của khu vườn, bớt ít hơn cỏ
		g.multimesh.visible_instance_count = int(g.multimesh.instance_count * [0.52, 0.8, 1.0][q])
		g.visibility_range_end = [34.0, 46.0, 56.0][q]
	grass_mat.set_shader_parameter("reach", [19.0, 31.0, 44.0][q])
