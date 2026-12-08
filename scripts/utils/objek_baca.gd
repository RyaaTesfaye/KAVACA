class_name ObjekBaca
extends Area2D

@export var judul_objek: String = "Prasasti Tua"
@export var teks_interaksi: String = "[E] Baca"
@export var daftar_baris: Array[String] = []
@export var komentar_baskara: String = ""

var player_dekat: bool = false
var label_info: Label

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	_buat_label_interaksi()
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _buat_label_interaksi() -> void:
	label_info = Label.new()
	label_info.text = GameManager.format_teks_tombol(teks_interaksi)
	var ls = LabelSettings.new()
	ls.font_size = 9
	ls.font_color = Color(0.98, 0.92, 0.62, 1.0)
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.95)
	label_info.label_settings = ls
	label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_info.position = Vector2(-56, -32)
	label_info.size = Vector2(112, 16)
	label_info.z_index = 20
	label_info.z_as_relative = false
	label_info.visible = false
	add_child(label_info)

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	if label_info:
		label_info.text = GameManager.format_teks_tombol(teks_interaksi)

func _physics_process(_delta: float) -> void:
	if label_info:
		label_info.visible = player_dekat and GameManager.boleh_kontrol_player()

func _unhandled_input(event: InputEvent) -> void:
	if player_dekat and GameManager.boleh_kontrol_player() and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_baca_lore()

func _baca_lore() -> void:
	var baris: Array[DialogBaris] = []
	for teks in daftar_baris:
		if teks.strip_edges() != "":
			baris.append(DialogBaris.buat("self", teks, judul_objek))
	if komentar_baskara.strip_edges() != "":
		baris.append(DialogBaris.buat("player", komentar_baskara, "Baskara"))
	if baris.is_empty():
		baris.append(DialogBaris.buat("self", "Tulisannya sudah banyak yang aus dimakan waktu.", judul_objek))
	DialogManager.mulai_dialog(baris, self)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = false
		if label_info:
			label_info.visible = false
