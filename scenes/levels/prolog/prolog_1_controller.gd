extends Node2D

const PlayerScript = preload("res://scripts/controllers/player_controllers.gd")
const TEX_IKON_RESOURCE: Texture2D = preload("res://assets/sprites/Icons/Outline/Resources_Icons_Outline.png")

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
		
	if baskara:
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.HANYA_GERAK)
		baskara.set_tampilan_kecil(true)
		baskara.berhenti_autopilot("kiri")
		
	_susun_semua_cutscene()
	
	await get_tree().physics_frame
	await DialogManager.tunggu_fade_selesai()
	DialogManager.tampilkan_banner_area("PROLOG I", "MALAM BARA", 2.5)
	await get_tree().create_timer(0.6).timeout
	_jalankan_alur_prolog()

func _tunggu_efek(durasi: float) -> void:
	var sisa: float = durasi
	while sisa > 0.0 and not cutscene_diskip:
		await get_tree().process_frame
		sisa -= get_process_delta_time()

func _input(event: InputEvent) -> void:
	if sedang_cutscene_prolog and not get_tree().paused:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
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
		DialogBaris.buat("pasukan_1", "Darma sang penjaga Kavaca. Lepas zirahmu, dan serahkan liontin di tangan istrimu. Tuan Varkas tidak suka menunggu.", "Komandan Varkas"),
		DialogBaris.buat("npc_darma", "Pasukan Varkas... jadi kalian masih memburu kami sampai ke desa sekecil ini?! Mira, bawa Baskara ke belakang sekarang!", "Darma"),
		DialogBaris.buat("npc_mira", "Darma, atap tetangga sudah dilahap api! Jalan barat sudah mereka kepung!", "Mira"),
		DialogBaris.buat("npc_darma", "Aku tahan mereka di sini. Jangan menoleh ke belakang, bawa Baskara keluar lewat gerbang timur!", "Darma"),
		DialogBaris.buat("pasukan_1", "Keras kepala. Kalau begitu kita ambil paksa di atas abu rumahmu.", "Komandan Varkas")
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
		DialogBaris.buat("pasukan_1", "Satu penghalang tumbang. Sekarang serahkan liontin itu, atau kalian menyusulnya.", "Komandan Varkas")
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
	
	if not cutscene_diskip:
		await _efek_serangan_mendadak()
		
	if not cutscene_diskip:
		cutscene_1.mulai_cutscene()
		await cutscene_1.cutscene_berakhir
		
	if not cutscene_diskip:
		await _efek_darma_tumbang()
		
	if not cutscene_diskip:
		cutscene_2.mulai_cutscene()
		await cutscene_2.cutscene_berakhir
		
	if not cutscene_diskip:
		await _efek_ledakan_mira()
		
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

func _efek_darma_tumbang() -> void:
	GameManager.sedang_cutscene = true
	AudioManager.play_sfx(sfx_serang, 0.06)
	GlobalSignal.kamera_guncang.emit(4.0, 0.18)
	await _tunggu_efek(0.22)
	if cutscene_diskip:
		return
	
	AudioManager.play_sfx(sfx_serang, 0.08)
	AudioManager.play_sfx(sfx_luka, 0.06)
	GlobalSignal.kamera_guncang.emit(5.8, 0.28)
	if npc_darma:
		npc_darma.sprite.modulate = Color(3.2, 0.5, 0.5, 1.0)
		var tw = create_tween()
		tw.tween_property(npc_darma, "global_position", Vector2(112, 12), 0.18)
		await tw.finished
		npc_darma.set_tumbang(true)
		npc_darma.sprite.modulate = Color(0.68, 0.6, 0.78, 1.0)
	await _tunggu_efek(0.35)

func _efek_ledakan_mira() -> void:
	GameManager.sedang_cutscene = true
	if npc_mira and baskara:
		EfekIkonTerbang.lempar_ikon(
			self,
			TEX_IKON_RESOURCE,
			Rect2(64, 0, 16, 16),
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
	DialogManager.set_hint_skip(false)
	GameManager.sedang_cutscene = false
	GameManager.kunci_input_sementara(0.18)
	AudioManager.play_bgm(bgm_serangan, 0.25)
	if modulasi_layar:
		modulasi_layar.color = Color(0.76, 0.56, 0.5, 1.0)
	if wadah_api:
		wadah_api.visible = true
	if npc_darma:
		npc_darma.global_position = Vector2(112, 12)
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
