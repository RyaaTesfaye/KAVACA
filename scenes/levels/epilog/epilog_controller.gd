extends Node2D

const SCENE_DESA_ASAL: PackedScene = preload("res://scenes/levels/prolog/prolog_3_desa_asal.tscn")
const SCENE_MAIN_MENU: String = "res://scenes/ui/menus/main_menu.tscn"
const TEX_LIONTIN_MIRA: Texture2D = preload("res://assets/sprites/Other/liontin_mira.png")
const TEX_BASKARA_FULL: Texture2D = preload("res://assets/sprites/characters/baskara_fullarmor.png")
const BGM_FAJAR: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 1.mp3")
const BGM_KI_DAGANG: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 2.mp3")
const SFX_KLIK: AudioStream = preload("res://assets/audio/sfx/click.wav")
const SFX_CAHAYA: AudioStream = preload("res://assets/audio/sfx/item_pickup.wav")

@onready var wadah_dunia: Node2D = $WadahDunia
@onready var cm_fajar: CanvasModulate = $WadahDunia/CanvasModulateFajar
@onready var panggung_post: Node2D = $PanggungPostCredit
@onready var npc_ki_dagang: NpcDasar = $PanggungPostCredit/NpcKiDagang
@onready var kamera_post: Camera2D = $PanggungPostCredit/KameraPost
@onready var overlay_kredit: ColorRect = $LayarKreditEpilog/OverlayKredit
@onready var tombol_lanjut: TextureButton = $LayarKreditEpilog/OverlayKredit/PanelKredit/VBoxKredit/TombolLanjut

var dunia_desa: Node2D = null
var baskara: CharacterBody2D = null
var npc_darma: NpcDasar = null
var makam_mira: Node2D = null
var kredit_selesai: bool = false
var sedang_selesai_epilog: bool = false

func _ready() -> void:
	get_tree().paused = false
	GameManager.sedang_cutscene = true
	GameManager.set_objektif("")
	overlay_kredit.visible = false
	panggung_post.visible = false
	tombol_lanjut.pressed.connect(_on_tombol_lanjut_kredit)
	
	_muat_teks_kredit_dari_main_menu()
	_bangun_dunia_fajar()
	AudioManager.play_bgm(BGM_FAJAR, 0.9)
	
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	await DialogManager.tunggu_fade_selesai()
	if not is_inside_tree():
		return
	DialogManager.tampilkan_banner_area("EPILOG", "FAJAR DI TANAH ASAL", 2.6)
	await _jalankan_epilog_sakral()

func _muat_teks_kredit_dari_main_menu() -> void:
	if not ResourceLoader.exists(SCENE_MAIN_MENU):
		return
	var packed = load(SCENE_MAIN_MENU) as PackedScene
	if packed == null:
		return
	var contoh: Node = packed.instantiate()
	var vbox_ep: VBoxContainer = $LayarKreditEpilog/OverlayKredit/PanelKredit/VBoxKredit
	for i in range(1, 7):
		var src = contoh.find_child("LabelKredit%d" % i, true, false) as Label
		var dst = vbox_ep.get_node_or_null("LabelKredit%d" % i) as Label
		if src and dst:
			dst.text = src.text
	contoh.queue_free()

func _bangun_dunia_fajar() -> void:
	dunia_desa = SCENE_DESA_ASAL.instantiate() as Node2D
	dunia_desa.set_script(null)
	wadah_dunia.add_child(dunia_desa)
	
	for nama_hapus in ["AreaReuniDarma", "GerbangDesa", "CutsceneReuni", "LingkunganMap/ZonaLatihanDash", "entitas/DummyLatihan"]:
		var n = dunia_desa.get_node_or_null(nama_hapus)
		if n:
			n.queue_free()
			
	var cm = dunia_desa.find_child("CanvasModulate", true, false) as CanvasModulate
	if cm:
		cm.queue_free()
	if cm_fajar:
		cm_fajar.visible = true
		
	var cuaca = dunia_desa.find_child("CuacaAmbient", true, false)
	if cuaca:
		cuaca.set("mode_cuaca", 0)
		
	makam_mira = dunia_desa.get_node_or_null("entitas/MakamMira") as Node2D
	npc_darma = dunia_desa.get_node_or_null("entitas/npc_darma") as NpcDasar
	baskara = dunia_desa.get_node_or_null("entitas/baskara") as CharacterBody2D
	
	if makam_mira:
		makam_mira.set_script(null)
		var area_m = makam_mira.get_node_or_null("AreaInteraksi")
		if area_m:
			area_m.queue_free()
		var lbl_m = makam_mira.get_node_or_null("LabelInteraksi")
		if lbl_m:
			lbl_m.visible = false
			
	var pos_makam: Vector2 = makam_mira.global_position if makam_mira else Vector2(159, -61)
	if npc_darma:
		npc_darma.bisa_interaksi = false
		npc_darma.global_position = pos_makam + Vector2(-8, 28)
		npc_darma.berhenti_autopilot("atas")
		
	if baskara:
		baskara.global_position = pos_makam + Vector2(280, 44)
		baskara.visible = false
		baskara.collision_mask = 0
		baskara.set_tampilan_kecil(false)
		baskara.set_mode_darma_prolog(true, TEX_BASKARA_FULL, Color.WHITE)
		baskara.mulai_autopilot()
		baskara.berhenti_autopilot("kiri")
		baskara.set_hud_tampil(false)
		if baskara.kamera:
			baskara.kamera.make_current()
			baskara.kamera.position = (npc_darma.global_position + Vector2(0, -10) - baskara.global_position).round() if npc_darma else Vector2(-280, -26)

