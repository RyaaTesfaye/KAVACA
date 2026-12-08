extends StaticBody2D

signal dinyalakan

@export var teks_interaksi: String = "[E] Nyalakan Altar"
@export var sfx_nyala: AudioStream = preload("res://assets/audio/sfx/aktivasi_shrine.wav")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_deteksi: Area2D = $AreaDeteksi
@onready var label_interaksi: Label = $LabelInteraksi

var player_dekat: bool = false
var sudah_nyala: bool = false

func _ready() -> void:
	anim.play("mati")
	_perbarui_label_interaksi()
	label_interaksi.visible = false
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_interaksi()

func _perbarui_label_interaksi() -> void:
	if label_interaksi:
		label_interaksi.text = GameManager.format_teks_tombol(teks_interaksi)

func _physics_process(_delta: float) -> void:
	if label_interaksi:
		label_interaksi.visible = player_dekat and (not sudah_nyala) and GameManager.boleh_kontrol_player()

func _unhandled_input(event: InputEvent) -> void:
	if player_dekat and not sudah_nyala and GameManager.boleh_kontrol_player() and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		nyalakan_altar()

func nyalakan_altar() -> void:
	sudah_nyala = true
	label_interaksi.visible = false
	anim.play("hidup")
	AudioManager.play_sfx(sfx_nyala, 0.04, -2.0)
	dinyalakan.emit()

func _on_area_deteksi_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = true

func _on_area_deteksi_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = false
		if label_interaksi:
			label_interaksi.visible = false
