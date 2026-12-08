extends Node2D

const PlayerScript = preload("res://scripts/controllers/player_controllers.gd")
const TEX_LIONTIN_MIRA: Texture2D = preload("res://assets/sprites/Other/liontin_mira.png")
const TEX_DARMA_FULLARMOR: Texture2D = preload("res://assets/sprites/characters/darma_fullarmor.png")
const TEX_BASKARA_POLOS: Texture2D = preload("res://assets/sprites/characters/Player.png")
const SCENE_PRAJURIT_VARKAS: PackedScene = preload("res://scenes/actors/enemies/skeleton_swordman.tscn")

@export var bgm_tenang: AudioStream = preload("res://assets/audio/bgm/Sedih/Sedih Pilihan 1.mp3")
@export var bgm_serangan: AudioStream = preload("res://assets/audio/bgm/Boss/Final Boss.mp3")
@export var sfx_ledakan_liontin: AudioStream = preload("res://assets/audio/sfx/shockwave.wav")
@export var sfx_serang: AudioStream = preload("res://assets/audio/sfx/player_slash.wav")
@export var sfx_luka: AudioStream = preload("res://assets/audio/sfx/player_hurt.wav")

@onready var modulasi_layar: CanvasModulate = $CanvasModulate
@onready var baskara = $entitas/baskara
@onready var npc_darma: NpcDasar = $entitas/npc_darma
@onready var npc_mira: NpcDasar = $entitas/npc_mira
@onready var pasukan_1: NpcDasar = $entitas/pasukan_1
@onready var pasukan_2: NpcDasar = $entitas/pasukan_2
@onready var pasukan_3: NpcDasar = $entitas/pasukan_3
@onready var cutscene_tenang: CutsceneTrigger = $CutsceneTenang
@onready var cutscene_1: CutsceneTrigger = $CutsceneBagian1
@onready var cutscene_2: CutsceneTrigger = $CutsceneBagian2
@onready var area_keluar: Area2D = $AreaKeluarDesa
@onready var visual_keluar: Node2D = $AreaKeluarDesa/VisualKeluar
@onready var wadah_api: Node2D = $LingkunganMap/ApiKebakaran
@onready var pemicu_batin_1: Area2D = $PemicuBatin1
@onready var pemicu_batin_2: Area2D = $PemicuBatin2
@onready var pemicu_batin_3: Area2D = $PemicuBatin3

var api_nodes: Array[Node] = []
var sedang_cutscene_prolog: bool = false
var sedang_aksi_darma: bool = false
var skill4_darma_dipakai: bool = false
var armor_cadangan: Dictionary = {}
var prajurit_aksi: Array[Node2D] = []
var prajurit_tumbang: int = 0
var decoy_baskara: Sprite2D = null
var cutscene_diskip: bool = false
var fase_kabur_aktif: bool = false
var sudah_keluar: bool = false
var batin_terpicu: Dictionary = {}
var waktu_visual: float = 0.0
var timer_getar_kabur: float = 2.6

func _ready() -> void:
	AudioManager.play_bgm(bgm_tenang, 0.5)
	if modulasi_layar:
		modulasi_layar.color = Color(0.94, 0.86, 0.78, 1.0)
	if wadah_api:
		wadah_api.visible = false
		api_nodes = wadah_api.get_children()
	if visual_keluar:
		visual_keluar.visible = false
	if pasukan_1:
		pasukan_1.visible = false
	if pasukan_2:
		pasukan_2.visible = false
	if pasukan_3:
		pasukan_3.visible = false
		
	if area_keluar and not area_keluar.body_entered.is_connected(_on_area_keluar_entered):
		area_keluar.body_entered.connect(_on_area_keluar_entered)
	if pemicu_batin_1 and not pemicu_batin_1.body_entered.is_connected(_on_batin_1):
		pemicu_batin_1.body_entered.connect(_on_batin_1)
	if pemicu_batin_2 and not pemicu_batin_2.body_entered.is_connected(_on_batin_2):
		pemicu_batin_2.body_entered.connect(_on_batin_2)
	if pemicu_batin_3 and not pemicu_batin_3.body_entered.is_connected(_on_batin_3):
		pemicu_batin_3.body_entered.connect(_on_batin_3)
	if not GlobalSignal.status_skill_aktif.is_connected(_on_status_skill_prolog):
		GlobalSignal.status_skill_aktif.connect(_on_status_skill_prolog)
		
	if baskara:
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.HANYA_GERAK)
		baskara.set_tampilan_kecil(true)
		baskara.berhenti_autopilot("kiri")
		
	_susun_semua_cutscene()
	
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	await DialogManager.tunggu_fade_selesai()
	if not is_inside_tree():
		return
	DialogManager.tampilkan_banner_area("PROLOG I", "MALAM BARA", 2.5)
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree():
		return
	_jalankan_alur_prolog()

