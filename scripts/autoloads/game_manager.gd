extends Node

const SCENE_MENU_PRASASTI = "res://scenes/ui/menus/menu_prasasti.tscn"
const PATH_KATALOG_LEVEL = "res://resources/levels/katalog_level.tres"
const PATH_MEMORI_PEDAGANG = "user://kavaca_merchant_mem.cfg"
const MAKS_LEVEL_BATU_ASAH: int = 5
const MAKS_LEVEL_JIMAT: int = 5

var max_hp: int = 100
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
var liontin_diambil: bool = false
var boss_aktif_id: String = "aksa"

var sedang_dialog: bool = false
var sedang_cutscene: bool = false
var sedang_sorot_altar: bool = false
var objektif_aktif: String = ""
var merchant_visited_zones: Array[String] = []
var cutscene_selesai: Dictionary = {}
var quest_status: Dictionary = {}
var upgrade_dibeli: Dictionary = {
	"batu_asah": false,
	"jimat_vitalitas": false
}
var level_batu_asah: int = 0
var level_jimat: int = 0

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
	_muat_memori_pedagang()

func _muat_memori_pedagang() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(PATH_MEMORI_PEDAGANG) == OK:
		var data = cfg.get_value("pedagang", "visited_zones", [])
		merchant_visited_zones.clear()
		if data is Array:
			for item in data:
				var s: String = str(item).strip_edges()
				if s != "" and not merchant_visited_zones.has(s):
					merchant_visited_zones.append(s)

func _simpan_memori_pedagang() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("pedagang", "visited_zones", merchant_visited_zones)
	cfg.save(PATH_MEMORI_PEDAGANG)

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

func catat_kunjungan_pedagang(zone_id: String) -> void:
	var kunci: String = zone_id.strip_edges().to_lower()
	if kunci != "" and not merchant_visited_zones.has(kunci):
		merchant_visited_zones.append(kunci)
		_simpan_memori_pedagang()

func sudah_bertemu_pedagang_sebelumnya(zone_id_sekarang: String) -> bool:
	var kunci: String = zone_id_sekarang.strip_edges().to_lower()
	for z in merchant_visited_zones:
		if z.to_lower() != kunci:
			return true
	return false

func bersihkan_state_transisi() -> void:
	Engine.time_scale = 1.0
	sedang_hitstop = false
	sedang_dialog = false
	sedang_cutscene = false
	sedang_sorot_altar = false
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
	match data.level_id:
		"babak_1":
			boss_aktif_id = "aksa"
		"babak_2":
			boss_aktif_id = "karang"
		"babak_3":
			boss_aktif_id = "sura"
		"babak_4":
			boss_aktif_id = "maruta"
		"babak_akhir":
			boss_aktif_id = "varkas"
	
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
	return not sedang_dialog and not sedang_cutscene and not sedang_sorot_altar and not DialogManager.sedang_fade and not apakah_input_terkunci()

func ubah_hp(jumlah: int) -> void:
	hp = clamp(hp + jumlah, 0, max_hp)
	GlobalSignal.hp_berubah.emit(hp, max_hp)

func tambah_koin(jumlah: int) -> void:
	koin = max(0, koin + jumlah)
	GlobalSignal.koin_berubah.emit(koin)

func buka_armor(nama_armor: String) -> void:
	if nama_armor == "liontin":
		liontin_diambil = true
		GlobalSignal.armor_dibuka.emit("liontin")
		return
	if armor_dimiliki.has(nama_armor):
		armor_dimiliki[nama_armor] = true
		GlobalSignal.armor_dibuka.emit(nama_armor)

func sudah_punya_hadiah(reward_id: String) -> bool:
	if reward_id == "liontin":
		return liontin_diambil
	return armor_dimiliki.get(reward_id, false)

