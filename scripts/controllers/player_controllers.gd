extends CharacterBody2D


@export var speed = 100
@export var kecepatan_dash = 2.5
@export var durasi_dash = 0.5
@export var hp = 5
@export var kebal : bool = false

@onready var sprite = $Sprite2D
@onready var anim = $AnimationPlayer
@onready var dash_timer = $DashTimer
@onready var state_machine = $StateMachine
@onready var hitbox = $Hitbox
@onready var timer_kebal = $TimerKebal
@onready var hurtbox = $Hurtbox

var last_anim_dir = "_bawah"

func _ready() -> void:
	state_machine.inisialisasi(self)
	
	
func _physics_process(delta: float) -> void:
	move_and_slide()
		
		
	
func update_arah():
	if velocity.x != 0:
		last_anim_dir = "_horizon"
		sprite.flip_h = (velocity.x < 0)
		if velocity.x < 0:
			hitbox.scale.x = -1
		else:
			hitbox.scale.x = 1
		
	elif velocity.y < 0:
		last_anim_dir = "_atas"
		
	elif velocity.y > 0:
		last_anim_dir = "_bawah"
		
		


func _on_hurtbox_kena_hit(damage_masuk: int) -> void:
	if kebal:
		return
	hp -= damage_masuk
	
	if hp <= 0:
		hp = 0
		anim.play("collapse")
		
	kebal = true
	sprite.modulate.a = 0.5
	timer_kebal.start()


func _on_timer_kebal_timeout() -> void:
	kebal = false
	sprite.modulate.a = 1
	
