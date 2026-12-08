extends State

enum FaseBlink { MENGHILANG, KUNCI_TARGET, MUNCUL, PULIH }

const RADIUS_LEDAKAN: float = 88.0

var fase: FaseBlink = FaseBlink.MENGHILANG
var waktu: float = 0.0
var posisi_tujuan: Vector2 = Vector2.ZERO
var node_indikator: Node2D = null

func masuk() -> void:
	aktor.velocity = Vector2.ZERO
	aktor.hadap_ke_target()
	fase = FaseBlink.MENGHILANG
	waktu = 0.24
	aktor.mainkan_anim("attack", Vector2.ZERO, true)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(aktor.sprite, "modulate:a", 0.0, 0.22)
	tw.tween_property(aktor.sprite, "scale", Vector2(aktor.skala_sprite_awal.x * 0.5, aktor.skala_sprite_awal.y * 1.35), 0.22)
	AudioManager.play_sfx(aktor.sfx_shoot, 0.06)

func update_physics(delta: float) -> void:
	waktu -= delta
	match fase:
		FaseBlink.MENGHILANG:
			if waktu <= 0.0:
				_mulai_kunci_target()
		FaseBlink.KUNCI_TARGET:
			if node_indikator and is_instance_valid(node_indikator):
				node_indikator.modulate.a = 0.65 + 0.35 * sin(waktu * 42.0)
			if waktu <= 0.0:
				_muncul_dan_ledakkan()
		FaseBlink.MUNCUL:
			if waktu <= 0.0:
				fase = FaseBlink.PULIH
				waktu = 0.38 if aktor.sedang_fase_dua() else 0.52
		FaseBlink.PULIH:
			if waktu <= 0.0:
				pindah_state.emit("aksa_idle")

func _mulai_kunci_target() -> void:
	fase = FaseBlink.KUNCI_TARGET
	waktu = 0.38 if aktor.sedang_fase_dua() else 0.48
	aktor.set_mode_udara(true)
	if aktor.target != null and is_instance_valid(aktor.target):
		var offset_acak: Vector2 = Vector2.RIGHT.rotated(randf() * TAU) * 24.0
		posisi_tujuan = aktor.target.global_position + offset_acak
	else:
		posisi_tujuan = aktor.global_position
	aktor.global_position = posisi_tujuan
	_buat_indikator()

func _buat_indikator() -> void:
	_hapus_indikator()
	if aktor.get_parent() == null:
		return
	node_indikator = Node2D.new()
	node_indikator.z_index = -1
	node_indikator.global_position = posisi_tujuan
	
	var isi: Polygon2D = Polygon2D.new()
	var garis: Line2D = Line2D.new()
	garis.width = 2.4
	garis.closed = true
	garis.default_color = Color(0.95, 0.25, 0.45, 0.95)
	var titik: PackedVector2Array = PackedVector2Array()
	for i in range(28):
		var s: float = TAU * float(i) / 28.0
		titik.append(Vector2.RIGHT.rotated(s) * RADIUS_LEDAKAN)
	isi.polygon = titik
	isi.color = Color(0.75, 0.12, 0.35, 0.28)
	garis.points = titik
	node_indikator.add_child(isi)
	node_indikator.add_child(garis)
	aktor.get_parent().add_child(node_indikator)

func _muncul_dan_ledakkan() -> void:
	fase = FaseBlink.MUNCUL
	waktu = 0.16
	_hapus_indikator()
	aktor.set_mode_udara(false)
	aktor.hadap_ke_target()
	aktor.mainkan_anim("attack", Vector2.ZERO, true)
	aktor.sprite.modulate = Color(2.2, 0.7, 1.1, 1.0)
	aktor.sprite.scale = Vector2(aktor.skala_sprite_awal.x * 1.2, aktor.skala_sprite_awal.y * 0.85)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(aktor.sprite, "modulate", aktor.warna_dasar, 0.2)
	tw.tween_property(aktor.sprite, "scale", aktor.skala_sprite_awal, 0.2).set_trans(Tween.TRANS_BACK)
	
	if aktor.get_parent():
		var gelombang: ShockwaveSlam = ShockwaveSlam.new()
		gelombang.global_position = aktor.global_position
		gelombang.radius_maks = RADIUS_LEDAKAN
		gelombang.damage = aktor.damage_slam
		aktor.get_parent().add_child(gelombang)
		
	AudioManager.play_sfx(aktor.sfx_slam, 0.05)
	GlobalSignal.kamera_guncang.emit(7.0, 0.28)

func _hapus_indikator() -> void:
	if node_indikator and is_instance_valid(node_indikator):
		node_indikator.queue_free()
	node_indikator = null

func keluar() -> void:
	_hapus_indikator()
	if aktor.sprite:
		aktor.sprite.modulate = aktor.warna_dasar
		aktor.sprite.scale = aktor.skala_sprite_awal
	if not aktor.is_dead:
		aktor.set_mode_udara(false)
