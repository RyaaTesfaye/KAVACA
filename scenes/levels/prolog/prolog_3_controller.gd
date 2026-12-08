extends Node2D

const PlayerScript = preload("res://scripts/controllers/player_controllers.gd")
const TEX_IKON_TOOL: Texture2D = preload("res://assets/sprites/Icons/Outline/Tool_Icons_Outline.png")
const TEX_IKON_FOOD: Texture2D = preload("res://assets/sprites/Icons/Outline/Food_Icons_Outline.png")

@export var bgm_reuni: AudioStream = preload("res://assets/audio/bgm/Sedih/Sedih Pilihan 1.mp3")
@export var bgm_latihan: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 2.mp3")
@export var sfx_lempar_pedang: AudioStream = preload("res://assets/audio/sfx/player_slash.wav")

@onready var baskara = $entitas/baskara
@onready var npc_darma: NpcDasar = $entitas/npc_darma
@onready var dummy_latihan: DummyLatihan = $entitas/DummyLatihan
@onready var cutscene_reuni: CutsceneTrigger = $CutsceneReuni
@onready var area_reuni: Area2D = $AreaReuniDarma
@onready var visual_arah_darma: Node2D = $AreaReuniDarma/VisualArahDarma
@onready var zona_dash: Node2D = $LingkunganMap/ZonaLatihanDash
@onready var label_zona_dash: Label = get_node_or_null("LingkunganMap/ZonaLatihanDash/LabelDash") as Label
@onready var gerbang_desa: Area2D = $GerbangDesa
@onready var visual_gerbang: Node2D = $GerbangDesa/VisualGerbang

var reuni_dimulai: bool = false
var tahap_latihan: int = 0 # 0=Eksplorasi/Reuni, 1=Attack, 2=Dash, 3=Potion, 4=Selesai
var hitung_attack: int = 0
var hitung_dash: int = 0
var sedang_transisi_tahap: bool = false
var sudah_keluar: bool = false
var cooldown_pesan_gerbang: float = 0.0
var waktu_visual: float = 0.0

func _ready() -> void:
	AudioManager.play_bgm(bgm_reuni, 0.5)
	if visual_gerbang:
		visual_gerbang.visible = false
	if zona_dash:
		zona_dash.visible = false
	_perbarui_label_zona_dash()
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	if npc_darma:
		npc_darma.bisa_interaksi = false
		
	if area_reuni and not area_reuni.body_entered.is_connected(_on_area_reuni_entered):
		area_reuni.body_entered.connect(_on_area_reuni_entered)
	if gerbang_desa and not gerbang_desa.body_entered.is_connected(_on_gerbang_entered):
		gerbang_desa.body_entered.connect(_on_gerbang_entered)
	if dummy_latihan and not dummy_latihan.dummy_terpukul.is_connected(_on_dummy_terpukul):
		dummy_latihan.dummy_terpukul.connect(_on_dummy_terpukul)
		
	if not GlobalSignal.player_berhasil_dash.is_connected(_on_player_dash):
		GlobalSignal.player_berhasil_dash.connect(_on_player_dash)
	if not GlobalSignal.player_berhasil_potion.is_connected(_on_player_potion):
		GlobalSignal.player_berhasil_potion.connect(_on_player_potion)
		
	if baskara:
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.HANYA_GERAK)
		baskara.set_tampilan_kecil(false)
		baskara.berhenti_autopilot("kanan")
		
	_susun_cutscene_reuni()
	
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	await DialogManager.tunggu_fade_selesai()
	if not is_inside_tree():
		return
	DialogManager.tampilkan_banner_area("PROLOG III", "SUMPAH DI ATAS ABU", 2.5)
	_jalankan_kedatangan()

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_zona_dash()

func _perbarui_label_zona_dash() -> void:
	if label_zona_dash:
		label_zona_dash.text = GameManager.format_teks_tombol("ZONA DASH [SHIFT]")

func _process(delta: float) -> void:
	if cooldown_pesan_gerbang > 0.0:
		cooldown_pesan_gerbang = maxf(0.0, cooldown_pesan_gerbang - delta)
	waktu_visual += delta
	if visual_arah_darma and visual_arah_darma.visible:
		visual_arah_darma.position.x = sin(waktu_visual * 4.5) * 2.5
	if visual_gerbang and visual_gerbang.visible:
		visual_gerbang.position.x = sin(waktu_visual * 4.8) * 2.8
	if zona_dash and zona_dash.visible:
		zona_dash.modulate.a = 0.72 + 0.25 * sin(waktu_visual * 5.0)

