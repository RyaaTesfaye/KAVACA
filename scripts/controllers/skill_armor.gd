class_name SkillArmor
extends Node

@export var durasi_tameng: float = 4.0
@export var cooldown_tameng: float = 11.0
@export var maks_hit_tameng: int = 2
@export var radius_dorong_tameng: float = 72.0
@export var kuat_dorong_tameng: float = 210.0

@export var durasi_terjang: float = 0.22
@export var jarak_terjang: float = 165.0
@export var cooldown_terjang: float = 6.5
@export var damage_terjang: int = 3
@export var radius_terjang: float = 22.0

@export var jeda_cas_full: float = 0.15
@export var radius_full: float = 150.0
@export var damage_full: int = 5
@export var durasi_buff_full: float = 5.0
@export var bonus_damage_full: int = 2
@export var cooldown_full: float = 17.0

@export var sfx_tameng: AudioStream = preload("res://assets/audio/sfx/shockwave.wav")
@export var sfx_terjang: AudioStream = preload("res://assets/audio/sfx/player_dash.wav")
@export var sfx_full: AudioStream = preload("res://assets/audio/sfx/shockwave.wav")

var player: CharacterBody2D = null

var tameng_aktif: bool = false
var sisa_durasi_tameng: float = 0.0
var sisa_hit_tameng: int = 0
var sisa_cd_tameng: float = 0.0
var visual_tameng: Node2D = null
var waktu_pulse_tameng: float = 0.0

var terjang_aktif: bool = false
var sisa_durasi_terjang: float = 0.0
var sisa_cd_terjang: float = 0.0
var arah_terjang: Vector2 = Vector2.DOWN
var timer_afterimage: float = 0.0
var musuh_terkena_terjang: Array[Node] = []

var sedang_cas_full: bool = false
var sisa_cas_full: float = 0.0
var buff_full_aktif: bool = false
var sisa_buff_full: float = 0.0
var sisa_cd_full: float = 0.0
var visual_buff_full: Polygon2D = null
var visual_cas_full: Line2D = null

func inisialisasi(p_player: CharacterBody2D) -> void:
	player = p_player

func _exit_tree() -> void:
	reset_semua_skill()

func _process(delta: float) -> void:
	if visual_tameng and is_instance_valid(visual_tameng):
		waktu_pulse_tameng += delta * 5.0
		var skala_p: float = 1.0 + sin(waktu_pulse_tameng) * 0.06
		visual_tameng.scale = Vector2(skala_p, skala_p)
		visual_tameng.rotation += delta * 1.4
	if visual_buff_full and is_instance_valid(visual_buff_full):
		visual_buff_full.rotation -= delta * 3.0
	if visual_cas_full and is_instance_valid(visual_cas_full) and jeda_cas_full > 0.0:
		var rasio: float = clampf(sisa_cas_full / jeda_cas_full, 0.0, 1.0)
		visual_cas_full.scale = Vector2(0.35 + rasio * 1.1, 0.35 + rasio * 1.1)

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.is_dead:
		return

	if sisa_cd_tameng > 0.0:
		sisa_cd_tameng = maxf(0.0, sisa_cd_tameng - delta)
		GlobalSignal.skill_cooldown_berubah.emit("chest", sisa_cd_tameng, cooldown_tameng)
	if tameng_aktif:
		sisa_durasi_tameng -= delta
		if sisa_durasi_tameng <= 0.0:
			_matikan_tameng(false)

	if sisa_cd_terjang > 0.0:
		sisa_cd_terjang = maxf(0.0, sisa_cd_terjang - delta)
		GlobalSignal.skill_cooldown_berubah.emit("leg", sisa_cd_terjang, cooldown_terjang)
	if terjang_aktif:
		_proses_terjang(delta)

	if sisa_cd_full > 0.0:
		sisa_cd_full = maxf(0.0, sisa_cd_full - delta)
		GlobalSignal.skill_cooldown_berubah.emit("boots", sisa_cd_full, cooldown_full)
	if sedang_cas_full:
		sisa_cas_full -= delta
		if sisa_cas_full <= 0.0:
			sedang_cas_full = false
			_lepas_ledakan_resonansi_kavaca()
	if buff_full_aktif:
		sisa_buff_full -= delta
		if sisa_buff_full <= 0.0:
			_matikan_buff_full()

func coba_aktifkan(nama_armor: String) -> void:
	if player == null or player.is_dead or not player.izin_skill or not GameManager.boleh_kontrol_player():
		return
	match nama_armor:
		"chest":
			aktifkan_tameng_karang()
		"leg":
			aktifkan_terjang_maruta()
		"boots":
			aktifkan_resonansi_kavaca()

