extends Area2D

@export var titik_kiri: Vector2 = Vector2(582, 176)
@export var titik_kanan: Vector2 = Vector2(646, 176)

func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and not body.get("sedang_dash") and not body.get("sedang_terjang"):
			var jarak_kiri: float = body.global_position.distance_to(titik_kiri)
			var jarak_kanan: float = body.global_position.distance_to(titik_kanan)
			var target: Vector2 = titik_kiri if jarak_kiri <= jarak_kanan else titik_kanan
			body.global_position = body.global_position.move_toward(target, 18.0)
