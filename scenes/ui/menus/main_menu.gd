extends Control

@export var bgm_menu: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 2.mp3")

@onready var tombol_mulai: TextureButton = $VBoxContainer/TombolMulai
@onready var tombol_keluar: TextureButton = $VBoxContainer/TombolKeluar

func _ready() -> void:
	get_tree().paused = false
	tombol_mulai.pressed.connect(_on_tombol_mulai_pressed)
	tombol_keluar.pressed.connect(_on_tombol_keluar_pressed)
	tombol_mulai.grab_focus()
	
	if bgm_menu:
		AudioManager.play_bgm(bgm_menu, 1.0)

func _on_tombol_mulai_pressed() -> void:
	GameManager.buka_menu_prasasti()

func _on_tombol_keluar_pressed() -> void:
	get_tree().quit()