func ambil_konfig_boss(id_boss: String = "") -> Dictionary:
	var kunci: String = id_boss.strip_edges().to_lower()
	if kunci == "":
		kunci = boss_aktif_id.strip_edges().to_lower()
	if kunci == "":
		kunci = "aksa"
	match kunci:
		"karang":
			return {
				"id": "karang",
				"level_id": "babak_2",
				"nama_boss": "KARANG, THE BASTION",
				"subjudul_boss": "Perisai Batu Benteng",
				"max_hp": 34,
				"speed": 48.0,
				"damage_kontak": 18,
				"damage_proyektil": 16,
				"damage_slam": 28,
				"skala": Vector2(2.45, 2.45),
				"texture_path": "res://assets/sprites/enemies/Enemies/Slime/Slime_Big/Slime_Big_Blue.png",
				"self_modulate": Color(0.9, 0.96, 1.0, 1.0),
				"warna_dasar": Color.WHITE,
				"warna_fase2": Color(0.95, 0.72, 0.58, 1.0),
				"canvas_tint": Color(0.88, 0.9, 0.96, 1.0),
				"bgm_path": "res://assets/audio/bgm/Boss/Karang, The Bastion.mp3",
				"reward_id": "chest",
				"reward_nama": "Zirah Dada Kavaca",
				"reward_region": Rect2(57, 0, 56, 56),
				"pesan_ambil": "Zirah Dada Kavaca pulih! Skill Baru: Tameng Karang [2]",
				"dialog_ambil": [
					"Zirah dada ini masih menyimpan bekas hantaman Malam Bara... akhirnya kembali.",
					"Tinggal Zirah Kaki dan Sepatu lagi sebelum zirah Ayah utuh sepenuhnya."
				],
				"judul_victory": "BABAK II SELESAI: ZIRAH DADA PULIH",
				"sub_victory": "Karang, The Bastion tumbang!\nZirah Dada Kavaca kembali ke tangan Baskara."
			}
		"sura":
			return {
				"id": "sura",
				"level_id": "babak_3",
				"nama_boss": "SURA, THE FANG",
				"subjudul_boss": "Pemburu Lembah Taring",
				"max_hp": 38,
				"speed": 68.0,
				"damage_kontak": 18,
				"damage_proyektil": 18,
				"damage_slam": 26,
				"skala": Vector2(2.3, 2.3),
				"texture_path": "res://assets/sprites/enemies/Enemies/Slime/Slime_Big/Slime_Big_Red.png",
				"self_modulate": Color.WHITE,
				"warna_dasar": Color.WHITE,
				"warna_fase2": Color(1.0, 0.44, 0.42, 1.0),
				"canvas_tint": Color(0.96, 0.9, 0.88, 1.0),
				"bgm_path": "res://assets/audio/bgm/Boss/Sura, The Fang.mp3",
				"reward_id": "leg",
				"reward_nama": "Zirah Kaki Kavaca",
				"reward_region": Rect2(114, 0, 56, 56),
				"pesan_ambil": "Zirah Kaki Kavaca pulih! Skill Baru: Terjang Maruta [3]",
				"dialog_ambil": [
					"Zirah Kaki Kavaca sudah di tanganku. Langkahku terasa jauh lebih mantap sekarang.",
					"Satu kepingan terakhir menungguku di Lintasan Maruta."
				],
				"judul_victory": "BABAK III SELESAI: ZIRAH KAKI PULIH",
				"sub_victory": "Sura, The Fang tumbang!\nZirah Kaki Kavaca kembali ke tangan Baskara."
			}
		"maruta":
			return {
				"id": "maruta",
				"level_id": "babak_4",
				"nama_boss": "MARUTA, THE TEMPEST",
				"subjudul_boss": "Penjaga Jalur Badai",
				"max_hp": 42,
				"speed": 74.0,
				"damage_kontak": 18,
				"damage_proyektil": 18,
				"damage_slam": 26,
				"skala": Vector2(2.25, 2.25),
				"texture_path": "res://assets/sprites/enemies/Enemies/Slime/Slime_Big/Slime_Big_Yellow.png",
				"self_modulate": Color.WHITE,
				"warna_dasar": Color.WHITE,
				"warna_fase2": Color(0.86, 0.72, 1.0, 1.0),
				"canvas_tint": Color(0.86, 0.94, 1.0, 1.0),
				"bgm_path": "res://assets/audio/bgm/Boss/Sura, The Fang.mp3",
				"reward_id": "boots",
				"reward_nama": "Sepatu Kavaca",
				"reward_region": Rect2(171, 0, 56, 56),
				"pesan_ambil": "Zirah Kavaca utuh! Skill Pamungkas: Resonansi Kavaca [4]",
				"dialog_ambil": [
					"Sepatu Kavaca... akhirnya keempat kepingan zirah Ayah bersatu lagi.",
					"Tidak ada alasan menunda lagi. Aku siap menembus Markas Varkas."
				],
				"judul_victory": "BABAK IV SELESAI: ZIRAH KAVACA UTUH",
				"sub_victory": "Maruta, The Tempest tumbang!\nKeempat bagian Zirah Kavaca telah kembali utuh."
			}
		"varkas":
			return {
				"id": "varkas",
				"level_id": "babak_akhir",
				"nama_boss": "VARKAS, PENGUASA BARA",
				"subjudul_boss": "Dalang Malam Bara",
				"max_hp": 54,
				"speed": 66.0,
				"damage_kontak": 20,
				"damage_proyektil": 20,
				"damage_slam": 30,
				"skala": Vector2(2.55, 2.55),
				"texture_path": "res://assets/sprites/enemies/Enemies/Slime/Slime_Big/Slime_Big_Pink.png",
				"self_modulate": Color(0.92, 0.45, 0.58, 1.0),
				"warna_dasar": Color.WHITE,
				"warna_fase2": Color(1.0, 0.28, 0.38, 1.0),
				"canvas_tint": Color(0.88, 0.78, 0.84, 1.0),
				"bgm_path": "res://assets/audio/bgm/Boss/Final Boss.mp3",
				"reward_id": "liontin",
				"reward_nama": "Liontin Mira",
				"reward_region": Rect2(0, 0, 0, 0),
				"pesan_ambil": "Liontin Mira akhirnya kembali ke tangan Baskara!",
				"dialog_ambil": [
					"Liontin Ibu... akhirnya benar-benar kembali, dan Malam Bara berakhir malam ini.",
					"Yah, Bu... warisan kalian sudah aman."
				],
				"judul_victory": "TAMAT: LIONTIN MIRA & KAVACA UTUH",
				"sub_victory": "Varkas tumbang di tahtanya!\nLiontin Mira dan Zirah Kavaca akhirnya kembali."
			}
		_:
			return {
				"id": "aksa",
				"level_id": "babak_1",
				"nama_boss": "AKSA, THE WATCHER",
				"subjudul_boss": "Penjaga Rimba Kuno",
				"max_hp": 25,
				"speed": 56.0,
				"damage_kontak": 15,
				"damage_proyektil": 15,
				"damage_slam": 25,
				"skala": Vector2(2.2, 2.2),
				"texture_path": "res://assets/sprites/enemies/Enemies/Slime/Slime_Big/Slime_Big_Green.png",
				"self_modulate": Color(0.75, 0.65, 1.0, 1.0),
				"warna_dasar": Color.WHITE,
				"warna_fase2": Color(1.0, 0.72, 0.88, 1.0),
				"canvas_tint": Color(0.95, 0.95, 0.98, 1.0),
				"bgm_path": "res://assets/audio/bgm/Boss/Aksa, The Watcher.mp3",
				"reward_id": "helm",
				"reward_nama": "Helm Kavaca",
				"reward_region": Rect2(0, 0, 56, 56),
				"pesan_ambil": "Helm Kavaca pulih! Skill Aktif: Resonance Sight [1]",
				"dialog_ambil": [
					"Helm milik Ayah... akhirnya satu bagian balik ke tangan kita.",
					"Masih ada tiga lagi. Tunggu saja, Varkas."
				],
				"judul_victory": "BABAK I SELESAI: HELM KAVACA PULIH",
				"sub_victory": "Aksa, The Watcher tumbang!\nHelm Kavaca milik Darma kembali ke tangan Baskara."
			}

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