func _jalankan_kedatangan() -> void:
	await get_tree().create_timer(0.45).timeout
	if not is_inside_tree() or not is_instance_valid(baskara):
		return
	DialogManager.tampilkan_gumam_berjalan(baskara, "Baskara", "Bau abu sejak sepuluh tahun lalu masih terasa... ada pusara Ibu di pinggir kebun lama.", 3.2)
	GameManager.set_objektif("Ziarah ke Makam Ibu atau temui Darma di Timur")
	GlobalSignal.tampilkan_pesan.emit("Ziarah ke Makam Mira [E] atau menuju rumah lama di Timur [WASD]")

func _on_area_reuni_entered(body: Node2D) -> void:
	if reuni_dimulai or not body.is_in_group("player"):
		return
	reuni_dimulai = true
	GameManager.set_objektif("")
	if visual_arah_darma:
		visual_arah_darma.visible = false
	_jalankan_reuni()

func _susun_cutscene_reuni() -> void:
	cutscene_reuni.id_cutscene = ""
	cutscene_reuni.auto_mulai = false
	cutscene_reuni.bisa_skip = true
	cutscene_reuni.sembunyikan_hud = true
	
	var s1: CutsceneStep = CutsceneStep.new()
	s1.tipe = CutsceneStep.TipeStep.GERAK_KE
	s1.target_aktor = "player"
	s1.posisi_tujuan = Vector2(572, -8)
	s1.speed_jalan = 82.0
	s1.arah_akhir = "kanan"
	
	var s2: CutsceneStep = CutsceneStep.new()
	s2.tipe = CutsceneStep.TipeStep.DIALOG
	s2.daftar_baris = [
		DialogBaris.buat("player", "Tunggu... sosok yang berdiri di teras rumah lama itu... Ayah?!", "Baskara"),
		DialogBaris.buat("npc_darma", "...Baskara? Langkahmu sudah jauh lebih mantap. Jadi benar kamu yang datang dari gerbang tadi.", "Darma"),
		DialogBaris.buat("player", "Ayah masih hidup?! Sepuluh tahun ini aku kira malam itu Ayah sudah...", "Baskara"),
		DialogBaris.buat("npc_darma", "Warga dusun sebelah menarikku keluar dari reruntuhan sebelum atapnya runtuh penuh. Berbulan-bulan aku terkapar. Begitu bangun, bahu dan kaki kananku sudah mati sebelah.", "Darma"),
		DialogBaris.buat("player", "Tapi kenapa Ayah nggak pernah sekali pun mencariku?!", "Baskara"),
		DialogBaris.buat("npc_darma", "Mata-mata Varkas mengintai bukit ini bertahun-tahun, Ra. Kalau aku nekat melacak tempatmu, sama saja aku mengantar pedang mereka ke lehermu.", "Darma"),
		DialogBaris.buat("player", "...Aku juga nggak berani pulang, Yah. Aku cuma pegang pesan terakhir Ibu. Sampai tadi pagi, pasukan Varkas menemukanku.", "Baskara"),
		DialogBaris.buat("player", "Kalung Ibu direbut, Yah. Kata mereka kalung itu bereaksi gara-gara Varkas memaksa segel zirah Ayah.", "Baskara"),
		DialogBaris.buat("npc_darma", "Sial... akhirnya dia kehabisan sabar juga. Malam itu Varkas memecah Zirah Kavaca jadi empat bagian: Helm, Zirah Dada, Zirah Kaki, dan Sepatu, lalu menitipkannya ke empat penjaganya.", "Darma"),
		DialogBaris.buat("npc_darma", "Tanpa Liontin Ibumu, keempat bagian itu nggak akan tunduk penuh. Sekarang liontinnya sudah di tangannya, tinggal tunggu waktu sampai dia menarik semuanya pulang.", "Darma"),
		DialogBaris.buat("player", "Kalau begitu aku yang harus merebut keempat bagian itu lebih dulu, sebelum Varkas sempat menyatukannya.", "Baskara"),
		DialogBaris.buat("npc_darma", "Dengan tangan kosong dan napas berantakan begitu? Mati konyol kamu. Tangkap pedang tua Ayah ini. Selama kakiku masih bisa berdiri, biar aku sendiri yang melatihmu bertarung.", "Darma")
	]
	
	cutscene_reuni.daftar_step = [s1, s2]

