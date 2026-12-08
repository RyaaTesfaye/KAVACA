extends CanvasLayer

signal dialog_selesai
signal fade_selesai

const LEBAR_MAKS_TEKS = 340.0
const SFX_KETIK_DEFAULT: AudioStream = preload("res://assets/audio/sfx/text_chat.wav")
const SFX_BANNER_AREA: AudioStream = preload("res://assets/audio/sfx/intro_banner.wav")

var sedang_aktif: bool = false
var sedang_ngetik: bool = false
var sedang_fade: bool = false
var bisa_lanjut_intertitle: bool = false
var minta_lanjut_intertitle: bool = false

var antrean_baris: Array[DialogBaris] = []
var indeks_baris: int = 0
var npc_pemicu: Node2D = null
var aktor_aktif: Node2D = null

var progres_karakter: float = 0.0
var speed_ketik_aktif: float = 42.0
var sisa_auto_lanjut: float = -1.0
var waktu_kedip: float = 0.0
var hitung_sfx: int = 0
var sfx_ketik_aktif: AudioStream = null

var tween_bubble: Tween
var tween_banner_area: Tween
var tween_banner_boss: Tween
var _tween_fade_aktif: Tween
var _tween_cam_boss: Tween
var _token_transisi: int = 0
var _sedang_di_aksi_tengah: bool = false
var aktor_gumam: Node2D = null
var sisa_waktu_gumam: float = 0.0

@onready var wadah_bubble: Control = $WadahBubble
@onready var ekor_luar: Polygon2D = $WadahBubble/EkorLuar
@onready var ekor_dalam: Polygon2D = $WadahBubble/EkorDalam
@onready var panel_bubble: PanelContainer = $WadahBubble/PanelBubble
@onready var label_nama: Label = $WadahBubble/PanelBubble/VBoxBubble/LabelNama
@onready var label_teks: Label = $WadahBubble/PanelBubble/VBoxBubble/HBoxBawah/LabelTeks
@onready var label_panah: Label = $WadahBubble/PanelBubble/VBoxBubble/HBoxBawah/LabelPanah

@onready var wadah_gumam: PanelContainer = $WadahGumam
@onready var label_gumam_nama: Label = $WadahGumam/VBoxGumam/LabelGumamNama
@onready var label_gumam_teks: Label = $WadahGumam/VBoxGumam/LabelGumamTeks

@onready var wadah_banner_area: VBoxContainer = $BannerArea
@onready var label_kode_area: Label = $BannerArea/LabelKodeArea
@onready var garis_area: ColorRect = $BannerArea/GarisArea
@onready var label_judul_area: Label = $BannerArea/LabelJudulArea

@onready var pita_banner_boss: ColorRect = $BannerBoss
@onready var label_boss_nama: Label = $BannerBoss/VBoxBoss/LabelBossNama
@onready var label_boss_sub: Label = $BannerBoss/VBoxBoss/LabelBossSub

@onready var label_skip: Label = $LabelSkip
@onready var layar_fade: ColorRect = $LayarFade
@onready var vbox_fade: VBoxContainer = $LayarFade/VBoxFade
@onready var label_fade: Label = $LayarFade/VBoxFade/LabelFade
@onready var label_fade_sub: Label = $LayarFade/VBoxFade/LabelFadeSub
@onready var label_fade_hint: Label = $LayarFade/LabelFadeHint

func _ready() -> void:
	wadah_bubble.visible = false
	wadah_gumam.visible = false
	wadah_banner_area.visible = false
	pita_banner_boss.visible = false
	label_skip.visible = false
	layar_fade.visible = false
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	_perbarui_hint_input()

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_hint_input()

func _perbarui_hint_input() -> void:
	if label_skip:
		label_skip.text = GameManager.format_teks_tombol("[Tab] Skip Cutscene")
	if label_fade_hint:
		label_fade_hint.text = GameManager.format_teks_tombol("[Spasi / Klik] Lanjutkan")

