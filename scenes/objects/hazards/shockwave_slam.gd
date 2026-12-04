class_name ShockwaveSlam
extends Hitbox

var radius_awal: float = 10.0
var radius_maks: float = 96.0
var durasi: float = 0.38
var waktu: float = 0.0

var bentuk_col: CircleShape2D
var cincin_luar: Line2D
var cincin_dalam: Line2D

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	
	var col = CollisionShape2D.new()
	bentuk_col = CircleShape2D.new()
	bentuk_col.radius = radius_awal
	col.shape = bentuk_col
	add_child(col)
	
	cincin_luar = Line2D.new()
	cincin_luar.width = 4.0
	cincin_luar.default_color = Color(1.0, 0.42, 0.55, 0.95)
	cincin_luar.closed = true
	add_child(cincin_luar)
	
	cincin_dalam = Line2D.new()
	cincin_dalam.width = 2.0
	cincin_dalam.default_color = Color(1.0, 0.92, 0.65, 0.85)
	cincin_dalam.closed = true
	add_child(cincin_dalam)
	
	_perbarui_cincin(radius_awal, 1.0)

func _physics_process(delta: float) -> void:
	waktu += delta
	var t = clampf(waktu / durasi, 0.0, 1.0)
	var ease_t = 1.0 - pow(1.0 - t, 2.0)
	var r = lerpf(radius_awal, radius_maks, ease_t)
	
	bentuk_col.radius = r
	_perbarui_cincin(r, 1.0 - t * 0.85)
	
	if waktu >= durasi:
		queue_free()

func _perbarui_cincin(radius: float, alpha: float) -> void:
	var titik_luar = PackedVector2Array()
	var titik_dalam = PackedVector2Array()
	var segmen = 28
	for i in range(segmen):
		var sudut = TAU * float(i) / float(segmen)
		var arah = Vector2.RIGHT.rotated(sudut)
		titik_luar.append(arah * radius)
		titik_dalam.append(arah * maxf(4.0, radius * 0.78))
	cincin_luar.points = titik_luar
	cincin_dalam.points = titik_dalam
	cincin_luar.modulate.a = alpha
	cincin_dalam.modulate.a = alpha
