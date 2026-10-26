extends CharacterBody2D


@export var speed = 100
@export var kecepatan_dash = 2.5
@export var durasi_dash = 0.5

@onready var sprite = $Sprite2D
@onready var anim = $AnimationPlayer
@onready var dash_timer = $DashTimer
@onready var state_machine = $StateMachine
var last_anim_dir = "_bawah"

func _ready() -> void:
	state_machine.inisialisasi(self)
	
	
func _physics_process(delta: float) -> void:
	
	move_and_slide()
		
		
	
func update_arah():
	if velocity.x != 0:
		last_anim_dir = "_horizon"
		sprite.flip_h = (velocity.x < 0)
		
	elif velocity.y < 0:
		last_anim_dir = "_atas"
		
	elif velocity.y > 0:
		last_anim_dir = "_bawah"
		
		
