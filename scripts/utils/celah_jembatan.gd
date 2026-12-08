extends Area2D

@export var titik_kiri: Vector2 = Vector2(582, 176)
@export var titik_kanan: Vector2 = Vector2(646, 176)

@onready var label_petunjuk_dash: Label = get_node_or_null("../LabelPetunjukDash") as Label

func _ready() -> void:
	_perbarui_label_dash()
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_dash()

func _perbarui_label_dash() -> void:
	if label_petunjuk_dash:
		label_petunjuk_dash.text = GameManager.format_teks_tombol("[Shift] Dash")

func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and not body.get("sedang_dash") and not body.get("sedang_terjang"):
			var jarak_kiri: float = body.global_position.distance_to(titik_kiri)
			var jarak_kanan: float = body.global_position.distance_to(titik_kanan)
			var target: Vector2 = titik_kiri if jarak_kiri <= jarak_kanan else titik_kanan
			body.global_position = body.global_position.move_toward(target, 18.0)