func ambil_bonus_damage() -> int:
	return bonus_damage_full if buff_full_aktif else 0

func serap_damage_tameng(posisi_penyerang: Vector2) -> bool:
	if not tameng_aktif or sisa_hit_tameng <= 0:
		return false
	sisa_hit_tameng -= 1
	AudioManager.play_sfx(sfx_tameng, 0.06)
	GlobalSignal.kamera_guncang.emit(3.0, 0.12)
	GameManager.efek_hitstop(0.08, 0.04)
	_spawn_cincin(player.global_position + Vector2(0.0, -6.0), 14.0, 44.0, 0.24, Color(1.0, 0.86, 0.4, 0.95), Color(0.55, 0.85, 1.0, 0.85))
	_dorong_musuh_sekitar(48.0, 140.0, posisi_penyerang)
	if sisa_hit_tameng <= 0:
		_matikan_tameng(true)
		GlobalSignal.tampilkan_pesan.emit("Tameng Karang pecah setelah menahan serangan!")
	else:
		GlobalSignal.tampilkan_pesan.emit("Tameng Karang menahan serangan! (Sisa %d hit)" % sisa_hit_tameng)
	return true

func aktifkan_tameng_karang() -> void:
	if not GameManager.armor_dimiliki.get("chest", false):
		return
	if sisa_cd_tameng > 0.0:
		return
	tameng_aktif = true
	sisa_durasi_tameng = durasi_tameng
	sisa_hit_tameng = maks_hit_tameng
	sisa_cd_tameng = cooldown_tameng
	waktu_pulse_tameng = 0.0

	GlobalSignal.skill_cooldown_berubah.emit("chest", sisa_cd_tameng, cooldown_tameng)
	GlobalSignal.status_skill_aktif.emit("chest", true)
	GlobalSignal.kamera_guncang.emit(3.2, 0.14)
	GlobalSignal.tampilkan_pesan.emit("Tameng Karang Aktif! (Menahan %d Hit)" % maks_hit_tameng)
	AudioManager.play_sfx(sfx_tameng, 0.06)

	_dorong_musuh_sekitar(radius_dorong_tameng, kuat_dorong_tameng, player.global_position)
	_spawn_cincin(player.global_position + Vector2(0.0, -6.0), 12.0, radius_dorong_tameng, 0.3, Color(1.0, 0.82, 0.36, 0.95), Color(0.7, 0.84, 0.98, 0.8))
	_pasang_visual_tameng()

func _dorong_musuh_sekitar(radius: float, kuat: float, pusat: Vector2) -> void:
	for musuh in get_tree().get_nodes_in_group("enemy"):
		if musuh is CharacterBody2D and is_instance_valid(musuh) and not musuh.get("is_dead"):
			var jarak: float = pusat.distance_to(musuh.global_position)
			if jarak <= radius:
				var arah: Vector2 = (musuh.global_position - pusat).normalized()
				if arah == Vector2.ZERO:
					arah = Vector2.UP
				if musuh.get("arah_knockback") != null:
					musuh.arah_knockback = arah
				musuh.velocity = arah * kuat
				musuh.move_and_slide()

func _pasang_visual_tameng() -> void:
	if visual_tameng and is_instance_valid(visual_tameng):
		visual_tameng.queue_free()
	visual_tameng = Node2D.new()
	visual_tameng.position = Vector2(0.0, -7.0)
	visual_tameng.z_index = 6

	var isi: Polygon2D = Polygon2D.new()
	var tepi: Line2D = Line2D.new()
	tepi.width = 2.0
	tepi.closed = true
	tepi.default_color = Color(1.0, 0.84, 0.38, 0.95)
	var titik: PackedVector2Array = PackedVector2Array()
	for i in range(8):
		var sudut: float = TAU * float(i) / 8.0
		titik.append(Vector2.RIGHT.rotated(sudut) * 16.0)
	isi.polygon = titik
	isi.color = Color(0.55, 0.78, 0.98, 0.24)
	tepi.points = titik
	visual_tameng.add_child(isi)
	visual_tameng.add_child(tepi)
	player.add_child(visual_tameng)

