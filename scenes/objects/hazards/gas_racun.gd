class_name GasRacun
extends Hitbox

@export var durasi_aktif: float = 1.9
@export var durasi_fade: float = 0.45
@export var interval_tick: float = 0.8
@export var fps_animasi: float = 10.0

var waktu_hidup: float = 0.0
var waktu_anim: float = 0.0
var waktu_tick: float = 0.0
var sedang_fade: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var col: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	add_to_group("gas_racun")
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	scale = Vector2(0.55, 0.55)
	var tw: Tween = create_tween()
	tw.tween_property(self, "scale", Vector2(1.3, 1.3), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _physics_process(delta: float) -> void:
	waktu_anim += delta
	if sprite:
		sprite.frame = int(waktu_anim * fps_animasi) % 6
	if sedang_fade:
		return
	waktu_hidup += delta
	waktu_tick += delta
	if waktu_tick >= interval_tick:
		waktu_tick = 0.0
		_segarkan_deteksi_hit()
	if waktu_hidup >= durasi_aktif:
		_mulai_fade()

func _segarkan_deteksi_hit() -> void:
	if col and not sedang_fade:
		col.disabled = true
		col.set_deferred("disabled", false)

func _mulai_fade() -> void:
	sedang_fade = true
	monitorable = false
	if col:
		col.set_deferred("disabled", true)
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, durasi_fade)
	tw.tween_callback(queue_free)
