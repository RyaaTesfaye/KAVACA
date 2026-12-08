extends Control

@export var bgm_menu: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 2.mp3")
@export var sfx_klik: AudioStream = preload("res://assets/audio/sfx/click.wav")
@export var jarak_pan_bg: float = 12.0
@export var durasi_pan_bg: float = 9.0

@onready var bg_main_menu: TextureRect = $BgMainMenu
@onready var partikel_atmosfer: CPUParticles2D = $PartikelAtmosfer
@onready var tombol_mulai: TextureButton = $VBoxContainer/TombolMulai
@onready var tombol_pengaturan: TextureButton = $VBoxContainer/TombolPengaturan
@onready var tombol_kredit: TextureButton = $VBoxContainer/TombolKredit
@onready var tombol_keluar: TextureButton = $VBoxContainer/TombolKeluar
@onready var overlay_kredit: ColorRect = $OverlayKredit
@onready var tombol_tutup_kredit: TextureButton = $OverlayKredit/PanelKredit/VBoxKredit/TombolTutupKredit
@onready var overlay_pengaturan: ColorRect = $OverlayPengaturan
@onready var slider_bgm: HSlider = $OverlayPengaturan/PanelPengaturan/VBoxPengaturan/SliderBgm
@onready var slider_sfx: HSlider = $OverlayPengaturan/PanelPengaturan/VBoxPengaturan/SliderSfx
@onready var label_nilai_bgm: Label = $OverlayPengaturan/PanelPengaturan/VBoxPengaturan/HBoxBgm/LabelNilaiBgm
@onready var label_nilai_sfx: Label = $OverlayPengaturan/PanelPengaturan/VBoxPengaturan/HBoxSfx/LabelNilaiSfx
@onready var tombol_tutup_pengaturan: TextureButton = $OverlayPengaturan/PanelPengaturan/VBoxPengaturan/TombolTutupPengaturan

var tween_pan_bg: Tween = null
var sedang_sinkron_audio: bool = false
var waktu_preview_sfx_ms: int = 0

func _ready() -> void:
	get_tree().paused = false
	overlay_kredit.visible = false
	overlay_pengaturan.visible = false
	for b in [tombol_mulai, tombol_pengaturan, tombol_kredit, tombol_keluar, tombol_tutup_kredit, tombol_tutup_pengaturan]:
		b.focus_mode = Control.FOCUS_ALL
	UiStyle.pasang_slider_volume(slider_bgm)
	UiStyle.pasang_slider_volume(slider_sfx)
		
	tombol_mulai.pressed.connect(_on_tombol_mulai_pressed)
	tombol_pengaturan.pressed.connect(_on_tombol_pengaturan_pressed)
	tombol_kredit.pressed.connect(_on_tombol_kredit_pressed)
	tombol_keluar.pressed.connect(_on_tombol_keluar_pressed)
	tombol_tutup_kredit.pressed.connect(_tutup_kredit)
	tombol_tutup_pengaturan.pressed.connect(_tutup_pengaturan)
	slider_bgm.value_changed.connect(_on_slider_bgm_changed)
	slider_sfx.value_changed.connect(_on_slider_sfx_changed)
	
	_perbarui_teks_mulai()
	_sinkronkan_slider_audio()
	tombol_mulai.grab_focus()
	resized.connect(_perbarui_tata_letak_bg)
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)

	if bgm_menu:
		AudioManager.play_bgm(bgm_menu, 1.0)

	call_deferred("_perbarui_tata_letak_bg")
	call_deferred("_mulai_animasi_pan_bg")

func _on_perangkat_input_berubah(pakai_gamepad: bool) -> void:
	if pakai_gamepad:
		_pulihkan_fokus_menu()

func _pulihkan_fokus_menu() -> void:
	if overlay_pengaturan.visible:
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), overlay_pengaturan):
			slider_bgm.grab_focus()
	elif overlay_kredit.visible:
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), overlay_kredit):
			tombol_tutup_kredit.grab_focus()
	else:
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), self):
			tombol_mulai.grab_focus()