func _jalankan_reuni() -> void:
	cutscene_reuni.mulai_cutscene()
	await cutscene_reuni.cutscene_berakhir
	if not is_inside_tree():
		return
	if npc_darma and baskara:
		AudioManager.play_sfx(sfx_lempar_pedang, 0.06)
		EfekIkonTerbang.lempar_ikon(
			self,
			TEX_IKON_TOOL,
			Rect2(64, 0, 16, 16),
			npc_darma.global_position + Vector2(-4, -14),
			baskara.global_position + Vector2(2, -12),
			0.5,
			32.0,
			-540.0,
			Color(1.0, 0.88, 0.45, 0.42),
			false,
			1.1
		)
		await get_tree().create_timer(0.52).timeout
		if not is_inside_tree() or not is_instance_valid(baskara):
			return
		baskara.sprite.modulate = Color(2.0, 1.9, 1.4, 1.0)
		var tw_tangkap = create_tween()
		tw_tangkap.tween_property(baskara.sprite, "modulate", Color.WHITE, 0.25)
	if npc_darma:
		npc_darma.bisa_interaksi = true
	_mulai_tahap_1_attack()

func _set_tahap(tahap_baru: int) -> void:
	tahap_latihan = tahap_baru
	if npc_darma and npc_darma.get("tahap_latihan") != null:
		npc_darma.set("tahap_latihan", tahap_baru)

func _mulai_tahap_1_attack() -> void:
	_set_tahap(1)
	hitung_attack = 0
	AudioManager.play_bgm(bgm_latihan, 0.7)
	if baskara:
		baskara.selesai_autopilot()
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.TUTORIAL)
		baskara.atur_izin_tutorial(true, false, false, false)
		baskara.set_hud_tampil(true)
	if dummy_latihan:
		dummy_latihan.set_sorot_target(true)
	GameManager.set_objektif("Pukul boneka latihan (0/3)")
	GlobalSignal.tampilkan_pesan.emit("Latihan 1/3: Serang Dummy Latihan 3x [Klik Kiri]")

func _on_dummy_terpukul(_total: int) -> void:
	if tahap_latihan != 1 or sedang_transisi_tahap:
		return
	hitung_attack += 1
	if hitung_attack < 3:
		GameManager.set_objektif("Pukul boneka latihan (%d/3)" % hitung_attack)
		GlobalSignal.tampilkan_pesan.emit("Latihan 1/3: Serang Dummy Latihan (%d/3) [Klik Kiri]" % hitung_attack)
	else:
		sedang_transisi_tahap = true
		GameManager.set_objektif("")
		if dummy_latihan:
			dummy_latihan.set_sorot_target(false)
		await _mulai_tahap_2_dash()
		sedang_transisi_tahap = false

func _mulai_tahap_2_dash() -> void:
	await get_tree().create_timer(0.2).timeout
	if not is_inside_tree():
		return
	DialogManager.tampilkan_gumam_berjalan(npc_darma, "Darma", "Lumayan! Sekarang coba melesat menghindar di halaman depan!", 2.8)
	
	_set_tahap(2)
	hitung_dash = 0
	if zona_dash:
		zona_dash.visible = true
	if baskara:
		baskara.atur_izin_tutorial(true, true, false, false)
	GameManager.set_objektif("Lakukan Dash di halaman (0/2)")
	GlobalSignal.tampilkan_pesan.emit("Latihan 2/3: Lakukan Dash 2x di halaman [Shift]")

func _on_player_dash() -> void:
	if tahap_latihan != 2 or sedang_transisi_tahap:
		return
	hitung_dash += 1
	if hitung_dash < 2:
		GameManager.set_objektif("Lakukan Dash di halaman (%d/2)" % hitung_dash)
		GlobalSignal.tampilkan_pesan.emit("Latihan 2/3: Lakukan Dash (%d/2) [Shift]" % hitung_dash)
	else:
		sedang_transisi_tahap = true
		GameManager.set_objektif("")
		if zona_dash:
			zona_dash.visible = false
		await _mulai_tahap_3_potion()
		sedang_transisi_tahap = false

