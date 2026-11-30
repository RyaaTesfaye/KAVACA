extends CharacterBody2D
class_name Slime

@export var speed: float = 50.0
@export var max_hp: int = 3
@export var radius_patroli: float = 100
@export var jarak_maks_kejar : float = 300
@export var kuat_knockback: float = 100
@export var rem_knockback: float = 800.0
@export var akselerasi: float = 6.0      
@export var radius_pisah: float = 32.0    
@export var kekuatan_pisah: float = 150.0

var arah_knockback: Vector2 = Vector2.ZERO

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
	
	if hp <= 0:
		is_dead = true
		mati()
	else:
		arah_knockback = (global_position - posisi_penyerang).normalized()
		fsm.ganti_state("enemy_hurt")

func mati():
	velocity = Vector2.ZERO
	fsm.set_physics_process(false)
	fsm.queue_free()
	
	$CollisionShape2D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape2D.set_deferred("disabled", true)
	anim.play("collapse")
	await anim.animation_finished
	queue_free()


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
