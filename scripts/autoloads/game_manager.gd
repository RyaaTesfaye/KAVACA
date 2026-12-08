extends Node

signal perangkat_input_berubah(pakai_gamepad: bool)

const SCENE_MENU_PRASASTI = "res://scenes/ui/menus/menu_prasasti.tscn"
const PATH_KATALOG_LEVEL = "res://resources/levels/katalog_level.tres"
const PATH_MEMORI_PEDAGANG = "user://kavaca_merchant_mem.cfg"
const PATH_SAVE_PROGRES = "user://kavaca_save.cfg"
const MAKS_LEVEL_BATU_ASAH: int = 5
const MAKS_LEVEL_JIMAT: int = 5

var max_hp: int = 100
var hp: int = 100
var koin: int = 0
var max_potion: int = 5
var potion: int = 1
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
var pakai_gamepad: bool = false
var objektif_utama: String = ""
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
	process_mode = Node.PROCESS_MODE_ALWAYS
	_siapkan_daftar_level()
	_muat_memori_pedagang()
	_muat_progres_game()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		return
	if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_set_pakai_gamepad(false)
	elif (event is InputEventJoypadButton and event.pressed) or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.35):
		_set_pakai_gamepad(true)

func _set_pakai_gamepad(nilai: bool) -> void:
	if pakai_gamepad == nilai:
		return
	pakai_gamepad = nilai
	perangkat_input_berubah.emit(pakai_gamepad)

func apakah_event_navigasi_gamepad(event: InputEvent) -> bool:
	if event is InputEventJoypadButton and event.pressed:
		return true
	if event is InputEventJoypadMotion and absf(event.axis_value) > 0.45:
		return event.axis == JOY_AXIS_LEFT_X or event.axis == JOY_AXIS_LEFT_Y
	return false