func _jalankan_epilog_sakral() -> void:
	await get_tree().create_timer(0.8).timeout
	if not is_inside_tree():
		return
	
	var baris_darma_ziarah: Array[DialogBaris] = [
		DialogBaris.buat("npc_darma", "Sudah lama sekali ya, Mir... fajar di desa ini akhirnya terasa hangat lagi.", "Darma"),
		DialogBaris.buat("npc_darma", "Anak kita sekarang sedang berjuang jauh di luar sana, berusaha merebut kembali Zirah Kavaca dan liontinmu dari tangan Varkas.", "Darma"),
		DialogBaris.buat("npc_darma", "Aku cuma bisa menjaga rumah ini dan terus berdoa... semoga Baskara menepati sumpahnya untuk pulang hidup-hidup.", "Darma")
	]
	DialogManager.mulai_dialog(baris_darma_ziarah, npc_darma)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return
	
	var pos_makam: Vector2 = makam_mira.global_position if makam_mira else Vector2(159, -61)
	var tujuan_baskara: Vector2 = pos_makam + Vector2(22, 28)
	if baskara and is_instance_valid(baskara):
		baskara.visible = true
		var cam: Camera2D = baskara.kamera
		while is_inside_tree() and is_instance_valid(baskara) and baskara.global_position.distance_to(tujuan_baskara) > 3.0:
			var dt: float = get_physics_process_delta_time()
			var arah: Vector2 = baskara.global_position.direction_to(tujuan_baskara)
			baskara.gerak_autopilot(arah, 68.0)
			if cam and npc_darma:
				var target_cam: Vector2 = npc_darma.global_position + Vector2(0, -10)
				if baskara.global_position.distance_to(npc_darma.global_position) < 160.0:
					target_cam = ((npc_darma.global_position + baskara.global_position) * 0.5) + Vector2(0, -10)
				cam.position = cam.position.lerp((target_cam - baskara.global_position).round(), 5.0 * dt)
			await get_tree().physics_frame
			if not is_inside_tree():
				return
		if not is_instance_valid(baskara):
			return
		baskara.global_position = tujuan_baskara
		baskara.berhenti_autopilot("kiri")
		if cam and npc_darma:
			var tw_cam: Tween = create_tween()
			tw_cam.tween_property(cam, "position", ((((npc_darma.global_position + baskara.global_position) * 0.5) + Vector2(0, -10)) - baskara.global_position).round(), 0.35)
			await tw_cam.finished
			if not is_inside_tree():
				return
			
	if npc_darma and baskara:
		npc_darma.hadap_ke_posisi(baskara.global_position)
		
	var baris_reuni: Array[DialogBaris] = [
		DialogBaris.buat("npc_darma", "...Langkah baja itu... Baskara?!", "Darma"),
		DialogBaris.buat("player", "Aku pulang, Yah. Zirah Kavaca sudah utuh kembali... dan Varkas tidak akan pernah melukai siapa pun lagi.", "Baskara")
	]
	DialogManager.mulai_dialog(baris_reuni, npc_darma)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	
	if baskara and makam_mira:
		baskara.berhenti_autopilot("atas")
		if npc_darma:
			npc_darma.berhenti_autopilot("atas")
		AudioManager.play_sfx(SFX_CAHAYA, 0.04)
		EfekIkonTerbang.lempar_ikon(
			dunia_desa,
			TEX_LIONTIN_MIRA,
			Rect2(),
			baskara.global_position + Vector2(0, -12),
			makam_mira.global_position + Vector2(0, -10),
			0.55,
			22.0,
			0.0,
			Color(0.38, 0.94, 1.0, 0.6),
			true,
			0.95
		)
		await get_tree().create_timer(0.55).timeout
		if not is_inside_tree():
			return
		var pulse: GelombangResonansi = GelombangResonansi.new()
		pulse.global_position = makam_mira.global_position + Vector2(0, -10)
		pulse.radius_awal = 8.0
		pulse.radius_maks = 72.0
		pulse.durasi = 0.75
		dunia_desa.add_child(pulse)
		if pulse.cincin_luar:
			pulse.cincin_luar.default_color = Color(0.45, 0.94, 1.0, 0.9)
		if pulse.cincin_dalam:
			pulse.cincin_dalam.default_color = Color(1.0, 0.9, 0.55, 0.85)
		await get_tree().create_timer(0.45).timeout
		if not is_inside_tree():
			return
		
	var baris_penutup: Array[DialogBaris] = [
		DialogBaris.buat("player", "Bu... Liontin Ibu sudah kembali. Malam Bara benar-benar berakhir hari ini.", "Baskara"),
		DialogBaris.buat("npc_darma", "Kamu benar-benar menepati sumpahmu, Ra. Zirah itu... bahkan jauh lebih pantas bersinar di bahumu sekarang.", "Darma"),
		DialogBaris.buat("player", "Ini bukan cuma soal menang, Yah. Aku pulang hidup-hidup, tepat seperti janji kita.", "Baskara"),
		DialogBaris.buat("npc_darma", "Selamat pulang, Baskara. Ayo kita masuk ke rumah... fajar baru sudah tiba.", "Darma")
	]
	DialogManager.mulai_dialog(baris_penutup, baskara)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree():
		return
	await _tampilkan_tamat_dan_kredit()

