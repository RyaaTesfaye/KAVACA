extends NpcDasar

@export var id_quest: String = "quest_jembatan_aksa"
@export var daftar_slime: Array[Node2D] = []
@export var jembatan_target: Node2D
@export var hadiah_koin: int = 20

@export var dialog_minta_tolong: Array[DialogBaris] = []
@export var dialog_masih_ada_slime: Array[DialogBaris] = []
@export var dialog_terima_kasih: Array[DialogBaris] = []
@export var dialog_setelah_beres: Array[DialogBaris] = []

var total_slime_awal: int = 0

func _siapkan_npc() -> void:
	if nama_npc == "Warga":
		nama_npc = "Pak Jati"
	await get_tree().process_frame
	if daftar_slime.is_empty():
		for musuh in get_tree().get_nodes_in_group("enemy"):
			if musuh is Node2D and is_instance_valid(musuh):
				daftar_slime.append(musuh)
	total_slime_awal = daftar_slime.size()
	for s in daftar_slime:
		if s != null and is_instance_valid(s) and s.has_signal("slime_mati"):
			if not s.slime_mati.is_connected(_on_slime_mati):
				s.slime_mati.connect(_on_slime_mati)
	
	if jembatan_target == null and get_tree().current_scene:
		jembatan_target = get_tree().current_scene.find_child("JembatanHutan", true, false) as Node2D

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
					DialogBaris.buat("self", "Waduh, akhirnya ada orang bawa pedang lewat! Mas, tolong saya dong, Slime di timur pondok lagi pada ngamuk.", nama_npc),
					DialogBaris.buat("self", "Jembatan sungai di bawah ambruk, tapi saya nggak berani ambil papan gara-gara mereka.", nama_npc),
					DialogBaris.buat("player", "Saya memang mau nyeberang ke kuil. Biar saya bereskan Slime-nya.", "Baskara"),
					DialogBaris.buat("self", "Serius nih?! Ada %d ekor di timur pondok. Kalau sudah aman, langsung balik sini ya!" % jml_target, nama_npc)
				]
			GameManager.quest_status[id_quest] = 1
			DialogManager.mulai_dialog(baris, self)
			await DialogManager.dialog_selesai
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
	
	await DialogManager.fade_layar("Pak Jati menyambung kembali jembatan sungai...", 1.15, func():
		GameManager.quest_status[id_quest] = 2
		if hadiah_koin > 0:
			GameManager.tambah_koin(hadiah_koin)
		if jembatan_target and jembatan_target.has_method("perbaiki_jembatan"):
			jembatan_target.perbaiki_jembatan()
	)
	
	var baris_penutup: Array[DialogBaris] = [
		DialogBaris.buat("self", "Nah, kuat lagi! Lewat jembatan di tenggara itu langsung nyambung ke sisi seberang.", nama_npc),
		DialogBaris.buat("self", "Kalau butuh ramuan, mampir dulu ke lapaknya Ki Dagang di seberang sana, Mas.", nama_npc)
	]
	DialogManager.mulai_dialog(baris_penutup, self)
	await DialogManager.dialog_selesai
	GameManager.set_objektif("Nyalakan Altar Kuno (0/2)")
	GlobalSignal.tampilkan_pesan.emit("Jembatan Diperbaiki! (+%d Koin)" % hadiah_koin)
