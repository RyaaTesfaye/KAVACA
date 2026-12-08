extends Node2D

const PlayerScript = preload("res://scripts/controllers/player_controllers.gd")
const TEX_LIONTIN_MIRA: Texture2D = preload("res://assets/sprites/Other/liontin_mira.png")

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
	if not is_inside_tree():
		return
	await DialogManager.tunggu_fade_selesai()
	if not is_inside_tree():
		return
	DialogManager.tampilkan_banner_area("PROLOG II", "SUAKA YANG RETAK", 2.5)
	_jalankan_monolog_awal()

func _exit_tree() -> void:
	cutscene_diskip = true
	sedang_cutscene_prolog = false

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
	if visual_arah and visual_arah.visible:
		visual_arah.position.x = sin(waktu_visual * 4.5) * 2.5
	if air_mancur and air_mancur.hframes > 1:
		air_mancur.frame = int(waktu_visual * 8.0) % air_mancur.hframes

func _jalankan_monolog_awal() -> void:
	await get_tree().create_timer(0.45).timeout
	if not is_inside_tree() or not is_instance_valid(baskara):
		return
	DialogManager.tampilkan_gumam_berjalan(baskara, "Baskara", "Aneh... sejak fajar tadi kalung Ibu terus berdenyut hangat. Aku ke alun-alun timur sebentar.", 3.2)
	GameManager.set_objektif("Menuju Alun-Alun Timur (atau sapa warga)")
	GlobalSignal.tampilkan_pesan.emit("Menuju Alun-Alun Timur [WASD] atau sapa warga desa [E]")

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
		DialogBaris.buat("pasukan_1", "Akhirnya ketemu juga, anak Darma. Begitu kupaksa segel Zirah Kavaca, liontin di lehermu langsung membalas.", "Varkas"),
		DialogBaris.buat("player", "Varkas?! Ini satu-satunya peninggalan Ibuku, jangan harap bisa kau bawa lari!", "Baskara"),
		DialogBaris.buat("pasukan_1", "Tangan kosong melawan sihir dan baja? Bereskan dia.", "Varkas")
	]
	cutscene_1.daftar_step = [s1a, s1b, s2a, s2b, s3a, s3b, s4]
	
	# Bagian 2: Liontin dirampas & dialog akhir Varkas sebelum mundur serentak
	cutscene_2.id_cutscene = ""
	cutscene_2.auto_mulai = false
	cutscene_2.bisa_skip = true
	cutscene_2.sembunyikan_hud = true
	cutscene_2.pulihkan_kontrol_di_akhir = false
	
	var b1: CutsceneStep = CutsceneStep.new()
	b1.tipe = CutsceneStep.TipeStep.DIALOG
	b1.daftar_baris = [
		DialogBaris.buat("pasukan_1", "Kuncinya akhirnya di tanganku. Zirah Kavaca akan segera tunduk sepenuhnya.", "Varkas"),
		DialogBaris.buat("player", "Kh... jangan... balikin...", "Baskara"),
		DialogBaris.buat("pasukan_1", "Biarkan saja. Orang tak terlatih seperti dia tak bakal bisa apa-apa. Kita pergi.", "Varkas")
	]
	
	cutscene_2.daftar_step = [b1]
	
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
		DialogBaris.buat("player", "Kalung Ibu direbut tepat di depan mataku, Pak... tangan kosong nggak sanggup menahan satu tebasan pun.", "Baskara"),
		DialogBaris.buat("npc_warga_1", "Mereka bersenjata lengkap, Ra. Jangan nekat mengejar tanpa persiapan.", "Pak Karto"),
		DialogBaris.buat("player", "Cukup sepuluh tahun aku lari. Aku mau pulang ke Desa Asal dan mulai belajar memegang pedang.", "Baskara")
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
		pasukan_1.global_position = Vector2(maxf(pos_p.x + 260.0, 1020.0), 26.0)
		pasukan_1.modulate = Color.WHITE
		pasukan_1.visible = true
	if pasukan_2:
		pasukan_2.global_position = Vector2(maxf(pos_p.x + 275.0, 1036.0), 16.0)
		pasukan_2.modulate = Color.WHITE
		pasukan_2.visible = true
	if pasukan_3:
		pasukan_3.global_position = Vector2(maxf(pos_p.x + 275.0, 1036.0), 42.0)
		pasukan_3.modulate = Color.WHITE
		pasukan_3.visible = true
		
	_susun_cutscene_sergap(pos_p)
	
	cutscene_1.mulai_cutscene()
	await cutscene_1.cutscene_berakhir
	if not is_inside_tree():
		return
	
	if not cutscene_diskip:
		await _efek_baskara_kalah(pos_p)
		if not is_inside_tree():
			return
		
	if not cutscene_diskip:
		cutscene_2.mulai_cutscene()
		await cutscene_2.cutscene_berakhir
		if not is_inside_tree():
			return
		
	if not cutscene_diskip:
		await _mundurkan_dan_hilangkan_pasukan(pos_p)
		if not is_inside_tree():
			return
	else:
		_sembunyikan_pasukan()
		
	if not cutscene_diskip:
		AudioManager.play_bgm(bgm_sedih, 0.5)
		if npc_warga_1:
			npc_warga_1.bisa_interaksi = false
			npc_warga_1.global_position = Vector2(pos_p.x - 245.0, pos_p.y + 4.0)
		cutscene_3.mulai_cutscene()
		await cutscene_3.cutscene_berakhir
		if not is_inside_tree():
			return
		
	sedang_cutscene_prolog = false
	await _akhiri_prolog_2()