func mulai_dialog(baris_list: Array[DialogBaris], pemicu: Node2D = null) -> void:
	if baris_list.is_empty():
		dialog_selesai.emit()
		return
		
	antrean_baris = baris_list
	indeks_baris = 0
	npc_pemicu = pemicu
	sedang_aktif = true
	GameManager.sedang_dialog = true
	GameManager.kunci_input_sementara(0.1)
	
	_tampilkan_baris_sekarang()

func _tampilkan_baris_sekarang() -> void:
	if indeks_baris >= antrean_baris.size():
		tutup_dialog()
		return
		
	var baris = antrean_baris[indeks_baris]
	aktor_aktif = _cari_aktor_bicara(baris.target_bicara)
	
	if baris.nama_tampil.strip_edges() != "":
		label_nama.text = baris.nama_tampil
		label_nama.visible = true
	else:
		label_nama.visible = false
		
	var teks_tampil: String = GameManager.format_teks_tombol(baris.teks)
	var font_dipakai: Font = label_teks.label_settings.font if (label_teks.label_settings and label_teks.label_settings.font) else label_teks.get_theme_default_font()
	var ukuran_font: int = label_teks.label_settings.font_size if label_teks.label_settings else 18
	var ukuran_teks: Vector2 = font_dipakai.get_string_size(teks_tampil, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran_font)
	if ukuran_teks.x <= LEBAR_MAKS_TEKS and not teks_tampil.contains("\n"):
		label_teks.autowrap_mode = TextServer.AUTOWRAP_OFF
		label_teks.custom_minimum_size = Vector2.ZERO
	else:
		label_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label_teks.custom_minimum_size = Vector2(LEBAR_MAKS_TEKS, 0)
		
	label_teks.text = teks_tampil
	label_teks.size = Vector2.ZERO
	label_teks.visible_characters = 0
	progres_karakter = 0.0
	speed_ketik_aktif = maxf(10.0, baris.speed_ketik)
	sisa_auto_lanjut = baris.auto_lanjut if baris.auto_lanjut > 0.0 else -1.0
	sfx_ketik_aktif = baris.sfx_ketik if baris.sfx_ketik != null else SFX_KETIK_DEFAULT
	hitung_sfx = 0
	sedang_ngetik = true
	label_panah.modulate.a = 0.0
	
	panel_bubble.size = Vector2.ZERO
	panel_bubble.reset_size()
	wadah_bubble.visible = true
	_update_posisi_bubble()
	call_deferred("_rapikan_ukuran_bubble")
	
	if tween_bubble and tween_bubble.is_running():
		tween_bubble.kill()
	panel_bubble.pivot_offset = panel_bubble.size * 0.5
	panel_bubble.scale = Vector2(0.88, 0.88)
	tween_bubble = create_tween()
	tween_bubble.tween_property(panel_bubble, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _rapikan_ukuran_bubble() -> void:
	if not sedang_aktif or panel_bubble == null:
		return
	label_teks.reset_size()
	panel_bubble.size = panel_bubble.get_combined_minimum_size()
	_update_posisi_bubble()

func _process(delta: float) -> void:
	if sisa_waktu_gumam > 0.0:
		if get_tree().paused:
			return
		if sedang_aktif or aktor_gumam == null or not is_instance_valid(aktor_gumam):
			tutup_gumam()
		else:
			sisa_waktu_gumam -= delta
			_update_posisi_gumam()
			if sisa_waktu_gumam <= 0.0:
				tutup_gumam()
				
	if not sedang_aktif or get_tree().paused:
		return
		
	_update_posisi_bubble()
	
	if sedang_ngetik:
		var total_huruf = label_teks.get_total_character_count()
		progres_karakter += speed_ketik_aktif * delta
		var jml_tampil = int(progres_karakter)
		if jml_tampil > label_teks.visible_characters:
			label_teks.visible_characters = jml_tampil
			hitung_sfx += 1
			if sfx_ketik_aktif and hitung_sfx % 4 == 0:
				AudioManager.play_sfx(sfx_ketik_aktif, 0.08, -10.0)
		if jml_tampil >= total_huruf:
			label_teks.visible_characters = -1
			sedang_ngetik = false
	else:
		waktu_kedip += delta * 6.0
		label_panah.modulate.a = 0.35 + 0.65 * absf(sin(waktu_kedip))
		if sisa_auto_lanjut > 0.0:
			sisa_auto_lanjut -= delta
			if sisa_auto_lanjut <= 0.0:
				lanjut_baris()

func _input(event: InputEvent) -> void:
	if sedang_fade and bisa_lanjut_intertitle and not get_tree().paused:
		var lanjut_inter: bool = false
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
			lanjut_inter = true
		elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER):
			lanjut_inter = true
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var hover_inter = get_viewport().gui_get_hovered_control()
			if hover_inter == null or not (hover_inter is BaseButton):
				lanjut_inter = true
		if lanjut_inter:
			minta_lanjut_intertitle = true
			get_viewport().set_input_as_handled()
			return
			
	if not sedang_aktif or get_tree().paused:
		return
		
	var ditekan_lanjut = false
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		ditekan_lanjut = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var hover = get_viewport().gui_get_hovered_control()
		if hover == null or not (hover is BaseButton):
			ditekan_lanjut = true
			
	if ditekan_lanjut:
		get_viewport().set_input_as_handled()
		if sedang_ngetik:
			label_teks.visible_characters = -1
			sedang_ngetik = false
		else:
			lanjut_baris()

