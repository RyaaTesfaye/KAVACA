extends Area2D

@export_file("*.tscn") var target_scene: String
@export var daftar_altar: Array[StaticBody2D]
@export var daftar_obor: Array[StaticBody2D]
@export var mode_victory: bool = false
@export var teks_interaksi: String = ""
@export var teks_transisi: String = "Memasuki Area Berikutnya..."
@export var terkunci_cutscene: bool = false
@export var id_boss_tujuan: String = ""
@export var sfx_portal_buka: AudioStream = preload("res://assets/audio/sfx/portal_opening.wav")
@export var sfx_portal_loop: AudioStream = preload("res://assets/audio/sfx/portal_sound.wav")
@export var sfx_teleport: AudioStream = preload("res://assets/audio/sfx/teleport_next_world.wav")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var label_info: Label = $LabelInfo
@onready var audio_portal: AudioStreamPlayer2D = $AudioPortalLoop

var jumlah_nyala: int = 0
var portal_aktif: bool = false
var player_di_portal: bool = false
var sedang_pindah: bool = false
var sedang_sorot_lokal: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	anim.process_mode = Node.PROCESS_MODE_ALWAYS
	anim.play("mati")
	if audio_portal:
		if sfx_portal_loop != null:
			audio_portal.stream = sfx_portal_loop
		if not audio_portal.finished.is_connected(_on_audio_portal_finished):
			audio_portal.finished.connect(_on_audio_portal_finished)
	if label_info:
		var teks_default: String = "[E] Selesaikan Babak" if mode_victory else "[E] Masuk Portal"
		var teks_mentah: String = teks_interaksi if teks_interaksi.strip_edges() != "" else teks_default
		label_info.text = GameManager.format_teks_tombol(teks_mentah)
		label_info.visible = false
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	if terkunci_cutscene:
		visible = false

	if mode_victory:
		GlobalSignal.armor_dibuka.connect(_on_armor_dibuka)
		GlobalSignal.boss_dikalahkan.connect(_on_boss_dikalahkan)
		var cfg_v: Dictionary = GameManager.ambil_konfig_boss()
		var reward_v: String = str(cfg_v.get("reward_id", "helm"))
		if GameManager.sudah_punya_hadiah(reward_v) and not GameManager.sedang_replay:
			var bos_ada: Node = null
			if get_tree().current_scene:
				bos_ada = get_tree().current_scene.find_child("AksaBoss", true, false)
			if bos_ada == null:
				buka_portal()
	else:
		for altar in daftar_altar:
			if altar and altar.has_signal("dinyalakan"):
				altar.dinyalakan.connect(_on_altar_dinyalakan)
		if daftar_altar.is_empty() and not terkunci_cutscene:
			buka_portal()

func _exit_tree() -> void:
	if sedang_sorot_lokal:
		sedang_sorot_lokal = false
		GameManager.sedang_sorot_altar = false
		if get_tree():
			get_tree().paused = false

func set_terkunci_cutscene(terkunci: bool) -> void:
	terkunci_cutscene = terkunci
	visible = not terkunci
	if terkunci and label_info:
		label_info.visible = false

func buka_kunci_cutscene() -> void:
	terkunci_cutscene = false
	visible = true
	if _semua_altar_nyala():
		buka_portal()
	elif player_di_portal:
		_perbarui_label_status()

func _semua_altar_nyala() -> bool:
	if daftar_altar.is_empty():
		return true
	return jumlah_nyala >= daftar_altar.size()

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_status()

func ambil_teks_objektif_altar() -> String:
	if daftar_altar.is_empty():
		return ""
	if _semua_altar_nyala():
		if terkunci_cutscene:
			return "Temui Varkas di Ruang Tahta"
		return "Masuk Portal yang sudah terbuka"
	return "Nyalakan Altar Kuno (%d/%d)" % [jumlah_nyala, daftar_altar.size()]

func _ada_objektif_prasyarat_aktif() -> bool:
	if GameManager.sedang_replay:
		return false
	var scene_aktif = get_tree().current_scene
	if scene_aktif == null:
		return false
	var penebang = scene_aktif.find_child("npc_penebang", true, false)
	if penebang != null:
		var id_q: String = str(penebang.get("id_quest")) if penebang.get("id_quest") != null else "quest_jembatan_aksa"
		if GameManager.quest_status.get(id_q, 0) < 2:
			return true
	return false