func _mulai_tahap_3_potion() -> void:
	await get_tree().create_timer(0.2).timeout
	if not is_inside_tree():
		return
	DialogManager.tampilkan_gumam_berjalan(npc_darma, "Darma", "Bagus! Satu lagi, jangan sok kuat kalau luka, langsung teguk ramuan ini!", 3.0)
	
	if npc_darma and baskara:
		EfekIkonTerbang.lempar_ikon(
			self,
			TEX_IKON_FOOD,
			Rect2(112, 112, 16, 16),
			npc_darma.global_position + Vector2(-4, -14),
			baskara.global_position + Vector2(2, -12),
			0.45,
			24.0,
			-180.0,
			Color(0.45, 1.0, 0.55, 0.4),
			false,
			1.0
		)
		await get_tree().create_timer(0.46).timeout
		if not is_inside_tree():
			return
	
	# Pastikan stok Potion minimal 3 dan HP berkurang sedikit agar latihan [Q] pasti bisa dipakai
	GameManager.potion = maxi(GameManager.potion, 3)
	GlobalSignal.potion_berubah.emit(GameManager.potion)
	var target_hp: int = maxi(15, GameManager.max_hp - 30)
	if GameManager.hp > target_hp:
		GameManager.ubah_hp(target_hp - GameManager.hp)
		
	_set_tahap(3)
	if baskara:
		baskara.atur_izin_tutorial(true, true, true, false)
	GameManager.set_objektif("Pulihkan HP dengan Ramuan [Q]")
	GlobalSignal.tampilkan_pesan.emit("Latihan 3/3: Pulihkan HP dengan Potion [Q]")

func _on_player_potion() -> void:
	if tahap_latihan != 3 or sedang_transisi_tahap:
		return
	sedang_transisi_tahap = true
	GameManager.set_objektif("")
	await _selesaikan_latihan()
	sedang_transisi_tahap = false

func _selesaikan_latihan() -> void:
	await get_tree().create_timer(0.4).timeout
	if not is_inside_tree():
		return
	GameManager.pulihkan_penuh()
	if baskara:
		baskara.set_mode_kontrol(PlayerScript.ModeKontrol.NORMAL)
		
	var baris: Array[DialogBaris] = [
		DialogBaris.buat("npc_darma", "Cukup. Tanganmu sudah mulai ingat caranya bertahan. Ayah nggak punya banyak lagi yang bisa diajarkan dari halaman ini.", "Darma"),
		DialogBaris.buat("npc_darma", "Kabar terakhir yang kudapat, Helm Kavaca disembunyikan di Rimba Aksa sebelah timur. Penjaganya dikenal warga sebagai Aksa, sang pengintai di balik kabut.", "Darma"),
		DialogBaris.buat("player", "Rimba Aksa... aku berangkat sekarang, Yah. Aku janji bawa pulang zirah Ayah dan kalung Ibu.", "Baskara"),
		DialogBaris.buat("npc_darma", "Jangan cuma mikir menang atau balas dendam, Ra. Pulang hidup-hidup ke rumah ini. Itu sumpah yang Ayah pegang darimu.", "Darma")
	]
	DialogManager.mulai_dialog(baris, npc_darma)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	
	_set_tahap(4)
	if visual_gerbang:
		visual_gerbang.visible = true
	GameManager.set_objektif("Keluar lewat Gerbang Timur")
	GlobalSignal.tampilkan_pesan.emit("Latihan Selesai! Keluar lewat Gerbang Timur menuju Prasasti Kavaca.")

func _on_gerbang_entered(body: Node2D) -> void:
	if sudah_keluar or not body.is_in_group("player"):
		return
	if tahap_latihan < 4:
		if cooldown_pesan_gerbang <= 0.0 and GameManager.boleh_kontrol_player():
			cooldown_pesan_gerbang = 1.6
			var baris_kunci: Array[DialogBaris] = [
				DialogBaris.buat("player", "Nanti dulu, latihannya belum beres. Ayah bakal marah kalau aku nekat keluar sekarang.", "Baskara")
			]
			DialogManager.mulai_dialog(baris_kunci, baskara)
		return
		
	sudah_keluar = true
	GameManager.set_objektif("")
	if baskara:
		baskara.mulai_autopilot()
	await GameManager.selesaikan_level_aktif("prolog_3")