func _exit_tree() -> void:
	cutscene_diskip = true
	sedang_cutscene_prolog = false
	if sedang_aksi_darma:
		sedang_aksi_darma = false
		if not armor_cadangan.is_empty():
			for k in armor_cadangan.keys():
				GameManager.armor_dimiliki[k] = armor_cadangan[k]
			armor_cadangan.clear()

func _on_status_skill_prolog(nama_armor: String, sedang_aktif: bool) -> void:
	if sedang_aksi_darma and nama_armor == "boots" and sedang_aktif:
		skill4_darma_dipakai = true

func _tunggu_efek(durasi: float) -> void:
	var sisa: float = durasi
	while sisa > 0.0 and not cutscene_diskip and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
		sisa -= get_process_delta_time()

func _input(event: InputEvent) -> void:
	if sedang_cutscene_prolog and not get_tree().paused:
		if (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB) \
			or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_BACK):
			cutscene_diskip = true

func _process(delta: float) -> void:
	waktu_visual += delta
	if wadah_api and wadah_api.visible:
		for i in range(api_nodes.size()):
			var api = api_nodes[i] as Sprite2D
			if api and api.hframes > 1:
				api.frame = (int(waktu_visual * 10.0) + i * 2) % api.hframes
	if visual_keluar and visual_keluar.visible:
		visual_keluar.position.x = sin(waktu_visual * 5.0) * 3.0
	if fase_kabur_aktif and not sudah_keluar and not get_tree().paused:
		timer_getar_kabur -= delta
		if timer_getar_kabur <= 0.0:
			timer_getar_kabur = randf_range(2.8, 4.4)
			GlobalSignal.kamera_guncang.emit(1.8, 0.16)

