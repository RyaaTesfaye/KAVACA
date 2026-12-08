extends StaticBody2D

const TEX_IKON_BUNGA: Texture2D = preload("res://assets/sprites/Icons/Outline/Other_Icons_Outline.png")

@onready var area_interaksi: Area2D = $AreaInteraksi
@onready var label_interaksi: Label = get_node_or_null("LabelInteraksi") as Label

var player_dekat: bool = false
var player_ref: Node2D = null
var sudah_ziarah: bool = false
var teks_interaksi_mentah: String = "[E] Ziarah Makam Ibu"

func _ready() -> void:
	if label_interaksi:
		if label_interaksi.text.strip_edges() != "":
			teks_interaksi_mentah = label_interaksi.text
		_perbarui_label_interaksi()
		label_interaksi.visible = false
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	if area_interaksi:
		if not area_interaksi.body_entered.is_connected(_on_entered):
			area_interaksi.body_entered.connect(_on_entered)
		if not area_interaksi.body_exited.is_connected(_on_exited):
			area_interaksi.body_exited.connect(_on_exited)

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_interaksi()

func _perbarui_label_interaksi() -> void:
	if label_interaksi:
		label_interaksi.text = GameManager.format_teks_tombol(teks_interaksi_mentah)

func _physics_process(_delta: float) -> void:
	if label_interaksi:
		label_interaksi.visible = player_dekat and GameManager.boleh_kontrol_player()

func _unhandled_input(event: InputEvent) -> void:
	if player_dekat and GameManager.boleh_kontrol_player() and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		var baris: Array[DialogBaris] = []
		if not sudah_ziarah:
			sudah_ziarah = true
			if player_ref and get_parent():
				EfekIkonTerbang.lempar_ikon(
					get_parent(),
					TEX_IKON_BUNGA,
					Rect2(64, 16, 16, 16),
					player_ref.global_position + Vector2(0, -12),
					global_position + Vector2(0, 4),
					0.45,
					18.0,
					0.0,
					Color(0.35, 0.92, 1.0, 0.35),
					true,
					0.85
				)
			baris = [
				DialogBaris.buat("player", "Maaf baru berani pulang setelah sepuluh tahun, Bu. Selama ini aku cuma memegang pesan Ibu buat terus hidup dan bersembunyi...", "Baskara"),
				DialogBaris.buat("player", "Tapi tadi pagi kalung Ibu direbut pasukan Varkas. Aku jatuh di tanah... bahkan menahan satu tebasan pun nggak sanggup.", "Baskara"),
				DialogBaris.buat("player", "Kali ini aku nggak akan lari lagi, Bu. Aku bakal rebut kembali kalung Ibu dan mengakhiri semua ini.", "Baskara")
			]
		else:
			baris = [
				DialogBaris.buat("player", "Tunggu sebentar lagi, Bu.", "Baskara")
			]
		DialogManager.mulai_dialog(baris, self)

func _on_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = true
		player_ref = body

func _on_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = false
		if player_ref == body:
			player_ref = null
		if label_interaksi:
			label_interaksi.visible = false