func ambil_harga_batu_asah(harga_dasar: int = 25, kenaikan: int = 20) -> int:
	return harga_dasar + (level_batu_asah * kenaikan)

func ambil_harga_jimat_hp(harga_dasar: int = 20, kenaikan: int = 15) -> int:
	return harga_dasar + (level_jimat * kenaikan)

func beli_batu_asah(harga: int) -> bool:
	if level_batu_asah >= MAKS_LEVEL_BATU_ASAH or koin < harga:
		return false
	tambah_koin(-harga)
	level_batu_asah += 1
	upgrade_dibeli["batu_asah"] = (level_batu_asah >= MAKS_LEVEL_BATU_ASAH)
	bonus_damage += 1
	GlobalSignal.stat_player_berubah.emit()
	return true

func beli_jimat_hp(harga: int, tambahan_hp: int = 25) -> bool:
	if level_jimat >= MAKS_LEVEL_JIMAT or koin < harga:
		return false
	tambah_koin(-harga)
	level_jimat += 1
	upgrade_dibeli["jimat_vitalitas"] = (level_jimat >= MAKS_LEVEL_JIMAT)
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
	merchant_visited_zones.clear()
	_simpan_memori_pedagang()
	for kunci_u in upgrade_dibeli.keys():
		upgrade_dibeli[kunci_u] = false
	level_batu_asah = 0
	level_jimat = 0
	for kunci in armor_dimiliki.keys():
		armor_dimiliki[kunci] = false
	liontin_diambil = false
	boss_aktif_id = "aksa"
	checkpoint_scene = scene_awal_default
	checkpoint_posisi = Vector2.ZERO
	pakai_posisi_checkpoint = false
	posisi_pindah_zona = Vector2.ZERO
	pakai_posisi_pindah_zona = false
	kunci_input_sementara(0.15)
	get_tree().paused = false
