class_name ProyektilAksa
extends Hitbox

var arah: Vector2 = Vector2.DOWN
var kecepatan: float = 165.0
var sisa_hidup: float = 3.5

var visual_luar: Polygon2D
var visual_inti: Polygon2D

func _ready() -> void:
	add_to_group("proyektil_musuh")
	collision_layer = 16
	collision_mask = 1
	monitoring = true
	monitorable = true
	
	var col = CollisionShape2D.new()
	var bentuk = CircleShape2D.new()
	bentuk.radius = 5.0
	col.shape = bentuk
	add_child(col)
	
	visual_luar = _buat_poligon(6.5, Color(0.55, 0.2, 0.95, 0.9))
	visual_inti = _buat_poligon(3.5, Color(0.95, 0.92, 0.55, 1.0))
	add_child(visual_luar)
	add_child(visual_inti)
	
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	GlobalSignal.boss_dikalahkan.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += arah * kecepatan * delta
	rotation += 8.0 * delta
	sisa_hidup -= delta
	if sisa_hidup <= 0.0:
		queue_free()

func _buat_poligon(radius: float, warna: Color) -> Polygon2D:
	var poly = Polygon2D.new()
	var titik = PackedVector2Array()
	for i in range(8):
		var sudut = TAU * float(i) / 8.0
		var r = radius if i % 2 == 0 else radius * 0.72
		titik.append(Vector2.RIGHT.rotated(sudut) * r)
	poly.polygon = titik
	poly.color = warna
	return poly

func _on_body_entered(_body: Node2D) -> void:
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		var pemilik = area.get_parent()
		if pemilik and pemilik.is_in_group("player"):
			if not pemilik.get("sedang_dash") and not pemilik.get("sedang_terjang"):
				queue_free()
