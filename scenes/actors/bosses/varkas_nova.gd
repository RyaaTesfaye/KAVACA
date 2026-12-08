extends State

const SCENE_PROYEKTIL: PackedScene = preload("res://scenes/objects/projectiles/proyektil_musuh.tscn")

enum FaseNova { CAS, TEMBAK, PULIH }

var fase: FaseNova = FaseNova.CAS
var waktu: float = 0.0
var visual_cas: Line2D = null

func masuk() -> void:
	aktor.velocity = Vector2.ZERO
	aktor.hadap_ke_target()
	fase = FaseNova.CAS
	waktu = 0.55
	aktor.mainkan_anim("attack", Vector2.ZERO, true)
	aktor.sprite.modulate = Color(1.9, 0.65, 0.9, 1.0)
	_buat_visual_cas()

func update_physics(delta: float) -> void:
	waktu -= delta
	if visual_cas and is_instance_valid(visual_cas) and fase == FaseNova.CAS:
		var r: float = clampf(waktu / 0.55, 0.0, 1.0)
		visual_cas.scale = Vector2(0.45 + r * 1.15, 0.45 + r * 1.15)
		visual_cas.rotation += delta * 4.0
		
	if fase == FaseNova.CAS and waktu <= 0.0:
		_hapus_visual_cas()
		_lepaskan_nova(10, 0.0, 165.0)
		if aktor.hp <= int(aktor.max_hp * 0.32):
			fase = FaseNova.TEMBAK
			waktu = 0.32
		else:
			aktor.sprite.modulate = aktor.warna_dasar
			fase = FaseNova.PULIH
			waktu = 0.48
	elif fase == FaseNova.TEMBAK and waktu <= 0.0:
		_lepaskan_nova(8, PI / 8.0, 180.0)
		aktor.sprite.modulate = aktor.warna_dasar
		fase = FaseNova.PULIH
		waktu = 0.5
	elif fase == FaseNova.PULIH and waktu <= 0.0:
		pindah_state.emit("aksa_idle")

func _lepaskan_nova(jumlah: int, sudut_awal: float, kecepatan: float) -> void:
	if aktor.get_parent() == null:
		return
	AudioManager.play_sfx(aktor.sfx_shoot, 0.04)
	GlobalSignal.kamera_guncang.emit(4.8, 0.2)
	var pulse: GelombangResonansi = GelombangResonansi.new()
	pulse.global_position = aktor.global_position + Vector2(0, -10)
	pulse.radius_awal = 12.0
	pulse.radius_maks = 78.0
	pulse.durasi = 0.35
	aktor.get_parent().add_child(pulse)
	if pulse.cincin_luar:
		pulse.cincin_luar.default_color = Color(1.0, 0.32, 0.52, 0.95)
	if pulse.cincin_dalam:
		pulse.cincin_dalam.default_color = Color(0.82, 0.38, 1.0, 0.9)
		
	for i in range(jumlah):
		var sudut: float = sudut_awal + TAU * float(i) / float(jumlah)
		var arah: Vector2 = Vector2.RIGHT.rotated(sudut)
		var proj: Node2D = SCENE_PROYEKTIL.instantiate() as Node2D
		proj.global_position = aktor.global_position + Vector2(0, -10) + arah * 14.0
		proj.setup("sihir", arah, aktor.damage_proyektil, kecepatan)
		aktor.get_parent().add_child(proj)

func _buat_visual_cas() -> void:
	visual_cas = aktor.get("visual_cas_nova") as Line2D
	if visual_cas:
		visual_cas.scale = Vector2(1.6, 1.6)
		visual_cas.rotation = 0.0
		visual_cas.visible = true

func _hapus_visual_cas() -> void:
	if visual_cas:
		visual_cas.visible = false
	visual_cas = null

func keluar() -> void:
	_hapus_visual_cas()
	if aktor.sprite:
		aktor.sprite.modulate = aktor.warna_dasar
