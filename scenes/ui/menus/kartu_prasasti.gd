class_name KartuPrasasti
extends Button

signal kartu_dipilih(data: LevelData, bunyikan_sfx: bool)
signal kartu_dikonfirmasi(data: LevelData)
signal kartu_difokuskan(kartu: KartuPrasasti)

@onready var label_kode: Label = $MarginIsi/VBoxIsi/LabelKode
@onready var bingkai_gambar: PanelContainer = $MarginIsi/VBoxIsi/BingkaiGambar
@onready var gambar_prasasti: TextureRect = $MarginIsi/VBoxIsi/BingkaiGambar/GambarPrasasti
@onready var label_placeholder: Label = $MarginIsi/VBoxIsi/BingkaiGambar/LabelPlaceholder
@onready var label_judul: Label = $MarginIsi/VBoxIsi/LabelJudul
@onready var label_badge: Label = $MarginIsi/VBoxIsi/LabelBadge

var data_level: LevelData = null
var terbuka_saat_ini: bool = false
var selesai_saat_ini: bool = false

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	pressed.connect(_on_ditekan)
	focus_entered.connect(_on_fokus_masuk)

func _gui_input(event: InputEvent) -> void:
	if data_level == null:
		return
	if event.is_action_pressed("ui_accept"):
		accept_event()
		kartu_dikonfirmasi.emit(data_level)

func atur_data(data: LevelData) -> void:
	data_level = data
	terbuka_saat_ini = GameManager.apakah_level_terbuka(data)
	selesai_saat_ini = GameManager.apakah_level_selesai(data.level_id)
	var adalah_prolog: bool = data.level_id.begins_with("prolog_")
	
	label_kode.text = data.kode_babak
	if label_kode.label_settings:
		var ls_k = label_kode.label_settings.duplicate() as LabelSettings
		if not terbuka_saat_ini:
			ls_k.font_color = UiStyle.WARNA_TEKS_REDUP
		elif adalah_prolog:
			ls_k.font_color = Color(0.86, 0.78, 0.62)
		else:
			ls_k.font_color = UiStyle.WARNA_TEKS_EMAS
		label_kode.label_settings = ls_k
		
	var tex_pakai: Texture2D = data.gambar_prasasti_terbuka if terbuka_saat_ini else data.gambar_prasasti_terkunci
	if tex_pakai == null and data.gambar_prasasti_terbuka != null:
		tex_pakai = data.gambar_prasasti_terbuka
		
	if tex_pakai:
		gambar_prasasti.texture = tex_pakai
		gambar_prasasti.visible = true
		gambar_prasasti.modulate = Color.WHITE if terbuka_saat_ini else Color(0.32, 0.3, 0.28, 0.85)
		label_placeholder.visible = false
	else:
		gambar_prasasti.visible = false
		label_placeholder.visible = true
		var ls_s = label_placeholder.label_settings.duplicate() as LabelSettings
		if data.adalah_coming_soon:
			label_placeholder.text = "SEGERA"
			ls_s.font_color = Color(0.48, 0.45, 0.42)
		elif selesai_saat_ini:
			label_placeholder.text = "SELESAI"
			ls_s.font_color = UiStyle.WARNA_SELESAI
		elif terbuka_saat_ini:
			label_placeholder.text = data.kode_babak
			ls_s.font_color = UiStyle.WARNA_TEKS_EMAS
		else:
			label_placeholder.text = "TERKUNCI"
			ls_s.font_color = Color(0.48, 0.45, 0.42)
		label_placeholder.label_settings = ls_s
		
	label_judul.text = data.judul_level
	if label_judul.label_settings:
		var ls_j = label_judul.label_settings.duplicate() as LabelSettings
		ls_j.font_color = UiStyle.WARNA_TEKS_UTAMA if terbuka_saat_ini else UiStyle.WARNA_TEKS_REDUP
		label_judul.label_settings = ls_j
		
	if label_badge.label_settings:
		var ls_b = label_badge.label_settings.duplicate() as LabelSettings
		if data.adalah_coming_soon:
			label_badge.text = "COMING SOON"
			ls_b.font_color = Color(0.55, 0.52, 0.48)
		elif selesai_saat_ini:
			label_badge.text = "SELESAI"
			ls_b.font_color = UiStyle.WARNA_SELESAI
		elif terbuka_saat_ini:
			label_badge.text = "TERBUKA"
			ls_b.font_color = UiStyle.WARNA_TEKS_EMAS
		else:
			label_badge.text = "TERKUNCI"
			ls_b.font_color = Color(0.55, 0.52, 0.48)
		label_badge.label_settings = ls_b
		
	set_terpilih(false)

func set_terpilih(dipilih: bool) -> void:
	if data_level == null:
		return
	var adalah_prolog: bool = data_level.level_id.begins_with("prolog_")
	var sb = StyleBoxFlat.new()
	if data_level.adalah_coming_soon:
		sb.bg_color = Color(0.1, 0.09, 0.08, 0.85)
		sb.border_color = Color(0.32, 0.3, 0.28, 0.85)
	elif selesai_saat_ini:
		sb.bg_color = Color(0.13, 0.18, 0.14, 0.96)
		sb.border_color = UiStyle.WARNA_SELESAI
	elif terbuka_saat_ini:
		sb.bg_color = Color(0.17, 0.14, 0.11, 0.96) if adalah_prolog else Color(0.21, 0.16, 0.11, 0.96)
		sb.border_color = Color(0.66, 0.56, 0.38, 1.0) if adalah_prolog else UiStyle.WARNA_BORDER
	else:
		sb.bg_color = Color(0.11, 0.1, 0.09, 0.9)
		sb.border_color = Color(0.36, 0.33, 0.3, 0.9)
		
	if dipilih:
		sb.border_color = UiStyle.WARNA_BORDER_FOKUS
		sb.bg_color = sb.bg_color.lightened(0.08)
		sb.set_border_width_all(3)
	else:
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	
	var sb_hover = sb.duplicate() as StyleBoxFlat
	sb_hover.border_color = UiStyle.WARNA_BORDER_FOKUS
	sb_hover.bg_color = sb.bg_color.lightened(0.1)
	
	var sb_fokus = sb_hover.duplicate() as StyleBoxFlat
	sb_fokus.set_border_width_all(3)
	
	add_theme_stylebox_override("normal", sb)
	add_theme_stylebox_override("hover", sb_hover)
	add_theme_stylebox_override("pressed", sb_hover)
	add_theme_stylebox_override("focus", sb_fokus)

func _on_ditekan() -> void:
	if data_level:
		kartu_dipilih.emit(data_level, true)

func _on_fokus_masuk() -> void:
	if data_level:
		kartu_dipilih.emit(data_level, false)
	kartu_difokuskan.emit(self)
