extends Area2D

@export var path_varkas: NodePath
@export var path_portal: NodePath
@export var sfx_kabur: AudioStream = preload("res://assets/audio/sfx/shockwave.wav")

var sudah_terpicu: bool = false
var varkas_node: Node2D = null
var portal_node: Area2D = null

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	varkas_node = get_node_or_null(path_varkas) as Node2D
	portal_node = get_node_or_null(path_portal) as Area2D
	
	if GameManager.cutscene_selesai.get("tahta_varkas_konfrontasi", false):
		sudah_terpicu = true
		if varkas_node:
			varkas_node.queue_free()
		_buka_portal_pasca_cutscene()
		call_deferred("_pulihkan_objektif_tahta")
	else:
		if varkas_node:
			varkas_node.visible = true
		if portal_node and portal_node.has_method("set_terkunci_cutscene"):
			portal_node.set_terkunci_cutscene(true)
			
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _buka_portal_pasca_cutscene() -> void:
	if portal_node == null:
		return
	if portal_node.has_method("buka_kunci_cutscene"):
		portal_node.buka_kunci_cutscene()
	else:
		portal_node.visible = true
		portal_node.set_deferred("monitoring", true)

func _pulihkan_objektif_tahta() -> void:
	if not is_inside_tree() or portal_node == null:
		return
	if bool(portal_node.get("portal_aktif")):
		GameManager.set_objektif("Kejar Varkas lewat Portal Tahta")
	elif portal_node.has_method("ambil_teks_objektif_altar"):
		var teks_altar: String = portal_node.ambil_teks_objektif_altar()
		if teks_altar != "":
			GameManager.set_objektif(teks_altar)

func _on_body_entered(body: Node2D) -> void:
	if sudah_terpicu or not body.is_in_group("player"):
		return
	sudah_terpicu = true
	GameManager.cutscene_selesai["tahta_varkas_konfrontasi"] = true
	_jalankan_konfrontasi(body)

func _jalankan_konfrontasi(player: Node2D) -> void:
	GameManager.sedang_cutscene = true
	if player.has_method("mulai_autopilot"):
		player.mulai_autopilot()
	if player.has_method("berhenti_autopilot"):
		player.berhenti_autopilot("atas")
	if player.has_method("set_hud_tampil"):
		player.set_hud_tampil(false)
		
	if varkas_node and is_instance_valid(varkas_node):
		varkas_node.visible = true
		
	var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	if cam and varkas_node and is_instance_valid(varkas_node):
		var offset_tengah: Vector2 = ((varkas_node.global_position - player.global_position) * 0.52).round()
		var tw_cam: Tween = create_tween()
		tw_cam.tween_property(cam, "position", offset_tengah, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tw_cam.finished
	else:
		await get_tree().create_timer(0.35).timeout
	if not is_inside_tree() or not is_instance_valid(player):
		return
	
	var baris_konfrontasi: Array[DialogBaris] = [
		DialogBaris.buat("BossVarkas", "Akhirnya anak Darma datang juga sampai ke ruang tahtaku. Aku kira kau mati beku di jalan.", "Varkas"),
		DialogBaris.buat("player", "Varkas!! Kembalikan Liontin Ibuku, dan akhiri semua kekacauan ini sekarang!", "Baskara"),
		DialogBaris.buat("BossVarkas", "Keras kepala persis seperti ayahmu malam itu. Sayang sekali, zirah yang kau kumpulkan justru memudahkan segel terakhirku terbuka.", "Varkas"),
		DialogBaris.buat("player", "Jangan banyak bicara! Aku bukan anak kecil yang dulu cuma bisa lari!", "Baskara"),
		DialogBaris.buat("BossVarkas", "Hahaha... kalau begitu buktikan sendiri di balik celah gerbang ini, Baskara. Aku tunggu di puncak altar!", "Varkas")
	]
	
	DialogManager.mulai_dialog(baris_konfrontasi, varkas_node if varkas_node else self)
	await DialogManager.dialog_selesai
	if not is_inside_tree() or not is_instance_valid(player):
		return
	
	if varkas_node and is_instance_valid(varkas_node):
		AudioManager.play_sfx(sfx_kabur, 0.05)
		GlobalSignal.kamera_guncang.emit(5.2, 0.32)
		
		var pulse: GelombangResonansi = GelombangResonansi.new()
		pulse.global_position = varkas_node.global_position + Vector2(0, -10)
		pulse.radius_maks = 140.0
		pulse.durasi = 0.45
		get_parent().add_child(pulse)
		
		var target_kabur: Vector2 = portal_node.global_position if portal_node else (varkas_node.global_position + Vector2(0, -40))
		var tw: Tween = create_tween()
		tw.set_parallel(true)
		tw.tween_property(varkas_node, "global_position", target_kabur, 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		tw.tween_property(varkas_node, "modulate", Color(0.25, 0.05, 0.35, 0.0), 0.45)
		tw.tween_property(varkas_node, "scale", Vector2(0.5, 1.4), 0.45)
		await tw.finished
		if not is_inside_tree():
			return
		if is_instance_valid(varkas_node):
			varkas_node.queue_free()
		
	await get_tree().create_timer(0.25).timeout
	if not is_inside_tree() or not is_instance_valid(player):
		return
	
	if cam and is_instance_valid(cam):
		var tw_balik: Tween = create_tween()
		tw_balik.tween_property(cam, "position", Vector2.ZERO, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw_balik.finished
		if not is_inside_tree() or not is_instance_valid(player):
			return
		
	var baris_reaksi: Array[DialogBaris] = [
		DialogBaris.buat("player", "Dia kabur lewat portal itu... nggak akan kubiarkan lolos. Aku menyusul sekarang!", "Baskara")
	]
	DialogManager.mulai_dialog(baris_reaksi, player)
	await DialogManager.dialog_selesai
	if not is_inside_tree() or not is_instance_valid(player):
		return
	
	_buka_portal_pasca_cutscene()
	GameManager.sedang_cutscene = false
	if player.has_method("selesai_autopilot"):
		player.selesai_autopilot()
	if player.has_method("set_hud_tampil"):
		player.set_hud_tampil(true)
	GameManager.kunci_input_sementara(0.15)
	
	if portal_node and portal_node.get("portal_aktif"):
		GameManager.set_objektif("Kejar Varkas lewat Portal Tahta")
		GlobalSignal.tampilkan_pesan.emit("Portal Tahta Terbuka! Masuk untuk mengejar Varkas [E]")
	else:
		GameManager.set_objektif("Nyalakan sisa Altar Kuno untuk membuka Portal Tahta")
		GlobalSignal.tampilkan_pesan.emit("Varkas kabur! Nyalakan semua Altar Kuno di markas untuk membuka Portal Tahta.")