func _susun_semua_cutscene() -> void:
	# Bagian 0: Suasana malam hangat sebelum serangan
	cutscene_tenang.id_cutscene = ""
	cutscene_tenang.auto_mulai = false
	cutscene_tenang.bisa_skip = true
	cutscene_tenang.sembunyikan_hud = true
	cutscene_tenang.pulihkan_kontrol_di_akhir = false
	
	var t1: CutsceneStep = CutsceneStep.new()
	t1.tipe = CutsceneStep.TipeStep.TUNGGU
	t1.durasi = 0.45
	
	var t2: CutsceneStep = CutsceneStep.new()
	t2.tipe = CutsceneStep.TipeStep.DIALOG
	t2.daftar_baris = [
		DialogBaris.buat("npc_mira", "Angin malamnya mulai menusuk, Ra. Masuk sebentar lagi ya, kalungnya jangan sampai lepas dari tanganmu.", "Mira"),
		DialogBaris.buat("player", "Nggak bakal lepas, Bu! Aneh deh, tiap kali dipegang rasanya selalu hangat kayak perapian.", "Baskara Kecil"),
		DialogBaris.buat("npc_darma", "Tuh dengar. Baru sebesar ini saja dia sudah pintar menjaga pusaka ibunya.", "Darma"),
		DialogBaris.buat("npc_mira", "Kamu juga, Darma. Zirah Kavaca itu berat, lepas dulu sebelum supnya dingin. Desa ini sudah lama tenang.", "Mira"),
		DialogBaris.buat("npc_darma", "Bentar lagi, Mir. Firasatku nggak enak dari sore tadi. Habis ngecek pagar barat, aku langsung masuk.", "Darma")
	]
	cutscene_tenang.daftar_step = [t1, t2]
	
	# Bagian 1: Pasukan Varkas menerobos masuk
	cutscene_1.id_cutscene = ""
	cutscene_1.auto_mulai = false
	cutscene_1.bisa_skip = true
	cutscene_1.sembunyikan_hud = true
	cutscene_1.pulihkan_kontrol_di_akhir = false
	
	var s1: CutsceneStep = CutsceneStep.new()
	s1.tipe = CutsceneStep.TipeStep.GERAK_KE
	s1.target_aktor = "pasukan_1"
	s1.posisi_tujuan = Vector2(68, 6)
	s1.speed_jalan = 98.0
	s1.arah_akhir = "kanan"
	
	var s2: CutsceneStep = CutsceneStep.new()
	s2.tipe = CutsceneStep.TipeStep.GERAK_KE
	s2.target_aktor = "pasukan_2"
	s2.posisi_tujuan = Vector2(52, -18)
	s2.speed_jalan = 104.0
	s2.arah_akhir = "kanan"
	
	var s3: CutsceneStep = CutsceneStep.new()
	s3.tipe = CutsceneStep.TipeStep.GERAK_KE
	s3.target_aktor = "pasukan_3"
	s3.posisi_tujuan = Vector2(52, 30)
	s3.speed_jalan = 104.0
	s3.arah_akhir = "kanan"
	
	var s4: CutsceneStep = CutsceneStep.new()
	s4.tipe = CutsceneStep.TipeStep.DIALOG
	s4.daftar_baris = [
		DialogBaris.buat("pasukan_1", "Darma sang penjaga Kavaca. Lepas zirahmu, dan serahkan liontin di tangan istrimu padaku. Kesabaranku sudah habis.", "Varkas"),
		DialogBaris.buat("npc_darma", "Varkas... jadi kau sendiri yang datang memburu kami sampai ke desa sekecil ini?! Mira, bawa Baskara ke belakang sekarang!", "Darma"),
		DialogBaris.buat("npc_mira", "Darma, atap tetangga sudah dilahap api! Jalan barat sudah mereka kepung!", "Mira"),
		DialogBaris.buat("npc_darma", "Aku tahan mereka di sini. Jangan menoleh ke belakang, bawa Baskara keluar lewat gerbang timur!", "Darma"),
		DialogBaris.buat("pasukan_1", "Keras kepala. Kalau begitu akan kuambil paksa di atas abu rumahmu.", "Varkas")
	]
	
	var s5: CutsceneStep = CutsceneStep.new()
	s5.tipe = CutsceneStep.TipeStep.GERAK_KE
	s5.target_aktor = "npc_darma"
	s5.posisi_tujuan = Vector2(92, 6)
	s5.speed_jalan = 92.0
	s5.arah_akhir = "kiri"
	
	cutscene_1.daftar_step = [s1, s2, s3, s4, s5]
	
	# Bagian 2: Pengorbanan Mira & perintah lari
	cutscene_2.id_cutscene = ""
	cutscene_2.auto_mulai = false
	cutscene_2.bisa_skip = true
	cutscene_2.sembunyikan_hud = true
	cutscene_2.pulihkan_kontrol_di_akhir = false
	
	var b1: CutsceneStep = CutsceneStep.new()
	b1.tipe = CutsceneStep.TipeStep.DIALOG
	b1.daftar_baris = [
		DialogBaris.buat("npc_darma", "Kh... kakiku kena tebas... Mira, jangan berdiri di situ! Bawa anak kita lari!", "Darma"),
		DialogBaris.buat("player", "Ayah?! Ayah bangun!! Jangan tinggalin kami!", "Baskara Kecil"),
		DialogBaris.buat("pasukan_1", "Satu penghalang tumbang. Sekarang serahkan liontin itu, atau kalian menyusulnya.", "Varkas")
	]
	
	var b2: CutsceneStep = CutsceneStep.new()
	b2.tipe = CutsceneStep.TipeStep.GERAK_KE
	b2.target_aktor = "npc_mira"
	b2.posisi_tujuan = Vector2(126, 8)
	b2.speed_jalan = 84.0
	b2.arah_akhir = "kiri"
	
	var b3: CutsceneStep = CutsceneStep.new()
	b3.tipe = CutsceneStep.TipeStep.DIALOG
	b3.daftar_baris = [
		DialogBaris.buat("npc_mira", "Jangan selangkah pun mendekati anakku!", "Mira"),
		DialogBaris.buat("npc_mira", "Baskara... genggam kalung Ibu erat-erat. Lari lurus ke gerbang timur, jangan pernah menoleh ke belakang.", "Mira"),
		DialogBaris.buat("player", "Bu... Ibu ikut lari juga, kan?! Aku nggak mau sendiri di luar sana!", "Baskara Kecil"),
		DialogBaris.buat("npc_mira", "Dengar Ibu, Ra. Selama kamu masih hidup, cahaya Ayah dan Ibu nggak akan pernah padam... LARI SEKARANG!", "Mira")
	]
	
	cutscene_2.daftar_step = [b1, b2, b3]

