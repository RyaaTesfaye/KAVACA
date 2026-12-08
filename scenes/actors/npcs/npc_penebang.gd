extends NpcDasar

@export var id_quest: String = "quest_jembatan_aksa"
@export var daftar_slime: Array[Node2D] = []
@export var jembatan_target: Node2D
@export var hadiah_koin: int = 20
@export var sfx_palu: AudioStream = preload("res://assets/audio/sfx/hammering.wav")

@export var dialog_minta_tolong: Array[DialogBaris] = []
@export var dialog_masih_ada_slime: Array[DialogBaris] = []
@export var dialog_terima_kasih: Array[DialogBaris] = []
@export var dialog_setelah_beres: Array[DialogBaris] = []

var total_slime_awal: int = 0

func _siapkan_npc() -> void:
	if nama_npc == "Warga":
		nama_npc = "Pak Jati"
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if jembatan_target == null and get_tree().current_scene:
		jembatan_target = get_tree().current_scene.find_child("JembatanHutan", true, false) as Node2D
		
	if daftar_slime.is_empty():
		var batas_x: float = jembatan_target.global_position.x - 16.0 if jembatan_target else 1050.0
		for musuh in get_tree().get_nodes_in_group("enemy"):
			if musuh is Node2D and is_instance_valid(musuh) and musuh.global_position.x < batas_x:
				daftar_slime.append(musuh)
	total_slime_awal = daftar_slime.size()
	for s in daftar_slime:
		if s != null and is_instance_valid(s) and s.has_signal("slime_mati"):
			if not s.slime_mati.is_connected(_on_slime_mati):
				s.slime_mati.connect(_on_slime_mati)
	if not GameManager.sedang_replay and GameManager.quest_status.get(id_quest, 0) == 1:
		sinkronkan_objektif_quest()

func sinkronkan_objektif_quest() -> void:
	var sisa: int = hitung_sisa_slime()
	if sisa > 0:
		GameManager.set_objektif("Kalahkan Slime di timur pondok (%d tersisa)" % sisa)
	else:
		GameManager.set_objektif("Lapor kembali ke Pak Jati")

func _on_slime_mati() -> void:
	var status: int = GameManager.quest_status.get(id_quest, 0)
	if status != 1:
		return
	var sisa: int = hitung_sisa_slime()
	if sisa > 0:
		GameManager.set_objektif("Kalahkan Slime di timur pondok (%d tersisa)" % sisa)
	else:
		GameManager.set_objektif("Lapor kembali ke Pak Jati")
		GlobalSignal.tampilkan_pesan.emit("Semua Slime dikalahkan! Kembali lapor ke Pak Jati.")

func hitung_sisa_slime() -> int:
	var sisa = 0
	for s in daftar_slime:
		if s != null and is_instance_valid(s) and not s.get("is_dead"):
			sisa += 1
	return sisa

