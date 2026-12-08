extends Control

const SCENE_MAIN_MENU = "res://scenes/ui/menus/main_menu.tscn"

@export var bgm_prasasti: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 2.mp3")
@export var scene_kartu_prasasti: PackedScene = preload("res://scenes/ui/menus/kartu_prasasti.tscn")
@export var background_custom: Texture2D
@export var tekstur_tombol: Texture2D
@export var tekstur_tombol_hover: Texture2D
@export var daftar_level_override: Array[LevelData] = []
@export var sfx_klik: AudioStream = preload("res://assets/audio/sfx/click.wav")

@onready var latar_warna: ColorRect = $LatarWarna
@onready var latar_gambar: TextureRect = $LatarGambar
@onready var btn_dev_buka: TextureButton = $MarginUtama/VBoxUtama/BarAtas/BtnDevBuka
@onready var btn_reset: TextureButton = $MarginUtama/VBoxUtama/BarAtas/BtnReset
@onready var btn_menu: TextureButton = $MarginUtama/VBoxUtama/BarAtas/BtnMenuUtama
@onready var panel_kiri: PanelContainer = $MarginUtama/VBoxUtama/IsiUtama/PanelKiri
@onready var scroll_prasasti: ScrollContainer = $MarginUtama/VBoxUtama/IsiUtama/PanelKiri/ScrollPrasasti
@onready var grid_prasasti: GridContainer = $MarginUtama/VBoxUtama/IsiUtama/PanelKiri/ScrollPrasasti/GridPrasasti
@onready var panel_detail: PanelContainer = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail
@onready var gambar_detail: TextureRect = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/BingkaiGambar/GambarDetail
@onready var simbol_detail: Label = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/BingkaiGambar/SimbolPlaceholder
@onready var label_kode_detail: Label = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/LabelKode
@onready var label_judul_detail: Label = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/LabelJudul
@onready var label_sub_detail: Label = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/LabelSub
@onready var label_status_detail: Label = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/LabelStatus
@onready var label_desk_detail: Label = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/LabelDeskripsi
@onready var label_info_bawah: Label = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/LabelInfoBawah
@onready var btn_mainkan: TextureButton = $MarginUtama/VBoxUtama/IsiUtama/PanelDetail/VBoxDetail/BtnMainkan

var data_terpilih: LevelData = null
var tombol_kartu: Dictionary = {}
var daftar_kartu: Array[KartuPrasasti] = []
var kartu_aktif: KartuPrasasti = null

func _ready() -> void:
	get_tree().paused = false
	if background_custom:
		latar_gambar.texture = background_custom
		latar_gambar.visible = true
		
	if not daftar_level_override.is_empty():
		GameManager.daftar_level = daftar_level_override
		
	_atur_gaya_panel()
	scroll_prasasti.follow_focus = true
	
	btn_dev_buka.visible = OS.is_debug_build()
	for b in [btn_dev_buka, btn_reset, btn_menu, btn_mainkan]:
		b.focus_mode = Control.FOCUS_ALL
	btn_dev_buka.pressed.connect(_on_toggle_dev_buka)
	btn_reset.pressed.connect(_on_reset_progres)
	btn_menu.pressed.connect(_on_kembali_menu)
	btn_mainkan.pressed.connect(_on_mainkan_ditekan)
	
	if bgm_prasasti:
		AudioManager.play_bgm(bgm_prasasti, 0.8)
		
	_bangun_kartu_prasasti()
	_pilih_level_awal()
	_update_tombol_dev()
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)

func _on_perangkat_input_berubah(pakai_gamepad: bool) -> void:
	if pakai_gamepad:
		_pulihkan_fokus_prasasti()

func _pulihkan_fokus_prasasti() -> void:
	if GameManager.apakah_fokus_ui_valid(get_viewport(), self):
		return
	if kartu_aktif != null and is_instance_valid(kartu_aktif):
		_fokus_ke_kartu(kartu_aktif)
	elif not daftar_kartu.is_empty() and is_instance_valid(daftar_kartu[0]):
		_fokus_ke_kartu(daftar_kartu[0])
	else:
		btn_menu.grab_focus()