func _tampilkan_tamat_dan_kredit() -> void:
	kredit_selesai = false
	await DialogManager.fade_layar(
		"TAMAT",
		2.6,
		func():
			overlay_kredit.visible = true
			tombol_lanjut.grab_focus(),
		"KAVACA: Warisan Ayah dan Ibu Telah Kembali Utuh.",
		0.9,
		1.4
	)
	
	while not kredit_selesai and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
		
	await _jalankan_post_credit_ki_dagang()

func _input(event: InputEvent) -> void:
	if overlay_kredit and overlay_kredit.visible and not kredit_selesai:
		if GameManager.apakah_event_navigasi_gamepad(event):
			if not GameManager.apakah_fokus_ui_valid(get_viewport(), overlay_kredit):
				tombol_lanjut.grab_focus()
				get_viewport().set_input_as_handled()

func _on_tombol_lanjut_kredit() -> void:
	if kredit_selesai:
		return
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	kredit_selesai = true

func _jalankan_post_credit_ki_dagang() -> void:
	await DialogManager.fade_layar(
		"Sementara itu, di sudut antah berantah...",
		1.5,
		func():
			overlay_kredit.visible = false
			wadah_dunia.visible = false
			if cm_fajar:
				cm_fajar.visible = false
			if dunia_desa and is_instance_valid(dunia_desa):
				dunia_desa.queue_free()
				dunia_desa = null
				baskara = null
				npc_darma = null
			panggung_post.visible = true
			kamera_post.make_current()
			AudioManager.play_bgm(BGM_KI_DAGANG, 0.6)
			if npc_ki_dagang:
				npc_ki_dagang.bisa_interaksi = false
				var titik_dlg = npc_ki_dagang.get_node_or_null("TitikDialog") as Marker2D
				if titik_dlg:
					titik_dlg.position = Vector2(0, -54)
				npc_ki_dagang.berhenti_autopilot("bawah"),
		"",
		0.7
	)
	
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return
	var baris_post: Array[DialogBaris] = [
		DialogBaris.buat("self", "Lho... sudah pada pulang semua? Padahal stok Batu Asah sama Ramuan segar baru saja datang!", "Ki Dagang"),
		DialogBaris.buat("self", "Ya sudahlah, saya gelar lapak di sini saja dulu... siapa tahu nanti ada pendekar nekat lewat lagi.", "Ki Dagang")
	]
	DialogManager.mulai_dialog(baris_post, npc_ki_dagang)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	
	await get_tree().create_timer(0.55).timeout
	if not is_inside_tree():
		return
	_kembali_ke_main_menu()

func _kembali_ke_main_menu() -> void:
	if sedang_selesai_epilog:
		return
	sedang_selesai_epilog = true
	await DialogManager.fade_layar("Terima kasih telah memainkan KAVACA.", 1.6, func():
		GameManager.bersihkan_state_transisi()
		GameManager.sedang_replay = false
		get_tree().change_scene_to_file(SCENE_MAIN_MENU)
	, "", 0.8)
