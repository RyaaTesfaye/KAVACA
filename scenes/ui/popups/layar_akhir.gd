extends CanvasLayer

enum Mode { NONE, PAUSE, GAME_OVER, VICTORY }

const SCENE_MAIN_MENU = "res://scenes/ui/menus/main_menu.tscn"
const SFX_KLIK: AudioStream = preload("res://assets/audio/sfx/click.wav")

@onready var label_notif: Label = $LabelNotif
@onready var panel_gelap: ColorRect = $PanelGelap
@onready var label_judul: Label = $PanelGelap/VBoxContainer/LabelJudul
@onready var label_sub: Label = $PanelGelap/VBoxContainer/LabelSub
@onready var tombol_utama: TextureButton = $PanelGelap/VBoxContainer/TombolUtama
@onready var tombol_prasasti: TextureButton = $PanelGelap/VBoxContainer/TombolPrasasti
@onready var tombol_menu: TextureButton = $PanelGelap/VBoxContainer/TombolMenu

var mode_aktif: Mode = Mode.NONE
var tween_notif: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel_gelap.visible = false
	label_notif.visible = false
	
	tombol_utama.pressed.connect(_on_tombol_utama_pressed)
	tombol_prasasti.pressed.connect(_on_tombol_prasasti_pressed)
	tombol_menu.pressed.connect(_on_tombol_menu_pressed)
	
	GlobalSignal.player_mati.connect(buka_game_over)
	GlobalSignal.demo_selesai.connect(buka_victory)
	GlobalSignal.toggle_pause.connect(toggle_menu_pause)
	GlobalSignal.tampilkan_pesan.connect(munculkan_notif)

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.sedang_sorot_altar:
		return
	if event.is_action_pressed("ui_cancel"):
		if mode_aktif == Mode.NONE or mode_aktif == Mode.PAUSE:
			toggle_menu_pause()
			get_viewport().set_input_as_handled()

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
	panel_gelap.visible = true
	get_tree().paused = true
	tombol_utama.grab_focus()

func buka_victory() -> void:
	mode_aktif = Mode.VICTORY
	var cfg: Dictionary = GameManager.ambil_konfig_boss()
	var nama_b: String = str(cfg.get("nama_boss", "AKSA, THE WATCHER"))
	if GameManager.sedang_replay:
		label_judul.text = "REPLAY SELESAI: %s TUMBANG" % nama_b
		label_sub.text = "Pertarungan ulang melawan %s berhasil diselesaikan." % nama_b
	else:
		label_judul.text = str(cfg.get("judul_victory", "BABAK SELESAI"))
		label_sub.text = str(cfg.get("sub_victory", "%s berhasil ditumbangkan!" % nama_b))
	label_judul.label_settings.font_color = UiStyle.WARNA_SELESAI
	_set_teks_tombol(tombol_utama, "Kembali ke Prasasti Kavaca")
	_set_teks_tombol(tombol_prasasti, "Lanjut Eksplorasi")
	_set_teks_tombol(tombol_menu, "Menu Utama")
	panel_gelap.visible = true
	get_tree().paused = true
	tombol_utama.grab_focus()

func _set_teks_tombol(tombol: TextureButton, teks: String) -> void:
	var lbl = tombol.get_node_or_null("Label") as Label
	if lbl:
		lbl.text = teks

func tutup_panel() -> void:
	mode_aktif = Mode.NONE
	panel_gelap.visible = false
	GameManager.kunci_input_sementara(0.12)
	get_tree().paused = false

func munculkan_notif(teks: String) -> void:
	if tween_notif and tween_notif.is_running():
		tween_notif.kill()
	label_notif.text = teks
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
			GameManager.buka_menu_prasasti()
		Mode.GAME_OVER:
			mode_aktif = Mode.NONE
			panel_gelap.visible = false
			GameManager.respawn_player()

func _on_tombol_prasasti_pressed() -> void:
	AudioManager.play_sfx(SFX_KLIK, 0.04, -3.0)
	if mode_aktif == Mode.VICTORY:
		tutup_panel()
		return
	mode_aktif = Mode.NONE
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