func _matikan_tameng(dengan_pecah: bool) -> void:
	if not tameng_aktif and visual_tameng == null:
		return
	tameng_aktif = false
	sisa_durasi_tameng = 0.0
	sisa_hit_tameng = 0
	if visual_tameng and is_instance_valid(visual_tameng):
		visual_tameng.queue_free()
	visual_tameng = null
	if dengan_pecah and player and is_instance_valid(player):
		_spawn_cincin(player.global_position + Vector2(0.0, -6.0), 14.0, 38.0, 0.22, Color(1.0, 0.9, 0.55, 0.95), Color(0.85, 0.92, 1.0, 0.7))
	GlobalSignal.status_skill_aktif.emit("chest", false)

func aktifkan_terjang_maruta() -> void:
	if not GameManager.armor_dimiliki.get("leg", false):
		return
	if sisa_cd_terjang > 0.0 or terjang_aktif or player.sedang_dash:
		return

	var input_dir: Vector2 = Input.get_vector("move_kiri", "move_kanan", "move_atas", "move_bawah")
	arah_terjang = input_dir.normalized() if input_dir != Vector2.ZERO else player.last_dir
	if arah_terjang == Vector2.ZERO:
		arah_terjang = Vector2.DOWN

	if player.state_machine and player.state_machine.current_state and player.state_machine.current_state.name.to_lower() == "attack":
		player.state_machine.ganti_state("idle")
	terjang_aktif = true
	player.sedang_terjang = true
	sisa_durasi_terjang = durasi_terjang
	sisa_cd_terjang = cooldown_terjang
	timer_afterimage = 0.0
	musuh_terkena_terjang.clear()

	player.set_collision_mask_value(3, false)
	player.set_collision_mask_value(6, false)
	player.velocity = arah_terjang * (jarak_terjang / maxf(0.05, durasi_terjang))
	player.update_arah()
	if player.anim:
		player.anim.play("dodge" + player.last_anim_dir, -1, 3.6)

	GlobalSignal.skill_cooldown_berubah.emit("leg", sisa_cd_terjang, cooldown_terjang)
	GlobalSignal.status_skill_aktif.emit("leg", true)
	GlobalSignal.kamera_guncang.emit(2.6, 0.14)
	GlobalSignal.tampilkan_pesan.emit("Terjang Maruta!")
	AudioManager.play_sfx(sfx_terjang, 0.08)
	_spawn_afterimage()
	_spawn_garis_angin()

func _proses_terjang(delta: float) -> void:
	sisa_durasi_terjang -= delta
	timer_afterimage -= delta

	var laju: float = jarak_terjang / maxf(0.05, durasi_terjang)
	player.velocity = arah_terjang * laju

	if timer_afterimage <= 0.0:
		timer_afterimage = 0.055
		_spawn_afterimage()

	var dmg_total: int = damage_terjang + GameManager.bonus_damage + ambil_bonus_damage()
	if player.resonance_aktif:
		dmg_total *= 2

	for musuh in get_tree().get_nodes_in_group("enemy"):
		if musuh is Node2D and is_instance_valid(musuh) and not musuh.get("is_dead"):
			if musuh_terkena_terjang.has(musuh):
				continue
			if player.global_position.distance_to(musuh.global_position) <= radius_terjang:
				musuh_terkena_terjang.append(musuh)
				if musuh.has_method("_on_hurtbox_kena_hit"):
					musuh._on_hurtbox_kena_hit(dmg_total, player.global_position)
				if musuh is CharacterBody2D:
					var dorong: Vector2 = (musuh.global_position - player.global_position).normalized()
					if dorong == Vector2.ZERO:
						dorong = arah_terjang
					musuh.velocity = dorong * 170.0

	if sisa_durasi_terjang <= 0.0:
		_akhiri_terjang()

func _akhiri_terjang() -> void:
	if not terjang_aktif:
		return
	terjang_aktif = false
	sisa_durasi_terjang = 0.0
	musuh_terkena_terjang.clear()
	if player and is_instance_valid(player):
		player.sedang_terjang = false
		player.set_collision_mask_value(3, true)
		player.set_collision_mask_value(6, true)
		player.velocity = Vector2.ZERO
		if is_inside_tree() and player.state_machine and not player.is_dead:
			player.state_machine.ganti_state("idle")
	GlobalSignal.status_skill_aktif.emit("leg", false)

func _spawn_afterimage() -> void:
	if player == null or player.sprite == null or player.get_parent() == null:
		return
	var bayangan: Sprite2D = Sprite2D.new()
	bayangan.texture = player.sprite.texture
	bayangan.hframes = player.sprite.hframes
	bayangan.vframes = player.sprite.vframes
	bayangan.frame = player.sprite.frame
	bayangan.flip_h = player.sprite.flip_h
	bayangan.offset = player.sprite.offset
	bayangan.scale = player.sprite.scale
	bayangan.global_position = player.global_position
	bayangan.modulate = Color(0.32, 0.94, 1.0, 0.72)
	bayangan.z_index = 4
	player.get_parent().add_child(bayangan)
	var tw: Tween = bayangan.create_tween()
	tw.tween_property(bayangan, "modulate:a", 0.0, 0.25)
	tw.tween_callback(bayangan.queue_free)

