extends StaticBody2D

@export var id_quest: String = "quest_jembatan_aksa"
@export var tekstur_rusak_custom: Texture2D
@export var tekstur_utuh_custom: Texture2D
@export var sfx_perbaikan: AudioStream

@onready var visual_rusak: Node2D = $VisualRusak
@onready var visual_utuh: Node2D = $VisualUtuh
@onready var col_penghalang: CollisionShape2D = $ColPenghalang
@onready var area_periksa: Area2D = $AreaPeriksa
@onready var label_periksa: Label = $LabelPeriksa

var sudah_utuh: bool = false
var player_dekat: bool = false
var teks_periksa_mentah: String = "[E] Jembatan Runtuh"

func _ready() -> void:
	if tekstur_rusak_custom and visual_rusak.has_node("SpriteCustomRusak"):
		var sr = visual_rusak.get_node("SpriteCustomRusak") as Sprite2D
		sr.texture = tekstur_rusak_custom
		sr.visible = true
		if visual_rusak.has_node("PalangPlaceholder"):
			visual_rusak.get_node("PalangPlaceholder").visible = false
			
	if tekstur_utuh_custom and visual_utuh.has_node("SpriteCustomUtuh"):
		var su = visual_utuh.get_node("SpriteCustomUtuh") as Sprite2D
		su.texture = tekstur_utuh_custom
		su.visible = true
		for nama_papan in ["PapanKiri", "PapanKanan"]:
			if visual_utuh.has_node(nama_papan):
				visual_utuh.get_node(nama_papan).visible = false
				
	if not area_periksa.body_entered.is_connected(_on_area_entered):
		area_periksa.body_entered.connect(_on_area_entered)
	if not area_periksa.body_exited.is_connected(_on_area_exited):
		area_periksa.body_exited.connect(_on_area_exited)
		
	if label_periksa and label_periksa.text.strip_edges() != "":
		teks_periksa_mentah = label_periksa.text
	_perbarui_label_periksa()
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	cek_status_jembatan()

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_periksa()

func _perbarui_label_periksa() -> void:
	if label_periksa:
		label_periksa.text = GameManager.format_teks_tombol(teks_periksa_mentah)

func _physics_process(_delta: float) -> void:
	if label_periksa:
		label_periksa.visible = (not sudah_utuh) and player_dekat and GameManager.boleh_kontrol_player()

func _unhandled_input(event: InputEvent) -> void:
	if not sudah_utuh and player_dekat and GameManager.boleh_kontrol_player() and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		var baris: Array[DialogBaris] = [
			DialogBaris.buat("player", "Jembatannya ambruk, padahal kuil Aksa ada di seberang timur.", "Baskara"),
			DialogBaris.buat("player", "Mungkin penebang kayu di dekat pondok tadi bisa menyambungnya.", "Baskara")
		]
		DialogManager.mulai_dialog(baris, self)

func cek_status_jembatan() -> void:
	var selesai: bool = GameManager.sedang_replay or GameManager.quest_status.get(id_quest, 0) >= 2
	set_jembatan_utuh(selesai)

func perbaiki_jembatan() -> void:
	GameManager.quest_status[id_quest] = 2
	AudioManager.play_sfx(sfx_perbaikan)
	set_jembatan_utuh(true)

func set_jembatan_utuh(utuh: bool) -> void:
	sudah_utuh = utuh
	visual_utuh.visible = utuh
	visual_rusak.visible = not utuh
	col_penghalang.set_deferred("disabled", utuh)
	if utuh and label_periksa:
		label_periksa.visible = false

func _on_area_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = true

func _on_area_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = false
		if label_periksa:
			label_periksa.visible = false
