extends CharacterBody2D


@export var speed = 100
@export var kecepatan_dash = 3
@export var durasi_dash = 0.5
@export var kebal : bool = false
@export var max_stamina: float = 100.0
@export var biaya_dash: float = 35.0      
@export var regen_stamina: float = 70.0 
var last_dir: Vector2 = Vector2.DOWN  
var stamina: float = 100.0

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
	GlobalSignal.stamina_berubah.emit(stamina, max_stamina)
	
	
func _physics_process(delta: float) -> void:
	move_and_slide()
	
	if stamina < max_stamina:
		stamina = min(stamina + regen_stamina * delta, max_stamina)
		GlobalSignal.stamina_berubah.emit(stamina, max_stamina)
		
		
	
func update_arah():
	if velocity != Vector2.ZERO:
		last_dir = velocity.normalized()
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
		
		


func _on_hurtbox_kena_hit(damage_masuk: int,posisi_penyerang: Vector2) -> void:
	if kebal:
		return
	GameManager.ubah_hp(-damage_masuk)
	
	if GameManager.hp <= 0:
		anim.play("collapse")
		
	kebal = true
	sprite.modulate = Color(1.0, 0.3, 0.3, 0.9)
	timer_kebal.start()


func _on_timer_kebal_timeout() -> void:
	kebal = false
	sprite.modulate = Color(1, 1, 1, 1)
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pakai_potion"):
		if GameManager.pakai_potion():
			efek_heal()
			
func efek_heal() -> void:
	sprite.modulate = Color(0.4, 1.0, 0.4)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.25)
	
