extends CanvasLayer

enum Mode { NONE, PAUSE, GAME_OVER, VICTORY }

const SCENE_MAIN_MENU = "res://scenes/ui/menus/main_menu.tscn"
const SFX_KLIK: AudioStream = preload("res://assets/audio/sfx/click.wav")

@onready var label_notif: Label = $LabelNotif
@onready var panel_gelap: ColorRect = $PanelGelap
@onready var label_judul: Label = $PanelGelap/VBoxContainer/LabelJudul
@onready var label_sub: Label = $PanelGelap/VBoxContainer/LabelSub
@onready var tombol_utama: TextureButton = $PanelGelap/VBoxContainer/TombolUtama
@onready var tombol_pengaturan: TextureButton = $PanelGelap/VBoxContainer/TombolPengaturan
@onready var tombol_kontrol: TextureButton = $PanelGelap/VBoxContainer/TombolKontrol
@onready var tombol_prasasti: TextureButton = $PanelGelap/VBoxContainer/TombolPrasasti
@onready var tombol_menu: TextureButton = $PanelGelap/VBoxContainer/TombolMenu
@onready var vbox_menu: VBoxContainer = $PanelGelap/VBoxContainer
@onready var panel_kontrol: PanelContainer = $PanelGelap/PanelKontrol
@onready var label_daftar_kontrol: Label = $PanelGelap/PanelKontrol/VBoxKontrol/LabelDaftarKontrol
@onready var tombol_tutup_kontrol: TextureButton = $PanelGelap/PanelKontrol/VBoxKontrol/TombolTutupKontrol
@onready var panel_pengaturan: PanelContainer = $PanelGelap/PanelPengaturan
@onready var slider_bgm: HSlider = $PanelGelap/PanelPengaturan/VBoxPengaturan/SliderBgm
@onready var slider_sfx: HSlider = $PanelGelap/PanelPengaturan/VBoxPengaturan/SliderSfx
@onready var label_nilai_bgm: Label = $PanelGelap/PanelPengaturan/VBoxPengaturan/HBoxBgm/LabelNilaiBgm
@onready var label_nilai_sfx: Label = $PanelGelap/PanelPengaturan/VBoxPengaturan/HBoxSfx/LabelNilaiSfx
@onready var tombol_tutup_pengaturan: TextureButton = $PanelGelap/PanelPengaturan/VBoxPengaturan/TombolTutupPengaturan

var mode_aktif: Mode = Mode.NONE
var tween_notif: Tween
var teks_notif_mentah: String = ""
var level_berikut_victory: LevelData = null
var sedang_sinkron_audio: bool = false
var waktu_preview_sfx_ms: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel_gelap.visible = false
	panel_kontrol.visible = false
	panel_pengaturan.visible = false
	label_notif.visible = false
	UiStyle.pasang_slider_volume(slider_bgm)
	UiStyle.pasang_slider_volume(slider_sfx)
	
	tombol_utama.pressed.connect(_on_tombol_utama_pressed)
	tombol_pengaturan.pressed.connect(_buka_panel_pengaturan)
	tombol_kontrol.pressed.connect(_buka_panel_kontrol)
	tombol_prasasti.pressed.connect(_on_tombol_prasasti_pressed)
	tombol_menu.pressed.connect(_on_tombol_menu_pressed)
	tombol_tutup_kontrol.pressed.connect(_tutup_panel_kontrol)
	tombol_tutup_pengaturan.pressed.connect(_tutup_panel_pengaturan)
	slider_bgm.value_changed.connect(_on_slider_bgm_changed)
	slider_sfx.value_changed.connect(_on_slider_sfx_changed)
	
	GlobalSignal.player_mati.connect(buka_game_over)
	GlobalSignal.demo_selesai.connect(buka_victory)
	GlobalSignal.toggle_pause.connect(toggle_menu_pause)
	GlobalSignal.tampilkan_pesan.connect(munculkan_notif)
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)

func _on_perangkat_input_berubah(pakai_gamepad: bool) -> void:
	if label_notif.visible and teks_notif_mentah != "":
		label_notif.text = GameManager.format_teks_tombol(teks_notif_mentah)
	if panel_kontrol.visible:
		_perbarui_teks_kontrol()
	if pakai_gamepad and panel_gelap.visible:
		_pulihkan_fokus_panel()

func _pulihkan_fokus_panel() -> void:
	if not panel_gelap.visible:
		return
	if panel_pengaturan.visible:
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), panel_pengaturan):
			slider_bgm.grab_focus()
	elif panel_kontrol.visible:
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), panel_kontrol):
			tombol_tutup_kontrol.grab_focus()
	elif vbox_menu.visible:
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), vbox_menu):
			tombol_utama.grab_focus()

