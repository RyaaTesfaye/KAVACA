class_name PindahZona
extends Area2D

@export_file("*.tscn") var scene_tujuan: String = ""
@export var posisi_spawn_tujuan: Vector2 = Vector2.ZERO
@export var otomatis_saat_masuk: bool = false
@export var teks_interaksi: String = "[E] Lanjut"
@export var teks_transisi: String = ""

@export var syarat_quest_id: String = ""
@export var minimal_status_quest: int = 1
@export_multiline var pesan_belum_syarat: String = "Aku belum siap meninggalkan tempat ini."

var player_di_area: bool = false
var sedang_pindah: bool = false
var label_info: Label

func _ready() -> void:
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
	ls.font_color = Color(0.98, 0.92, 0.58, 1.0)
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.95)
	label_info.label_settings = ls
	label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_info.position = Vector2(-55, -28)
	label_info.size = Vector2(110, 16)
	label_info.visible = false
	add_child(label_info)

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	if label_info:
		label_info.text = GameManager.format_teks_tombol(teks_interaksi)

func _physics_process(_delta: float) -> void:
	if label_info:
		label_info.visible = (not otomatis_saat_masuk) and player_di_area and (not sedang_pindah) and GameManager.boleh_kontrol_player()

func _unhandled_input(event: InputEvent) -> void:
	if not otomatis_saat_masuk and player_di_area and not sedang_pindah and GameManager.boleh_kontrol_player():
		if event.is_action_pressed("interact"):
			get_viewport().set_input_as_handled()
			_coba_pindah()

func _coba_pindah() -> void:
	if sedang_pindah or scene_tujuan == "":
		return
	if syarat_quest_id != "" and GameManager.quest_status.get(syarat_quest_id, 0) < minimal_status_quest:
		var baris: Array[DialogBaris] = [
			DialogBaris.buat("player", pesan_belum_syarat, "Baskara")
		]
		DialogManager.mulai_dialog(baris, self)
		return
		
	sedang_pindah = true
	await GameManager.pindah_ke_zona(scene_tujuan, posisi_spawn_tujuan, teks_transisi)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_di_area = true
		if otomatis_saat_masuk and GameManager.boleh_kontrol_player():
			_coba_pindah()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_di_area = false
		if label_info:
			label_info.visible = false
