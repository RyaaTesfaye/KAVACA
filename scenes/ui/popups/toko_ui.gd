extends CanvasLayer

const TEX_IKON_TOOL: Texture2D = preload("res://assets/sprites/Icons/Outline/Tool_Icons_Outline.png")
const TEX_IKON_RES: Texture2D = preload("res://assets/sprites/Icons/Outline/Resources_Icons_Outline.png")

@export var harga_potion: int = 15
@export var harga_batu_asah: int = 25
@export var kenaikan_batu_asah: int = 20
@export var harga_jimat_hp: int = 20
@export var kenaikan_jimat_hp: int = 15
@export var tambahan_hp_jimat: int = 25

@export var ikon_potion: Texture2D = preload("res://assets/sprites/ui/potion kavaca.png")
@export var ikon_batu_asah: Texture2D
@export var ikon_jimat_hp: Texture2D
@export var tekstur_panel_custom: Texture2D
@export var tekstur_tombol: Texture2D
@export var tekstur_tombol_hover: Texture2D
@export var sfx_beli: AudioStream = preload("res://assets/audio/sfx/shop_buy.wav")
@export var sfx_klik: AudioStream = preload("res://assets/audio/sfx/click.wav")

@onready var latar_gelap: ColorRect = $LatarGelap
@onready var panel_toko: PanelContainer = $LatarGelap/PanelToko
@onready var label_koin: Label = $LatarGelap/PanelToko/VBoxUtama/HeaderBox/LabelKoinToko
@onready var label_info: Label = $LatarGelap/PanelToko/VBoxUtama/LabelInfo
@onready var ikon_1: TextureRect = $LatarGelap/PanelToko/VBoxUtama/BarisPotion/Ikon
@onready var info_1: Label = $LatarGelap/PanelToko/VBoxUtama/BarisPotion/TeksItem
@onready var btn_potion: TextureButton = $LatarGelap/PanelToko/VBoxUtama/BarisPotion/BtnBeli
@onready var ikon_2: TextureRect = $LatarGelap/PanelToko/VBoxUtama/BarisDamage/Ikon
@onready var info_2: Label = $LatarGelap/PanelToko/VBoxUtama/BarisDamage/TeksItem
@onready var btn_damage: TextureButton = $LatarGelap/PanelToko/VBoxUtama/BarisDamage/BtnBeli
@onready var ikon_3: TextureRect = $LatarGelap/PanelToko/VBoxUtama/BarisHP/Ikon
@onready var info_3: Label = $LatarGelap/PanelToko/VBoxUtama/BarisHP/TeksItem
@onready var btn_hp: TextureButton = $LatarGelap/PanelToko/VBoxUtama/BarisHP/BtnBeli
@onready var btn_tutup: TextureButton = $LatarGelap/PanelToko/VBoxUtama/BtnTutup

var sedang_buka: bool = false

func _ready() -> void:
	layer = 14
	latar_gelap.visible = false
	_atur_gaya()
	
	btn_potion.pressed.connect(_on_beli_potion)
	btn_damage.pressed.connect(_on_beli_damage)
	btn_hp.pressed.connect(_on_beli_hp)
	btn_tutup.pressed.connect(tutup_toko)
	GlobalSignal.koin_berubah.connect(_on_koin_berubah)
	GlobalSignal.potion_berubah.connect(_on_koin_berubah)
	GlobalSignal.stat_player_berubah.connect(_on_stat_berubah)

func _on_koin_berubah(_jumlah: int) -> void:
	if sedang_buka:
		refresh_tampilan()

func _on_stat_berubah() -> void:
	if sedang_buka:
		refresh_tampilan()

func _unhandled_input(event: InputEvent) -> void:
	if sedang_buka and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact")):
		get_viewport().set_input_as_handled()
		tutup_toko()

