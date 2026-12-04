extends NpcDasar

@export var tekstur_lapak_custom: Texture2D
@export var dialog_sapaan: Array[DialogBaris] = []

@onready var sprite_lapak: Sprite2D = get_node_or_null("SpriteLapak")
@onready var toko_ui = $TokoUI

var sudah_pernah_sapa: bool = false

func _siapkan_npc() -> void:
	if nama_npc == "Warga":
		nama_npc = "Ki Dagang"
	if tekstur_lapak_custom and sprite_lapak:
		sprite_lapak.texture = tekstur_lapak_custom

func mulai_bicara() -> void:
	var baris: Array[DialogBaris] = dialog_sapaan
	if baris.is_empty():
		if not sudah_pernah_sapa:
			baris = [
				DialogBaris.buat("self", "Wah, jembatannya sudah nyambung lagi? Pantes ada pelanggan baru mampir ke sisi hutan sini.", nama_npc),
				DialogBaris.buat("self", "Kalau mau masuk ke balik gerbang dua altar itu, mending belanja bekal dulu, Mas. Katanya di dalam ada makhluk berhelm yang ganas bukan main.", nama_npc)
			]
			sudah_pernah_sapa = true
		else:
			baris = [
				DialogBaris.buat("self", "Cari ramuan atau mau asah pedang lagi, Mas? Lihat-lihat saja dulu.", nama_npc)
			]
			
	DialogManager.mulai_dialog(baris, self)
	await DialogManager.dialog_selesai
	
	if toko_ui and toko_ui.has_method("buka_toko"):
		toko_ui.buka_toko()