func _jalankan_alur_prolog() -> void:
	sedang_cutscene_prolog = true
	cutscene_diskip = false
	
	cutscene_tenang.mulai_cutscene()
	await cutscene_tenang.cutscene_berakhir
	if not is_inside_tree():
		return
	
	if not cutscene_diskip:
		await _efek_serangan_mendadak()
		if not is_inside_tree():
			return
		
	if not cutscene_diskip:
		cutscene_1.mulai_cutscene()
		await cutscene_1.cutscene_berakhir
		if not is_inside_tree():
			return
		
	if not cutscene_diskip:
		await _jalankan_aksi_darma()
		if not is_inside_tree():
			return
		
	if not cutscene_diskip:
		await _efek_darma_tumbang()
		if not is_inside_tree():
			return
		
	if not cutscene_diskip:
		cutscene_2.mulai_cutscene()
		await cutscene_2.cutscene_berakhir
		if not is_inside_tree():
			return
		
	if not cutscene_diskip:
		await _efek_ledakan_mira()
		if not is_inside_tree():
			return
		
	sedang_cutscene_prolog = false
	_mulai_fase_kabur()

func _efek_serangan_mendadak() -> void:
	GameManager.sedang_cutscene = true
	AudioManager.play_sfx(sfx_ledakan_liontin, 0.04)
	AudioManager.play_bgm(bgm_serangan, 0.25)
	GlobalSignal.kamera_guncang.emit(7.5, 0.42)
	
	if wadah_api:
		wadah_api.visible = true
	if modulasi_layar:
		var tw_m = create_tween()
		tw_m.tween_property(modulasi_layar, "color", Color(0.76, 0.56, 0.5, 1.0), 0.35)
		
	if pasukan_1:
		pasukan_1.visible = true
	if pasukan_2:
		pasukan_2.visible = true
	if pasukan_3:
		pasukan_3.visible = true
	if npc_darma:
		npc_darma.berhenti_autopilot("kiri")
	if npc_mira:
		npc_mira.berhenti_autopilot("kiri")
	if baskara:
		baskara.berhenti_autopilot("kiri")
		
	await _tunggu_efek(0.5)