func _perbarui_label_status() -> void:
	if label_info == null:
		return
	if terkunci_cutscene or GameManager.sedang_sorot_altar:
		label_info.visible = false
		return
	if portal_aktif:
		var teks_default: String = "[E] Selesaikan Babak" if mode_victory else "[E] Masuk Portal"
		var teks_mentah: String = teks_interaksi if teks_interaksi.strip_edges() != "" else teks_default
		label_info.text = GameManager.format_teks_tombol(teks_mentah)
		label_info.visible = player_di_portal
	elif not daftar_altar.is_empty():
		var sisa: int = maxi(0, daftar_altar.size() - jumlah_nyala)
		label_info.text = "Segel Altar (%d/%d)" % [jumlah_nyala, daftar_altar.size()]
		label_info.visible = player_di_portal and sisa > 0
	else:
		label_info.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or GameManager.sedang_sorot_altar:
		return
	if terkunci_cutscene or not player_di_portal or sedang_pindah:
		return
	if not GameManager.boleh_kontrol_player() or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	if not portal_aktif:
		var sisa: int = maxi(1, daftar_altar.size() - jumlah_nyala)
		GlobalSignal.tampilkan_pesan.emit("Portal terkunci! Nyalakan %d Altar Kuno lagi." % sisa)
		return
	if mode_victory:
		sedang_pindah = true
		AudioManager.play_sfx(sfx_teleport, 0.03, -2.0)
		var cfg_selesai: Dictionary = GameManager.ambil_konfig_boss()
		var id_lvl: String = str(cfg_selesai.get("level_id", "babak_1"))
		GameManager.selesaikan_level_aktif(id_lvl, false)
		if id_lvl == "babak_akhir":
			await GameManager.pindah_ke_zona("res://scenes/levels/epilog/epilog_fajar.tscn", Vector2.ZERO, "Fajar Menyingsing di Tanah Asal...", true)
			return
		GlobalSignal.demo_selesai.emit()
	elif target_scene != "":
		sedang_pindah = true
		AudioManager.play_sfx(sfx_teleport, 0.03, -2.0)
		if id_boss_tujuan.strip_edges() != "":
			GameManager.boss_aktif_id = id_boss_tujuan.strip_edges().to_lower()
			var cfg_t: Dictionary = GameManager.ambil_konfig_boss(GameManager.boss_aktif_id)
			var lvl_t: String = str(cfg_t.get("level_id", ""))
			if lvl_t != "":
				GameManager.level_aktif_id = lvl_t
		await GameManager.pindah_ke_zona(target_scene, Vector2.ZERO, teks_transisi, true)

func _on_armor_dibuka(nama_armor: String) -> void:
	if not mode_victory:
		return
	var cfg_v: Dictionary = GameManager.ambil_konfig_boss()
	if nama_armor == str(cfg_v.get("reward_id", "helm")):
		buka_portal()

func _on_boss_dikalahkan() -> void:
	if not mode_victory:
		return
	var cfg_v: Dictionary = GameManager.ambil_konfig_boss()
	var reward_v: String = str(cfg_v.get("reward_id", "helm"))
	if GameManager.sedang_replay or GameManager.sudah_punya_hadiah(reward_v):
		buka_portal()

func _on_altar_dinyalakan() -> void:
	var idx_obor: int = jumlah_nyala
	var obor_target: StaticBody2D = null
	if idx_obor < daftar_obor.size():
		obor_target = daftar_obor[idx_obor]

	jumlah_nyala += 1
	var total_altar: int = maxi(1, daftar_altar.size())
	var semua_nyala: bool = _semua_altar_nyala()

	if GameManager.sedang_sorot_altar or GameManager.sedang_cutscene or get_tree().paused:
		_nyalakan_langsung(obor_target, semua_nyala, total_altar)
		return

	_sorot_kamera_altar(obor_target, semua_nyala, total_altar)

func _nyalakan_langsung(obor_target: StaticBody2D, semua_nyala: bool, total_altar: int) -> void:
	if obor_target and is_instance_valid(obor_target):
		obor_target.nyalakan()
	_perbarui_status_pasca_altar(semua_nyala, total_altar)

func _perbarui_status_pasca_altar(semua_nyala: bool, total_altar: int) -> void:
	var prasyarat_aktif: bool = _ada_objektif_prasyarat_aktif()
	if semua_nyala:
		if not terkunci_cutscene:
			if not portal_aktif:
				buka_portal()
			GameManager.tampilkan_status_sementara("Semua Altar menyala - Portal terbuka", 2.8)
			if not prasyarat_aktif:
				GameManager.set_objektif("Masuk Portal yang sudah terbuka")
			GlobalSignal.tampilkan_pesan.emit("Semua Altar Menyala! Portal Terbuka!")
		else:
			GameManager.tampilkan_status_sementara("Semua Altar menyala - Segel Ruang Tahta melemah", 2.8)
			if not prasyarat_aktif:
				GameManager.set_objektif("Temui Varkas di Ruang Tahta")
			GlobalSignal.tampilkan_pesan.emit("Semua Altar Menyala! Segel Ruang Tahta melemah!")
	else:
		var sisa: int = maxi(0, total_altar - jumlah_nyala)
		GameManager.tampilkan_status_sementara("Altar Kuno dinyalakan (%d/%d)" % [jumlah_nyala, total_altar], 2.8)
		if not prasyarat_aktif:
			GameManager.set_objektif("Nyalakan Altar Kuno (%d/%d)" % [jumlah_nyala, total_altar])
		GlobalSignal.tampilkan_pesan.emit("Altar Kuno Menyala! (%d/%d, sisa %d)" % [jumlah_nyala, total_altar, sisa])
	_perbarui_label_status()

