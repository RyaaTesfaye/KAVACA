class_name AreaDialog
extends Area2D

@export var id_monolog: String = ""
@export var nama_pembicara: String = "Baskara"
@export var daftar_baris: Array[String] = []
@export var mode_gumam: bool = false
@export var durasi_gumam: float = 3.0
@export var jeda_awal: float = 0.0
@export var objektif_baru: String = ""

var sudah_terpicu: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	if id_monolog != "" and GameManager.cutscene_selesai.get(id_monolog, false):
		sudah_terpicu = true
		if objektif_baru.strip_edges() != "":
			call_deferred("_pulihkan_objektif_jika_kosong")
		return
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if sudah_terpicu or not body.is_in_group("player"):
		return
	if id_monolog != "" and GameManager.cutscene_selesai.get(id_monolog, false):
		sudah_terpicu = true
		if objektif_baru.strip_edges() != "":
			call_deferred("_pulihkan_objektif_jika_kosong")
		return
		
	sudah_terpicu = true
	if id_monolog != "":
		GameManager.cutscene_selesai[id_monolog] = true
		
	await DialogManager.tunggu_fade_selesai()
	if not is_inside_tree():
		return
	while GameManager.sedang_dialog or GameManager.sedang_cutscene:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		
	if jeda_awal > 0.0:
		await get_tree().create_timer(jeda_awal).timeout
		if not is_inside_tree():
			return
		
	if not is_instance_valid(body):
		return
		
	if mode_gumam and not daftar_baris.is_empty():
		DialogManager.tampilkan_gumam_berjalan(body, nama_pembicara, daftar_baris[0], durasi_gumam)
	elif not daftar_baris.is_empty():
		var antrean: Array[DialogBaris] = []
		for teks in daftar_baris:
			if teks.strip_edges() != "":
				antrean.append(DialogBaris.buat("player", teks, nama_pembicara))
		if not antrean.is_empty():
			DialogManager.mulai_dialog(antrean, body)
			await DialogManager.dialog_selesai
			if not is_inside_tree():
				return
			
	if objektif_baru.strip_edges() != "":
		_terapkan_objektif_sinkron()

func _pulihkan_objektif_jika_kosong() -> void:
	if not is_inside_tree():
		return
	if GameManager.objektif_utama == "":
		_terapkan_objektif_sinkron()

func _terapkan_objektif_sinkron() -> void:
	if not is_inside_tree():
		return
	if get_tree().current_scene:
		var portal = get_tree().current_scene.find_child("PortalBoss", true, false)
		if portal and portal.has_method("ambil_teks_objektif_altar"):
			var jumlah_nyala: int = int(portal.get("jumlah_nyala"))
			var portal_aktif: bool = bool(portal.get("portal_aktif"))
			if jumlah_nyala > 0 or portal_aktif:
				var teks_portal: String = portal.ambil_teks_objektif_altar()
				if teks_portal != "":
					GameManager.set_objektif(teks_portal)
					return
	GameManager.set_objektif(objektif_baru)
