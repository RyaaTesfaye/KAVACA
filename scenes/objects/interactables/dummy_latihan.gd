class_name DummyLatihan
extends StaticBody2D

signal dummy_terpukul(total_pukulan: int)

@export var tekstur_custom: Texture2D
@export var sfx_pukul: AudioStream = preload("res://assets/audio/sfx/Slime Hurt.MP3")

@onready var sprite: Sprite2D = $Sprite2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var label_status: Label = $LabelStatus
@onready var penanda_target: Label = $PenandaTarget

var total_pukulan: int = 0
var kebal_sementara: bool = false
var tween_goyang: Tween = null
var waktu_anim: float = 0.0

func _ready() -> void:
	if tekstur_custom and sprite:
		sprite.texture = tekstur_custom
		sprite.hframes = 1
		sprite.frame = 0
		sprite.visible = true
	elif sprite:
		sprite.visible = true
			
	if hurtbox and not hurtbox.kena_hit.is_connected(_on_hurtbox_kena_hit):
		hurtbox.kena_hit.connect(_on_hurtbox_kena_hit)
	if label_status:
		label_status.visible = false

func _process(delta: float) -> void:
	if penanda_target and penanda_target.visible:
		waktu_anim += delta * 5.0
		penanda_target.position.y = -38.0 + sin(waktu_anim) * 2.5

func set_sorot_target(aktif: bool) -> void:
	if penanda_target:
		penanda_target.visible = aktif

func _on_hurtbox_kena_hit(_damage_masuk: int, posisi_penyerang: Vector2) -> void:
	if kebal_sementara:
		return
	kebal_sementara = true
	total_pukulan += 1
	
	AudioManager.play_sfx(sfx_pukul, 0.14)
	GlobalSignal.kamera_guncang.emit(2.2, 0.08)
	GameManager.efek_hitstop(0.08, 0.04)
	
	var arah_miring: float = 14.0 if global_position.x >= posisi_penyerang.x else -14.0
	var target_visual: Node2D = sprite
	if target_visual:
		if tween_goyang and tween_goyang.is_running():
			tween_goyang.kill()
		target_visual.modulate = Color(3.5, 3.5, 3.5, 1.0)
		tween_goyang = create_tween()
		tween_goyang.set_parallel(true)
		tween_goyang.tween_property(target_visual, "modulate", Color.WHITE, 0.12)
		tween_goyang.tween_property(target_visual, "rotation_degrees", arah_miring, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween_goyang.chain().tween_property(target_visual, "rotation_degrees", -arah_miring * 0.45, 0.08)
		tween_goyang.chain().tween_property(target_visual, "rotation_degrees", 0.0, 0.09)
		
	_tampilkan_feedback_pukul()
	dummy_terpukul.emit(total_pukulan)
	
	await get_tree().create_timer(0.18).timeout
	kebal_sementara = false

func _tampilkan_feedback_pukul() -> void:
	if label_status == null:
		return
	label_status.text = "HIT!"
	label_status.visible = true
	label_status.position = Vector2(-24, -30)
	label_status.modulate.a = 1.0
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(label_status, "position:y", -44.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(label_status, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(func(): label_status.visible = false)
