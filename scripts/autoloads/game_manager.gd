extends Node

const SCENE_MENU_PRASASTI = "res://scenes/ui/menus/menu_prasasti.tscn"
const PATH_KATALOG_LEVEL = "res://resources/levels/katalog_level.tres"

var max_hp: int = 99999999
var hp: int = 100
var koin: int = 0
var max_potion: int = 5
var potion: int = 3
var heal_potion: int = 35
var bonus_damage: int = 0

var armor_dimiliki: Dictionary = {
	"helm": false,
	"chest": false,
	"leg": false,
	"boots": false
}

var sedang_dialog: bool = false
var sedang_cutscene: bool = false
var objektif_aktif: String = ""
var cutscene_selesai: Dictionary = {}
var quest_status: Dictionary = {}
var upgrade_dibeli: Dictionary = {
	"batu_asah": false,
	"jimat_vitalitas": false
}

var daftar_level: Array[LevelData] = []
var level_selesai: Dictionary = {}
var level_aktif_id: String = ""
var sedang_replay: bool = false
var debug_buka_semua_level: bool = false

var scene_awal_default: String = "res://scenes/levels/zones/hutan_aksa.tscn"
var checkpoint_scene: String = "res://scenes/levels/zones/hutan_aksa.tscn"
var checkpoint_posisi: Vector2 = Vector2.ZERO
var pakai_posisi_checkpoint: bool = false
var posisi_pindah_zona: Vector2 = Vector2.ZERO
var pakai_posisi_pindah_zona: bool = false
var waktu_buka_input_ms: int = 0
var sedang_hitstop: bool = false

func _ready() -> void:
	_siapkan_daftar_level()

func _siapkan_daftar_level() -> void:
	daftar_level.clear()
	var katalog = load(PATH_KATALOG_LEVEL) as KatalogLevel
	if katalog and not katalog.daftar_level.is_empty():
		daftar_level.assign(katalog.daftar_level)

func ambil_data_level(id_level: String) -> LevelData:
	for d in daftar_level:
		if d.level_id == id_level:
			return d
	return null

func apakah_level_selesai(id_level: String) -> bool:
	return level_selesai.get(id_level, false)

func apakah_level_terbuka(data: LevelData) -> bool:
	if data == null or data.adalah_coming_soon:
		return false
	if debug_buka_semua_level:
		return true
	if data.prasyarat_level_id == "":
		return true
	return apakah_level_selesai(data.prasyarat_level_id)

func set_objektif(teks: String) -> void:
	objektif_aktif = teks.strip_edges()
	GlobalSignal.objektif_berubah.emit(objektif_aktif)

func bersihkan_state_transisi() -> void:
	Engine.time_scale = 1.0
	sedang_hitstop = false
	sedang_dialog = false
	sedang_cutscene = false
	set_objektif("")
	DialogManager.paksa_henti_dialog()
	DialogManager.tutup_gumam()
	DialogManager.set_hint_skip(false)

func buka_menu_prasasti() -> void:
	bersihkan_state_transisi()
	sedang_replay = false
	get_tree().paused = false
	kunci_input_sementara(0.15)
	get_tree().change_scene_to_file(SCENE_MENU_PRASASTI)

func mulai_level(id_level: String, teks_fade: String = "") -> void:
	var data = ambil_data_level(id_level)
	if data == null or data.scene_path == "":
		return
	if not ResourceLoader.exists(data.scene_path):
		GlobalSignal.tampilkan_pesan.emit("Scene %s belum tersedia." % data.judul_level)
		return
		
	bersihkan_state_transisi()
	level_aktif_id = data.level_id
	sedang_replay = apakah_level_selesai(data.level_id)
	
	# Anti-softlock: selalu mulai level dengan HP penuh & minimal 3 Potion
	pulihkan_penuh()
	
	checkpoint_scene = data.scene_path
	checkpoint_posisi = Vector2.ZERO
	pakai_posisi_checkpoint = false
	posisi_pindah_zona = Vector2.ZERO
	pakai_posisi_pindah_zona = false
	get_tree().paused = false
	kunci_input_sementara(0.2)
	
	if data.level_id == "prolog_2" and teks_fade != "":
		await DialogManager.fade_layar(
			teks_fade,
			2.8,
			func(): get_tree().change_scene_to_file(data.scene_path),
			"Di desa pengasingan yang tenang, liontin Mira perlahan kembali menghangat.",
			0.8,
			1.5
		)
	else:
		await DialogManager.fade_layar(teks_fade, 0.5, func():
			get_tree().change_scene_to_file(data.scene_path)
		, "", 0.8)

func selesaikan_level_aktif(id_paksa: String = "", otomatis_pindah: bool = true) -> void:
	var id_target = id_paksa if id_paksa != "" else level_aktif_id
	var baru_pertama_tamat = not apakah_level_selesai(id_target) and not sedang_replay
	if id_target != "":
		level_selesai[id_target] = true
		
	if not otomatis_pindah:
		return
		
	var data = ambil_data_level(id_target)
	if baru_pertama_tamat and data != null and data.lanjut_otomatis_ke_level_id != "":
		var data_lanjut = ambil_data_level(data.lanjut_otomatis_ke_level_id)
		if data_lanjut != null and ResourceLoader.exists(data_lanjut.scene_path):
			await mulai_level(data_lanjut.level_id, data.teks_transisi_lanjut)
			return
			
	await DialogManager.fade_layar("Kembali ke Prasasti Kavaca...", 0.65, func():
		buka_menu_prasasti()
	, "", 0.8)