func mulai_bicara() -> void:
	var status: int = GameManager.quest_status.get(id_quest, 0)
	if GameManager.sedang_replay:
		status = 2
	var sisa = hitung_sisa_slime()
	
	if status == 0:
		if total_slime_awal > 0 and sisa == 0:
			await _selesaikan_misi(true)
		else:
			var jml_target = maxi(1, sisa)
			var baris: Array[DialogBaris] = dialog_minta_tolong
			if baris.is_empty():
				baris = [
					DialogBaris.buat("self", "Waduh, akhirnya ada orang bawa pedang lewat sini! Mas, tolong saya dong, monster di timur pondok lagi pada ngamuk sejak kabut turun.", nama_npc),
					DialogBaris.buat("self", "Jembatan sungai di tenggara ambruk semalam, tapi saya nggak berani ambil papan gara-gara kawanan Slime liar itu.", nama_npc),
					DialogBaris.buat("player", "Saya memang mau menyeberang menuju altar kuno. Biar saya bersihkan jalan di timur pondok dulu, Pak.", "Baskara"),
					DialogBaris.buat("self", "Serius nih, Mas?! Masih ada %d ekor berkeliaran di sana. Begitu aman, langsung balik sini ya, biar langsung saya sambung jembatannya!" % jml_target, nama_npc)
				]
			GameManager.quest_status[id_quest] = 1
			GameManager.simpan_progres()
			DialogManager.mulai_dialog(baris, self)
			await DialogManager.dialog_selesai
			if not is_inside_tree():
				return
			GameManager.set_objektif("Kalahkan Slime di timur pondok (%d tersisa)" % jml_target)
			GlobalSignal.tampilkan_pesan.emit("Misi Aktif: Kalahkan %d Slime di Timur Pondok!" % jml_target)
			
	elif status == 1:
		if sisa > 0:
			var baris_sisa: Array[DialogBaris] = dialog_masih_ada_slime
			if baris_sisa.is_empty():
				baris_sisa = [
					DialogBaris.buat("self", "Masih kelihatan %d ekor lagi di timur pondok, Mas. Hati-hati, loncatannya lumayan kenceng!" % sisa, nama_npc)
				]
			DialogManager.mulai_dialog(baris_sisa, self)
		else:
			await _selesaikan_misi(false)
			
	else:
		var baris_akhir: Array[DialogBaris] = dialog_setelah_beres
		if baris_akhir.is_empty():
			baris_akhir = [
				DialogBaris.buat("self", "Jembatannya sudah kuat kok, Mas. Hati-hati saja kalau sudah masuk dekat kuil sana, hawanya nggak enak.", nama_npc)
			]
		DialogManager.mulai_dialog(baris_akhir, self)

func _selesaikan_misi(langsung_bersih: bool) -> void:
	var baris_lapor: Array[DialogBaris] = dialog_terima_kasih
	if baris_lapor.is_empty():
		if langsung_bersih:
			baris_lapor = [
				DialogBaris.buat("self", "Lho, Slime di timur sudah disapu bersih semua sama Mas?!", nama_npc),
				DialogBaris.buat("player", "Sudah aman, Pak. Jembatannya bisa disambung sekarang?", "Baskara"),
				DialogBaris.buat("self", "Beres! Ini ada sedikit ongkos buat bekal di jalan. Tunggu sebentar ya, saya pasang papannya!", nama_npc)
			]
		else:
			baris_lapor = [
				DialogBaris.buat("self", "Mantap! Akhirnya sunyi juga sebelah timur pondok!", nama_npc),
				DialogBaris.buat("self", "Ini sedikit koin buat Mas, lumayan buat jajan di seberang. Bentar, saya benerin jembatannya dulu!", nama_npc)
			]
			
	DialogManager.mulai_dialog(baris_lapor, self)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	
	await DialogManager.fade_layar("Pak Jati menyambung kembali jembatan sungai...", 1.15, func():
		AudioManager.play_sfx(sfx_palu, 0.04, -2.0)
		GameManager.quest_status[id_quest] = 2
		GameManager.simpan_progres()
		if hadiah_koin > 0:
			GameManager.tambah_koin(hadiah_koin)
		if jembatan_target and jembatan_target.has_method("perbaiki_jembatan"):
			jembatan_target.perbaiki_jembatan()
	)
	if not is_inside_tree():
		return
	
	var baris_penutup: Array[DialogBaris] = [
		DialogBaris.buat("self", "Nah, kuat lagi! Lewat jembatan di tenggara itu langsung tembus ke sisi seberang tempat dua altar kuno berdiri.", nama_npc),
		DialogBaris.buat("self", "Kalau butuh ramuan atau asah pedang, mampir dulu ke lapaknya Ki Dagang di kemah seberang. Aneh juga sih, di hutan sesepi ini dia masih sempat buka warung.", nama_npc)
	]
	DialogManager.mulai_dialog(baris_penutup, self)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	var teks_altar: String = "Nyalakan Altar Kuno (0/2)"
	if get_tree().current_scene:
		var portal = get_tree().current_scene.find_child("PortalBoss", true, false)
		if portal and portal.has_method("ambil_teks_objektif_altar"):
			var teks_portal: String = portal.ambil_teks_objektif_altar()
			if teks_portal != "":
				teks_altar = teks_portal
	GameManager.set_objektif(teks_altar)
	GlobalSignal.tampilkan_pesan.emit("Jembatan Diperbaiki! (+%d Koin)" % hadiah_koin)
