class_name GelombangResonansi
extends Node2D

var radius_awal: float = 10.0
var radius_maks: float = 280.0
var durasi: float = 0.55
var waktu: float = 0.0

var cincin_luar: Line2D
var cincin_dalam: Line2D

func _ready() -> void:
	z_index = 5
	cincin_luar = Line2D.new()
	cincin_luar.width = 3.5
	cincin_luar.default_color = Color(0.25, 0.92, 1.0, 0.95)
	cincin_luar.closed = true
	add_child(cincin_luar)
	
	cincin_dalam = Line2D.new()
	cincin_dalam.width = 2.0
	cincin_dalam.default_color = Color(0.88, 0.52, 0.98, 0.85)
	cincin_dalam.closed = true
	add_child(cincin_dalam)
	
	_gambar_cincin(radius_awal, 1.0)

func _process(delta: float) -> void:
	waktu += delta
	var t = clampf(waktu / durasi, 0.0, 1.0)
	var ease_t = 1.0 - pow(1.0 - t, 3.0)
	var r = lerpf(radius_awal, radius_maks, ease_t)
	_gambar_cincin(r, 1.0 - t)
	if waktu >= durasi:
		queue_free()

func _gambar_cincin(radius: float, alpha: float) -> void:
	var titik_luar = PackedVector2Array()
	var titik_dalam = PackedVector2Array()
	var segmen = 36
	for i in range(segmen):
		var sudut = TAU * float(i) / float(segmen)
		var arah = Vector2.RIGHT.rotated(sudut)
		titik_luar.append(arah * radius)
		titik_dalam.append(arah * maxf(4.0, radius * 0.84))
	cincin_luar.points = titik_luar
	cincin_dalam.points = titik_dalam
	cincin_luar.modulate.a = alpha
	cincin_dalam.modulate.a = alpha
