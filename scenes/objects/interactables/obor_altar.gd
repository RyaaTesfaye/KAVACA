extends StaticBody2D

@export var sfx_nyala: AudioStream = preload("res://assets/audio/sfx/api.wav")
@export var sfx_api_loop: AudioStream = preload("res://assets/audio/sfx/api.wav")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var audio_api: AudioStreamPlayer2D = $AudioApiLoop

var sudah_nyala: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	anim.process_mode = Node.PROCESS_MODE_ALWAYS
	anim.play("mati")
	if audio_api:
		if sfx_api_loop != null:
			audio_api.stream = sfx_api_loop
		if not audio_api.finished.is_connected(_on_audio_api_finished):
			audio_api.finished.connect(_on_audio_api_finished)

func _on_audio_api_finished() -> void:
	if sudah_nyala and is_inside_tree() and audio_api:
		audio_api.play()

func nyalakan() -> void:
	if sudah_nyala:
		return
	sudah_nyala = true
	anim.play("hidup")
	AudioManager.play_sfx(sfx_nyala, 0.06, -3.0)
	if audio_api and not audio_api.playing:
		audio_api.play()
	_efek_nyala()

func _efek_nyala() -> void:
	var skala_awal: Vector2 = anim.scale
	anim.modulate = Color(2.4, 1.8, 0.85, 1.0)
	anim.scale = skala_awal * 1.24
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(anim, "modulate", Color.WHITE, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(anim, "scale", skala_awal, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	if get_parent():
		var pulse: GelombangResonansi = GelombangResonansi.new()
		pulse.process_mode = Node.PROCESS_MODE_ALWAYS
		pulse.global_position = global_position + Vector2(0.0, -34.0)
		pulse.radius_awal = 6.0
		pulse.radius_maks = 44.0
		pulse.durasi = 0.42
		get_parent().add_child(pulse)
		if pulse.cincin_luar:
			pulse.cincin_luar.default_color = Color(1.0, 0.82, 0.3, 0.96)
		if pulse.cincin_dalam:
			pulse.cincin_dalam.default_color = Color(1.0, 0.52, 0.2, 0.85)