func _spawn_garis_angin() -> void:
	if player == null or player.get_parent() == null:
		return
	var garis: Line2D = Line2D.new()
	garis.width = 2.4
	garis.default_color = Color(0.45, 0.98, 1.0, 0.9)
	garis.z_index = 5
	var tegak: Vector2 = Vector2(-arah_terjang.y, arah_terjang.x)
	var asal: Vector2 = player.global_position + Vector2(0.0, -6.0)
	garis.points = PackedVector2Array([
		asal - arah_terjang * 14.0 + tegak * 4.0,
		asal + arah_terjang * 24.0 + tegak * 4.0
	])
	player.get_parent().add_child(garis)
	var tw: Tween = garis.create_tween()
	tw.tween_property(garis, "modulate:a", 0.0, 0.22)
	tw.tween_callback(garis.queue_free)

func aktifkan_resonansi_kavaca() -> void:
	if not GameManager.armor_dimiliki.get("boots", false):
		return
	if sisa_cd_full > 0.0 or sedang_cas_full:
		return
	sedang_cas_full = true
	sisa_cas_full = jeda_cas_full
	sisa_cd_full = cooldown_full

	GlobalSignal.skill_cooldown_berubah.emit("boots", sisa_cd_full, cooldown_full)
	GlobalSignal.status_skill_aktif.emit("boots", true)
	GlobalSignal.tampilkan_pesan.emit("Resonansi Kavaca!")
	_pasang_visual_cas_full()

func _pasang_visual_cas_full() -> void:
	if visual_cas_full and is_instance_valid(visual_cas_full):
		visual_cas_full.queue_free()
	visual_cas_full = Line2D.new()
	visual_cas_full.width = 2.5
	visual_cas_full.closed = true
	visual_cas_full.default_color = Color(1.0, 0.88, 0.36, 0.95)
	visual_cas_full.position = Vector2(0.0, -6.0)
	visual_cas_full.z_index = 7
	var titik: PackedVector2Array = PackedVector2Array()
	for i in range(20):
		var s: float = TAU * float(i) / 20.0
		titik.append(Vector2.RIGHT.rotated(s) * 24.0)
	visual_cas_full.points = titik
	player.add_child(visual_cas_full)

func _lepas_ledakan_resonansi_kavaca() -> void:
	if visual_cas_full and is_instance_valid(visual_cas_full):
		visual_cas_full.queue_free()
	visual_cas_full = null
	if player == null or not is_instance_valid(player) or player.is_dead:
		GlobalSignal.status_skill_aktif.emit("boots", false)
		return

	var pusat: Vector2 = player.global_position + Vector2(0.0, -6.0)
	AudioManager.play_sfx(sfx_full, 0.04)
	GlobalSignal.kamera_guncang.emit(6.8, 0.28)
	GameManager.efek_hitstop(0.07, 0.05)

	_spawn_cincin(pusat, 14.0, radius_full, 0.46, Color(1.0, 0.86, 0.34, 0.98), Color(0.32, 0.84, 1.0, 0.92))
	_spawn_cincin(pusat, 8.0, radius_full * 0.72, 0.34, Color(1.0, 0.96, 0.75, 0.85), Color(1.0, 0.78, 0.25, 0.8))

	if player.sprite:
		player.sprite.modulate = Color(2.4, 2.1, 1.2, 1.0)
		var tw_f: Tween = player.create_tween()
		tw_f.tween_property(player.sprite, "modulate", _warna_normal_player(), 0.26)

	var dmg_aoe: int = damage_full + GameManager.bonus_damage * 2
	if player.resonance_aktif:
		dmg_aoe *= 2

	for musuh in get_tree().get_nodes_in_group("enemy"):
		if musuh is Node2D and is_instance_valid(musuh) and not musuh.get("is_dead"):
			if pusat.distance_to(musuh.global_position) <= radius_full:
				if musuh.has_method("_on_hurtbox_kena_hit"):
					musuh._on_hurtbox_kena_hit(dmg_aoe, pusat)
				if musuh is CharacterBody2D:
					var arah_k: Vector2 = (musuh.global_position - pusat).normalized()
					if arah_k == Vector2.ZERO:
						arah_k = Vector2.UP
					musuh.velocity = arah_k * 260.0

	_hancurkan_proyektil_dan_gas(pusat, radius_full)
	_aktifkan_buff_full()

