class_name CuacaAmbient
extends Node2D

enum ModeCuaca {
	ANGIN_SEPOI,
	DAUN_GUGUR,
	ABU_KEBAKARAN,
	HUTAN_MISTIS,
	DEBU_KUNO
}

const TEX_WIND: Texture2D = preload("res://assets/sprites/Weather effects/Wind_Anim.png")

@export var mode_cuaca: ModeCuaca = ModeCuaca.ANGIN_SEPOI
@export var jumlah_partikel: int = 20

var partikel_list: Array[Dictionary] = []
var angin_list: Array[Dictionary] = []
var rng = RandomNumberGenerator.new()
var waktu_global: float = 0.0

func _ready() -> void:
	z_index = 40
	rng.randomize()
	_bangun_partikel()
	if mode_cuaca in [ModeCuaca.ANGIN_SEPOI, ModeCuaca.DAUN_GUGUR, ModeCuaca.HUTAN_MISTIS]:
		_bangun_hembusan_angin()

func _ambil_pusat_kamera() -> Vector2:
	var cam = get_viewport().get_camera_2d()
	if cam:
		return cam.get_screen_center_position()
	return global_position

func _bangun_partikel() -> void:
	var pusat = _ambil_pusat_kamera()
	for i in range(jumlah_partikel):
		var p = Polygon2D.new()
		p.polygon = _bentuk_partikel()
		p.color = _warna_partikel()
		add_child(p)
		
		var data = {
			"node": p,
			"pos": pusat + Vector2(rng.randf_range(-260.0, 260.0), rng.randf_range(-160.0, 160.0)),
			"vel": _kecepatan_partikel(),
			"fase": rng.randf_range(0.0, TAU),
			"skala": rng.randf_range(0.75, 1.35),
			"alpha_dasar": p.color.a
		}
		p.position = data["pos"]
		p.scale = Vector2.ONE * data["skala"]
		partikel_list.append(data)

func _bangun_hembusan_angin() -> void:
	var jumlah_angin: int = 3 if mode_cuaca == ModeCuaca.HUTAN_MISTIS else 2
	for i in range(jumlah_angin):
		var sp = Sprite2D.new()
		sp.texture = TEX_WIND
		sp.hframes = 14
		sp.vframes = 1
		sp.modulate = Color(1.0, 1.0, 1.0, 0.38 if mode_cuaca == ModeCuaca.ANGIN_SEPOI else 0.3)
		sp.scale = Vector2(1.35, 1.35)
		sp.visible = false
		add_child(sp)
		angin_list.append({
			"node": sp,
			"aktif": false,
			"t": 0.0,
			"tunggu": rng.randf_range(0.8, 4.2) + float(i) * 1.4,
			"vel_x": rng.randf_range(38.0, 62.0)
		})

func _bentuk_partikel() -> PackedVector2Array:
	match mode_cuaca:
		ModeCuaca.DAUN_GUGUR:
			return PackedVector2Array([Vector2(-2.2, 0), Vector2(0, -1.3), Vector2(2.2, 0), Vector2(0, 1.3)])
		ModeCuaca.ABU_KEBAKARAN:
			return PackedVector2Array([Vector2(-1.4, -1.4), Vector2(1.4, -1.4), Vector2(1.4, 1.4), Vector2(-1.4, 1.4)])
		_:
			return PackedVector2Array([Vector2(-1.5, 0), Vector2(0, -1.5), Vector2(1.5, 0), Vector2(0, 1.5)])

func _warna_partikel() -> Color:
	match mode_cuaca:
		ModeCuaca.ANGIN_SEPOI:
			var pilihan: Array[Color] = [
				Color(1.0, 0.98, 0.88, 0.65),
				Color(1.0, 0.86, 0.9, 0.6),
				Color(0.95, 1.0, 0.82, 0.55)
			]
			return pilihan[rng.randi_range(0, pilihan.size() - 1)]
		ModeCuaca.DAUN_GUGUR:
			var pilihan_d: Array[Color] = [
				Color(0.96, 0.76, 0.28, 0.78),
				Color(0.88, 0.62, 0.22, 0.74),
				Color(0.98, 0.86, 0.44, 0.72)
			]
			return pilihan_d[rng.randi_range(0, pilihan_d.size() - 1)]
		ModeCuaca.ABU_KEBAKARAN:
			if rng.randf() < 0.62:
				return Color(1.0, rng.randf_range(0.38, 0.72), 0.14, 0.85)
			return Color(0.26, 0.22, 0.24, 0.55)
		ModeCuaca.HUTAN_MISTIS:
			var r: float = rng.randf()
			if r < 0.45:
				return Color(0.98, 0.96, 0.52, 0.78) # kunang-kunang hangat
			elif r < 0.75:
				return Color(0.45, 0.95, 0.88, 0.65) # spora rimba cyan
			return Color(0.54, 0.82, 0.36, 0.68) # daun rimba gugur
		ModeCuaca.DEBU_KUNO:
			return Color(0.56, 0.76, 0.98, 0.38)
	return Color.WHITE