func lanjut_baris() -> void:
	indeks_baris += 1
	if indeks_baris >= antrean_baris.size():
		tutup_dialog()
	else:
		_tampilkan_baris_sekarang()

func tutup_dialog(pancarkan_sinyal: bool = true) -> void:
	if not sedang_aktif:
		return
	if tween_bubble and tween_bubble.is_running():
		tween_bubble.kill()
	sedang_aktif = false
	sedang_ngetik = false
	wadah_bubble.visible = false
	antrean_baris.clear()
	aktor_aktif = null
	npc_pemicu = null
	
	GameManager.sedang_dialog = false
	GameManager.kunci_input_sementara(0.18)
	if pancarkan_sinyal:
		dialog_selesai.emit()

func paksa_henti_dialog(pancarkan_sinyal: bool = true) -> void:
	if sedang_aktif:
		tutup_dialog(pancarkan_sinyal)

func batalkan_semua_transisi() -> void:
	if tween_bubble and tween_bubble.is_running():
		tween_bubble.kill()
	if tween_banner_area and tween_banner_area.is_running():
		tween_banner_area.kill()
	if tween_banner_boss and tween_banner_boss.is_running():
		tween_banner_boss.kill()
	if _tween_cam_boss and _tween_cam_boss.is_running():
		_tween_cam_boss.kill()
		
	tutup_dialog(false)
	tutup_gumam()
	set_hint_skip(false)
	
	if wadah_banner_area:
		wadah_banner_area.visible = false
	if pita_banner_boss:
		pita_banner_boss.visible = false
		
	if not _sedang_di_aksi_tengah:
		_token_transisi += 1
		if _tween_fade_aktif and _tween_fade_aktif.is_running():
			_tween_fade_aktif.kill()
		sedang_fade = false
		bisa_lanjut_intertitle = false
		minta_lanjut_intertitle = false
		if layar_fade:
			layar_fade.visible = false
			layar_fade.modulate.a = 0.0
		if vbox_fade:
			vbox_fade.modulate.a = 0.0
		if label_fade_hint:
			label_fade_hint.visible = false
			label_fade_hint.modulate.a = 0.0

func set_hint_skip(tampil: bool) -> void:
	if label_skip:
		label_skip.visible = tampil

func _cari_aktor_bicara(id_target: String) -> Node2D:
	var kunci = id_target.strip_edges()
	if kunci == "" or kunci.to_lower() == "npc" or kunci.to_lower() == "self":
		if npc_pemicu and is_instance_valid(npc_pemicu):
			return npc_pemicu
	if kunci.to_lower() == "player" or kunci.to_lower() == "baskara":
		var p = get_tree().get_first_node_in_group("player") as Node2D
		if p:
			return p
	if get_tree().current_scene:
		var hasil = get_tree().current_scene.find_child(kunci, true, false) as Node2D
		if hasil:
			return hasil
	if npc_pemicu and is_instance_valid(npc_pemicu):
		return npc_pemicu
	return get_tree().get_first_node_in_group("player") as Node2D