func _hancurkan_proyektil_dan_gas(pusat: Vector2, radius: float) -> void:
	var daftar_hapus: Array[Node] = []
	for grup in ["proyektil_musuh", "gas_racun"]:
		for n in get_tree().get_nodes_in_group(grup):
			if n is Node2D and is_instance_valid(n) and not daftar_hapus.has(n):
				if pusat.distance_to(n.global_position) <= radius:
					daftar_hapus.append(n)
	if player.get_parent():
		for anak in player.get_parent().get_children():
			if anak is Node2D and is_instance_valid(anak) and not daftar_hapus.has(anak):
				if anak is ProyektilMusuh or anak is ProyektilAksa or anak is GasRacun:
					if pusat.distance_to(anak.global_position) <= radius:
						daftar_hapus.append(anak)
	for target in daftar_hapus:
		if is_instance_valid(target):
			_spawn_cincin(target.global_position, 4.0, 16.0, 0.18, Color(1.0, 0.9, 0.45, 0.95), Color(0.5, 0.9, 1.0, 0.7))
			target.queue_free()

func _aktifkan_buff_full() -> void:
	buff_full_aktif = true
	sisa_buff_full = durasi_buff_full
	if player.has_method("update_stat_player"):
		player.update_stat_player()
	if visual_buff_full and is_instance_valid(visual_buff_full):
		visual_buff_full.queue_free()
	visual_buff_full = Polygon2D.new()
	var titik: PackedVector2Array = PackedVector2Array()
	for i in range(16):
		var s: float = TAU * float(i) / 16.0
		var r: float = 15.0 if i % 2 == 0 else 11.5
		titik.append(Vector2.RIGHT.rotated(s) * r)
	visual_buff_full.polygon = titik
	visual_buff_full.color = Color(1.0, 0.86, 0.35, 0.24)
	visual_buff_full.position = Vector2(0.0, -5.0)
	visual_buff_full.z_index = -1
	player.add_child(visual_buff_full)
	GlobalSignal.tampilkan_pesan.emit("Resonansi Kavaca! (+%d Damage selama %ds)" % [bonus_damage_full, int(durasi_buff_full)])

func _matikan_buff_full() -> void:
	if not buff_full_aktif and visual_buff_full == null:
		return
	buff_full_aktif = false
	sisa_buff_full = 0.0
	if visual_buff_full and is_instance_valid(visual_buff_full):
		visual_buff_full.queue_free()
	visual_buff_full = null
	if player and is_instance_valid(player) and player.has_method("update_stat_player"):
		player.update_stat_player()
	GlobalSignal.status_skill_aktif.emit("boots", false)

func _warna_normal_player() -> Color:
	if player and player.resonance_aktif:
		return Color(0.82, 0.96, 1.0, 1.0)
	return Color.WHITE

func _spawn_cincin(posisi: Vector2, r_awal: float, r_maks: float, durasi: float, warna_luar: Color, warna_dalam: Color) -> void:
	if player == null or player.get_parent() == null:
		return
	var pulse: GelombangResonansi = GelombangResonansi.new()
	pulse.global_position = posisi
	pulse.radius_awal = r_awal
	pulse.radius_maks = r_maks
	pulse.durasi = durasi
	player.get_parent().add_child(pulse)
	if pulse.cincin_luar:
		pulse.cincin_luar.default_color = warna_luar
	if pulse.cincin_dalam:
		pulse.cincin_dalam.default_color = warna_dalam

func reset_semua_skill() -> void:
	_matikan_tameng(false)
	_akhiri_terjang()
	sedang_cas_full = false
	sisa_cas_full = 0.0
	if visual_cas_full and is_instance_valid(visual_cas_full):
		visual_cas_full.queue_free()
	visual_cas_full = null
	_matikan_buff_full()
	sisa_cd_tameng = 0.0
	sisa_cd_terjang = 0.0
	sisa_cd_full = 0.0
	GlobalSignal.skill_cooldown_berubah.emit("chest", 0.0, cooldown_tameng)
	GlobalSignal.skill_cooldown_berubah.emit("leg", 0.0, cooldown_terjang)
	GlobalSignal.skill_cooldown_berubah.emit("boots", 0.0, cooldown_full)
	GlobalSignal.status_skill_aktif.emit("chest", false)
	GlobalSignal.status_skill_aktif.emit("leg", false)
	GlobalSignal.status_skill_aktif.emit("boots", false)