func _kecepatan_partikel() -> Vector2:
	match mode_cuaca:
		ModeCuaca.ANGIN_SEPOI:
			return Vector2(rng.randf_range(12.0, 24.0), rng.randf_range(4.0, 10.0))
		ModeCuaca.DAUN_GUGUR:
			return Vector2(rng.randf_range(8.0, 18.0), rng.randf_range(10.0, 18.0))
		ModeCuaca.ABU_KEBAKARAN:
			return Vector2(rng.randf_range(10.0, 24.0), rng.randf_range(-26.0, -12.0))
		ModeCuaca.HUTAN_MISTIS:
			return Vector2(rng.randf_range(-6.0, 10.0), rng.randf_range(-7.0, 7.0))
		ModeCuaca.DEBU_KUNO:
			return Vector2(rng.randf_range(-5.0, 5.0), rng.randf_range(-10.0, -4.0))
	return Vector2.ZERO

func _process(delta: float) -> void:
	waktu_global += delta
	var pusat = _ambil_pusat_kamera()
	var batas_x: float = 270.0
	var batas_y: float = 165.0
	
	for data in partikel_list:
		var node: Polygon2D = data["node"]
		var pos: Vector2 = data["pos"]
		var vel: Vector2 = data["vel"]
		var fase: float = data["fase"]
		
		var goyang_x: float = sin(waktu_global * 1.8 + fase) * 8.0
		var goyang_y: float = cos(waktu_global * 1.4 + fase) * 5.0
		pos += (vel + Vector2(goyang_x, goyang_y)) * delta
		
		# Wrap lembut agar selalu hadir di sekitar layar kamera
		if pos.x > pusat.x + batas_x:
			pos.x = pusat.x - batas_x + rng.randf_range(0.0, 20.0)
			pos.y = pusat.y + rng.randf_range(-batas_y, batas_y)
		elif pos.x < pusat.x - batas_x:
			pos.x = pusat.x + batas_x - rng.randf_range(0.0, 20.0)
			pos.y = pusat.y + rng.randf_range(-batas_y, batas_y)
			
		if pos.y > pusat.y + batas_y:
			pos.y = pusat.y - batas_y + rng.randf_range(0.0, 15.0)
			pos.x = pusat.x + rng.randf_range(-batas_x, batas_x)
		elif pos.y < pusat.y - batas_y:
			pos.y = pusat.y + batas_y - rng.randf_range(0.0, 15.0)
			pos.x = pusat.x + rng.randf_range(-batas_x, batas_x)
			
		data["pos"] = pos
		node.position = pos
		
		if mode_cuaca == ModeCuaca.DAUN_GUGUR or mode_cuaca == ModeCuaca.ANGIN_SEPOI:
			node.rotation = sin(waktu_global * 2.6 + fase) * 0.8
		elif mode_cuaca == ModeCuaca.HUTAN_MISTIS or mode_cuaca == ModeCuaca.ABU_KEBAKARAN:
			var kelip: float = 0.55 + 0.45 * sin(waktu_global * 4.2 + fase)
			node.color.a = float(data["alpha_dasar"]) * kelip
			
	for a in angin_list:
		var sp: Sprite2D = a["node"]
		if not a["aktif"]:
			a["tunggu"] = float(a["tunggu"]) - delta
			if float(a["tunggu"]) <= 0.0:
				a["aktif"] = true
				a["t"] = 0.0
				sp.position = pusat + Vector2(rng.randf_range(-210.0, 90.0), rng.randf_range(-115.0, 115.0))
				sp.frame = 0
				sp.visible = true
		else:
			a["t"] = float(a["t"]) + delta
			sp.position.x += float(a["vel_x"]) * delta
			var idx: int = int(float(a["t"]) * 12.0)
			if idx >= 14:
				a["aktif"] = false
				a["tunggu"] = rng.randf_range(2.2, 5.5)
				sp.visible = false
			else:
				sp.frame = idx