func _update_posisi_bubble() -> void:
	if aktor_aktif == null or not is_instance_valid(aktor_aktif):
		return
		
	var titik_kepala = aktor_aktif.get_node_or_null("TitikDialog") as Node2D
	var pos_layar: Vector2
	if titik_kepala:
		pos_layar = titik_kepala.get_global_transform_with_canvas().origin
	else:
		pos_layar = aktor_aktif.get_global_transform_with_canvas().origin + Vector2(0, -68)
		
	var ukuran_panel = panel_bubble.size
	var ukuran_vp = get_viewport().get_visible_rect().size
	
	var pos_panel = Vector2(
		pos_layar.x - ukuran_panel.x * 0.5,
		pos_layar.y - ukuran_panel.y - 14.0
	)
	pos_panel.x = clampf(pos_panel.x, 14.0, maxf(14.0, ukuran_vp.x - ukuran_panel.x - 14.0))
	pos_panel.y = clampf(pos_panel.y, 14.0, maxf(14.0, ukuran_vp.y - ukuran_panel.y - 24.0))
	
	panel_bubble.position = pos_panel
	panel_bubble.pivot_offset = ukuran_panel * 0.5
	
	var x_ekor = clampf(pos_layar.x, pos_panel.x + 16.0, pos_panel.x + ukuran_panel.x - 16.0)
	var y_ekor = pos_panel.y + ukuran_panel.y
	ekor_luar.position = Vector2(x_ekor, y_ekor)
	ekor_dalam.position = Vector2(x_ekor, y_ekor)

func tampilkan_gumam_berjalan(target_aktor: Node2D, nama: String, teks: String, durasi: float = 2.4) -> void:
	if target_aktor == null or not is_instance_valid(target_aktor) or sedang_aktif:
		return
	aktor_gumam = target_aktor
	sisa_waktu_gumam = maxf(0.8, durasi)
	label_gumam_nama.text = nama
	label_gumam_nama.visible = (nama.strip_edges() != "")
	
	var teks_gumam: String = GameManager.format_teks_tombol(teks)
	var font_g: Font = label_gumam_teks.label_settings.font if (label_gumam_teks.label_settings and label_gumam_teks.label_settings.font) else label_gumam_teks.get_theme_default_font()
	var ukuran_font_g: int = label_gumam_teks.label_settings.font_size if label_gumam_teks.label_settings else 18
	var uk_g: Vector2 = font_g.get_string_size(teks_gumam, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran_font_g)
	if uk_g.x <= 320.0 and not teks_gumam.contains("\n"):
		label_gumam_teks.autowrap_mode = TextServer.AUTOWRAP_OFF
		label_gumam_teks.custom_minimum_size = Vector2.ZERO
	else:
		label_gumam_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label_gumam_teks.custom_minimum_size = Vector2(320.0, 0)
	label_gumam_teks.text = teks_gumam
	label_gumam_teks.size = Vector2.ZERO
	wadah_gumam.size = Vector2.ZERO
	wadah_gumam.reset_size()
	wadah_gumam.visible = true
	_update_posisi_gumam()
	call_deferred("_rapikan_ukuran_gumam")

func _rapikan_ukuran_gumam() -> void:
	if sisa_waktu_gumam <= 0.0 or wadah_gumam == null:
		return
	label_gumam_teks.reset_size()
	wadah_gumam.size = wadah_gumam.get_combined_minimum_size()
	_update_posisi_gumam()

func tutup_gumam() -> void:
	sisa_waktu_gumam = 0.0
	aktor_gumam = null
	if wadah_gumam:
		wadah_gumam.visible = false