func _input(event: InputEvent) -> void:
	if GameManager.apakah_event_navigasi_gamepad(event):
		if not GameManager.apakah_fokus_ui_valid(get_viewport(), self):
			_pulihkan_fokus_prasasti()
			if not (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B):
				get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.apakah_tombol_batal_menu(event):
		get_viewport().set_input_as_handled()
		var fokus: Control = get_viewport().gui_get_focus_owner()
		if fokus != null and not (fokus is KartuPrasasti) and kartu_aktif != null and is_instance_valid(kartu_aktif):
			AudioManager.play_sfx(sfx_klik, 0.04, -4.0)
			_fokus_ke_kartu(kartu_aktif)
			return
		_on_kembali_menu()

func _atur_gaya_panel() -> void:
	latar_warna.color = Color(0.08, 0.06, 0.05, 1.0)
	panel_detail.add_theme_stylebox_override("panel", UiStyle.buat_panel(3, 6, 18, 16))
	var sb_kiri = UiStyle.buat_panel(2, 6, 12, 12)
	sb_kiri.bg_color = UiStyle.WARNA_PANEL_GELAP
	panel_kiri.add_theme_stylebox_override("panel", sb_kiri)
	
	for b in [btn_dev_buka, btn_reset, btn_menu, btn_mainkan]:
		if tekstur_tombol != null:
			b.texture_normal = tekstur_tombol
		if tekstur_tombol_hover != null:
			b.texture_hover = tekstur_tombol_hover
			b.texture_pressed = tekstur_tombol_hover
			b.texture_focused = tekstur_tombol_hover

func _bangun_kartu_prasasti() -> void:
	for child in grid_prasasti.get_children():
		grid_prasasti.remove_child(child)
		child.queue_free()
	tombol_kartu.clear()
	daftar_kartu.clear()
	kartu_aktif = null
	
	if scene_kartu_prasasti == null:
		return
	for data in GameManager.daftar_level:
		var kartu = scene_kartu_prasasti.instantiate() as KartuPrasasti
		kartu.focus_mode = Control.FOCUS_ALL
		grid_prasasti.add_child(kartu)
		kartu.atur_data(data)
		kartu.kartu_dipilih.connect(_pilih_level)
		kartu.kartu_dikonfirmasi.connect(_on_kartu_dikonfirmasi)
		kartu.kartu_difokuskan.connect(_on_kartu_difokuskan)
		tombol_kartu[data.level_id] = kartu
		daftar_kartu.append(kartu)
	_sambungkan_fokus_grid()

func _pilih_level_awal() -> void:
	if GameManager.daftar_level.is_empty():
		return
	var kandidat: LevelData = GameManager.daftar_level[0]
	_pilih_level(kandidat, false)
	var kartu_awal = tombol_kartu.get(kandidat.level_id) as KartuPrasasti
	if kartu_awal:
		kartu_awal.grab_focus()
		call_deferred("_fokus_ke_kartu", kartu_awal)

func _fokus_ke_kartu(kartu: KartuPrasasti) -> void:
	if kartu == null or not is_instance_valid(kartu):
		return
	kartu.grab_focus()
	scroll_prasasti.ensure_control_visible(kartu)

func _on_kartu_difokuskan(kartu: KartuPrasasti) -> void:
	if kartu == null or not is_instance_valid(kartu):
		return
	kartu_aktif = kartu
	scroll_prasasti.ensure_control_visible(kartu)
	_perbarui_tetangga_fokus_detail()

func _on_kartu_dikonfirmasi(data: LevelData) -> void:
	_pilih_level(data, true)
	if not btn_mainkan.disabled:
		btn_mainkan.grab_focus()

