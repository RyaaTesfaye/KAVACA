extends CanvasLayer

signal toko_ditutup

const TEX_IKON_TOOL: Texture2D = preload("res://assets/sprites/Icons/Outline/Tool_Icons_Outline.png")
const TEX_IKON_RES: Texture2D = preload("res://assets/sprites/Icons/Outline/Resources_Icons_Outline.png")

@export var harga_potion: int = 15
@export var harga_batu_asah: int = 25
@export var harga_jimat_hp: int = 20

@export var ikon_potion: Texture2D = preload("res://assets/sprites/ui/potion kavaca.png")
@export var ikon_batu_asah: Texture2D
@export var ikon_jimat_hp: Texture2D
@export var tekstur_panel_custom: Texture2D
@export var tekstur_tombol: Texture2D
@export var tekstur_tombol_hover: Texture2D
@export var sfx_beli: AudioStream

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

func _on_koin_berubah(_jumlah: int) -> void:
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
	sedang_buka = false
	latar_gelap.visible = false
	GameManager.sedang_dialog = false
	GameManager.kunci_input_sementara(0.18)
	toko_ditutup.emit()

func refresh_tampilan() -> void:
	label_koin.text = "Koin: %d" % GameManager.koin
	
	info_1.text = "Ramuan Penyembuh (%d/%d)\nPulihkan +%d HP saat bertarung" % [GameManager.potion, GameManager.max_potion, GameManager.heal_potion]
	if GameManager.potion >= GameManager.max_potion:
		_set_teks_tombol(btn_potion, "Penuh")
		_set_aktif_tombol(btn_potion, false)
	else:
		_set_teks_tombol(btn_potion, "%d Koin" % harga_potion)
		_set_aktif_tombol(btn_potion, GameManager.koin >= harga_potion)
		
	info_2.text = "Batu Asah Darma\nPermanen +1 Attack Damage"
	if GameManager.upgrade_dibeli.get("batu_asah", false):
		_set_teks_tombol(btn_damage, "Terbeli")
		_set_aktif_tombol(btn_damage, false)
	else:
		_set_teks_tombol(btn_damage, "%d Koin" % harga_batu_asah)
		_set_aktif_tombol(btn_damage, GameManager.koin >= harga_batu_asah)
		
	info_3.text = "Jimat Vitalitas\nPermanen +25 Max HP dan Pulih"
	if GameManager.upgrade_dibeli.get("jimat_vitalitas", false):
		_set_teks_tombol(btn_hp, "Terbeli")
		_set_aktif_tombol(btn_hp, false)
	else:
		_set_teks_tombol(btn_hp, "%d Koin" % harga_jimat_hp)
		_set_aktif_tombol(btn_hp, GameManager.koin >= harga_jimat_hp)

func _set_teks_tombol(tombol: TextureButton, teks: String) -> void:
	var lbl = tombol.get_node_or_null("Label") as Label
	if lbl:
		lbl.text = teks

func _set_aktif_tombol(tombol: TextureButton, aktif: bool) -> void:
	tombol.disabled = not aktif
	tombol.modulate = Color.WHITE if aktif else Color(0.55, 0.55, 0.55, 0.85)

func _on_beli_potion() -> void:
	if GameManager.beli_potion_toko(harga_potion):
		AudioManager.play_sfx(sfx_beli)
		label_info.text = "Berhasil membeli 1 Ramuan Penyembuh!"
		refresh_tampilan()

func _on_beli_damage() -> void:
	if GameManager.beli_batu_asah(harga_batu_asah):
		AudioManager.play_sfx(sfx_beli)
		label_info.text = "Pedang diasah! Damage serangan meningkat permanen (+1)."
		refresh_tampilan()

func _on_beli_hp() -> void:
	if GameManager.beli_jimat_hp(harga_jimat_hp, 25):
		AudioManager.play_sfx(sfx_beli)
		label_info.text = "Jimat aktif! Max HP bertambah permanen (+25)."
		refresh_tampilan()
