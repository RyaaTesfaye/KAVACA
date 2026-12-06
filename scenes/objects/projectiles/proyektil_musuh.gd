class_name ProyektilMusuh
extends Hitbox

const TEX_PANAH: Texture2D = preload("res://assets/sprites/Other/anak_panah.png")
const TEX_SIHIR: Texture2D = preload("res://assets/sprites/Other/Skeleton_Mage_Projectile.png")

var tipe: String = "sihir"
var arah: Vector2 = Vector2.RIGHT
var kecepatan: float = 165.0
var sisa_hidup: float = 2.8
var waktu_anim: float = 0.0
var sudah_hancur: bool = false

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("proyektil_musuh")
	collision_layer = 16
	collision_mask = 3
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)
	_terapkan_visual()

func setup(p_tipe: String, p_arah: Vector2, p_damage: int, p_kecepatan: float) -> void:
	tipe = p_tipe
	arah = p_arah.normalized() if p_arah.length() > 0.01 else Vector2.RIGHT
	damage = p_damage
	kecepatan = p_kecepatan
	if is_node_ready():
		_terapkan_visual()

func _terapkan_visual() -> void:
	if not sprite:
		return
	if tipe == "panah":
		sprite.texture = TEX_PANAH
		sprite.hframes = 1
		sprite.vframes = 1
		sprite.frame = 0
		sprite.scale = Vector2(1.15, 1.15)
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
		rotation = arah.angle()
	else:
		sprite.texture = TEX_SIHIR
		sprite.hframes = 8
		sprite.vframes = 1
		sprite.frame = 0
		sprite.scale = Vector2(1.05, 1.05)
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
		rotation = arah.angle() - PI * 0.5

func _physics_process(delta: float) -> void:
	if sudah_hancur:
		return
	global_position += arah * kecepatan * delta
	if tipe == "sihir" and sprite:
		waktu_anim += delta
		sprite.frame = int(waktu_anim * 14.0) % 8
	sisa_hidup -= delta
	if sisa_hidup <= 0.0:
		_hancurkan()

func _on_body_entered(body: Node2D) -> void:
	if sudah_hancur:
		return
	if body.is_in_group("enemy"):
		return
	if body.is_in_group("player"):
		if body.get("sedang_dash") or body.get("sedang_terjang"):
			return
		_hancurkan_tertunda()
		return
	_hancurkan()

func _hancurkan_tertunda() -> void:
	if sudah_hancur:
		return
	sudah_hancur = true
	set_deferred("monitoring", false)
	call_deferred("queue_free")

func _hancurkan() -> void:
	if sudah_hancur:
		return
	sudah_hancur = true
	queue_free()