func _sambungkan_fokus_grid() -> void:
	var jumlah: int = daftar_kartu.size()
	var kolom: int = maxi(1, grid_prasasti.columns)
	var tombol_atas: Array[Control] = []
	if btn_dev_buka.visible:
		tombol_atas.append(btn_dev_buka)
	tombol_atas.append(btn_reset)
	tombol_atas.append(btn_menu)
	
	for idx_a in range(tombol_atas.size()):
		var t: Control = tombol_atas[idx_a]
		t.focus_neighbor_left = t.get_path_to(tombol_atas[idx_a - 1]) if idx_a > 0 else t.get_path_to(t)
		t.focus_neighbor_right = t.get_path_to(tombol_atas[idx_a + 1]) if idx_a + 1 < tombol_atas.size() else t.get_path_to(t)
		
	for i in range(jumlah):
		var kartu: KartuPrasasti = daftar_kartu[i]
		var baris: int = i / kolom
		var kol: int = i % kolom
		
		kartu.focus_neighbor_left = kartu.get_path_to(daftar_kartu[i - 1]) if kol > 0 else kartu.get_path_to(kartu)
		if kol < kolom - 1 and i + 1 < jumlah:
			kartu.focus_neighbor_right = kartu.get_path_to(daftar_kartu[i + 1])
		else:
			kartu.focus_neighbor_right = kartu.get_path_to(kartu)
			
		if baris > 0:
			kartu.focus_neighbor_top = kartu.get_path_to(daftar_kartu[i - kolom])
		else:
			kartu.focus_neighbor_top = kartu.get_path_to(btn_menu)
			
		if i + kolom < jumlah:
			kartu.focus_neighbor_bottom = kartu.get_path_to(daftar_kartu[i + kolom])
		else:
			kartu.focus_neighbor_bottom = kartu.get_path_to(kartu)

func _perbarui_tetangga_fokus_detail() -> void:
	if kartu_aktif != null and is_instance_valid(kartu_aktif):
		btn_mainkan.focus_neighbor_left = btn_mainkan.get_path_to(kartu_aktif)
		btn_menu.focus_neighbor_bottom = btn_menu.get_path_to(kartu_aktif)
		btn_reset.focus_neighbor_bottom = btn_reset.get_path_to(kartu_aktif)
		if btn_dev_buka.visible:
			btn_dev_buka.focus_neighbor_bottom = btn_dev_buka.get_path_to(kartu_aktif)
	btn_mainkan.focus_neighbor_top = btn_mainkan.get_path_to(btn_menu)
	btn_mainkan.focus_neighbor_right = btn_mainkan.get_path_to(btn_mainkan)
	btn_mainkan.focus_neighbor_bottom = btn_mainkan.get_path_to(btn_mainkan)
	
	var jumlah: int = daftar_kartu.size()
	var kolom: int = maxi(1, grid_prasasti.columns)
	for i in range(jumlah):
		var kartu: KartuPrasasti = daftar_kartu[i]
		var kol: int = i % kolom
		if kol == kolom - 1 or i == jumlah - 1:
			kartu.focus_neighbor_right = kartu.get_path_to(btn_mainkan) if not btn_mainkan.disabled else kartu.get_path_to(kartu)