func efek_hitstop(skala_waktu: float = 0.06, durasi: float = 0.05) -> void:
	if sedang_hitstop or get_tree().paused:
		return
	sedang_hitstop = true
	Engine.time_scale = skala_waktu
	await get_tree().create_timer(durasi, true, false, true).timeout
	Engine.time_scale = 1.0
	sedang_hitstop = false

func kunci_input_sementara(durasi_detik: float = 0.12) -> void:
	waktu_buka_input_ms = Time.get_ticks_msec() + int(durasi_detik * 1000.0)

func apakah_input_terkunci() -> bool:
	return Time.get_ticks_msec() < waktu_buka_input_ms

func boleh_kontrol_player() -> bool:
	return not sedang_dialog and not sedang_cutscene and not DialogManager.sedang_fade and not apakah_input_terkunci()

func ubah_hp(jumlah: int) -> void:
	hp = clamp(hp + jumlah, 0, max_hp)
	GlobalSignal.hp_berubah.emit(hp, max_hp)

func tambah_koin(jumlah: int) -> void:
	koin = max(0, koin + jumlah)
	GlobalSignal.koin_berubah.emit(koin)

func buka_armor(nama_armor: String) -> void:
	if armor_dimiliki.has(nama_armor):
		armor_dimiliki[nama_armor] = true
		GlobalSignal.armor_dibuka.emit(nama_armor)

func pakai_potion() -> bool:
	if potion > 0 and hp < max_hp and hp > 0:
		potion -= 1
		ubah_hp(heal_potion)
		GlobalSignal.potion_berubah.emit(potion)
		return true
	return false

func beli_potion_toko(harga: int) -> bool:
	if koin < harga or potion >= max_potion:
		return false
	tambah_koin(-harga)
	potion += 1
	GlobalSignal.potion_berubah.emit(potion)
	return true

func beli_batu_asah(harga: int) -> bool:
	if upgrade_dibeli.get("batu_asah", false) or koin < harga:
		return false
	tambah_koin(-harga)
	upgrade_dibeli["batu_asah"] = true
	bonus_damage += 1
	GlobalSignal.stat_player_berubah.emit()
	return true

func beli_jimat_hp(harga: int, tambahan_hp: int = 25) -> bool:
	if upgrade_dibeli.get("jimat_vitalitas", false) or koin < harga:
		return false
	tambah_koin(-harga)
	upgrade_dibeli["jimat_vitalitas"] = true
	max_hp += tambahan_hp
	hp = min(hp + tambahan_hp, max_hp)
	GlobalSignal.hp_berubah.emit(hp, max_hp)
	GlobalSignal.stat_player_berubah.emit()
	return true

func pulihkan_penuh() -> void:
	hp = max_hp
	potion = max(potion, 3)
	GlobalSignal.hp_berubah.emit(hp, max_hp)
	GlobalSignal.potion_berubah.emit(potion)

func simpan_checkpoint(scene_path: String, posisi: Vector2) -> void:
	if scene_path != "":
		checkpoint_scene = scene_path
	checkpoint_posisi = posisi
	pulihkan_penuh()

func respawn_player() -> void:
	bersihkan_state_transisi()
	pulihkan_penuh()
	pakai_posisi_checkpoint = (checkpoint_posisi != Vector2.ZERO)
	kunci_input_sementara(0.15)
	get_tree().paused = false
	get_tree().change_scene_to_file(checkpoint_scene)

func pindah_ke_zona(scene_tujuan: String, pos_spawn: Vector2 = Vector2.ZERO, teks_transisi: String = "", reset_checkpoint: bool = false) -> void:
	if scene_tujuan == "":
		return
	var path_tujuan: String = scene_tujuan
	if path_tujuan.begins_with("uid://"):
		var uid_id: int = ResourceUID.text_to_id(path_tujuan)
		if ResourceUID.has_id(uid_id):
			path_tujuan = ResourceUID.get_id_path(uid_id)
	bersihkan_state_transisi()
	pakai_posisi_checkpoint = false
	if reset_checkpoint:
		checkpoint_posisi = Vector2.ZERO
		checkpoint_scene = path_tujuan
	posisi_pindah_zona = pos_spawn
	pakai_posisi_pindah_zona = (pos_spawn != Vector2.ZERO)
	kunci_input_sementara(0.2)
	await DialogManager.fade_layar(teks_transisi, 0.5, func():
		get_tree().change_scene_to_file(path_tujuan)
	, "", 0.8)

func mulai_petualangan_baru(scene_mulai: String = "") -> void:
	if scene_mulai != "":
		scene_awal_default = scene_mulai
	reset_game_baru()
	get_tree().change_scene_to_file(scene_awal_default)

func reset_game_baru() -> void:
	bersihkan_state_transisi()
	max_hp = 100
	hp = max_hp
	koin = 0
	max_potion = 5
	potion = 3
	bonus_damage = 0
	sedang_replay = false
	level_aktif_id = ""
	level_selesai.clear()
	cutscene_selesai.clear()
	quest_status.clear()
	for kunci_u in upgrade_dibeli.keys():
		upgrade_dibeli[kunci_u] = false
	for kunci in armor_dimiliki.keys():
		armor_dimiliki[kunci] = false
	checkpoint_scene = scene_awal_default
	checkpoint_posisi = Vector2.ZERO
	pakai_posisi_checkpoint = false
	posisi_pindah_zona = Vector2.ZERO
	pakai_posisi_pindah_zona = false
	kunci_input_sementara(0.15)
	get_tree().paused = false