func _input(event: InputEvent) -> void:
	if not panel_gelap.visible:
		return
	if GameManager.apakah_event_navigasi_gamepad(event):
		var akar_aktif: Node = panel_pengaturan if panel_pengaturan.visible else (panel_kontrol if panel_kontrol.visible else vbox_menu)
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), akar_aktif):
			_pulihkan_fokus_panel()
			if not (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B):
				get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.sedang_sorot_altar:
		return
	var batal_menu: bool = event.is_action_pressed("ui_cancel") or (panel_gelap.visible and GameManager.apakah_tombol_batal_menu(event))
	if batal_menu:
		if panel_pengaturan.visible:
			_tutup_panel_pengaturan()
			get_viewport().set_input_as_handled()
			return
		if panel_kontrol.visible:
			_tutup_panel_kontrol()
			get_viewport().set_input_as_handled()
			return
		if mode_aktif == Mode.NONE or mode_aktif == Mode.PAUSE:
			toggle_menu_pause()
			get_viewport().set_input_as_handled()

func _sinkronkan_slider_audio() -> void:
	sedang_sinkron_audio = true
	var v_bgm: float = round(AudioManager.ambil_volume_bgm() * 100.0)
	var v_sfx: float = round(AudioManager.ambil_volume_sfx() * 100.0)
	slider_bgm.value = v_bgm
	slider_sfx.value = v_sfx
	label_nilai_bgm.text = "%d%%" % int(v_bgm)
	label_nilai_sfx.text = "%d%%" % int(v_sfx)
	sedang_sinkron_audio = false

func _buka_panel_pengaturan() -> void:
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	_sinkronkan_slider_audio()
	vbox_menu.visible = false
	panel_kontrol.visible = false
	panel_pengaturan.visible = true
	slider_bgm.grab_focus()

func _tutup_panel_pengaturan() -> void:
	if not panel_pengaturan.visible:
		return
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	panel_pengaturan.visible = false
	vbox_menu.visible = true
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
		AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)

func _buka_panel_kontrol() -> void:
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	_perbarui_teks_kontrol()
	vbox_menu.visible = false
	panel_kontrol.visible = true
	tombol_tutup_kontrol.grab_focus()

func _tutup_panel_kontrol() -> void:
	if not panel_kontrol.visible:
		return
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	panel_kontrol.visible = false
	vbox_menu.visible = true
	tombol_kontrol.grab_focus()

func _perbarui_teks_kontrol() -> void:
	var mode_str: String = "Gamepad" if GameManager.pakai_gamepad else "Keyboard & Mouse"
	var gerak: String = "[L-Stick] / [D-Pad]" if GameManager.pakai_gamepad else "[WASD] / Panah"
	var skip_btn: String = "[Back]" if GameManager.pakai_gamepad else "[Tab]"
	var baris: PackedStringArray = [
		"Mode Aktif: %s" % mode_str,
		"",
		"Gerak : %s" % gerak,
		"Serang : %s" % GameManager.ambil_label_tombol("attack"),
		"Dash / Menghindar : %s" % GameManager.ambil_label_tombol("dash"),
		"Interaksi / Bicara : %s" % GameManager.ambil_label_tombol("interact"),
		"Minum Ramuan : %s" % GameManager.ambil_label_tombol("pakai_potion"),
		"Resonance Sight (Helm) : %s (1.5x Damage)" % GameManager.ambil_label_tombol("skill_helm"),
		"Tameng Karang (Dada) : %s (Tahan 2 Serangan)" % GameManager.ambil_label_tombol("skill_chest"),
		"Terjang Maruta (Kaki) : %s (Terjang Cepat)" % GameManager.ambil_label_tombol("skill_leg"),
		"Resonansi Kavaca (Full) : %s (AoE Hapus Proyektil)" % GameManager.ambil_label_tombol("skill_boots"),
		"Jeda : %s   |   Skip Cutscene : %s" % [GameManager.ambil_label_tombol("ui_cancel"), skip_btn]
	]
	label_daftar_kontrol.text = "\n".join(baris)

func toggle_menu_pause() -> void:
	if GameManager.sedang_sorot_altar:
		return
	if mode_aktif == Mode.GAME_OVER or mode_aktif == Mode.VICTORY:
		return
	if mode_aktif == Mode.PAUSE:
		tutup_panel()
	else:
		mode_aktif = Mode.PAUSE
		label_judul.text = "PERMAINAN DIJEDA"
		label_judul.label_settings.font_color = UiStyle.WARNA_TEKS_EMAS
		label_sub.text = "Istirahat sejenak, Baskara."
		_set_teks_tombol(tombol_utama, "Lanjutkan")
		_set_teks_tombol(tombol_prasasti, "Prasasti Kavaca")
		_set_teks_tombol(tombol_menu, "Menu Utama")
		tombol_prasasti.visible = true
		tombol_pengaturan.visible = true
		tombol_kontrol.visible = true
		vbox_menu.visible = true
		panel_kontrol.visible = false
		panel_pengaturan.visible = false
		panel_gelap.visible = true
		get_tree().paused = true
		tombol_utama.grab_focus()