func _sembunyikan_pasukan() -> void:
	for p in [pasukan_1, pasukan_2, pasukan_3]:
		if p and is_instance_valid(p):
			p.visible = false
			p.modulate.a = 0.0

func _mundurkan_dan_hilangkan_pasukan(pos_p: Vector2) -> void:
	var x_kabur: float = maxf(pos_p.x + 290.0, 1060.0)
	var pasangan: Array = [
		[pasukan_1, Vector2(maxf(822.0, pos_p.x + 60.0), 26.0), Vector2(x_kabur, 26.0)],
		[pasukan_2, Vector2(maxf(826.0, pos_p.x + 70.0), 16.0), Vector2(x_kabur + 12.0, 16.0)],
		[pasukan_3, Vector2(maxf(826.0, pos_p.x + 70.0), 42.0), Vector2(x_kabur + 12.0, 42.0)],
	]
	var tahap: Array[int] = [0, 0, 0]
	var selesai_semua: bool = false
	var timer_maks: float = 2.6
	while not selesai_semua and not cutscene_diskip and timer_maks > 0.0 and is_inside_tree():
		var dt: float = get_physics_process_delta_time()
		timer_maks -= dt
		selesai_semua = true
		for i in range(pasangan.size()):
			var aktor_p: NpcDasar = pasangan[i][0]
			if aktor_p == null or not is_instance_valid(aktor_p) or not aktor_p.visible:
				continue
			var target_pos: Vector2 = pasangan[i][1] if tahap[i] == 0 else pasangan[i][2]
			var jarak: float = aktor_p.global_position.distance_to(target_pos)
			if jarak <= 4.0:
				if tahap[i] == 0:
					tahap[i] = 1
					selesai_semua = false
				else:
					aktor_p.visible = false
			else:
				selesai_semua = false
				var arah: Vector2 = aktor_p.global_position.direction_to(target_pos)
				aktor_p.gerak_autopilot(arah, 165.0)
				if tahap[i] == 1 and aktor_p.global_position.x > pos_p.x + 150.0:
					aktor_p.modulate.a = maxf(0.0, aktor_p.modulate.a - dt * 2.4)
					if aktor_p.modulate.a <= 0.02:
						aktor_p.visible = false
		await get_tree().physics_frame
		if not is_inside_tree():
			return
	_sembunyikan_pasukan()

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
			TEX_LIONTIN_MIRA,
			Rect2(),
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