func _atur_gaya() -> void:
	if tekstur_panel_custom:
		var sbt = StyleBoxTexture.new()
		sbt.texture = tekstur_panel_custom
		sbt.content_margin_left = 22
		sbt.content_margin_right = 22
		sbt.content_margin_top = 18
		sbt.content_margin_bottom = 18
		panel_toko.add_theme_stylebox_override("panel", sbt)
		
	ikon_1.texture = ikon_potion
	ikon_2.texture = ikon_batu_asah if ikon_batu_asah else _buat_atlas_ikon(TEX_IKON_TOOL, Rect2(64, 0, 16, 16))
	ikon_3.texture = ikon_jimat_hp if ikon_jimat_hp else _buat_atlas_ikon(TEX_IKON_RES, Rect2(64, 32, 16, 16))
	
	for b in [btn_potion, btn_damage, btn_hp, btn_tutup]:
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if tekstur_tombol != null:
			b.texture_normal = tekstur_tombol
		if tekstur_tombol_hover != null:
			b.texture_hover = tekstur_tombol_hover
			b.texture_pressed = tekstur_tombol_hover
			b.texture_focused = tekstur_tombol_hover

func _buat_atlas_ikon(tex: Texture2D, rect: Rect2) -> AtlasTexture:
	var at = AtlasTexture.new()
	at.atlas = tex
	at.region = rect
	return at

func buka_toko() -> void:
	sedang_buka = true
	GameManager.sedang_dialog = true
	GameManager.kunci_input_sementara(0.12)
	label_info.text = "Pilih bekal perjalananmu, Baskara."
	refresh_tampilan()
	latar_gelap.visible = true
	if not btn_potion.disabled:
		btn_potion.grab_focus()
	elif not btn_damage.disabled:
		btn_damage.grab_focus()
	elif not btn_hp.disabled:
		btn_hp.grab_focus()
	else:
		btn_tutup.grab_focus()

func tutup_toko() -> void:
	if not sedang_buka:
		return
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	sedang_buka = false
	latar_gelap.visible = false
	GameManager.sedang_dialog = false
	GameManager.kunci_input_sementara(0.18)

func refresh_tampilan() -> void:
	label_koin.text = "Koin: %d" % GameManager.koin
	
	info_1.text = "Ramuan Penyembuh (%d/%d)\nPulihkan +%d HP dengan tombol [Q]" % [GameManager.potion, GameManager.max_potion, GameManager.heal_potion]
	if GameManager.potion >= GameManager.max_potion:
		_set_teks_tombol(btn_potion, "PENUH (%d/%d)" % [GameManager.potion, GameManager.max_potion])
		_set_status_tombol(btn_potion, false, false)
	else:
		_set_teks_tombol(btn_potion, "%d Koin" % harga_potion)
		_set_status_tombol(btn_potion, true, GameManager.koin >= harga_potion)
		
	var lv_asah: int = GameManager.level_batu_asah
	var maks_asah: int = GameManager.MAKS_LEVEL_BATU_ASAH
	var harga_asah_kini: int = GameManager.ambil_harga_batu_asah(harga_batu_asah, kenaikan_batu_asah)
	info_2.text = "Batu Asah Darma (Lv %d/%d)\nPermanen +1 Damage (Bonus: +%d)" % [lv_asah, maks_asah, GameManager.bonus_damage]
	if lv_asah >= maks_asah:
		_set_teks_tombol(btn_damage, "MAKS")
		_set_status_tombol(btn_damage, false, false)
	else:
		_set_teks_tombol(btn_damage, "%d Koin" % harga_asah_kini)
		_set_status_tombol(btn_damage, true, GameManager.koin >= harga_asah_kini)
		
	var lv_jimat: int = GameManager.level_jimat
	var maks_jimat: int = GameManager.MAKS_LEVEL_JIMAT
	var harga_jimat_kini: int = GameManager.ambil_harga_jimat_hp(harga_jimat_hp, kenaikan_jimat_hp)
	var total_bonus_hp: int = lv_jimat * tambahan_hp_jimat
	info_3.text = "Jimat Vitalitas (Lv %d/%d)\nPermanen +%d Max HP & Pulih (Bonus: +%d)" % [lv_jimat, maks_jimat, tambahan_hp_jimat, total_bonus_hp]
	if lv_jimat >= maks_jimat:
		_set_teks_tombol(btn_hp, "MAKS")
		_set_status_tombol(btn_hp, false, false)
	else:
		_set_teks_tombol(btn_hp, "%d Koin" % harga_jimat_kini)
		_set_status_tombol(btn_hp, true, GameManager.koin >= harga_jimat_kini)

