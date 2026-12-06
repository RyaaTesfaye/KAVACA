extends Control

@export var bgm_menu: AudioStream = preload("res://assets/audio/bgm/cozy/Cozy Pilihan 2.mp3")
@export var sfx_klik: AudioStream = preload("res://assets/audio/sfx/click.wav")
@export var jarak_pan_bg: float = 12.0
@export var durasi_pan_bg: float = 9.0

@onready var bg_main_menu: TextureRect = $BgMainMenu
@onready var partikel_atmosfer: CPUParticles2D = $PartikelAtmosfer
@onready var tombol_mulai: TextureButton = $VBoxContainer/TombolMulai
@onready var tombol_keluar: TextureButton = $VBoxContainer/TombolKeluar

var tween_pan_bg: Tween = null

func _ready() -> void:
	get_tree().paused = false
	tombol_mulai.pressed.connect(_on_tombol_mulai_pressed)
	tombol_keluar.pressed.connect(_on_tombol_keluar_pressed)
	tombol_mulai.grab_focus()
	resized.connect(_perbarui_tata_letak_bg)

	if bgm_menu:
		AudioManager.play_bgm(bgm_menu, 1.0)

	call_deferred("_perbarui_tata_letak_bg")
	call_deferred("_mulai_animasi_pan_bg")

func _perbarui_tata_letak_bg() -> void:
	if bg_main_menu:
		bg_main_menu.pivot_offset = bg_main_menu.size * 0.5
	if partikel_atmosfer:
		partikel_atmosfer.position = Vector2(size.x * 0.5, size.y + 8.0)
		partikel_atmosfer.emission_rect_extents = Vector2(size.x * 0.52, 18.0)

func _mulai_animasi_pan_bg() -> void:
	if bg_main_menu == null:
		return
	if tween_pan_bg and tween_pan_bg.is_running():
		tween_pan_bg.kill()
	bg_main_menu.position.x = 0.0
	var tw_awal: Tween = create_tween()
	tw_awal.tween_property(bg_main_menu, "position:x", jarak_pan_bg, durasi_pan_bg * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw_awal.tween_callback(_mulai_loop_pan_bg)
	tween_pan_bg = tw_awal

func _mulai_loop_pan_bg() -> void:
	if bg_main_menu == null or not is_inside_tree():
		return
	tween_pan_bg = create_tween().set_loops()
	tween_pan_bg.tween_property(bg_main_menu, "position:x", -jarak_pan_bg, durasi_pan_bg).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_pan_bg.tween_property(bg_main_menu, "position:x", jarak_pan_bg, durasi_pan_bg).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_tombol_mulai_pressed() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	GameManager.buka_menu_prasasti()

func _on_tombol_keluar_pressed() -> void:
	AudioManager.play_sfx(sfx_klik, 0.04, -3.0)
	get_tree().quit()
