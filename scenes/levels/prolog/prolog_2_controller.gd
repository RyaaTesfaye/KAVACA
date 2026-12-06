extends Node2D

const PlayerScript = preload("res://scripts/controllers/player_controllers.gd")
const TEX_IKON_RESOURCE: Texture2D = preload("res://assets/sprites/Icons/Outline/Resources_Icons_Outline.png")

@export var bgm_tenang: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 1.mp3")
@export var bgm_sergap: AudioStream = preload("res://assets/audio/bgm/Boss/Final Boss.mp3")
@export var bgm_sedih: AudioStream = preload("res://assets/audio/bgm/Sedih/Sedih Pilihan 1.mp3")
@export var sfx_serang: AudioStream = preload("res://assets/audio/sfx/player_slash.wav")
@export var sfx_luka: AudioStream = preload("res://assets/audio/sfx/player_hurt.wav")

@onready var baskara = $entitas/baskara
@onready var npc_warga_1: NpcDasar = $entitas/npc_warga_1
@onready var pasukan_1: NpcDasar = $entitas/pasukan_1
@onready var pasukan_2: NpcDasar = $entitas/pasukan_2
@onready var pasukan_3: NpcDasar = $entitas/pasukan_3
@onready var air_mancur: Sprite2D = get_node_or_null("LingkunganMap/AirMancurAlun")
@onready var area_penyergapan: Area2D = $AreaPenyergapan
@onready var visual_arah: Node2D = $AreaPenyergapan/VisualArah
@onready var cutscene_1: CutsceneTrigger = $CutsceneSergap1
@onready var cutscene_2: CutsceneTrigger = $CutsceneSergap2
@onready var cutscene_3: CutsceneTrigger = $CutscenePascaSergap

var penyergapan_dimulai: bool = false
var sedang_cutscene_prolog: bool = false
var cutscene_diskip: bool = false
var sudah_selesai: bool = false
var waktu_visual: float = 0.0

func _ready() -> void:
	AudioManager.play_bgm(bgm_tenang, 0.6)
	if pasukan_1:
		pasukan_1.visible = false
	if pasukan_2:
		pasukan_2.visible = false
	if pasukan_3:
		pasukan_3.visible = false
	if area_penyergapan and not area_penyergapan.body_entered.is_connected(_on_area_penyergapan_entered):
		area_penyergapan.body_entered.connect(_on_area_penyergapan_entered)
		
	if baskara:
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.HANYA_GERAK)
		baskara.set_tampilan_kecil(false)
		baskara.berhenti_autopilot("kanan")
		
	await get_tree().physics_frame
	await DialogManager.tunggu_fade_selesai()
	DialogManager.tampilkan_banner_area("PROLOG II", "SUAKA YANG RETAK", 2.5)
	_jalankan_monolog_awal()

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
	if visual_arah and visual_arah.visible:
		visual_arah.position.x = sin(waktu_visual * 4.5) * 2.5
	if air_mancur and air_mancur.hframes > 1:
		air_mancur.frame = int(waktu_visual * 8.0) % air_mancur.hframes

func _jalankan_monolog_awal() -> void:
	await get_tree().create_timer(0.65).timeout
	var baris_awal: Array[DialogBaris] = [
		DialogBaris.buat("player", "Aneh... sejak fajar tadi kalung Ibu terus berdenyut hangat. Padahal sepuluh tahun ini tenang-tenang saja.", "Baskara"),
		DialogBaris.buat("player", "Semoga cuma perasaanku saja. Aku mampir sapa warga dulu sebelum ke alun-alun timur.", "Baskara")
	]
	DialogManager.mulai_dialog(baris_awal, baskara)
	await DialogManager.dialog_selesai
	GameManager.set_objektif("Sapa warga atau menuju Alun-Alun Timur")
	GlobalSignal.tampilkan_pesan.emit("Sapa warga desa [E] atau menuju Alun-Alun Timur [WASD]")

func _on_area_penyergapan_entered(body: Node2D) -> void:
	if penyergapan_dimulai or not body.is_in_group("player"):
		return
	penyergapan_dimulai = true
	if visual_arah:
		visual_arah.visible = false
	_mulai_penyergapan()

