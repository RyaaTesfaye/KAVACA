extends CutsceneTrigger

func _ready() -> void:
	if id_cutscene == "":
		id_cutscene = "hutan_aksa_intro"
	if daftar_step.is_empty():
		_susun_step_default()
	if not cutscene_berakhir.is_connected(_on_intro_selesai):
		cutscene_berakhir.connect(_on_intro_selesai)
	if _apakah_sudah_selesai():
		_sinkronkan_objektif_hutan()
	super._ready()

func _on_intro_selesai() -> void:
	_sinkronkan_objektif_hutan()

func _sinkronkan_objektif_hutan() -> void:
	call_deferred("_terapkan_objektif_hutan")

func _terapkan_objektif_hutan() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var status_jembatan: int = GameManager.quest_status.get("quest_jembatan_aksa", 0)
	if GameManager.sedang_replay or status_jembatan >= 2:
		var teks_altar: String = "Nyalakan Altar Kuno (0/2)"
		if get_tree().current_scene:
			var portal = get_tree().current_scene.find_child("PortalBoss", true, false)
			if portal and portal.has_method("ambil_teks_objektif_altar"):
				var teks_portal: String = portal.ambil_teks_objektif_altar()
				if teks_portal != "":
					teks_altar = teks_portal
		GameManager.set_objektif(teks_altar)
	elif status_jembatan == 1:
		var penebang = get_tree().current_scene.find_child("npc_penebang", true, false) if get_tree().current_scene else null
		if penebang and penebang.has_method("sinkronkan_objektif_quest"):
			penebang.sinkronkan_objektif_quest()
		else:
			GameManager.set_objektif("Kalahkan Slime di timur pondok")
	else:
		GameManager.set_objektif("Temui Pak Jati di dekat pondok")

func _susun_step_default() -> void:
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if player and not GameManager.cutscene_selesai.get(id_cutscene, false) and not GameManager.pakai_posisi_checkpoint and not GameManager.pakai_posisi_pindah_zona:
		player.global_position = Vector2(248, -19)
		
	var s1: CutsceneStep = CutsceneStep.new()
	s1.tipe = CutsceneStep.TipeStep.GERAK_KE
	s1.target_aktor = "player"
	s1.posisi_tujuan = Vector2(315, -19)
	s1.speed_jalan = 68.0
	s1.arah_akhir = "kanan"
	
	var s2: CutsceneStep = CutsceneStep.new()
	s2.tipe = CutsceneStep.TipeStep.DIALOG
	s2.daftar_baris = [
		DialogBaris.buat("player", "Jadi ini Rimba Aksa... kabutnya tebal dan udaranya terasa berat. Langkah pertama buat merebut Helm Kavaca milik Ayah.", "Baskara")
	]
	
	var s3: CutsceneStep = CutsceneStep.new()
	s3.tipe = CutsceneStep.TipeStep.GESER_KAMERA
	s3.posisi_tujuan = Vector2(476, -20)
	s3.durasi = 0.85
	
	var s4: CutsceneStep = CutsceneStep.new()
	s4.tipe = CutsceneStep.TipeStep.DIALOG
	s4.daftar_baris = [
		DialogBaris.buat("npc_penebang", "Aduh, sial betul hari ini! Slime sama jamur peledak di timur pondok makin liar saja, gimana mau ambil kayu buat jembatan?!", "Pak Jati")
	]
	
	var s5: CutsceneStep = CutsceneStep.new()
	s5.tipe = CutsceneStep.TipeStep.RESET_KAMERA
	s5.durasi = 0.75
	
	var s6: CutsceneStep = CutsceneStep.new()
	s6.tipe = CutsceneStep.TipeStep.DIALOG
	s6.daftar_baris = [
		DialogBaris.buat("player", "Penebang kayu itu sepertinya tahu medan hutan ini. Coba kutanya dia dulu soal jalan menuju kuil altar.", "Baskara")
	]
	
	daftar_step = [s1, s2, s3, s4, s5, s6]