func _jalankan_aksi_darma() -> void:
	sedang_aksi_darma = true
	skill4_darma_dipakai = false
	prajurit_tumbang = 0
	prajurit_aksi.clear()
	armor_cadangan = GameManager.armor_dimiliki.duplicate()
	
	var pos_darma_awal: Vector2 = npc_darma.global_position if npc_darma else Vector2(92, 6)
	var pos_p2: Vector2 = pasukan_2.global_position if pasukan_2 else Vector2(52, -18)
	var pos_p3: Vector2 = pasukan_3.global_position if pasukan_3 else Vector2(52, 30)
	var cam: Camera2D = baskara.kamera if baskara else null
	
	GameManager.sedang_cutscene = true
	if cam and baskara:
		var tw_masuk: Tween = create_tween()
		tw_masuk.set_parallel(true)
		tw_masuk.tween_property(cam, "position", (pos_darma_awal - baskara.global_position).round(), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if pasukan_1:
			tw_masuk.tween_property(pasukan_1, "global_position", Vector2(28, 6), 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tw_masuk.finished
	if cutscene_diskip:
		_pulihkan_state_darma(true)
		return
		
	for k in GameManager.armor_dimiliki.keys():
		GameManager.armor_dimiliki[k] = true
		
	var entitas_node: Node2D = $entitas
	decoy_baskara = Sprite2D.new()
	decoy_baskara.texture = TEX_BASKARA_POLOS
	decoy_baskara.hframes = 8
	decoy_baskara.vframes = int(round(float(TEX_BASKARA_POLOS.get_height()) / 64.0))
	decoy_baskara.frame = 8
	decoy_baskara.flip_h = true
	decoy_baskara.scale = Vector2(0.75, 0.75)
	decoy_baskara.position = Vector2(162, 2)
	entitas_node.add_child(decoy_baskara)
	
	if npc_darma:
		npc_darma.visible = false
	if pasukan_2:
		pasukan_2.visible = false
	if pasukan_3:
		pasukan_3.visible = false
	if pasukan_1:
		pasukan_1.berhenti_autopilot("kanan")
		
	if baskara:
		baskara.global_position = pos_darma_awal
		if cam:
			cam.position = Vector2.ZERO
		baskara.set_tampilan_kecil(false)
		baskara.set_mode_darma_prolog(true, TEX_DARMA_FULLARMOR, Color(0.72, 0.82, 0.98, 1.0))
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.NORMAL)
		baskara.berhenti_autopilot("kiri")
		baskara.set_hud_tampil(true)
		
	_spawn_prajurit_prolog(pos_p2, 22, false)
	_spawn_prajurit_prolog(pos_p3, 22, false)
	_spawn_prajurit_prolog(Vector2(6, 6), 22, false)
	
	DialogManager.tampilkan_gumam_berjalan(baskara, "Darma", "Mundur, Mira! Akan kutahan mereka dengan Zirah Kavaca!", 2.4)
	GameManager.set_objektif("Kendalikan Darma: Tahan pasukan Varkas!")
	GlobalSignal.tampilkan_pesan.emit("Giliranmu mengendalikan Darma! Serang [Klik Kiri] / Dash [Shift]")
	
	await _tunggu_efek(0.45)
	if cutscene_diskip:
		_pulihkan_state_darma(true)
		return
		
	if baskara:
		baskara.selesai_autopilot()
		for p in prajurit_aksi:
			if p != null and is_instance_valid(p):
				p.set("target", baskara)
	GameManager.sedang_cutscene = false
	GameManager.kunci_input_sementara(0.08)
	
	var waktu_tahap_1: float = 0.0
	while not cutscene_diskip and not skill4_darma_dipakai and prajurit_tumbang < 1 and waktu_tahap_1 < 5.5 and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
		if not get_tree().paused:
			waktu_tahap_1 += get_process_delta_time()
			
	if not cutscene_diskip and not skill4_darma_dipakai:
		_spawn_prajurit_prolog(Vector2(4, -24), 26, true)
		_spawn_prajurit_prolog(Vector2(4, 34), 26, true)
		if baskara:
			baskara.set_sorot_skill_4(true)
		GameManager.set_objektif("Lepaskan Resonansi Kavaca [4]!")
		GlobalSignal.tampilkan_pesan.emit("Prajurit mengepung! Tekan [4] untuk melepaskan Resonansi Kavaca!")
		
		var waktu_tunggu_4: float = 0.0
		while not cutscene_diskip and not skill4_darma_dipakai and _hitung_prajurit_hidup() > 0 and waktu_tunggu_4 < 18.0 and is_inside_tree():
			await get_tree().process_frame
			if not is_inside_tree():
				return
			if not get_tree().paused:
				waktu_tunggu_4 += get_process_delta_time()
				
	if skill4_darma_dipakai and not cutscene_diskip:
		await _tunggu_efek(0.65)
		if not is_inside_tree():
			return
		
	await _pulihkan_state_darma(cutscene_diskip)

func _spawn_prajurit_prolog(pos: Vector2, hp_target: int, langsung_kejar: bool = true) -> void:
	var p = SCENE_PRAJURIT_VARKAS.instantiate() as Node2D
	p.global_position = pos
	p.set("max_hp", hp_target)
	p.set("koin_drop", 0)
	p.set("damage_serangan", 10)
	p.set("damage_kontak", 8)
	p.set("speed", 60.0)
	if p.has_signal("slime_mati"):
		p.slime_mati.connect(_on_prajurit_prolog_mati)
	$entitas.add_child(p)
	if langsung_kejar and baskara:
		p.set("target", baskara)
	prajurit_aksi.append(p)

func _on_prajurit_prolog_mati() -> void:
	prajurit_tumbang += 1

func _hitung_prajurit_hidup() -> int:
	var hidup: int = 0
	for p in prajurit_aksi:
		if p != null and is_instance_valid(p) and not bool(p.get("is_dead")):
			hidup += 1
	return hidup

func _pulihkan_state_darma(instan: bool = false) -> void:
	if not sedang_aksi_darma:
		return
	sedang_aksi_darma = false
	GameManager.sedang_cutscene = true
	GameManager.set_objektif("")
	DialogManager.tutup_gumam()
	
	if baskara and is_instance_valid(baskara):
		baskara.set_sorot_skill_4(false)
		baskara.mulai_autopilot()
		
	if not instan and not prajurit_aksi.is_empty():
		var tw_hilang: Tween = create_tween()
		tw_hilang.set_parallel(true)
		for p in prajurit_aksi:
			if p != null and is_instance_valid(p):
				p.set("target", null)
				tw_hilang.tween_property(p, "modulate:a", 0.0, 0.2)
		await tw_hilang.finished
		
	if not armor_cadangan.is_empty():
		for k in armor_cadangan.keys():
			GameManager.armor_dimiliki[k] = armor_cadangan[k]
		armor_cadangan.clear()
		
	for p in prajurit_aksi:
		if p != null and is_instance_valid(p):
			p.queue_free()
	prajurit_aksi.clear()
	
	if decoy_baskara and is_instance_valid(decoy_baskara):
		decoy_baskara.queue_free()
	decoy_baskara = null
	
	GameManager.hp = GameManager.max_hp
	GlobalSignal.hp_berubah.emit(GameManager.hp, GameManager.max_hp)
	
	var pos_darma_akhir: Vector2 = Vector2(92, 6)
	var arah_darma_kiri: bool = true
	if baskara and is_instance_valid(baskara):
		pos_darma_akhir = baskara.global_position
		arah_darma_kiri = baskara.sprite.flip_h if baskara.sprite else true
		var cam: Camera2D = baskara.kamera
		baskara.set_mode_darma_prolog(false)
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.HANYA_GERAK)
		baskara.set_tampilan_kecil(true)
		baskara.global_position = Vector2(162, 10)
		baskara.berhenti_autopilot("kiri")
		baskara.set_hud_tampil(false)
		if cam:
			cam.position = Vector2.ZERO if instan else (pos_darma_akhir - Vector2(162, 10)).round()
		
	if npc_darma and is_instance_valid(npc_darma):
		npc_darma.global_position = pos_darma_akhir
		npc_darma.visible = true
		npc_darma.berhenti_autopilot("kiri" if arah_darma_kiri else "kanan")
	if pasukan_1 and is_instance_valid(pasukan_1):
		pasukan_1.visible = true
		pasukan_1.berhenti_autopilot("kanan")