func _set_teks_tombol(tombol: TextureButton, teks: String) -> void:
	var lbl = tombol.get_node_or_null("Label") as Label
	if lbl:
		lbl.text = teks

func _set_status_tombol(tombol: TextureButton, bisa_diklik: bool, koin_cukup: bool) -> void:
	tombol.disabled = not bisa_diklik
	if not bisa_diklik:
		tombol.modulate = Color(0.5, 0.5, 0.5, 0.82)
	elif not koin_cukup:
		tombol.modulate = Color(0.68, 0.6, 0.56, 0.9)
	else:
		tombol.modulate = Color.WHITE

func _on_beli_potion() -> void:
	if GameManager.potion >= GameManager.max_potion:
		label_info.text = "Ki Dagang: Kantong ramuanmu sudah penuh (%d/%d), Mas!" % [GameManager.potion, GameManager.max_potion]
		refresh_tampilan()
		return
	if GameManager.koin < harga_potion:
		label_info.text = "Ki Dagang: Koinmu kurang untuk Ramuan (%d Koin), Mas." % harga_potion
		return
	if GameManager.beli_potion_toko(harga_potion):
		AudioManager.play_sfx(sfx_beli)
		label_info.text = "Ki Dagang: Mantap! Stok ramuan sekarang %d/%d." % [GameManager.potion, GameManager.max_potion]
		refresh_tampilan()

func _on_beli_damage() -> void:
	if GameManager.level_batu_asah >= GameManager.MAKS_LEVEL_BATU_ASAH:
		label_info.text = "Ki Dagang: Bilah pedangmu sudah setajam maksimal (Lv %d/%d)!" % [GameManager.level_batu_asah, GameManager.MAKS_LEVEL_BATU_ASAH]
		refresh_tampilan()
		return
	var harga_kini: int = GameManager.ambil_harga_batu_asah(harga_batu_asah, kenaikan_batu_asah)
	if GameManager.koin < harga_kini:
		label_info.text = "Ki Dagang: Koinmu belum cukup buat asah pedang (%d Koin), Mas." % harga_kini
		return
	if GameManager.beli_batu_asah(harga_kini):
		AudioManager.play_sfx(sfx_beli)
		label_info.text = "Ki Dagang: Pedang diasah ke Lv %d/%d! Damage permanen +%d." % [GameManager.level_batu_asah, GameManager.MAKS_LEVEL_BATU_ASAH, GameManager.bonus_damage]
		refresh_tampilan()

func _on_beli_hp() -> void:
	if GameManager.level_jimat >= GameManager.MAKS_LEVEL_JIMAT:
		label_info.text = "Ki Dagang: Daya Jimat Vitalitasmu sudah maksimal (Lv %d/%d)!" % [GameManager.level_jimat, GameManager.MAKS_LEVEL_JIMAT]
		refresh_tampilan()
		return
	var harga_kini: int = GameManager.ambil_harga_jimat_hp(harga_jimat_hp, kenaikan_jimat_hp)
	if GameManager.koin < harga_kini:
		label_info.text = "Ki Dagang: Koinmu belum cukup buat Jimat Vitalitas (%d Koin), Mas." % harga_kini
		return
	if GameManager.beli_jimat_hp(harga_kini, tambahan_hp_jimat):
		AudioManager.play_sfx(sfx_beli)
		label_info.text = "Ki Dagang: Jimat naik ke Lv %d/%d! Max HP +%d dan langsung pulih." % [GameManager.level_jimat, GameManager.MAKS_LEVEL_JIMAT, tambahan_hp_jimat]
		refresh_tampilan()