func apakah_tombol_batal_menu(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_cancel"):
		return true
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		return true
	return false

func apakah_fokus_ui_valid(vp: Viewport, akar: Node = null) -> bool:
	if vp == null:
		return false
	var f: Control = vp.gui_get_focus_owner()
	if f == null or not is_instance_valid(f):
		return false
	if not f.is_visible_in_tree():
		return false
	if f is BaseButton and f.disabled:
		return false
	if akar != null and not (f == akar or akar.is_ancestor_of(f)):
		return false
	return true

func ambil_label_tombol(action_name: String, bungkus_kurung: bool = true) -> String:
	var label: String = ""
	if InputMap.has_action(action_name):
		var events: Array[InputEvent] = InputMap.action_get_events(action_name)
		if pakai_gamepad:
			for ev in events:
				label = _nama_tombol_gamepad(ev)
				if label != "":
					break
		else:
			for ev in events:
				label = _nama_tombol_keyboard(ev)
				if label != "":
					break
	if label == "":
		label = _fallback_label_tombol(action_name)
	if bungkus_kurung and label != "":
		return "[%s]" % label
	return label

func _nama_tombol_gamepad(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		match event.button_index:
			JOY_BUTTON_A: return "A"
			JOY_BUTTON_B: return "B"
			JOY_BUTTON_X: return "X"
			JOY_BUTTON_Y: return "Y"
			JOY_BUTTON_BACK: return "Back"
			JOY_BUTTON_GUIDE: return "Home"
			JOY_BUTTON_START: return "Start"
			JOY_BUTTON_LEFT_STICK: return "L3"
			JOY_BUTTON_RIGHT_STICK: return "R3"
			JOY_BUTTON_LEFT_SHOULDER: return "LB"
			JOY_BUTTON_RIGHT_SHOULDER: return "RB"
			JOY_BUTTON_DPAD_UP: return "D-Up"
			JOY_BUTTON_DPAD_DOWN: return "D-Down"
			JOY_BUTTON_DPAD_LEFT: return "D-Left"
			JOY_BUTTON_DPAD_RIGHT: return "D-Right"
	elif event is InputEventJoypadMotion:
		match event.axis:
			JOY_AXIS_TRIGGER_LEFT: return "LT"
			JOY_AXIS_TRIGGER_RIGHT: return "RT"
			JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y: return "L-Stick"
			JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y: return "R-Stick"
	return ""

func _nama_tombol_keyboard(event: InputEvent) -> String:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT: return "Klik Kiri"
			MOUSE_BUTTON_RIGHT: return "Klik Kanan"
			MOUSE_BUTTON_MIDDLE: return "Klik Tengah"
	elif event is InputEventKey:
		var kode: Key = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
		match kode:
			KEY_ESCAPE: return "Esc"
			KEY_SPACE: return "Space"
			KEY_ENTER, KEY_KP_ENTER: return "Enter"
			KEY_SHIFT: return "Shift"
			KEY_CTRL: return "Ctrl"
			KEY_ALT: return "Alt"
			KEY_TAB: return "Tab"
			KEY_BACKSPACE: return "Backspace"
			KEY_UP: return "Up"
			KEY_DOWN: return "Down"
			KEY_LEFT: return "Left"
			KEY_RIGHT: return "Right"
			_:
				var nama: String = OS.get_keycode_string(kode)
				if nama != "":
					return nama
	return ""

func _fallback_label_tombol(action_name: String) -> String:
	if pakai_gamepad:
		match action_name:
			"interact": return "Y"
			"attack": return "X"
			"dash": return "A"
			"pakai_potion": return "B"
			"skill_helm": return "RB"
			"skill_chest": return "LB"
			"skill_leg": return "RT"
			"skill_boots": return "LT"
			"ui_accept": return "A"
			"ui_cancel": return "Start"
			_: return "A"
	match action_name:
		"interact": return "E"
		"attack": return "Klik Kiri"
		"dash": return "Shift"
		"pakai_potion": return "Q"
		"skill_helm": return "1"
		"skill_chest": return "2"
		"skill_leg": return "3"
		"skill_boots": return "4"
		"ui_accept": return "Space"
		"ui_cancel": return "Esc"
		_: return ""

func format_teks_tombol(teks: String) -> String:
	if teks == "" or not teks.contains("["):
		return teks
	var hasil: String = teks
	hasil = hasil.replace("[E]", ambil_label_tombol("interact"))
	hasil = hasil.replace("[Q]", ambil_label_tombol("pakai_potion"))
	hasil = hasil.replace("[Shift]", ambil_label_tombol("dash"))
	hasil = hasil.replace("[SHIFT]", ambil_label_tombol("dash") if pakai_gamepad else ambil_label_tombol("dash").to_upper())
	hasil = hasil.replace("[Klik Kiri]", ambil_label_tombol("attack"))
	hasil = hasil.replace("[1]", ambil_label_tombol("skill_helm"))
	hasil = hasil.replace("[2]", ambil_label_tombol("skill_chest"))
	hasil = hasil.replace("[3]", ambil_label_tombol("skill_leg"))
	hasil = hasil.replace("[4]", ambil_label_tombol("skill_boots"))
	hasil = hasil.replace("[Esc]", ambil_label_tombol("ui_cancel"))
	hasil = hasil.replace("[WASD]", "[L-Stick]" if pakai_gamepad else "[WASD]")
	hasil = hasil.replace("[Spasi / Klik]", ambil_label_tombol("ui_accept") if pakai_gamepad else "[Spasi / Klik]")
	hasil = hasil.replace("[Tab]", "[Back]" if pakai_gamepad else "[Tab]")
	return hasil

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

func simpan_progres() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("progres", "level_selesai", level_selesai)
	cfg.set_value("progres", "cutscene_selesai", cutscene_selesai)
	cfg.set_value("progres", "quest_status", quest_status)
	cfg.set_value("progres", "armor_dimiliki", armor_dimiliki)
	cfg.set_value("progres", "liontin_diambil", liontin_diambil)
	cfg.set_value("stat", "max_hp", max_hp)
	cfg.set_value("stat", "koin", koin)
	cfg.set_value("stat", "potion", potion)
	cfg.set_value("stat", "bonus_damage", bonus_damage)
	cfg.set_value("stat", "level_batu_asah", level_batu_asah)
	cfg.set_value("stat", "level_jimat", level_jimat)
	cfg.set_value("stat", "upgrade_dibeli", upgrade_dibeli)
	cfg.save(PATH_SAVE_PROGRES)

func _muat_progres_game() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(PATH_SAVE_PROGRES) != OK:
		return
	var d_level = cfg.get_value("progres", "level_selesai", {})
	if d_level is Dictionary:
		level_selesai = d_level.duplicate(true)
	var d_cut = cfg.get_value("progres", "cutscene_selesai", {})
	if d_cut is Dictionary:
		cutscene_selesai = d_cut.duplicate(true)
	var d_quest = cfg.get_value("progres", "quest_status", {})
	if d_quest is Dictionary:
		quest_status = d_quest.duplicate(true)
	var d_armor = cfg.get_value("progres", "armor_dimiliki", {})
	if d_armor is Dictionary:
		for k in armor_dimiliki.keys():
			armor_dimiliki[k] = bool(d_armor.get(k, false))
	liontin_diambil = bool(cfg.get_value("progres", "liontin_diambil", false))
	
	max_hp = maxi(100, int(cfg.get_value("stat", "max_hp", 100)))
	hp = max_hp
	koin = maxi(0, int(cfg.get_value("stat", "koin", 0)))
	potion = clampi(int(cfg.get_value("stat", "potion", 1)), 1, max_potion)
	bonus_damage = maxi(0, int(cfg.get_value("stat", "bonus_damage", 0)))
	level_batu_asah = clampi(int(cfg.get_value("stat", "level_batu_asah", 0)), 0, MAKS_LEVEL_BATU_ASAH)
	level_jimat = clampi(int(cfg.get_value("stat", "level_jimat", 0)), 0, MAKS_LEVEL_JIMAT)
	var d_up = cfg.get_value("stat", "upgrade_dibeli", {})
	if d_up is Dictionary:
		for ku in upgrade_dibeli.keys():
			upgrade_dibeli[ku] = bool(d_up.get(ku, false))

func _hapus_save_progres() -> void:
	if FileAccess.file_exists(PATH_SAVE_PROGRES):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH_SAVE_PROGRES))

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