func buka_game_over() -> void:
	mode_aktif = Mode.GAME_OVER
	label_judul.text = "BASKARA TUMBANG"
	label_judul.label_settings.font_color = Color(0.95, 0.32, 0.32)
	label_sub.text = "Bangkit kembali dari Shrine terakhir."
	_set_teks_tombol(tombol_utama, "Respawn di Shrine")
	_set_teks_tombol(tombol_prasasti, "Prasasti Kavaca")
	_set_teks_tombol(tombol_menu, "Menu Utama")
	tombol_prasasti.visible = true
	tombol_pengaturan.visible = false
	tombol_kontrol.visible = false
	vbox_menu.visible = true
	panel_kontrol.visible = false
	panel_pengaturan.visible = false
	panel_gelap.visible = true
	get_tree().paused = true
	tombol_utama.grab_focus()

func buka_victory() -> void:
	mode_aktif = Mode.VICTORY
	var cfg: Dictionary = GameManager.ambil_konfig_boss()
	var nama_b: String = str(cfg.get("nama_boss", "AKSA, THE WATCHER"))
	var id_lvl_kini: String = str(cfg.get("level_id", GameManager.level_aktif_id))
	level_berikut_victory = null if GameManager.sedang_replay else GameManager.ambil_level_berikutnya(id_lvl_kini)
	if GameManager.sedang_replay:
		label_judul.text = "REPLAY SELESAI: %s TUMBANG" % nama_b
		label_sub.text = "Pertarungan ulang melawan %s berhasil diselesaikan." % nama_b
	else:
		label_judul.text = str(cfg.get("judul_victory", "BABAK SELESAI"))
		label_sub.text = str(cfg.get("sub_victory", "%s berhasil ditumbangkan!" % nama_b))
	label_judul.label_settings.font_color = UiStyle.WARNA_SELESAI
	if level_berikut_victory != null:
		_set_teks_tombol(tombol_utama, "Lanjut: %s" % level_berikut_victory.judul_level)
		_set_teks_tombol(tombol_prasasti, "Prasasti Kavaca")
		tombol_prasasti.visible = true
	else:
		_set_teks_tombol(tombol_utama, "Kembali ke Prasasti Kavaca")
		tombol_prasasti.visible = false
	_set_teks_tombol(tombol_menu, "Menu Utama")
	tombol_pengaturan.visible = false
	tombol_kontrol.visible = false
	vbox_menu.visible = true
	panel_kontrol.visible = false
	panel_pengaturan.visible = false
	panel_gelap.visible = true
	get_tree().paused = true
	tombol_utama.grab_focus()

func _set_teks_tombol(tombol: TextureButton, teks: String) -> void:
	var lbl = tombol.get_node_or_null("Label") as Label
	if lbl:
		lbl.text = teks

func tutup_panel() -> void:
	mode_aktif = Mode.NONE
	panel_kontrol.visible = false
	panel_pengaturan.visible = false
	vbox_menu.visible = true
	panel_gelap.visible = false
	GameManager.kunci_input_sementara(0.12)
	get_tree().paused = false

func munculkan_notif(teks: String) -> void:
	if tween_notif and tween_notif.is_running():
		tween_notif.kill()
	teks_notif_mentah = teks
	label_notif.text = GameManager.format_teks_tombol(teks_notif_mentah)
	label_notif.modulate.a = 0.0
	label_notif.visible = true
	
	tween_notif = create_tween()
	tween_notif.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_notif.tween_property(label_notif, "modulate:a", 1.0, 0.2)
	tween_notif.tween_interval(2.6)
	tween_notif.tween_property(label_notif, "modulate:a", 0.0, 0.4)
	tween_notif.tween_callback(func(): label_notif.visible = false)

func _on_tombol_utama_pressed() -> void:
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	match mode_aktif:
		Mode.PAUSE:
			tutup_panel()
		Mode.VICTORY:
			mode_aktif = Mode.NONE
			panel_gelap.visible = false
			if level_berikut_victory != null:
				var id_next: String = level_berikut_victory.level_id
				var judul_next: String = level_berikut_victory.judul_level
				level_berikut_victory = null
				GameManager.mulai_level(id_next, "Menuju %s..." % judul_next)
			else:
				GameManager.buka_menu_prasasti()
		Mode.GAME_OVER:
			mode_aktif = Mode.NONE
			panel_gelap.visible = false
			GameManager.respawn_player()

func _on_tombol_prasasti_pressed() -> void:
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	mode_aktif = Mode.NONE
	level_berikut_victory = null
	panel_gelap.visible = false
	GameManager.buka_menu_prasasti()

func _on_tombol_menu_pressed() -> void:
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	mode_aktif = Mode.NONE
	panel_gelap.visible = false
	GameManager.bersihkan_state_transisi()
	GameManager.sedang_replay = false
	get_tree().paused = false
	if ResourceLoader.exists(SCENE_MAIN_MENU):
		get_tree().change_scene_to_file(SCENE_MAIN_MENU)