func _susun_cutscene_sergap(pos_player: Vector2) -> void:
	# Bagian 1: Penyergapan (mengitari sisi selatan AirMancurAlun di x=860, y=-23 agar tidak menembus air mancur)
	cutscene_1.id_cutscene = ""
	cutscene_1.auto_mulai = false
	cutscene_1.bisa_skip = true
	cutscene_1.sembunyikan_hud = true
	cutscene_1.pulihkan_kontrol_di_akhir = false
	
	var y_tengah: float = clampf(pos_player.y - 2.0, -24.0, 44.0)
	var y_atas: float = clampf(pos_player.y - 26.0, -34.0, 26.0)
	var y_bawah: float = clampf(pos_player.y + 24.0, 4.0, 56.0)
	
	var s1a: CutsceneStep = CutsceneStep.new()
	s1a.tipe = CutsceneStep.TipeStep.GERAK_KE
	s1a.target_aktor = "pasukan_1"
	s1a.posisi_tujuan = Vector2(822.0, 26.0)
	s1a.speed_jalan = 152.0
	s1a.arah_akhir = "kiri"
	
	var s1b: CutsceneStep = CutsceneStep.new()
	s1b.tipe = CutsceneStep.TipeStep.GERAK_KE
	s1b.target_aktor = "pasukan_1"
	s1b.posisi_tujuan = Vector2(minf(pos_player.x + 56.0, 822.0), y_tengah)
	s1b.speed_jalan = 148.0
	s1b.arah_akhir = "kiri"
	
	var s2a: CutsceneStep = CutsceneStep.new()
	s2a.tipe = CutsceneStep.TipeStep.GERAK_KE
	s2a.target_aktor = "pasukan_2"
	s2a.posisi_tujuan = Vector2(826.0, 16.0)
	s2a.speed_jalan = 156.0
	s2a.arah_akhir = "kiri"
	
	var s2b: CutsceneStep = CutsceneStep.new()
	s2b.tipe = CutsceneStep.TipeStep.GERAK_KE
	s2b.target_aktor = "pasukan_2"
	s2b.posisi_tujuan = Vector2(minf(pos_player.x + 70.0, 826.0), y_atas)
	s2b.speed_jalan = 152.0
	s2b.arah_akhir = "kiri"
	
	var s3a: CutsceneStep = CutsceneStep.new()
	s3a.tipe = CutsceneStep.TipeStep.GERAK_KE
	s3a.target_aktor = "pasukan_3"
	s3a.posisi_tujuan = Vector2(826.0, 42.0)
	s3a.speed_jalan = 156.0
	s3a.arah_akhir = "kiri"
	
	var s3b: CutsceneStep = CutsceneStep.new()
	s3b.tipe = CutsceneStep.TipeStep.GERAK_KE
	s3b.target_aktor = "pasukan_3"
	s3b.posisi_tujuan = Vector2(minf(pos_player.x + 70.0, 826.0), y_bawah)
	s3b.speed_jalan = 152.0
	s3b.arah_akhir = "kiri"
	
	var s4: CutsceneStep = CutsceneStep.new()
	s4.tipe = CutsceneStep.TipeStep.DIALOG
	s4.daftar_baris = [
		DialogBaris.buat("pasukan_1", "Akhirnya ketemu juga. Sepuluh tahun bersembunyi di desa pengasingan sekecil ini, anak Darma?", "Komandan Varkas"),
		DialogBaris.buat("player", "Jubah gelap dan lambang tulang itu... kalian pasukan Varkas dari Malam Bara?!", "Baskara"),
		DialogBaris.buat("pasukan_1", "Begitu Tuan Varkas memaksa membuka segel Zirah Kavaca, liontin di lehermu langsung membalas. Bodoh sekali kau masih memakainya tiap hari.", "Komandan Varkas"),
		DialogBaris.buat("player", "Ini satu-satunya peninggalan Ibuku! Langkahin dulu mayatku kalau mau bawa lari!", "Baskara"),
		DialogBaris.buat("pasukan_1", "Tangan kosong melawan baja? Jangan buang waktuku. Bereskan dia.", "Komandan Varkas")
	]
	cutscene_1.daftar_step = [s1a, s1b, s2a, s2b, s3a, s3b, s4]
	
	# Bagian 2: Liontin dirampas & pasukan mundur mengitari sisi selatan AirMancurAlun
	cutscene_2.id_cutscene = ""
	cutscene_2.auto_mulai = false
	cutscene_2.bisa_skip = true
	cutscene_2.sembunyikan_hud = true
	cutscene_2.pulihkan_kontrol_di_akhir = false
	
	var b1: CutsceneStep = CutsceneStep.new()
	b1.tipe = CutsceneStep.TipeStep.DIALOG
	b1.daftar_baris = [
		DialogBaris.buat("pasukan_1", "Kuncinya sudah di tangan kita. Tinggal lapor ke Tuan Varkas.", "Komandan Varkas"),
		DialogBaris.buat("player", "Kh... jangan... balikin...", "Baskara"),
		DialogBaris.buat("pasukan_1", "Biarkan saja. Orang tak terlatih seperti dia tak bakal bisa apa-apa. Kita pergi.", "Komandan Varkas")
	]
	
	var b2a: CutsceneStep = CutsceneStep.new()
	b2a.tipe = CutsceneStep.TipeStep.GERAK_KE
	b2a.target_aktor = "pasukan_1"
	b2a.posisi_tujuan = Vector2(822.0, 26.0)
	b2a.speed_jalan = 152.0
	b2a.arah_akhir = "kanan"
	
	var b2b: CutsceneStep = CutsceneStep.new()
	b2b.tipe = CutsceneStep.TipeStep.GERAK_KE
	b2b.target_aktor = "pasukan_1"
	b2b.posisi_tujuan = Vector2(990.0, 26.0)
	b2b.speed_jalan = 158.0
	b2b.arah_akhir = "kanan"
	
	var b3a: CutsceneStep = CutsceneStep.new()
	b3a.tipe = CutsceneStep.TipeStep.GERAK_KE
	b3a.target_aktor = "pasukan_2"
	b3a.posisi_tujuan = Vector2(826.0, 16.0)
	b3a.speed_jalan = 152.0
	b3a.arah_akhir = "kanan"
	
	var b3b: CutsceneStep = CutsceneStep.new()
	b3b.tipe = CutsceneStep.TipeStep.GERAK_KE
	b3b.target_aktor = "pasukan_2"
	b3b.posisi_tujuan = Vector2(996.0, 16.0)
	b3b.speed_jalan = 158.0
	b3b.arah_akhir = "kanan"
	
	var b4a: CutsceneStep = CutsceneStep.new()
	b4a.tipe = CutsceneStep.TipeStep.GERAK_KE
	b4a.target_aktor = "pasukan_3"
	b4a.posisi_tujuan = Vector2(826.0, 42.0)
	b4a.speed_jalan = 152.0
	b4a.arah_akhir = "kanan"
	
	var b4b: CutsceneStep = CutsceneStep.new()
	b4b.tipe = CutsceneStep.TipeStep.GERAK_KE
	b4b.target_aktor = "pasukan_3"
	b4b.posisi_tujuan = Vector2(996.0, 42.0)
	b4b.speed_jalan = 158.0
	b4b.arah_akhir = "kanan"
	
	cutscene_2.daftar_step = [b1, b2a, b2b, b3a, b3b, b4a, b4b]
	
	# Bagian 3: Pak Karto menolong & tekad pulang ke Desa Asal
	cutscene_3.id_cutscene = ""
	cutscene_3.auto_mulai = false
	cutscene_3.bisa_skip = true
	cutscene_3.sembunyikan_hud = true
	cutscene_3.pulihkan_kontrol_di_akhir = false
	
	var p1: CutsceneStep = CutsceneStep.new()
	p1.tipe = CutsceneStep.TipeStep.GERAK_KE
	p1.target_aktor = "npc_warga_1"
	p1.posisi_tujuan = Vector2(pos_player.x - 42.0, pos_player.y + 4.0)
	p1.speed_jalan = 118.0
	p1.arah_akhir = "kanan"
	
	var p2: CutsceneStep = CutsceneStep.new()
	p2.tipe = CutsceneStep.TipeStep.DIALOG
	p2.daftar_baris = [
		DialogBaris.buat("npc_warga_1", "Baskara!! Ya Tuhan, mukamu penuh darah! Siapa orang-orang tadi?!", "Pak Karto")
	]
	
	var p3: CutsceneStep = CutsceneStep.new()
	p3.tipe = CutsceneStep.TipeStep.PLAY_ANIM
	p3.target_aktor = "player"
	p3.nama_anim = "idle_horizon"
	p3.durasi = 0.25
	
	var p4: CutsceneStep = CutsceneStep.new()
	p4.tipe = CutsceneStep.TipeStep.DIALOG
	p4.daftar_baris = [
		DialogBaris.buat("player", "Saya nggak apa-apa, Pak... cuma kalung Ibu. Mereka merampasnya tepat di depan mata saya.", "Baskara"),
		DialogBaris.buat("npc_warga_1", "Tarik napas dulu, Ra. Mereka bersenjata lengkap, kamu cuma bakal cari mati kalau nekat mengejar dengan tangan kosong.", "Pak Karto"),
		DialogBaris.buat("player", "Saya tahu, Pak. Sepuluh tahun saya menunduk dan sembunyi... sampai peninggalan terakhir Ibu pun nggak sanggup saya pertahankan.", "Baskara"),
		DialogBaris.buat("player", "Cukup sudah saya lari. Saya mau pulang ke Desa Asal, melihat apa yang tersisa di sana, lalu mulai belajar memegang pedang.", "Baskara")
	]
	
	cutscene_3.daftar_step = [p1, p2, p3, p4]

