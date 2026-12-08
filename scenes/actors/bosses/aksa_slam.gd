extends State

enum FaseSlam { PERSIAPAN, MELAYANG, TERKUNCI, TURUN, PULIH }

const TINGGI_LOMPAT = -175.0
const RADIUS_SLAM = 96.0

var fase: FaseSlam = FaseSlam.PERSIAPAN
var waktu: float = 0.0
var node_indikator: Node2D = null
var bayangan: Polygon2D = null

func masuk() -> void:
	aktor.velocity = Vector2.ZERO
	aktor.hadap_ke_target()
	aktor.mainkan_anim("idle")
	
	fase = FaseSlam.PERSIAPAN
	waktu = 0.28
	aktor.sprite.scale = Vector2(aktor.skala_sprite_awal.x * 1.2, aktor.skala_sprite_awal.y * 0.75)

func update_physics(delta: float) -> void:
	waktu -= delta
	
	match fase:
		FaseSlam.PERSIAPAN:
			if waktu <= 0.0:
				_mulai_melayang()
				
		FaseSlam.MELAYANG:
			if aktor.target != null and is_instance_valid(aktor.target):
				var kec_udara = 165.0 if aktor.sedang_fase_dua() else 135.0
				aktor.global_position = aktor.global_position.move_toward(aktor.target.global_position, kec_udara * delta)
			if node_indikator and is_instance_valid(node_indikator):
				node_indikator.global_position = aktor.global_position
			if waktu <= 0.0:
				fase = FaseSlam.TERKUNCI
				waktu = 0.34 if aktor.sedang_fase_dua() else 0.42
				_tandai_indikator_terkunci()
				
		FaseSlam.TERKUNCI:
			if node_indikator and is_instance_valid(node_indikator):
				node_indikator.modulate.a = 0.65 + 0.35 * sin(waktu * 45.0)
			if waktu <= 0.0:
				fase = FaseSlam.TURUN
				waktu = 0.11
				var tw = create_tween()
				tw.tween_property(aktor.sprite, "position:y", aktor.posisi_sprite_awal.y, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				
		FaseSlam.TURUN:
			if waktu <= 0.0:
				_hantam_tanah()
				
		FaseSlam.PULIH:
			if waktu <= 0.0:
				pindah_state.emit("aksa_idle")

func _mulai_melayang() -> void:
	fase = FaseSlam.MELAYANG
	waktu = 0.6
	aktor.set_mode_udara(true)
	aktor.sprite.scale = Vector2(aktor.skala_sprite_awal.x * 0.85, aktor.skala_sprite_awal.y * 1.25)
	
	var tw = create_tween()
	tw.tween_property(aktor.sprite, "position:y", TINGGI_LOMPAT, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	_buat_bayangan_dan_indikator()

func _buat_bayangan_dan_indikator() -> void:
	bayangan = Polygon2D.new()
	var titik_b = PackedVector2Array()
	for i in range(16):
		var s = TAU * float(i) / 16.0
		titik_b.append(Vector2(cos(s) * 18.0, sin(s) * 9.0))
	bayangan.polygon = titik_b
	bayangan.color = Color(0, 0, 0, 0.42)
	bayangan.z_index = -1
	aktor.add_child(bayangan)
	
	if aktor.get_parent() == null:
		return
	node_indikator = Node2D.new()
	node_indikator.z_index = -1
	node_indikator.global_position = aktor.global_position
	
	var isi = Polygon2D.new()
	var garis = Line2D.new()
	garis.width = 2.0
	garis.closed = true
	garis.default_color = Color(1.0, 0.25, 0.3, 0.85)
	
	var titik_lingkar = PackedVector2Array()
	for i in range(28):
		var sudut = TAU * float(i) / 28.0
		titik_lingkar.append(Vector2.RIGHT.rotated(sudut) * RADIUS_SLAM)
	isi.polygon = titik_lingkar
	isi.color = Color(1.0, 0.18, 0.22, 0.22)
	garis.points = titik_lingkar
	
	node_indikator.add_child(isi)
	node_indikator.add_child(garis)
	aktor.get_parent().add_child(node_indikator)

func _tandai_indikator_terkunci() -> void:
	if node_indikator and is_instance_valid(node_indikator):
		var isi = node_indikator.get_child(0) as Polygon2D
		var garis = node_indikator.get_child(1) as Line2D
		if isi:
			isi.color = Color(1.0, 0.3, 0.2, 0.38)
		if garis:
			garis.default_color = Color(1.0, 0.9, 0.5, 1.0)
			garis.width = 3.0

func _hantam_tanah() -> void:
	fase = FaseSlam.PULIH
	waktu = 0.45 if aktor.sedang_fase_dua() else 0.65
	
	aktor.sprite.position = aktor.posisi_sprite_awal
	aktor.sprite.scale = Vector2(aktor.skala_sprite_awal.x * 1.25, aktor.skala_sprite_awal.y * 0.72)
	var tw = create_tween()
	tw.tween_property(aktor.sprite, "scale", aktor.skala_sprite_awal, 0.22).set_trans(Tween.TRANS_BACK)
	
	_bersihkan_visual_slam()
	aktor.set_mode_udara(false)
	
	if aktor.get_parent():
		var gelombang = ShockwaveSlam.new()
		gelombang.global_position = aktor.global_position
		gelombang.radius_maks = RADIUS_SLAM
		gelombang.damage = aktor.damage_slam
		aktor.get_parent().add_child(gelombang)
		
	AudioManager.play_sfx(aktor.sfx_slam, 0.05)
	GlobalSignal.kamera_guncang.emit(8.0, 0.32)

func _bersihkan_visual_slam() -> void:
	if bayangan and is_instance_valid(bayangan):
		bayangan.queue_free()
	bayangan = null
	if node_indikator and is_instance_valid(node_indikator):
		node_indikator.queue_free()
	node_indikator = null

func keluar() -> void:
	_bersihkan_visual_slam()
	aktor.sprite.position = aktor.posisi_sprite_awal
	aktor.sprite.scale = aktor.skala_sprite_awal
	if not aktor.is_dead:
		aktor.set_mode_udara(false)