func _hitung_offset_kamera_terklem(cam: Camera2D, player: Node2D, target_dunia: Vector2) -> Vector2:
	var view_size: Vector2 = get_viewport_rect().size
	var zoom_x: float = maxf(0.1, cam.zoom.x)
	var zoom_y: float = maxf(0.1, cam.zoom.y)
	var half_w: float = (view_size.x * 0.5) / zoom_x
	var half_h: float = (view_size.y * 0.5) / zoom_y
	var min_x: float = float(cam.limit_left) + half_w
	var max_x: float = float(cam.limit_right) - half_w
	var min_y: float = float(cam.limit_top) + half_h
	var max_y: float = float(cam.limit_bottom) - half_h
	var tx: float = target_dunia.x
	var ty: float = target_dunia.y
	if min_x <= max_x:
		tx = clampf(tx, min_x, max_x)
	if min_y <= max_y:
		ty = clampf(ty, min_y, max_y)
	return (Vector2(tx, ty) - player.global_position).round()

func _sorot_kamera_altar(obor_target: StaticBody2D, semua_nyala: bool, total_altar: int) -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D if player else null
	if player == null or cam == null:
		_nyalakan_langsung(obor_target, semua_nyala, total_altar)
		return

	sedang_sorot_lokal = true
	GameManager.sedang_sorot_altar = true
	var mode_cam_asal: Node.ProcessMode = cam.process_mode
	cam.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	_perbarui_label_status()

	var titik_obor: Vector2 = (obor_target.global_position + Vector2(0.0, -24.0)) if (obor_target and is_instance_valid(obor_target)) else (global_position + Vector2(0.0, -40.0))
	var offset_obor: Vector2 = _hitung_offset_kamera_terklem(cam, player, titik_obor)

	var tw_ke_obor: Tween = create_tween()
	tw_ke_obor.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw_ke_obor.tween_property(cam, "position", offset_obor, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tw_ke_obor.finished

	if not is_inside_tree():
		return
	await get_tree().create_timer(0.14, true).timeout
	if not is_inside_tree():
		return

	if obor_target and is_instance_valid(obor_target):
		obor_target.nyalakan()

	if semua_nyala and not terkunci_cutscene:
		await get_tree().create_timer(0.32, true).timeout
		if not is_inside_tree():
			return
		var titik_portal: Vector2 = global_position + Vector2(0.0, -40.0)
		var offset_portal: Vector2 = _hitung_offset_kamera_terklem(cam, player, titik_portal)
		var tw_portal: Tween = create_tween()
		tw_portal.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_portal.tween_property(cam, "position", offset_portal, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw_portal.finished
		if not is_inside_tree():
			return
		buka_portal()
		_perbarui_status_pasca_altar(semua_nyala, total_altar)
		await get_tree().create_timer(0.7, true).timeout
	else:
		_perbarui_status_pasca_altar(semua_nyala, total_altar)
		await get_tree().create_timer(0.65, true).timeout

	if not is_inside_tree():
		return
	if is_instance_valid(cam):
		var tw_balik: Tween = create_tween()
		tw_balik.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_balik.tween_property(cam, "position", Vector2.ZERO, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await tw_balik.finished
		if is_instance_valid(cam):
			cam.position = Vector2.ZERO
			cam.process_mode = mode_cam_asal

	sedang_sorot_lokal = false
	GameManager.sedang_sorot_altar = false
	get_tree().paused = false
	GameManager.kunci_input_sementara(0.15)
	_perbarui_label_status()

func _on_audio_portal_finished() -> void:
	if portal_aktif and visible and is_inside_tree() and audio_portal:
		audio_portal.play()

func buka_portal() -> void:
	var baru_buka: bool = not portal_aktif
	portal_aktif = true
	anim.play("hidup")
	if audio_portal and visible and not audio_portal.playing:
		audio_portal.play()
	if baru_buka:
		_efek_portal_nyala()
	if mode_victory:
		GameManager.set_objektif("Masuk Portal Kemenangan")
	_perbarui_label_status()

func _efek_portal_nyala() -> void:
	AudioManager.play_sfx(sfx_portal_buka, 0.05)
	anim.modulate = Color(2.0, 2.2, 2.8, 1.0)
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(anim, "modulate", Color.WHITE, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if get_parent():
		var pulse: GelombangResonansi = GelombangResonansi.new()
		pulse.process_mode = Node.PROCESS_MODE_ALWAYS
		pulse.global_position = global_position + Vector2(0.0, -40.0)
		pulse.radius_awal = 12.0
		pulse.radius_maks = 86.0
		pulse.durasi = 0.5
		get_parent().add_child(pulse)
		if pulse.cincin_luar:
			pulse.cincin_luar.default_color = Color(0.45, 0.92, 1.0, 0.96)
		if pulse.cincin_dalam:
			pulse.cincin_dalam.default_color = Color(1.0, 0.88, 0.4, 0.88)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_di_portal = true
		_perbarui_label_status()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_di_portal = false
		if label_info:
			label_info.visible = false