func _mulai_penyergapan() -> void:
	sedang_cutscene_prolog = true
	cutscene_diskip = false
	GameManager.set_objektif("")
	AudioManager.play_bgm(bgm_sergap, 0.3)
	
	var pos_p: Vector2 = baskara.global_position if baskara else Vector2(768, 10)
	if baskara:
		baskara.berhenti_autopilot("kanan")
	if pasukan_1:
		pasukan_1.global_position = Vector2(maxf(pos_p.x + 215.0, 968.0), 26.0)
		pasukan_1.visible = true
	if pasukan_2:
		pasukan_2.global_position = Vector2(maxf(pos_p.x + 230.0, 984.0), 16.0)
		pasukan_2.visible = true
	if pasukan_3:
		pasukan_3.global_position = Vector2(maxf(pos_p.x + 230.0, 984.0), 42.0)
		pasukan_3.visible = true
		
	_susun_cutscene_sergap(pos_p)
	
	cutscene_1.mulai_cutscene()
	await cutscene_1.cutscene_berakhir
	
	if not cutscene_diskip:
		await _efek_baskara_kalah(pos_p)
		
	if not cutscene_diskip:
		cutscene_2.mulai_cutscene()
		await cutscene_2.cutscene_berakhir
		
	if not cutscene_diskip:
		AudioManager.play_bgm(bgm_sedih, 0.5)
		if npc_warga_1:
			npc_warga_1.bisa_interaksi = false
			npc_warga_1.global_position = Vector2(pos_p.x - 245.0, pos_p.y + 4.0)
		cutscene_3.mulai_cutscene()
		await cutscene_3.cutscene_berakhir
		
	sedang_cutscene_prolog = false
	await _akhiri_prolog_2()