func _pilih_level(data: LevelData, bunyikan_sfx: bool = true) -> void:
	data_terpilih = data
	if bunyikan_sfx:
		AudioManager.play_sfx(sfx_klik)
		
	for d in GameManager.daftar_level:
		var k = tombol_kartu.get(d.level_id) as KartuPrasasti
		if k:
			k.set_terpilih(d == data)
	kartu_aktif = tombol_kartu.get(data.level_id) as KartuPrasasti
			
	var terbuka = GameManager.apakah_level_terbuka(data)
	var selesai = GameManager.apakah_level_selesai(data.level_id)
	
	label_kode_detail.text = data.kode_babak
	label_judul_detail.text = data.judul_level
	label_sub_detail.text = data.subjudul
	label_desk_detail.text = data.deskripsi
	
	var tex_pakai: Texture2D = data.gambar_prasasti_terbuka if terbuka else data.gambar_prasasti_terkunci
	if tex_pakai == null and data.gambar_prasasti_terbuka != null:
		tex_pakai = data.gambar_prasasti_terbuka
		
	if tex_pakai:
		gambar_detail.texture = tex_pakai
		gambar_detail.visible = true
		gambar_detail.modulate = Color.WHITE if terbuka else Color(0.35, 0.32, 0.3, 0.85)
		simbol_detail.visible = false
	else:
		gambar_detail.visible = false
		simbol_detail.visible = true
		if data.adalah_coming_soon:
			simbol_detail.text = "COMING SOON"
		elif selesai:
			simbol_detail.text = "%s (SELESAI)" % data.kode_babak
		elif terbuka:
			simbol_detail.text = "%s\n%s" % [data.kode_babak, data.subjudul]
		else:
			simbol_detail.text = "TERKUNCI"
			
	if data.adalah_coming_soon:
		label_status_detail.text = "Status: Coming Soon"
		label_status_detail.modulate = Color(0.68, 0.65, 0.6)
		label_info_bawah.text = "Level ini masih dalam tahap pengembangan."
		_set_teks_tombol(btn_mainkan, "Coming Soon")
		_set_aktif_tombol(btn_mainkan, false)
	elif not terbuka:
		var data_syarat = GameManager.ambil_data_level(data.prasyarat_level_id)
		var nama_syarat = data_syarat.judul_level if data_syarat else data.prasyarat_level_id
		label_status_detail.text = "Status: Terkunci"
		label_status_detail.modulate = Color(0.9, 0.45, 0.45)
		label_info_bawah.text = "Selesaikan %s terlebih dahulu untuk membuka level ini." % nama_syarat
		_set_teks_tombol(btn_mainkan, "Terkunci")
		_set_aktif_tombol(btn_mainkan, false)
	elif selesai:
		label_status_detail.text = "Status: Selesai"
		label_status_detail.modulate = UiStyle.WARNA_SELESAI
		label_info_bawah.text = "Mode Replay: musuh tidak menjatuhkan koin dan hadiah quest tidak berulang."
		_set_teks_tombol(btn_mainkan, "Mainkan Ulang")
		_set_aktif_tombol(btn_mainkan, true)
	else:
		label_status_detail.text = "Status: Belum Selesai"
		label_status_detail.modulate = UiStyle.WARNA_TEKS_EMAS
		label_info_bawah.text = "HP penuh dan stok Potion siap digunakan."
		_set_teks_tombol(btn_mainkan, "Mainkan")
		_set_aktif_tombol(btn_mainkan, true)
	_perbarui_tetangga_fokus_detail()

func _set_teks_tombol(tombol: TextureButton, teks: String) -> void:
	var lbl = tombol.get_node_or_null("Label") as Label
	if lbl:
		lbl.text = teks

func _set_aktif_tombol(tombol: TextureButton, aktif: bool) -> void:
	tombol.disabled = not aktif
	tombol.modulate = Color.WHITE if aktif else Color(0.55, 0.55, 0.55, 0.85)

func _update_tombol_dev() -> void:
	_set_teks_tombol(btn_dev_buka, "[DEV] Buka: ON" if GameManager.debug_buka_semua_level else "[DEV] Buka: OFF")

func _on_toggle_dev_buka() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	GameManager.debug_buka_semua_level = not GameManager.debug_buka_semua_level
	_update_tombol_dev()
	_bangun_kartu_prasasti()
	if data_terpilih:
		_pilih_level(data_terpilih, false)
		if kartu_aktif:
			call_deferred("_fokus_ke_kartu", kartu_aktif)

func _on_reset_progres() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	GameManager.reset_game_baru()
	_bangun_kartu_prasasti()
	_pilih_level_awal()
	label_info_bawah.text = "Progres sesi berhasil direset ke awal."

func _on_kembali_menu() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	get_tree().change_scene_to_file(SCENE_MAIN_MENU)

func _on_mainkan_ditekan() -> void:
	if data_terpilih == null or not GameManager.apakah_level_terbuka(data_terpilih):
		return
	if not ResourceLoader.exists(data_terpilih.scene_path):
		label_info_bawah.text = "Scene %s belum tersedia." % data_terpilih.judul_level
		return
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	GameManager.mulai_level(data_terpilih.level_id)