func _efek_darma_tumbang() -> void:
	GameManager.sedang_cutscene = true
	var target_darma: Vector2 = npc_darma.global_position if npc_darma else Vector2(92, 6)
	if pasukan_1:
		var pos_serang: Vector2 = target_darma + Vector2(-24, 0)
		var tw_maju: Tween = create_tween()
		tw_maju.tween_property(pasukan_1, "global_position", pos_serang, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		await tw_maju.finished
	if cutscene_diskip:
		return
		
	AudioManager.play_sfx(sfx_serang, 0.06)
	GlobalSignal.kamera_guncang.emit(4.2, 0.18)
	await _tunggu_efek(0.18)
	if cutscene_diskip:
		return
	
	AudioManager.play_sfx(sfx_serang, 0.08)
	AudioManager.play_sfx(sfx_luka, 0.06)
	GlobalSignal.kamera_guncang.emit(5.8, 0.28)
	if npc_darma:
		npc_darma.sprite.modulate = Color(3.2, 0.5, 0.5, 1.0)
		var pos_jatuh: Vector2 = target_darma + Vector2(16.0, 4.0)
		var tw = create_tween()
		tw.tween_property(npc_darma, "global_position", pos_jatuh, 0.18)
		await tw.finished
		npc_darma.set_tumbang(true)
		npc_darma.sprite.modulate = Color(0.68, 0.6, 0.78, 1.0)
		
	if pasukan_2 and pasukan_3:
		pasukan_2.global_position = Vector2(-10, -20)
		pasukan_3.global_position = Vector2(-10, 32)
		pasukan_2.visible = true
		pasukan_3.visible = true
		var tw_kepung: Tween = create_tween()
		tw_kepung.set_parallel(true)
		tw_kepung.tween_property(pasukan_2, "global_position", Vector2(52, -18), 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw_kepung.tween_property(pasukan_3, "global_position", Vector2(52, 30), 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		if baskara and baskara.kamera:
			tw_kepung.tween_property(baskara.kamera, "position", Vector2.ZERO, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await tw_kepung.finished
	elif baskara and baskara.kamera:
		var tw_cam: Tween = create_tween()
		tw_cam.tween_property(baskara.kamera, "position", Vector2.ZERO, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await tw_cam.finished
	await _tunggu_efek(0.25)

func _efek_ledakan_mira() -> void:
	GameManager.sedang_cutscene = true
	if npc_mira and baskara:
		EfekIkonTerbang.lempar_ikon(
			self,
			TEX_LIONTIN_MIRA,
			Rect2(),
			npc_mira.global_position + Vector2(0, -14),
			baskara.global_position + Vector2(0, -10),
			0.45,
			22.0,
			0.0,
			Color(0.32, 0.94, 1.0, 0.5),
			false,
			0.95
		)
		await _tunggu_efek(0.45)
		if cutscene_diskip:
			return
		baskara.sprite.modulate = Color(1.5, 2.2, 2.6, 1.0)
		var tw_kilau = create_tween()
		tw_kilau.tween_property(baskara.sprite, "modulate", Color.WHITE, 0.25)
		
	AudioManager.play_sfx(sfx_ledakan_liontin, 0.04)
	GlobalSignal.kamera_guncang.emit(7.5, 0.38)
	
	if npc_mira:
		var pulse = GelombangResonansi.new()
		pulse.global_position = npc_mira.global_position + Vector2(0, -8)
		pulse.radius_maks = 230.0
		pulse.durasi = 0.6
		add_child(pulse)
		
		var tw_push = create_tween()
		tw_push.set_parallel(true)
		if pasukan_1:
			tw_push.tween_property(pasukan_1, "global_position", Vector2(16, 6), 0.25).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		if pasukan_2:
			tw_push.tween_property(pasukan_2, "global_position", Vector2(2, -22), 0.25).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		if pasukan_3:
			tw_push.tween_property(pasukan_3, "global_position", Vector2(2, 34), 0.25).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		await tw_push.finished
		
		npc_mira.set_tumbang(true)
		npc_mira.sprite.modulate = Color(0.65, 0.84, 0.92, 0.85)
		
	await _tunggu_efek(0.35)

func _mulai_fase_kabur() -> void:
	if sedang_aksi_darma:
		_pulihkan_state_darma(true)
	if baskara and baskara.kamera:
		baskara.kamera.position = Vector2.ZERO
	DialogManager.set_hint_skip(false)
	GameManager.sedang_cutscene = false
	GameManager.kunci_input_sementara(0.18)
	AudioManager.play_bgm(bgm_serangan, 0.25)
	if modulasi_layar:
		modulasi_layar.color = Color(0.76, 0.56, 0.5, 1.0)
	if wadah_api:
		wadah_api.visible = true
	if npc_darma:
		if cutscene_diskip:
			npc_darma.global_position = Vector2(112, 12)
		if not npc_darma.sedang_tumbang:
			npc_darma.set_tumbang(true)
		npc_darma.sprite.modulate = Color(0.68, 0.6, 0.78, 1.0)
	if npc_mira:
		npc_mira.global_position = Vector2(126, 8)
		npc_mira.set_tumbang(true)
		npc_mira.sprite.modulate = Color(0.65, 0.84, 0.92, 0.85)
	if pasukan_1:
		pasukan_1.visible = true
		pasukan_1.global_position = Vector2(16, 6)
		pasukan_1.berhenti_autopilot("kanan")
	if pasukan_2:
		pasukan_2.visible = true
		pasukan_2.global_position = Vector2(2, -22)
		pasukan_2.berhenti_autopilot("kanan")
	if pasukan_3:
		pasukan_3.visible = true
		pasukan_3.global_position = Vector2(2, 34)
		pasukan_3.berhenti_autopilot("kanan")
		
	if baskara:
		baskara.selesai_autopilot()
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.HANYA_GERAK)
		baskara.set_hud_tampil(true)
		baskara.berhenti_autopilot("kanan")
		
	fase_kabur_aktif = true
	if visual_keluar:
		visual_keluar.visible = true
	GameManager.set_objektif("Lari ke gerbang timur desa")
	GlobalSignal.tampilkan_pesan.emit("Lari melewati puing ke Gerbang Timur Desa! [WASD]")

func _picu_batin(id_batin: String, teks: String) -> void:
	if not fase_kabur_aktif or sudah_keluar or batin_terpicu.get(id_batin, false):
		return
	batin_terpicu[id_batin] = true
	GlobalSignal.kamera_guncang.emit(2.6, 0.2)
	DialogManager.tampilkan_gumam_berjalan(baskara, "Baskara Kecil", teks, 2.5)

func _on_batin_1(body: Node2D) -> void:
	if body.is_in_group("player"):
		_picu_batin("b1", "Ayah... Ibu... Jalannya ketutup puing, lewat bawah!")

func _on_batin_2(body: Node2D) -> void:
	if body.is_in_group("player"):
		_picu_batin("b2", "Uhuk... asapnya perih... jangan nengok, terus lari!")

func _on_batin_3(body: Node2D) -> void:
	if body.is_in_group("player"):
		_picu_batin("b3", "Kalung Ibu masih hangat... dikit lagi gerbang desa!")

func _on_area_keluar_entered(body: Node2D) -> void:
	if not fase_kabur_aktif or sudah_keluar:
		return
	if not body.is_in_group("player"):
		return
	sudah_keluar = true
	GameManager.set_objektif("")
	DialogManager.tutup_gumam()
	if baskara:
		baskara.mulai_autopilot()
	await GameManager.selesaikan_level_aktif("prolog_1")