func _efek_baskara_kalah(pos_p: Vector2) -> void:
	GameManager.sedang_cutscene = true
	if baskara:
		var tw_nekat = create_tween()
		tw_nekat.tween_property(baskara, "global_position", Vector2(pos_p.x + 12.0, pos_p.y), 0.14)
		await tw_nekat.finished
		
	if pasukan_1:
		var tw_maju = create_tween()
		tw_maju.tween_property(pasukan_1, "global_position", Vector2(pos_p.x + 28.0, pos_p.y), 0.13).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		await tw_maju.finished
		
	AudioManager.play_sfx(sfx_serang, 0.05)
	AudioManager.play_sfx(sfx_luka, 0.05)
	GlobalSignal.kamera_guncang.emit(6.5, 0.3)
	
	if baskara:
		baskara.sprite.modulate = Color(4.0, 0.4, 0.4, 1.0)
		baskara.anim.play("collapse")
		var tw_mundur = create_tween()
		tw_mundur.set_parallel(true)
		tw_mundur.tween_property(baskara, "global_position", Vector2(pos_p.x - 16.0, pos_p.y + 4.0), 0.22)
		tw_mundur.tween_property(baskara.sprite, "modulate", Color.WHITE, 0.22)
		await tw_mundur.finished
		
	if baskara and pasukan_1:
		EfekIkonTerbang.lempar_ikon(
			self,
			TEX_IKON_RESOURCE,
			Rect2(64, 0, 16, 16),
			baskara.global_position + Vector2(0, -10),
			pasukan_1.global_position + Vector2(0, -14),
			0.48,
			24.0,
			180.0,
			Color(0.35, 0.95, 1.0, 0.55),
			false,
			0.95
		)
		await _tunggu_efek(0.52)
	else:
		await _tunggu_efek(0.45)

func _akhiri_prolog_2() -> void:
	if sudah_selesai:
		return
	sudah_selesai = true
	DialogManager.set_hint_skip(false)
	GameManager.sedang_cutscene = false
	if baskara:
		baskara.mulai_autopilot()
	await GameManager.selesaikan_level_aktif("prolog_2")