func _input(event: InputEvent) -> void:
	if GameManager.apakah_event_navigasi_gamepad(event):
		var akar_aktif: Node = overlay_pengaturan if overlay_pengaturan.visible else (overlay_kredit if overlay_kredit.visible else self)
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), akar_aktif):
			_pulihkan_fokus_menu()
			if not (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B):
				get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.apakah_tombol_batal_menu(event):
		if overlay_pengaturan.visible:
			get_viewport().set_input_as_handled()
			_tutup_pengaturan()
		elif overlay_kredit.visible:
			get_viewport().set_input_as_handled()
			_tutup_kredit()

func _perbarui_teks_mulai() -> void:
	var lbl = tombol_mulai.get_node_or_null("Label") as Label
	if lbl:
		lbl.text = "Lanjutkan Petualangan" if not GameManager.level_selesai.is_empty() else "Mulai Petualangan"

func _perbarui_tata_letak_bg() -> void:
	if bg_main_menu:
		bg_main_menu.pivot_offset = bg_main_menu.size * 0.5
	if partikel_atmosfer:
		partikel_atmosfer.position = Vector2(size.x * 0.5, size.y + 8.0)
		partikel_atmosfer.emission_rect_extents = Vector2(size.x * 0.52, 18.0)

func _mulai_animasi_pan_bg() -> void:
	if bg_main_menu == null:
		return
	if tween_pan_bg and tween_pan_bg.is_running():
		tween_pan_bg.kill()
	bg_main_menu.position.x = 0.0
	var tw_awal: Tween = create_tween()
	tw_awal.tween_property(bg_main_menu, "position:x", jarak_pan_bg, durasi_pan_bg * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_awal.tween_callback(_mulai_loop_pan_bg)
	tween_pan_bg = tw_awal

func _mulai_loop_pan_bg() -> void:
	if bg_main_menu == null or not is_inside_tree():
		return
	tween_pan_bg = create_tween().set_loops()
	tween_pan_bg.tween_property(bg_main_menu, "position:x", -jarak_pan_bg, durasi_pan_bg).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_pan_bg.tween_property(bg_main_menu, "position:x", jarak_pan_bg, durasi_pan_bg).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_tombol_mulai_pressed() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	if GameManager.level_selesai.is_empty() and not GameManager.debug_buka_semua_level:
		GameManager.mulai_level("prolog_1")
	else:
		GameManager.buka_menu_prasasti()

func _sinkronkan_slider_audio() -> void:
	sedang_sinkron_audio = true
	var v_bgm: float = round(AudioManager.ambil_volume_bgm() * 100.0)
	var v_sfx: float = round(AudioManager.ambil_volume_sfx() * 100.0)
	slider_bgm.value = v_bgm
	slider_sfx.value = v_sfx
	label_nilai_bgm.text = "%d%%" % int(v_bgm)
	label_nilai_sfx.text = "%d%%" % int(v_sfx)
	sedang_sinkron_audio = false

func _on_tombol_pengaturan_pressed() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	_sinkronkan_slider_audio()
	overlay_pengaturan.visible = true
	slider_bgm.grab_focus()

func _tutup_pengaturan() -> void:
	if not overlay_pengaturan.visible:
		return
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	overlay_pengaturan.visible = false
	tombol_pengaturan.grab_focus()

func _on_slider_bgm_changed(nilai: float) -> void:
	label_nilai_bgm.text = "%d%%" % int(round(nilai))
	if sedang_sinkron_audio:
		return
	AudioManager.set_volume_bgm(nilai / 100.0)

func _on_slider_sfx_changed(nilai: float) -> void:
	label_nilai_sfx.text = "%d%%" % int(round(nilai))
	if sedang_sinkron_audio:
		return
	AudioManager.set_volume_sfx(nilai / 100.0)
	var sekarang_ms: int = Time.get_ticks_msec()
	if sekarang_ms - waktu_preview_sfx_ms >= 140:
		waktu_preview_sfx_ms = sekarang_ms
		AudioManager.play_sfx(sfx_klik, 0.04, -3.0)

func _on_tombol_kredit_pressed() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	overlay_kredit.visible = true
	tombol_tutup_kredit.grab_focus()

func _tutup_kredit() -> void:
	if not overlay_kredit.visible:
		return
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	overlay_kredit.visible = false
	tombol_kredit.grab_focus()

func _on_tombol_keluar_pressed() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	get_tree().quit()
