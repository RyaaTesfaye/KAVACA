extends StaticBody2D

@export var teks_interaksi: String = "[E] Pulihkan & Simpan"
@export var sfx_aktif: AudioStream = preload("res://assets/audio/sfx/aktivasi_shrine.wav")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_deteksi: Area2D = $AreaDeteksi
@onready var label_interaksi: Label = $LabelInteraksi

var player_dekat: bool = false
var player_ref: Node2D = null
var sudah_aktif: bool = false

func _ready() -> void:
	if label_interaksi and label_interaksi.text.strip_edges() != "":
		teks_interaksi = label_interaksi.text
	_perbarui_label_interaksi()
	label_interaksi.visible = false
	if label_interaksi.label_settings:
		label_interaksi.label_settings.outline_size = 3
		label_interaksi.label_settings.outline_color = Color(0, 0, 0, 0.9)
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
		
	var scene_sekarang = ""
	if get_tree().current_scene:
		scene_sekarang = get_tree().current_scene.scene_file_path
		
	if GameManager.checkpoint_scene == scene_sekarang and GameManager.checkpoint_posisi.distance_to(global_position + Vector2(0, 18)) < 24.0:
		sudah_aktif = true
		anim.play("hidup")
	else:
		anim.play("mati")

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_interaksi()

func _perbarui_label_interaksi() -> void:
	if label_interaksi:
		label_interaksi.text = GameManager.format_teks_tombol(teks_interaksi)

func _physics_process(_delta: float) -> void:
	if label_interaksi:
		label_interaksi.visible = player_dekat and (not sudah_aktif) and GameManager.boleh_kontrol_player()

func _unhandled_input(event: InputEvent) -> void:
	if player_dekat and not sudah_aktif and GameManager.boleh_kontrol_player() and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		aktifkan_shrine()

func aktifkan_shrine() -> void:
	sudah_aktif = true
	label_interaksi.visible = false
	anim.play("hidup")
	
	var scene_sekarang = ""
	if get_tree().current_scene:
		scene_sekarang = get_tree().current_scene.scene_file_path
		
	GameManager.simpan_checkpoint(scene_sekarang, global_position + Vector2(0, 18))
	AudioManager.play_sfx(sfx_aktif)
	
	if player_ref and player_ref.has_method("efek_heal"):
		player_ref.efek_heal()
		
	GameManager.tampilkan_status_sementara("Shrine aktif - Titik bangkit tersimpan", 2.6)
	GlobalSignal.tampilkan_pesan.emit("Shrine Aktif: HP dan Potion Dipulihkan!")

func _on_area_deteksi_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = true
		player_ref = body

func _on_area_deteksi_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = false
		if player_ref == body:
			player_ref = null
		if label_interaksi:
			label_interaksi.visible = false
