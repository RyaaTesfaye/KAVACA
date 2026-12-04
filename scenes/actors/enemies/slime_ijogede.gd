extends CharacterBody2D
class_name Slime

signal slime_mati

@export var speed: float = 50.0
@export var max_hp: int = 3
@export var koin_drop: int = 6
@export var radius_patroli: float = 100
@export var jarak_maks_kejar : float = 300
@export var kuat_knockback: float = 100
@export var rem_knockback: float = 800.0
@export var akselerasi: float = 6.0      
@export var radius_pisah: float = 32.0    
@export var kekuatan_pisah: float = 150.0
@export var sfx_hurt: AudioStream = preload("res://assets/audio/sfx/Slime Hurt.MP3")

var arah_knockback: Vector2 = Vector2.ZERO
var tween_flash: Tween

var posisi_awal: Vector2
var hp: int
var is_dead: bool = false
var target : CharacterBody2D = null

@onready var anim = $AnimationPlayer
@onready var fsm = $StateMachine
@onready var sprite = $Sprite2D
@onready var timer_rute = $TimerRute
@onready var navagent = $navagent

func _ready():
	hp = max_hp
	fsm.inisialisasi(self)
	posisi_awal = global_position


func _on_hurtbox_kena_hit(damage_masuk: int,posisi_penyerang : Vector2) -> void:
	if is_dead:
		return
	
	hp -= damage_masuk
	AudioManager.play_sfx(sfx_hurt, 0.12)
	_efek_hit_flash()
	GameManager.efek_hitstop(0.08, 0.04)
	GlobalSignal.kamera_guncang.emit(2.2, 0.1)
	
	if hp <= 0:
		is_dead = true
		mati()
	else:
		arah_knockback = (global_position - posisi_penyerang).normalized()
		fsm.ganti_state("enemy_hurt")

func _efek_hit_flash() -> void:
	if tween_flash and tween_flash.is_running():
		tween_flash.kill()
	sprite.modulate = Color(8.0, 8.0, 8.0, 1.0)
	tween_flash = create_tween()
	tween_flash.tween_property(sprite, "modulate", Color.WHITE, 0.09)

func mati():
	velocity = Vector2.ZERO
	fsm.set_physics_process(false)
	fsm.queue_free()
	
	$CollisionShape2D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape2D.set_deferred("disabled", true)
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	
	if koin_drop > 0 and not GameManager.sedang_replay:
		GameManager.tambah_koin(koin_drop)
		_munculkan_teks_koin()
	slime_mati.emit()
	
	anim.play("collapse")
	await anim.animation_finished
	queue_free()

func _munculkan_teks_koin() -> void:
	if get_parent() == null:
		return
	var lbl = Label.new()
	lbl.text = "+%d Koin" % koin_drop
	var ls = LabelSettings.new()
	ls.font_size = 9
	ls.font_color = Color(1.0, 0.9, 0.35, 1.0)
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.95)
	lbl.label_settings = ls
	lbl.global_position = global_position + Vector2(-18, -20)
	lbl.z_index = 10
	get_parent().add_child(lbl)
	
	var tw = lbl.create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 18.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.75).set_delay(0.15)
	tw.chain().tween_callback(lbl.queue_free)


func _on_area_deteksi_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		target = body
		timer_rute.start(0.2)


func _on_area_deteksi_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
		timer_rute.stop()


func _on_timer_rute_timeout() -> void:
	if target != null:
		navagent.target_position = target.global_position