func ambil_level_berikutnya(id_level: String = "") -> LevelData:
	var id_cari: String = id_level if id_level != "" else level_aktif_id
	for i in range(daftar_level.size() - 1):
		if daftar_level[i].level_id == id_cari:
			var berikut: LevelData = daftar_level[i + 1]
			if berikut != null and not berikut.adalah_coming_soon and ResourceLoader.exists(berikut.scene_path):
				return berikut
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
	objektif_utama = teks.strip_edges()
	objektif_aktif = objektif_utama
	GlobalSignal.objektif_berubah.emit(objektif_utama)

func tampilkan_status_sementara(teks: String, durasi: float = 2.6) -> void:
	var bersih: String = teks.strip_edges()
	if bersih == "":
		return
	GlobalSignal.status_objektif_sementara.emit(bersih, maxf(1.0, durasi))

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
	DialogManager.batalkan_semua_transisi()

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
	simpan_progres()
		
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

func munculkan_angka_damage(induk: Node, posisi: Vector2, jumlah: int) -> void:
	if induk == null or not is_instance_valid(induk) or jumlah <= 0:
		return
	var warna: Color = Color(0.98, 0.98, 0.98, 1.0)
	var ukuran_font: int = 10
	var teks: String = str(jumlah)
	var p = get_tree().get_first_node_in_group("player")
	if p != null and is_instance_valid(p):
		if bool(p.get("resonance_aktif")):
			warna = Color(0.32, 0.94, 1.0, 1.0)
			ukuran_font = 12
			teks = "%d!" % jumlah
		elif str(p.get("tipe_serang_aktif")) == "stab":
			warna = Color(1.0, 0.86, 0.36, 1.0)
			ukuran_font = 11
			
	var lbl: Label = Label.new()
	lbl.text = teks
	var ls: LabelSettings = LabelSettings.new()
	ls.font_size = ukuran_font
	ls.font_color = warna
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.95)
	lbl.label_settings = ls
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 14
	var geser_x: float = randf_range(-10.0, 10.0)
	lbl.global_position = posisi + Vector2(geser_x - 10.0, randf_range(-4.0, 2.0))
	induk.add_child(lbl)
	
	lbl.scale = Vector2(1.28, 1.28)
	var tw: Tween = lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "position:y", lbl.position.y - 18.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.35).set_delay(0.22)
	tw.chain().tween_callback(lbl.queue_free)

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
		simpan_progres()
		return
	if armor_dimiliki.has(nama_armor):
		armor_dimiliki[nama_armor] = true
		GlobalSignal.armor_dibuka.emit(nama_armor)
		simpan_progres()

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
				"max_hp": 380,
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
				"reward_region": Rect2(43, 0, 42, 35),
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
				"max_hp": 500,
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
				"reward_region": Rect2(92, 0, 30, 35),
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
				"max_hp": 640,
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
				"reward_region": Rect2(132, 0, 34, 35),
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
				"max_hp": 900,
				"speed": 68.0,
				"damage_kontak": 20,
				"damage_proyektil": 20,
				"damage_slam": 28,
				"skala": Vector2(1.9, 1.9),
				"texture_path": "res://assets/sprites/enemies/Enemies/Skeleton/Skeleton_Mage.png",
				"adalah_varkas": true,
				"self_modulate": Color(0.95, 0.72, 0.84, 1.0),
				"warna_dasar": Color.WHITE,
				"warna_fase2": Color(1.0, 0.45, 0.55, 1.0),
				"canvas_tint": Color(0.84, 0.74, 0.82, 1.0),
				"bgm_path": "res://assets/audio/bgm/Boss/Final Boss.mp3",
				"reward_id": "liontin",
				"reward_nama": "Liontin Mira",
				"reward_region": Rect2(0, 0, 0, 0),
				"pesan_ambil": "Liontin Mira akhirnya kembali ke tangan Baskara!",
				"dialog_ambil": [
					"Liontin Ibu... akhirnya benar-benar kembali, dan Malam Bara berakhir malam ini.",
					"Aku harus segera pulang membawa kabar ini ke Ayah."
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
				"max_hp": 260,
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
				"reward_region": Rect2(0, 0, 41, 35),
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
	simpan_progres()
	return true

func ambil_skala_musuh_zona() -> Dictionary:
	var nama_scene: String = ""
	if get_tree() and get_tree().current_scene and get_tree().current_scene.scene_file_path != "":
		nama_scene = get_tree().current_scene.scene_file_path.get_file().get_basename().to_lower()
	match nama_scene:
		"undakan_sura":
			return {"hp": 1.25, "dmg": 1.15}
		"lintasan_maruta":
			return {"hp": 1.45, "dmg": 1.22}
		"markas_varkas":
			return {"hp": 1.70, "dmg": 1.30}
		_:
			return {"hp": 1.0, "dmg": 1.0}

func ambil_harga_batu_asah(_harga_dasar: int = 30, _kenaikan: int = 25) -> int:
	const TABEL_HARGA: Array[int] = [30, 55, 85, 115, 150]
	var idx: int = clampi(level_batu_asah, 0, TABEL_HARGA.size() - 1)
	return TABEL_HARGA[idx]

func ambil_harga_jimat_hp(_harga_dasar: int = 25, _kenaikan: int = 20) -> int:
	const TABEL_HARGA: Array[int] = [25, 45, 70, 95, 125]
	var idx: int = clampi(level_jimat, 0, TABEL_HARGA.size() - 1)
	return TABEL_HARGA[idx]

func beli_batu_asah(harga: int) -> bool:
	if level_batu_asah >= MAKS_LEVEL_BATU_ASAH or koin < harga:
		return false
	tambah_koin(-harga)
	level_batu_asah += 1
	upgrade_dibeli["batu_asah"] = (level_batu_asah >= MAKS_LEVEL_BATU_ASAH)
	bonus_damage += 2
	GlobalSignal.stat_player_berubah.emit()
	simpan_progres()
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
	simpan_progres()
	return true

func pulihkan_penuh() -> void:
	hp = max_hp
	potion = max(potion, 1)
	GlobalSignal.hp_berubah.emit(hp, max_hp)
	GlobalSignal.potion_berubah.emit(potion)

func simpan_checkpoint(scene_path: String, posisi: Vector2) -> void:
	if scene_path != "":
		checkpoint_scene = scene_path
	checkpoint_posisi = posisi
	pulihkan_penuh()
	simpan_progres()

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
	potion = 1
	bonus_damage = 0
	sedang_replay = false
	level_aktif_id = ""
	level_selesai.clear()
	cutscene_selesai.clear()
	quest_status.clear()
	merchant_visited_zones.clear()
	_simpan_memori_pedagang()
	_hapus_save_progres()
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