func _update_posisi_gumam() -> void:
	if aktor_gumam == null or not is_instance_valid(aktor_gumam):
		return
	var titik = aktor_gumam.get_node_or_null("TitikDialog") as Node2D
	var pos_layar: Vector2
	if titik:
		pos_layar = titik.get_global_transform_with_canvas().origin
	else:
		pos_layar = aktor_gumam.get_global_transform_with_canvas().origin + Vector2(0, -64)
	var uk = wadah_gumam.size
	var vp = get_viewport().get_visible_rect().size
	var px = clampf(pos_layar.x - uk.x * 0.5, 14.0, maxf(14.0, vp.x - uk.x - 14.0))
	var py = clampf(pos_layar.y - uk.y - 12.0, 14.0, maxf(14.0, vp.y - uk.y - 20.0))
	wadah_gumam.position = Vector2(px, py)

func tunggu_fade_selesai() -> void:
	if sedang_fade:
		await fade_selesai

func fade_layar(
	teks_tengah: String = "",
	durasi_gelap: float = 0.5,
	aksi_tengah: Callable = Callable(),
	subjudul_tengah: String = "",
	durasi_fade: float = 0.8,
	izinkan_lanjut_setelah: float = -1.0
) -> void:
	tutup_gumam()
	_token_transisi += 1
	var token_ini: int = _token_transisi
	if _tween_fade_aktif and _tween_fade_aktif.is_running():
		_tween_fade_aktif.kill()
	sedang_fade = true
	bisa_lanjut_intertitle = false
	minta_lanjut_intertitle = false
	
	var ada_teks: bool = (teks_tengah.strip_edges() != "")
	var ada_sub: bool = (subjudul_tengah.strip_edges() != "")
	label_fade.text = teks_tengah
	label_fade.visible = ada_teks
	label_fade_sub.text = subjudul_tengah
	label_fade_sub.visible = ada_sub
	label_fade_hint.visible = false
	label_fade_hint.modulate.a = 0.0
	vbox_fade.modulate.a = 0.0
	
	layar_fade.modulate.a = 0.0
	layar_fade.visible = true
	
	var waktu_fade: float = maxf(0.15, durasi_fade)
	var tw_masuk = create_tween()
	_tween_fade_aktif = tw_masuk
	tw_masuk.tween_property(layar_fade, "modulate:a", 1.0, waktu_fade).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_masuk.finished
	if token_ini != _token_transisi:
		return
	
	if aksi_tengah.is_valid():
		_sedang_di_aksi_tengah = true
		aksi_tengah.call()
		_sedang_di_aksi_tengah = false
	if token_ini != _token_transisi:
		return
		
	if ada_teks or ada_sub:
		var tw_teks_masuk = create_tween()
		_tween_fade_aktif = tw_teks_masuk
		tw_teks_masuk.tween_property(vbox_fade, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tw_teks_masuk.finished
		if token_ini != _token_transisi:
			return
		
	if durasi_gelap > 0.0:
		var waktu_tahan: float = 0.0
		while waktu_tahan < durasi_gelap:
			await get_tree().process_frame
			if token_ini != _token_transisi:
				return
			if get_tree().paused:
				continue
			waktu_tahan += get_process_delta_time()
			if izinkan_lanjut_setelah >= 0.0 and waktu_tahan >= izinkan_lanjut_setelah:
				if not bisa_lanjut_intertitle:
					bisa_lanjut_intertitle = true
					label_fade_hint.visible = true
					var tw_hint = create_tween()
					tw_hint.tween_property(label_fade_hint, "modulate:a", 0.9, 0.25)
				if minta_lanjut_intertitle:
					break
					
	bisa_lanjut_intertitle = false
	if (ada_teks or ada_sub) and vbox_fade.modulate.a > 0.01:
		var tw_teks_keluar = create_tween()
		_tween_fade_aktif = tw_teks_keluar
		tw_teks_keluar.set_parallel(true)
		tw_teks_keluar.tween_property(vbox_fade, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		if label_fade_hint.visible:
			tw_teks_keluar.tween_property(label_fade_hint, "modulate:a", 0.0, 0.25)
		await tw_teks_keluar.finished
		if token_ini != _token_transisi:
			return
		
	label_fade_hint.visible = false
	var tw_keluar = create_tween()
	_tween_fade_aktif = tw_keluar
	tw_keluar.tween_property(layar_fade, "modulate:a", 0.0, waktu_fade).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_keluar.finished
	if token_ini != _token_transisi:
		return
	
	layar_fade.visible = false
	sedang_fade = false
	GameManager.kunci_input_sementara(0.15)
	fade_selesai.emit()

func tampilkan_banner_area(kode_babak: String, nama_area: String, durasi_tahan: float = 2.6) -> void:
	if tween_banner_area and tween_banner_area.is_running():
		tween_banner_area.kill()
	AudioManager.play_sfx(SFX_BANNER_AREA, 0.02, -3.0)
		
	label_kode_area.text = kode_babak.to_upper()
	label_kode_area.visible = (kode_babak.strip_edges() != "")
	label_judul_area.text = nama_area.to_upper()
	
	wadah_banner_area.modulate.a = 0.0
	wadah_banner_area.offset_top = 34.0
	wadah_banner_area.visible = true
	garis_area.pivot_offset = Vector2(garis_area.custom_minimum_size.x * 0.5, 1.0)
	garis_area.scale = Vector2(0.0, 1.0)
	
	tween_banner_area = create_tween()
	tween_banner_area.set_parallel(true)
	tween_banner_area.tween_property(wadah_banner_area, "modulate:a", 1.0, 0.45)
	tween_banner_area.tween_property(wadah_banner_area, "offset_top", 50.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween_banner_area.tween_property(garis_area, "scale:x", 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween_banner_area.chain().tween_interval(durasi_tahan)
	tween_banner_area.chain().tween_property(wadah_banner_area, "modulate:a", 0.0, 0.55)
	tween_banner_area.chain().tween_callback(func(): wadah_banner_area.visible = false)

func tampilkan_banner_boss(nama_boss: String, subjudul_boss: String = "", node_boss: Node2D = null, sfx_stinger: AudioStream = null) -> void:
	if tween_banner_boss and tween_banner_boss.is_running():
		tween_banner_boss.kill()
	if _tween_cam_boss and _tween_cam_boss.is_running():
		_tween_cam_boss.kill()
		
	var token_ini: int = _token_transisi
	var kunci_sebelumnya = GameManager.sedang_cutscene
	GameManager.sedang_cutscene = true
	
	var player = get_tree().get_first_node_in_group("player") as Node2D
	var cam: Camera2D = null
	if player and player.has_node("Camera2D"):
		cam = player.get_node("Camera2D") as Camera2D
		
	if cam and node_boss and is_instance_valid(node_boss):
		var offset_bos: Vector2 = (node_boss.global_position - player.global_position).round()
		var tw_cam = create_tween()
		_tween_cam_boss = tw_cam
		tw_cam.tween_property(cam, "position", offset_bos, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tw_cam.finished
		if token_ini != _token_transisi:
			return
		
	AudioManager.play_sfx(sfx_stinger)
	GlobalSignal.kamera_guncang.emit(4.2, 0.24)
	
	label_boss_nama.text = nama_boss.to_upper()
	label_boss_sub.text = subjudul_boss
	label_boss_sub.visible = (subjudul_boss.strip_edges() != "")
	
	pita_banner_boss.modulate.a = 0.0
	pita_banner_boss.visible = true
	tween_banner_boss = create_tween()
	tween_banner_boss.tween_property(pita_banner_boss, "modulate:a", 1.0, 0.25)
	tween_banner_boss.tween_interval(1.05)
	tween_banner_boss.tween_property(pita_banner_boss, "modulate:a", 0.0, 0.3)
	await tween_banner_boss.finished
	if token_ini != _token_transisi:
		return
	pita_banner_boss.visible = false
	
	if cam and is_instance_valid(cam):
		var tw_balik = create_tween()
		_tween_cam_boss = tw_balik
		tw_balik.tween_property(cam, "position", Vector2.ZERO, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw_balik.finished
		if token_ini != _token_transisi:
			return
		
	GameManager.sedang_cutscene = kunci_sebelumnya
	GameManager.kunci_input_sementara(0.1)
